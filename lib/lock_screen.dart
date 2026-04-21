// lib/lock_screen.dart
import 'package:emi_locker/dpc_service.dart';
import 'package:emi_locker/emi_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class LockScreen extends StatefulWidget {
  final EmiInfo emiInfo;
  const LockScreen({super.key, required this.emiInfo});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulse;
  bool _paying = false;
  bool _showPaymentConfirm = false;
  bool _unlockSuccess = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hideUI();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _applyKiosk();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _hideUI();
  }

  void _hideUI() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky,
        overlays: []);
  }

  Future<void> _applyKiosk() async {
    final isOwner = await DeviceService.isDeviceOwner();
    if (isOwner && mounted) await DeviceService.startLockTask();
    if (mounted) _hideUI();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulse.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emi = widget.emiInfo;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D14),
        body: GestureDetector(
          onVerticalDragStart: (_) {},
          onHorizontalDragStart: (_) {},
          child: _unlockSuccess
              ? _successScreen()
              : _showPaymentConfirm
                  ? _confirmScreen(emi)
                  : _lockScreen(emi),
        ),
      ),
    );
  }

  // ── 1. Lock Screen ────────────────────────────────────────────────────────
  Widget _lockScreen(EmiInfo emi) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _header(),
            const SizedBox(height: 32),
            _lockIcon(),
            const SizedBox(height: 28),
            _emiCard(emi),
            const SizedBox(height: 16),
            if (emi.isOverdue) _overdueAlert(emi),
            const Spacer(),
            _payButton(emi),
            const SizedBox(height: 10),
            _callButton(emi),
            const SizedBox(height: 16),
            Text(
              'Device ID: ${emi.deviceId}  ·  EMI Locker DPC',
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 9, color: const Color(0xFF374151)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── 2. Payment Confirm Screen ─────────────────────────────────────────────
  Widget _confirmScreen(EmiInfo emi) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
              ),
              child: const Icon(Icons.payment_rounded,
                  color: Color(0xFFF59E0B), size: 36),
            ),
            const SizedBox(height: 24),
            Text('Payment Verify Karo',
                style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
            const SizedBox(height: 8),
            Text(
              'Kya aapka \u20b9${emi.emiAmount.toStringAsFixed(0)} ka\npayment complete hua?',
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF9CA3AF),
                  height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _paying ? null : _confirmPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: _paying
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check_circle_outline, size: 20),
                label: Text(
                  _paying ? 'Unlock ho raha hai...' : 'Haan, Payment Ho Gaya',
                  style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () =>
                    setState(() => _showPaymentConfirm = false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF9CA3AF),
                  side: const BorderSide(color: Color(0xFF374151)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: Text('Wapas Jao',
                    style: GoogleFonts.poppins(fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Unlock Success Screen ──────────────────────────────────────────────
  Widget _successScreen() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981).withValues(alpha: 0.15),
                border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.5),
                    width: 2),
              ),
              child: const Icon(Icons.lock_open_rounded,
                  color: Color(0xFF10B981), size: 48),
            ),
            const SizedBox(height: 28),
            Text('Device Unlock Ho Gaya!',
                style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'EMI payment ke liye shukriya.\nAb aap apna phone normally use kar sakte hain.',
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF9CA3AF),
                  height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text('Phone Use Karein',
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Actions ───────────────────────────────────────────────────────────────
  Future<void> _pay(EmiInfo emi) async {
    setState(() => _paying = true);
    try {
      final uri = Uri.parse(emi.paymentLink);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      if (mounted) setState(() => _showPaymentConfirm = true);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  Future<void> _confirmPayment() async {
    setState(() => _paying = true);
    await DeviceService.unlockDevice();
    await EmiInfo.clearLocal();
    if (mounted) setState(() { _paying = false; _unlockSuccess = true; });
  }

  // ── Widgets ───────────────────────────────────────────────────────────────
  Widget _header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('EMI LOCKER',
            style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFEF4444),
                letterSpacing: 2)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A22),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) => Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(
                        const Color(0xFFEF4444),
                        const Color(0xFFEF4444).withValues(alpha: 0.3),
                        _pulse.value),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text('LOCKED',
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: const Color(0xFFEF4444),
                      letterSpacing: 1)),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms);
  }

  Widget _lockIcon() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, child) => Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFEF4444).withValues(alpha: 0.1),
              border: Border.all(
                color: Color.lerp(
                    const Color(0xFFEF4444).withValues(alpha: 0.6),
                    const Color(0xFFEF4444).withValues(alpha: 0.2),
                    _pulse.value)!,
                width: 1.5,
              ),
            ),
            child: child,
          ),
          child: const Icon(Icons.lock_rounded,
              color: Color(0xFFEF4444), size: 36),
        ),
        const SizedBox(height: 14),
        Text('Device Locked',
            style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
        const SizedBox(height: 4),
        Text('EMI payment pending hai',
            style: GoogleFonts.jetBrainsMono(
                fontSize: 11, color: const Color(0xFF6B7280))),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 600.ms);
  }

  Widget _emiCard(EmiInfo emi) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFFEF4444).withValues(alpha: 0.2)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(children: [
            const Icon(Icons.smartphone, color: Color(0xFF6B7280), size: 14),
            const SizedBox(width: 6),
            Text(emi.productName,
                style: GoogleFonts.poppins(
                    fontSize: 12, color: const Color(0xFF9CA3AF))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _stat('Total EMI', '₹${emi.totalAmount.toStringAsFixed(0)}'),
            const Spacer(),
            _stat('Paid', '₹${emi.paidAmount.toStringAsFixed(0)}'),
          ]),
          const SizedBox(height: 10),
          Stack(children: [
            Container(
                height: 6,
                decoration: BoxDecoration(
                    color: const Color(0xFF111118),
                    borderRadius: BorderRadius.circular(3))),
            FractionallySizedBox(
              widthFactor: emi.progressPercent / 100,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFFEF4444), Color(0xFFF87171)]),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${emi.paidEmis}/${emi.totalEmis} EMI paid',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 10, color: const Color(0xFF6B7280))),
            Text('${emi.progressPercent.toStringAsFixed(0)}% complete',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 10, color: const Color(0xFF6B7280))),
          ]),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF2D2D38), height: 1),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _stat('Due Date', _fmtDate(emi.dueDate),
                color: const Color(0xFFEF4444)),
            _stat('Due Amount', '₹${emi.emiAmount.toStringAsFixed(0)}',
                color: const Color(0xFFF59E0B)),
          ]),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms, duration: 600.ms);
  }

  Widget _stat(String label, String value, {Color? color}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 9,
                  color: const Color(0xFF6B7280),
                  letterSpacing: 0.8)),
          const SizedBox(height: 2),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: color ?? Colors.white)),
        ],
      );

  Widget _overdueAlert(EmiInfo emi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => Container(
            width: 7, height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(
                  const Color(0xFFEF4444),
                  const Color(0xFFEF4444).withValues(alpha: 0.2),
                  _pulse.value),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${emi.daysOverdue} din se EMI pending — isliye device lock hai',
            style: GoogleFonts.poppins(
                fontSize: 11, color: const Color(0xFFFCA5A5)),
          ),
        ),
      ]),
    ).animate().fadeIn(delay: 600.ms).shake(duration: 600.ms, delay: 800.ms);
  }

  Widget _payButton(EmiInfo emi) {
    return SizedBox(
      width: double.infinity, height: 52,
      child: ElevatedButton(
        onPressed: _paying ? null : () => _pay(emi),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: _paying
            ? const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : Text('Abhi EMI Bharo — ₹${emi.emiAmount.toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    ).animate().fadeIn(delay: 700.ms, duration: 500.ms);
  }

  Widget _callButton(EmiInfo emi) {
    return SizedBox(
      width: double.infinity, height: 46,
      child: OutlinedButton.icon(
        onPressed: () => launchUrl(Uri.parse('tel:${emi.financePhone}')),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF9CA3AF),
          side: const BorderSide(color: Color(0xFF374151)),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        icon: const Icon(Icons.phone_outlined, size: 16),
        label: Text('${emi.financeCompany} se baat karo',
            style: GoogleFonts.poppins(fontSize: 12)),
      ),
    ).animate().fadeIn(delay: 800.ms, duration: 500.ms);
  }

  String _fmtDate(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
                'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}
