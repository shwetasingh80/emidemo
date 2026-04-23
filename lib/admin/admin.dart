import 'package:emi_locker/admin/model/lock_his_model.dart';
import 'package:emi_locker/admin/view_model/lock_unlock_view_model.dart';
import 'package:emi_locker/admin/view_model/locked_his_view_model.dart';
import 'package:emi_locker/dpc_service.dart';
import 'package:emi_locker/emi_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(getLockedUserProvider.notifier).getBookingHisApi(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(getLockedUserProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: switch (state) {
                LockedLoading() => const Center(
                  child: CircularProgressIndicator(color: Color(0xFFEF4444)),
                ),
                LockedUserError(:final error) => Center(
                  child: Text(
                    error,
                    style: GoogleFonts.poppins(color: Colors.red),
                  ),
                ),
                LockedUserSuccess(lockedUsers: final lockedUser) =>
                  _buildContent(lockedUser),
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(List<Data> items) {
    final lockedCount = items.where((d) => d.isLocked == true).length;
    final unlockedCount = items.where((d) => d.isLocked == false).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsGrid(items.length, lockedCount, unlockedCount),
          const SizedBox(height: 20),
          _buildHistoryList(items),
        ],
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
                    color: const Color(0xFF111827),
                  ),
                ),
                TextSpan(
                  text: 'LOCKER',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFEF4444),
                  ),
                ),
                TextSpan(
                  text: '  Admin',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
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
            onPressed: () =>
                ref.read(getLockedUserProvider.notifier).getBookingHisApi(),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFEF4444),
            ),
            child: Center(
              child: Text(
                'A',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(int total, int locked, int unlocked) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'OVERVIEW',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10,
            color: const Color(0xFF9CA3AF),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.6,
          children: [
            _statCard(
              '$total',
              'Total Records',
              color: const Color(0xFF111827),
            ),
            _statCard('$locked', 'Locked', color: const Color(0xFFEF4444)),
            _statCard('$unlocked', 'Unlocked', color: const Color(0xFF10B981)),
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
          Text(
            value,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            style: GoogleFonts.jetBrainsMono(
              fontSize: 9,
              color: const Color(0xFF9CA3AF),
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<Data> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'LOCK HISTORY',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                color: const Color(0xFF9CA3AF),
                letterSpacing: 1.5,
              ),
            ),
            Text(
              '${items.length} records',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                color: const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(items.length, (i) => _buildHistoryCard(items[i], i)),
      ],
    );
  }

  Widget _buildHistoryCard(Data item, int index) {
    final isLocked = item.isLocked == true;
    final color = isLocked ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    final bgColor = isLocked
        ? const Color(0xFFFEE2E2)
        : const Color(0xFFD1FAE5);
    final initials = (item.actionBy ?? 'A').substring(0, 1).toUpperCase();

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
                        shape: BoxShape.circle,
                        color: color,
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.imei ?? '-',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          Text(
                            'By: ${item.actionBy ?? '-'} · #${item.id}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10,
                              color: const Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.lockAction ?? '-',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: const Color(0xFFF3F4F6)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 12,
                      color: const Color(0xFF9CA3AF),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.reason ?? '-',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ),
                    Text(
                      _formatDate(item.actionDate),
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _actionButton(
                        label: 'Lock',
                        icon: Icons.lock_rounded,
                        color: const Color(0xFFEF4444),
                        onTap: () => _lockAction(item),
                        disabled: isLocked,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _actionButton(
                        label: 'Unlock',
                        icon: Icons.lock_open_rounded,
                        color: const Color(0xFF10B981),
                        onTap: () => _unlockAction(item),
                        disabled: !isLocked,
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
          delay: Duration(milliseconds: 100 * index),
          duration: 400.ms,
        )
        .slideX(begin: 0.05, end: 0);
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return dateStr;
    }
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
              : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: disabled
                ? const Color(0xFFE5E7EB)
                : color.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 12,
              color: disabled ? const Color(0xFFD1D5DB) : color,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: disabled ? const Color(0xFFD1D5DB) : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _lockAction(Data item) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Want to Device Lock?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'IMEI: ${item.imei}',
              style: GoogleFonts.jetBrainsMono(fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: 'Reason',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) return;
              Navigator.pop(context);
              await ref
                  .read(lockUnlockProvider.notifier)
                  .lockDevice(item.imei!, reason);
              final lockState = ref.read(lockUnlockProvider);
              if (!context.mounted) return;
              if (lockState is LockUnlockSuccess) {
                // EmiInfo locally save karo taaki splash screen detect kar sake
                final emi = EmiInfo.mockData().copyWith(
                  isLocked: true,
                  deviceId: item.imei ?? '',
                  dueDate: DateTime.now().subtract(const Duration(days: 1)),
                );
                await emi.saveLocally();
                await emi.saveForOverlay();
                await DeviceService.lockDevice();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(lockState.message),
                    backgroundColor: const Color(0xFFEF4444),
                  ),
                );
                ref.read(getLockedUserProvider.notifier).getBookingHisApi();
                // Lock screen pe navigate karo
                Navigator.pushReplacementNamed(
                  context,
                  '/lock',
                  arguments: emi,
                );
              } else if (lockState is LockUnlockError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(lockState.error),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: Text(
              'Lock',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _unlockAction(Data item) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Want to Device Unlock?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'IMEI: ${item.imei}',
              style: GoogleFonts.jetBrainsMono(fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonController,
              decoration: InputDecoration(
                labelText: 'Reason',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) return;
              Navigator.pop(context);
              await ref
                  .read(lockUnlockProvider.notifier)
                  .unlockDevice(item.imei!, reason);
              final unlockState = ref.read(lockUnlockProvider);
              if (!context.mounted) return;
              if (unlockState is LockUnlockSuccess) {
                await DeviceService.unlockDevice();
                await EmiInfo.clearLocal();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(unlockState.message),
                    backgroundColor: const Color(0xFF10B981),
                  ),
                );
                ref.read(getLockedUserProvider.notifier).getBookingHisApi();
              } else if (unlockState is LockUnlockError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(unlockState.error),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
            ),
            child: Text(
              'Unlock',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
