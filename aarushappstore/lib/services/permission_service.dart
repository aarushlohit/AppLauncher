import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

enum PermissionResult {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

class PermissionService {
  static final PermissionService _instance = PermissionService._();

  factory PermissionService() => _instance;

  PermissionService._();

  // Check if storage permission is granted
  Future<bool> hasStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      if (sdkInt >= 33) {
        // Android 13+ doesn't need storage permission for app-specific directories
        return true;
      } else if (sdkInt >= 30) {
        // Android 11-12: Check manage external storage
        return await Permission.manageExternalStorage.isGranted;
      } else {
        // Android 10 and below
        return await Permission.storage.isGranted;
      }
    }
    return true;
  }

  // Request storage permission
  Future<PermissionResult> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      if (sdkInt >= 33) {
        // Android 13+: No storage permission needed for Downloads
        return PermissionResult.granted;
      } else if (sdkInt >= 30) {
        // Android 11-12: Request manage external storage
        final status = await Permission.manageExternalStorage.request();
        return _mapPermissionStatus(status);
      } else {
        // Android 10 and below
        final status = await Permission.storage.request();
        return _mapPermissionStatus(status);
      }
    }
    return PermissionResult.granted;
  }

  // Check if install from unknown sources is allowed
  Future<bool> canInstallPackages() async {
    if (Platform.isAndroid) {
      return await Permission.requestInstallPackages.isGranted;
    }
    return false;
  }

  // Request install packages permission
  Future<PermissionResult> requestInstallPackagesPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.requestInstallPackages.request();
      return _mapPermissionStatus(status);
    }
    return PermissionResult.denied;
  }

  // Open app settings
  Future<bool> openSettings() async {
    return await openAppSettings();
  }

  // Check notification permission
  Future<bool> hasNotificationPermission() async {
    return await Permission.notification.isGranted;
  }

  // Request notification permission
  Future<PermissionResult> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return _mapPermissionStatus(status);
  }

  // Map PermissionStatus to our PermissionResult
  PermissionResult _mapPermissionStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return PermissionResult.granted;
      case PermissionStatus.denied:
        return PermissionResult.denied;
      case PermissionStatus.permanentlyDenied:
        return PermissionResult.permanentlyDenied;
      case PermissionStatus.restricted:
        return PermissionResult.restricted;
      default:
        return PermissionResult.denied;
    }
  }

  // Get permission status message
  String getPermissionMessage(PermissionResult result) {
    switch (result) {
      case PermissionResult.granted:
        return 'Permission granted';
      case PermissionResult.denied:
        return 'Permission denied. Please grant permission to continue.';
      case PermissionResult.permanentlyDenied:
        return 'Permission permanently denied. Please enable it in settings.';
      case PermissionResult.restricted:
        return 'Permission restricted by system policy.';
    }
  }
}
