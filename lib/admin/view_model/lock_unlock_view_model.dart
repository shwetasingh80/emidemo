import 'package:emi_locker/admin/repo/lock_unlock_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class LockUnlockState {
  const LockUnlockState();
}

class LockUnlockInitial extends LockUnlockState {
  const LockUnlockInitial();
}

class LockUnlockLoading extends LockUnlockState {
  const LockUnlockLoading();
}

class LockUnlockSuccess extends LockUnlockState {
  final String message;
  const LockUnlockSuccess(this.message);
}

class LockUnlockError extends LockUnlockState {
  final String error;
  const LockUnlockError(this.error);
}

class LockUnlockViewModel extends Notifier<LockUnlockState> {
  @override
  LockUnlockState build() => const LockUnlockInitial();

  Future<void> lockDevice(String imei, String reason) async {
    state = const LockUnlockLoading();
    try {
      final result = await ref
          .read(lockUnlockRepoProvider)
          .lockDevice(imei, reason);
      if (result.success == true) {
        state = LockUnlockSuccess(
          result.message ?? 'Device locked successfully',
        );
      } else {
        state = LockUnlockError(result.message ?? 'Lock failed');
      }
    } catch (e, st) {
      debugPrint('LockUnlock error: $e\n$st');
      state = LockUnlockError(e.toString());
    }
  }

  Future<void> unlockDevice(String imei, String reason) async {
    state = const LockUnlockLoading();
    try {
      final result = await ref
          .read(lockUnlockRepoProvider)
          .unlockDevice(imei, reason);
      if (result.success == true) {
        state = LockUnlockSuccess(
          result.message ?? 'Device unlocked successfully',
        );
      } else {
        state = LockUnlockError(result.message ?? 'Unlock failed');
      }
    } catch (e, st) {
      debugPrint('LockUnlock error: $e\n$st');
      state = LockUnlockError(e.toString());
    }
  }
}

final lockUnlockProvider =
    NotifierProvider<LockUnlockViewModel, LockUnlockState>(
      LockUnlockViewModel.new,
    );
