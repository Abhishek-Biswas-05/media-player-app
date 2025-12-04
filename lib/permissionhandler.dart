import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'global.dart';

bool _dialogShown = false;
bool permissionAsked = true;
bool _showedOnce = true;

Future<void> checkAndHandlePermissions(BuildContext context) async {

  if(permissionAsked && videoBox.isNotEmpty) return;
  permissionAsked = true;

  if(videoBox.isEmpty) _showedOnce = false;


  final result = await PhotoManager.requestPermissionExtend();

  if (result == PermissionState.authorized ||
      result == PermissionState.limited) {
    _dialogShown = false;
    if (!_showedOnce){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Welcome to Media Player!')),
      );
      _showedOnce = true;
    }
    else{
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reloaded!')),
      );
    }
    await syncDeviceVideosToHive();
  } else if (result == PermissionState.denied && !_dialogShown) {
    _dialogShown = true;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Permission required'),
        content: Text('Please enable photo access in settings.'),
        actions: [
          TextButton(
            child: Text('Open Settings'),
            onPressed: () {
              PhotoManager.openSetting();
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
