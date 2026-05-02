import 'package:permission_handler/permission_handler.dart';

class PermissionHandlerUtil {
  static Future<bool> checkMicrophonePermission() async {
    final status = await Permission.microphone.status;
    return status.isGranted;
  }

  static Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  static Future<bool> checkNotificationPermission() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  static Future<bool> checkStoragePermission() async {
    return true;
  }

  static Future<bool> requestStoragePermission() async {
    return true;
  }

  static Future<Map<String, bool>> requestAllPermissions() async {
    final Map<Permission, PermissionStatus> statuses = await [
      Permission.microphone,
      Permission.notification,
    ].request();

    return {
      'microphone': statuses[Permission.microphone]?.isGranted ?? false,
      'notification': statuses[Permission.notification]?.isGranted ?? false,
      'storage': true,
    };
  }

  static Future<bool> allGranted() async {
    final mic = await Permission.microphone.isGranted;
    final notif = await Permission.notification.isGranted;
    return mic && notif;
  }

  static Future<void> openSettings() async {
    await openAppSettings();
  }
}
