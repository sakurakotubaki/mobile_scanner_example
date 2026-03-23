import 'package:permission_handler/permission_handler.dart';

/// カメラ権限を管理するヘルパークラス
class PermissionHelper {
  /// カメラ権限をリクエストし、結果を返す
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// カメラ権限の現在の状態を確認
  static Future<bool> hasCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  /// カメラ権限が永久に拒否されているか確認
  static Future<bool> isCameraPermissionPermanentlyDenied() async {
    final status = await Permission.camera.status;
    return status.isPermanentlyDenied;
  }

  /// 設定画面を開く（権限が永久に拒否された場合に使用）
  static Future<bool> openSettings() async {
    return await openAppSettings();
  }
}
