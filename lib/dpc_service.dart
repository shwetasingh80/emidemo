import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class DeviceService {
  static const _ch = MethodChannel('emi_locker/device');

  static Future<bool> isDeviceOwner() async {
    try {
      return await _ch.invokeMethod<bool>('isDeviceOwner') ?? false;
    } catch (e) {
      debugPrint('isDeviceOwner: $e');
      return false;
    }
  }

  static Future<bool> isDeviceAdminActive() async {
    try {
      return await _ch.invokeMethod<bool>('isDeviceAdminActive') ?? false;
    } catch (e) {
      debugPrint('isDeviceAdminActive: $e');
      return false;
    }
  }

  static Future<bool> isLocked() async {
    try {
      return await _ch.invokeMethod<bool>('isLocked') ?? false;
    } catch (e) {
      debugPrint('isLocked: $e');
      return false;
    }
  }

  static Future<bool> lockDevice() async {
    try {
      return await _ch.invokeMethod<bool>('lockDevice') ?? false;
    } catch (e) {
      debugPrint('lockDevice: $e');
      return false;
    }
  }

  static Future<bool> unlockDevice() async {
    try {
      return await _ch.invokeMethod<bool>('unlockDevice') ?? false;
    } catch (e) {
      debugPrint('unlockDevice: $e');
      return false;
    }
  }

  static Future<bool> releaseDevice() async {
    try {
      return await _ch.invokeMethod<bool>('releaseDevice') ?? false;
    } catch (e) {
      debugPrint('releaseDevice: $e');
      return false;
    }
  }

  static Future<void> startLockTask() async {
    try {
      await _ch.invokeMethod('startLockTask');
    } catch (_) {}
  }

  static Future<void> stopLockTask() async {
    try {
      await _ch.invokeMethod('stopLockTask');
    } catch (_) {}
  }

  static Future<bool> hasOverlayPermission() async {
    try {
      return await _ch.invokeMethod<bool>('hasOverlayPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    try {
      await _ch.invokeMethod('requestOverlayPermission');
    } catch (_) {}
  }

  static Future<void> enableAdmin() async {
    try {
      await _ch.invokeMethod('enableAdmin');
    } catch (_) {}
  }

  static Future<bool> isAccessibilityEnabled() async {
    try {
      return await _ch.invokeMethod<bool>('isAccessibilityEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestAccessibilityPermission() async {
    try {
      await _ch.invokeMethod('requestAccessibilityPermission');
    } catch (_) {}
  }

  static Future<void> hideOverlay() async {
    try {
      await _ch.invokeMethod('hideOverlay');
    } catch (_) {}
  }

  static Future<void> showOverlay() async {
    try {
      await _ch.invokeMethod('showOverlay');
    } catch (_) {}
  }

}
