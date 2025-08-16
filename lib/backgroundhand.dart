// import 'dart:async';
// import 'dart:isolate';
// import 'package:flutter_foreground_task/flutter_foreground_task.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:drift_flutter/drift_flutter.dart';
// import '../database/app_db.dart';

// class BackgroundHandler {
//   static const String _channelId = 'location_tracker_channel';
//   static const String _channelName = 'Location Tracker Service';
//   static const String _channelDesc =
//       'This notification appears when location tracking is active.';

//   static Future<void> initForegroundTask() async {
//     try {
//       FlutterForegroundTask.init(
//         androidNotificationOptions: AndroidNotificationOptions(
//           channelId: _channelId,
//           channelName: _channelName,
//           channelDescription: _channelDesc,
//           channelImportance: NotificationChannelImportance.LOW,
//           priority: NotificationPriority.LOW,
//           iconData: const NotificationIconData(
//             resType: ResourceType.mipmap,
//             resPrefix: ResourcePrefix.ic,
//             name: 'launcher',
//           ),
//         ),
//         iosNotificationOptions: const IOSNotificationOptions(
//           showNotification: true,
//           playSound: false,
//         ),
//         foregroundTaskOptions: const ForegroundTaskOptions(
//           interval: 1000,
//           autoRunOnBoot: true,
//           allowWifiLock: true,
//           allowWakeLock: true,
//         ),
//       );
//       print('Foreground task initialized successfully');
//     } catch (e) {
//       print('Error initializing foreground task: $e');
//     }
//   }

//   static Future<bool> startForegroundTask({
//     required String routeId,
//     required AppDatabase database,
//   }) async {
//     try {
//       print('Starting foreground task for route: $routeId');

//       if (!await FlutterForegroundTask.canDrawOverlays) {
//         print('Requesting overlay permission...');
//         final isGranted =
//             await FlutterForegroundTask.openSystemAlertWindowSettings();
//         if (!isGranted) {
//           print('Overlay permission denied');
//           return false;
//         }
//       }

//       await FlutterForegroundTask.startService(
//         notificationTitle: "Location Tracker Active",
//         notificationText: "Tracking your route in background",
//         callback: startCallback,
//       );

//       // Store routeId for the background task
//       await FlutterForegroundTask.saveData(key: 'routeId', value: routeId);

//       print('Foreground task started successfully');
//       return true;
//     } catch (e) {
//       print('Error starting foreground task: $e');
//       return false;
//     }
//   }

//   static Future<void> stopForegroundTask() async {
//     try {
//       print('Stopping foreground task...');
//       await FlutterForegroundTask.stopService();
//       print('Foreground task stopped successfully');
//     } catch (e) {
//       print('Error stopping foreground task: $e');
//     }
//   }

//   @pragma('vm:entry-point')
//   static void startCallback() {
//     print('Background callback started');
//     FlutterForegroundTask.setTaskHandler(LocationTaskHandler());
//   }
// }

// @pragma('vm:entry-point')
// class LocationTaskHandler extends TaskHandler {
//   StreamSubscription<Position>? _positionStream;

//   @override
//   Future<void> onStart(DateTime timestamp, SendPort? sendPort) async {
//     print('Background task handler started');
//     await _startLocationTracking();
//   }

//   @override
//   Future<void> onEvent(DateTime timestamp, SendPort? sendPort) async {
//     // Simple event counter for tracking
//   }

//   @override
//   Future<void> onRepeatEvent(DateTime timestamp, SendPort? sendPort) async {
//     // Handle repeat events if needed
//   }

//   @override
//   Future<void> onDestroy(DateTime timestamp, SendPort? sendPort) async {
//     print('Background task handler destroyed');
//     _positionStream?.cancel();
//   }

//   @override
//   void onButtonPressed(String id) {
//     print('Background task button pressed: $id');
//   }

//   Future<void> _startLocationTracking() async {
//     try {
//       print('Starting background location tracking...');

//       // Get routeId from saved data
//       final routeId = await FlutterForegroundTask.getData<String>(
//         key: 'routeId',
//       );
//       if (routeId == null) {
//         print('No routeId found in background task');
//         return;
//       }

//       print('Background tracking for route: $routeId');

//       // Start location stream
//       _positionStream =
//           Geolocator.getPositionStream(
//             locationSettings: const LocationSettings(
//               accuracy: LocationAccuracy.high,
//               distanceFilter: 10, // meters
//             ),
//           ).listen(
//             (Position position) async {
//               print(
//                 'Background location update: ${position.latitude}, ${position.longitude}',
//               );
//               await _saveLocation(position, routeId);
//             },
//             onError: (error) {
//               print('Background location stream error: $error');
//             },
//           );

//       print('Background location tracking started successfully');
//     } catch (e) {
//       print('Error starting background location tracking: $e');
//     }
//   }

//   Future<void> _saveLocation(Position position, String routeId) async {
//     try {
//       // Create a new database instance for the background task
//       final database = AppDatabase(driftDatabase(name: 'app'));

//       await database.insertPoint(
//         LocationPointsCompanion.insert(
//           latitude: position.latitude,
//           longitude: position.longitude,
//           routeId: routeId,
//         ),
//       );

//       print(
//         'Background location saved: ${position.latitude}, ${position.longitude}',
//       );
//     } catch (e) {
//       print('Error saving background location: $e');
//     }
//   }
// }
// //background_hnadler.dart