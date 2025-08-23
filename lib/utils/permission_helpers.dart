import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionsHelper {
  /// Request camera permission
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status == PermissionStatus.granted;
  }

  /// Request storage permission
  static Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status == PermissionStatus.granted;
  }

  /// Check if camera permission is granted
  static Future<bool> hasCameraPermission() async {
    return await Permission.camera.isGranted;
  }

  /// Check if storage permission is granted
  static Future<bool> hasStoragePermission() async {
    return await Permission.storage.isGranted;
  }

  /// Request all required permissions
  static Future<Map<Permission, PermissionStatus>>
  requestAllPermissions() async {
    return await [Permission.camera, Permission.storage].request();
  }

  /// Show permission dialog
  static Future<bool> showPermissionDialog(
    BuildContext context,
    String permission,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text('$permission Permission Required'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Grant Permission'),
              ),
            ],
          ),
    );
    return result ?? false;
  }

  /// Handle permission denied scenario
  static Future<void> handlePermissionDenied(
    BuildContext context,
    String permission,
  ) async {
    final shouldOpenSettings = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('$permission Permission Denied'),
            content: const Text(
              'This permission is required for the app to function properly. '
              'Please grant the permission in app settings.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Open Settings'),
              ),
            ],
          ),
    );

    if (shouldOpenSettings == true) {
      await openAppSettings();
    }
  }

  /// Check and request camera permission with user feedback
  static Future<bool> checkAndRequestCameraPermission(
    BuildContext context,
  ) async {
    if (await hasCameraPermission()) {
      return true;
    }

    final shouldRequest = await showPermissionDialog(
      context,
      'Camera',
      'Camera access is needed to capture visiting card images.',
    );

    if (!shouldRequest) return false;

    final granted = await requestCameraPermission();
    if (!granted && context.mounted) {
      await handlePermissionDenied(context, 'Camera');
    }

    return granted;
  }

  /// Check and request storage permission with user feedback
  static Future<bool> checkAndRequestStoragePermission(
    BuildContext context,
  ) async {
    if (await hasStoragePermission()) {
      return true;
    }

    final shouldRequest = await showPermissionDialog(
      context,
      'Storage',
      'Storage access is needed to save visiting card images and select images from gallery.',
    );

    if (!shouldRequest) return false;

    final granted = await requestStoragePermission();
    if (!granted && context.mounted) {
      await handlePermissionDenied(context, 'Storage');
    }

    return granted;
  }
}
