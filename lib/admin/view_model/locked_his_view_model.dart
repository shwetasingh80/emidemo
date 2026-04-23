import 'package:emi_locker/admin/model/lock_his_model.dart';
import 'package:emi_locker/admin/repo/lock_history_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class LockedUserState {
  const LockedUserState();
}

class LockedUserInitial extends LockedUserState {
  const LockedUserInitial();
}

class LockedLoading extends LockedUserState {
  const LockedLoading();
}

class LockedUserSuccess extends LockedUserState {
  final List<Data> lockedUsers;
  final String? message;
  const LockedUserSuccess({required this.lockedUsers, this.message});
}

class LockedUserError extends LockedUserState {
  final String error;
  const LockedUserError(this.error);
}

class LockedHisViewModel extends Notifier<LockedUserState> {
  @override
  LockedUserState build() => const LockedUserInitial();

  Future<void> getBookingHisApi() async {
    state = const LockedLoading();
    try {
      final value = await ref.read(lockedHisRepoProvider).getLockedUsersApi();
      if (value.success == true) {
        state = LockedUserSuccess(
          lockedUsers: value.data ?? [],
          message: value.message,
        );
      } else {
        state = LockedUserError(value.message ?? 'Something went wrong');
      }
    } catch (e, st) {
      debugPrint('ViewModel error: $e\n$st');
      state = LockedUserError(e.toString());
    }
  }
}

final getLockedUserProvider =
    NotifierProvider<LockedHisViewModel, LockedUserState>(
  LockedHisViewModel.new,
);
