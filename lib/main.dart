// lib/main.dart
import 'package:emi_locker/admin.dart';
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
    // Background mein bhi lock state check hoti hai
    return true;
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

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
      home: const _SplashChecker(),
      routes: {
        '/lock': (ctx) {
          final emi = ModalRoute.of(ctx)!.settings.arguments as EmiInfo?;
          return LockScreen(emiInfo: emi ?? EmiInfo.mockData());
        },
        '/admin': (ctx) => const AdminDashboardScreen(),
        '/home': (ctx) => const _HomeScreen(),
        '/provisioning': (ctx) => const ProvisioningScreen(),
      },
    );
  }
}

// ── Splash - check karo locked hai ya nahi ────────────────────────────────
class _SplashChecker extends StatefulWidget {
  const _SplashChecker();
  @override
  State<_SplashChecker> createState() => _SplashCheckerState();
}

class _SplashCheckerState extends State<_SplashChecker> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    // TESTING: Native lock check + mock data fallback
    final isLocked = await DeviceService.isLocked();
    final emi = await EmiInfo.loadFromLocal();

    if (!mounted) return;

    if (isLocked || emi?.isLocked == true) {
      Navigator.pushReplacementNamed(context, '/lock',
          arguments: emi ?? EmiInfo.mockData());
    } else {
      Navigator.pushReplacementNamed(context, '/home');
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
                color: const Color(0xFFEF4444).withOpacity(0.15),
                border: Border.all(
                  color: const Color(0xFFEF4444).withOpacity(0.4),
                  width: 1.5,
                ),
              ),
              child: const Icon(Icons.lock_rounded,
                  color: Color(0xFFEF4444), size: 32),
            ),
            const SizedBox(height: 20),
            const Text('EMI LOCKER',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3)),
            const SizedBox(height: 40),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Color(0xFFEF4444)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Home Screen - normal user screen ─────────────────────────────────────
class _HomeScreen extends StatefulWidget {
  const _HomeScreen();
  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  bool _isAdmin = false;
  bool _hasOverlay = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final admin = await DeviceService.isDeviceAdminActive();
    final overlay = await DeviceService.hasOverlayPermission();
    if (mounted) setState(() { _isAdmin = admin; _hasOverlay = overlay; });
    // Overlay permission nahi hai to Google Maps jaisa dialog dikhao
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
              child: const Icon(Icons.layers_rounded,
                  color: Color(0xFFEF4444), size: 22),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Permission Required',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'EMI Locker ko "Appear on Top" permission chahiye taaki:',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
            const SizedBox(height: 12),
            _permissionPoint('🔒', 'EMI due hone pe screen lock ho sake'),
            _permissionPoint('📱', 'Lock screen sab apps ke upar dikhe'),
            _permissionPoint('🚫', 'User lock bypass na kar sake'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Baad Mein',
                style: TextStyle(color: Colors.grey)),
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
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Allow Karo'),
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
            child: Text(text,
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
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
            const Text('Sab EMI current hai'),
            const SizedBox(height: 32),

            // Device Admin status
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isAdmin ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _isAdmin ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isAdmin ? Icons.verified_user : Icons.warning_amber_rounded,
                    color: _isAdmin ? const Color(0xFF065F46) : const Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isAdmin ? 'Device Admin: Active ✅' : 'Device Admin: OFF ❌',
                    style: TextStyle(
                      color: _isAdmin ? const Color(0xFF065F46) : const Color(0xFFDC2626),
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
                color: _hasOverlay ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _hasOverlay ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _hasOverlay ? Icons.layers_rounded : Icons.layers_clear_rounded,
                    color: _hasOverlay ? const Color(0xFF065F46) : const Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _hasOverlay ? 'Overlay: Active ✅' : 'Overlay: OFF ❌',
                    style: TextStyle(
                      color: _hasOverlay ? const Color(0xFF065F46) : const Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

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
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Device Admin Enable Karo',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),

            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/admin'),
              child: const Text('Admin Panel'),
            ),
          ],
        ),
      ),
    );
  }
}
