// lib/admin.dart
import 'package:emi_locker/dpc_service.dart';
import 'package:emi_locker/emi_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

enum DeviceStatus { locked, active, dueSoon }

class _DeviceItem {
  final String id;
  final String name;
  final String initials;
  final String device;
  final Color color;
  DeviceStatus status;
  double dueAmount;
  int daysOverdue;

  _DeviceItem({
    required this.id,
    required this.name,
    required this.initials,
    required this.device,
    required this.color,
    required this.status,
    required this.dueAmount,
    required this.daysOverdue,
  });
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final List<_DeviceItem> _devices = [
    _DeviceItem(id: '2041', name: 'Ramesh Sharma', initials: 'RS',
        device: 'Redmi Note 13', status: DeviceStatus.locked,
        dueAmount: 4800, daysOverdue: 6, color: const Color(0xFFEF4444)),
    _DeviceItem(id: '1887', name: 'Priya Kumari', initials: 'PK',
        device: 'Samsung A35', status: DeviceStatus.active,
        dueAmount: 0, daysOverdue: 0, color: const Color(0xFF10B981)),
    _DeviceItem(id: '2108', name: 'Anil Verma', initials: 'AV',
        device: 'Vivo Y38', status: DeviceStatus.dueSoon,
        dueAmount: 3600, daysOverdue: 0, color: const Color(0xFFF59E0B)),
    _DeviceItem(id: '1654', name: 'Sunita Devi', initials: 'SD',
        device: 'Realme C55', status: DeviceStatus.active,
        dueAmount: 0, daysOverdue: 0, color: const Color(0xFF8B5CF6)),
    _DeviceItem(id: '2250', name: 'Mukesh Patel', initials: 'MP',
        device: 'Oppo A78', status: DeviceStatus.locked,
        dueAmount: 5200, daysOverdue: 3, color: const Color(0xFFEF4444)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsGrid(),
                    const SizedBox(height: 20),
                    _buildAlertBanner(),
                    const SizedBox(height: 20),
                    _buildDeviceList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                    text: 'EMI ',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF111827))),
                TextSpan(
                    text: 'LOCKER',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEF4444))),
                TextSpan(
                    text: '  Admin',
                    style: GoogleFonts.jetBrainsMono(
                        fontSize: 11, color: const Color(0xFF9CA3AF))),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.qr_code_rounded, color: Color(0xFFEF4444)),
            tooltip: 'New Device Provision',
            onPressed: () => Navigator.pushNamed(context, '/provisioning'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF6B7280)),
            onPressed: () => setState(() {}),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFFEF4444)),
            child: Center(
              child: Text('A',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    final lockedCount =
        _devices.where((d) => d.status == DeviceStatus.locked).length;
    final activeCount =
        _devices.where((d) => d.status == DeviceStatus.active).length;
    final totalDue = _devices
        .where((d) => d.status == DeviceStatus.locked)
        .fold(0.0, (sum, d) => sum + d.dueAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('OVERVIEW',
            style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                color: const Color(0xFF9CA3AF),
                letterSpacing: 1.5)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: [
            _statCard('${_devices.length}', 'Total Devices',
                color: const Color(0xFF111827)),
            _statCard('$lockedCount', 'Locked',
                color: const Color(0xFFEF4444)),
            _statCard('$activeCount', 'Active',
                color: const Color(0xFF10B981)),
            _statCard('₹${totalDue.toStringAsFixed(0)}', 'Pending EMI',
                color: const Color(0xFFF59E0B)),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _statCard(String value, String label, {required Color color}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: color)),
          const SizedBox(height: 2),
          Text(label.toUpperCase(),
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 9,
                  color: const Color(0xFF9CA3AF),
                  letterSpacing: 0.8)),
        ],
      ),
    );
  }

  Widget _buildAlertBanner() {
    final overdue = _devices.where((d) => d.daysOverdue > 0).toList();
    if (overdue.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFFDC2626), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${overdue.length} device(s) overdue hain — immediate action zaruri hai',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: const Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).shake(delay: 500.ms, duration: 500.ms);
  }

  Widget _buildDeviceList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('DEVICES',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    color: const Color(0xFF9CA3AF),
                    letterSpacing: 1.5)),
            Text('${_devices.length} total',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 10, color: const Color(0xFF9CA3AF))),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(
            _devices.length, (i) => _buildDeviceCard(_devices[i], i)),
      ],
    );
  }

  Widget _buildDeviceCard(_DeviceItem device, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle, color: device.color),
                  child: Center(
                    child: Text(device.initials,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(device.name,
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF111827))),
                      Text('${device.device} · #${device.id}',
                          style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              color: const Color(0xFF9CA3AF))),
                    ],
                  ),
                ),
                _statusBadge(device.status),
              ],
            ),
          ),
          if (device.status != DeviceStatus.active) ...[
            Container(height: 1, color: const Color(0xFFF3F4F6)),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    device.daysOverdue > 0
                        ? Icons.access_time
                        : Icons.schedule,
                    size: 12,
                    color: device.daysOverdue > 0
                        ? const Color(0xFFEF4444)
                        : const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    device.daysOverdue > 0
                        ? '${device.daysOverdue} din overdue'
                        : 'Due soon',
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: device.daysOverdue > 0
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFF59E0B)),
                  ),
                  const Spacer(),
                  Text('₹${device.dueAmount.toStringAsFixed(0)} pending',
                      style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF374151))),
                ],
              ),
            ),
          ],
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _actionButton(
                    label: 'Lock',
                    icon: Icons.lock_rounded,
                    color: const Color(0xFFEF4444),
                    onTap: () => _lockDevice(device),
                    disabled: device.status == DeviceStatus.locked,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    label: 'Unlock',
                    icon: Icons.lock_open_rounded,
                    color: const Color(0xFF10B981),
                    onTap: () => _unlockDevice(device),
                    disabled: device.status == DeviceStatus.active,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    label: 'Details',
                    icon: Icons.info_outline_rounded,
                    color: const Color(0xFF6B7280),
                    onTap: () => _showDeviceDetails(device),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(
        delay: Duration(milliseconds: 100 * index), duration: 400.ms)
        .slideX(begin: 0.05, end: 0);
  }

  Widget _statusBadge(DeviceStatus status) {
    final (label, bg, fg) = switch (status) {
      DeviceStatus.locked =>
      ('Locked', const Color(0xFFFEE2E2), const Color(0xFFB91C1C)),
      DeviceStatus.active =>
      ('Active', const Color(0xFFD1FAE5), const Color(0xFF065F46)),
      DeviceStatus.dueSoon =>
      ('Due Soon', const Color(0xFFFEF3C7), const Color(0xFF92400E)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
      BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: GoogleFonts.jetBrainsMono(
              fontSize: 9, fontWeight: FontWeight.w500, color: fg)),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool disabled = false,
  }) {
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: disabled
              ? const Color(0xFFF3F4F6)
              : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: disabled
                ? const Color(0xFFE5E7EB)
                : color.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 12,
                color: disabled ? const Color(0xFFD1D5DB) : color),
            const SizedBox(width: 4),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color:
                    disabled ? const Color(0xFFD1D5DB) : color)),
          ],
        ),
      ),
    );
  }

  // ── Actions ───────────────────────────────────────────────────────────────
  void _lockDevice(_DeviceItem device) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Device Lock Karo?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('${device.name} ka device lock ho jaayega. Wo kuch bhi use nahi kar payega.',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // PEHLE data save karo, PHIR lock karo
              final emi = EmiInfo.mockData().copyWith(
                isLocked: true,
                dueDate: DateTime.now().subtract(const Duration(days: 3)),
              );
              await emi.saveLocally();
              await emi.saveForOverlay();
              // Ab lock karo - overlay mein data already hai
              await DeviceService.lockDevice();
              setState(() => device.status = DeviceStatus.locked);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Device lock ho gaya'),
                  backgroundColor: Color(0xFFEF4444),
                ));
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444)),
            child: Text('Lock Karo',
                style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _unlockDevice(_DeviceItem device) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Device Unlock Karo?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
            '${device.name} ka device unlock ho jaayega. EMI payment confirm hai?',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.poppins())),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await DeviceService.unlockDevice();
              // Local state clear karo
              await EmiInfo.clearLocal();
              setState(() {
                device.status = DeviceStatus.active;
                device.dueAmount = 0;
                device.daysOverdue = 0;
              });
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${device.name} ka device unlock ho gaya'),
                  backgroundColor: const Color(0xFF10B981),
                ));
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981)),
            child: Text('Unlock Karo',
                style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeviceDetails(_DeviceItem device) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device Details',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            _detailRow('Device ID', '#${device.id}'),
            _detailRow('Customer', device.name),
            _detailRow('Device', device.device),
            _detailRow('Status', device.status.name.toUpperCase()),
            if (device.dueAmount > 0)
              _detailRow('Due Amount', '₹${device.dueAmount.toStringAsFixed(0)}'),
            if (device.daysOverdue > 0)
              _detailRow('Days Overdue', '${device.daysOverdue} din'),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: const Color(0xFF6B7280))),
          Text(value,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF111827))),
        ],
      ),
    );
  }
}