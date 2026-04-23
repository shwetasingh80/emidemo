import 'package:emi_locker/admin/admin.dart';
import 'package:emi_locker/auth/login_screen.dart';
import 'package:emi_locker/auth/token_service.dart';
import 'package:emi_locker/dpc_service.dart';
import 'package:emi_locker/emi_model.dart';
import 'package:emi_locker/lock_screen.dart';
import 'package:emi_locker/provisioning_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    return true;
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  await Workmanager().registerPeriodicTask(
    'emi_periodic_check',
    'emi_check_task',
    frequency: const Duration(hours: 12),
    constraints: Constraints(networkType: NetworkType.connected),
  );

  runApp(const ProviderScope(child: EmiLockerApp()));
}

class EmiLockerApp extends StatelessWidget {
  const EmiLockerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMI Locker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFEF4444),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const SplashChecker(),
      routes: {
        '/lock': (ctx) {
          final emi = ModalRoute.of(ctx)!.settings.arguments as EmiInfo?;
          return LockScreen(emiInfo: emi ?? EmiInfo.mockData());
        },
        '/admin': (ctx) => const AdminDashboardScreen(),
        '/home': (ctx) => const HomeScreen(),
        '/provisioning': (ctx) => const ProvisioningScreen(),
        '/login': (ctx) => const LoginScreen(),
      },
    );
  }
}

// ── Splash - check karo locked hai ya nahi ────────────────────────────────
class SplashChecker extends StatefulWidget {
  const SplashChecker({super.key});
  @override
  State<SplashChecker> createState() => _SplashCheckerState();
}

class _SplashCheckerState extends State<SplashChecker> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    // Pehle lock check karo
    final emi = await EmiInfo.loadFromLocal();
    if (emi?.isLocked == true) {
      Navigator.pushReplacementNamed(context, '/lock', arguments: emi);
      return;
    }

    // Phir login check karo
    final isLoggedIn = await TokenService.isLoggedIn();
    if (!mounted) return;
    if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                border: Border.all(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: Color(0xFFEF4444),
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'EMI LOCKER',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 40),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Home Screen - normal user screen ─────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isAdmin = false;
  bool _hasOverlay = false;
  bool _hasAccessibility = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final admin = await DeviceService.isDeviceAdminActive();
    final overlay = await DeviceService.hasOverlayPermission();
    final accessibility = await DeviceService.isAccessibilityEnabled();
    if (mounted) {
      setState(() {
        _isAdmin = admin;
        _hasOverlay = overlay;
        _hasAccessibility = accessibility;
      });
    }
    if (!overlay && mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) _showOverlayPermissionDialog();
    }
  }

  void _showOverlayPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.layers_rounded,
                color: Color(0xFFEF4444),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Permission Required',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Allow th permission of EMI Locker for "Appear on Top" because:',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            _permissionPoint('🔒', 'Lock the device when EMI is due.'),
            _permissionPoint(
              '📱',
              'The lock screen should overlay all applications.',
            ),
            _permissionPoint(
              '🚫',
              'The user should not be able to bypass the lock.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              DeviceService.requestOverlayPermission();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Allow'),
          ),
        ],
      ),
    );
  }

  Widget _permissionPoint(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EMI Locker')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 64),
            const SizedBox(height: 16),
            const Text('Device Active', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            const Text('All Current EMI'),
            const SizedBox(height: 32),

            // Device Admin status
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isAdmin
                    ? const Color(0xFFD1FAE5)
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _isAdmin
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isAdmin
                        ? Icons.verified_user
                        : Icons.warning_amber_rounded,
                    color: _isAdmin
                        ? const Color(0xFF065F46)
                        : const Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isAdmin ? 'Device Admin: Active ✅' : 'Device Admin: OFF ❌',
                    style: TextStyle(
                      color: _isAdmin
                          ? const Color(0xFF065F46)
                          : const Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Overlay status
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _hasOverlay
                    ? const Color(0xFFD1FAE5)
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _hasOverlay
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _hasOverlay
                        ? Icons.layers_rounded
                        : Icons.layers_clear_rounded,
                    color: _hasOverlay
                        ? const Color(0xFF065F46)
                        : const Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _hasOverlay ? 'Overlay: Active ✅' : 'Overlay: OFF ❌',
                    style: TextStyle(
                      color: _hasOverlay
                          ? const Color(0xFF065F46)
                          : const Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            // Accessibility/Protection status
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _hasAccessibility
                    ? const Color(0xFFD1FAE5)
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _hasAccessibility
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _hasAccessibility
                        ? Icons.security
                        : Icons.security_outlined,
                    color: _hasAccessibility
                        ? const Color(0xFF065F46)
                        : const Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _hasAccessibility
                        ? 'Uninstall Protection: ON ✅'
                        : 'Uninstall Protection: OFF ❌',
                    style: TextStyle(
                      color: _hasAccessibility
                          ? const Color(0xFF065F46)
                          : const Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (!_hasAccessibility)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await DeviceService.requestAccessibilityPermission();
                    await Future.delayed(const Duration(seconds: 2));
                    _checkPermissions();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.security),
                  label: const Text(
                    'Uninstall Protection should be Enable',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),

            const SizedBox(height: 8),

            // Agar admin active nahi hai to enable button dikhao
            if (!_isAdmin)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await DeviceService.enableAdmin();
                    await Future.delayed(const Duration(seconds: 1));
                    _checkPermissions();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text(
                    'Device Admin should be Enable',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),

            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: const Text('Admin Login'),
            ),
          ],
        ),
      ),
    );
  }
}
