import 'package:flutter/material.dart';
import 'package:geo__location/history.dart';
import 'package:geo__location/service/location_service.dart';
import 'package:geo__location/widget/gmap.dart';
// import 'package:permission_handler/permission_handler.dart' 
import 'package:uuid/uuid.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'database/app_db.dart';
import 'package:geo__location/permission.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final AppDatabase db;
  LocationService? locationService;
  String? routeId;
  bool _isTracking = false;
  bool _isInitialized = false;
  String? _permissionError;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    db = AppDatabase(driftDatabase(name: 'app'));
    _init();
  }

  Future<void> _init() async {
    try {
      print('Requesting permissions...');
      final permissionsGranted = await PermissionHelper.requestPermissions();

      if (permissionsGranted) {
        print('Permissions granted, initializing location service...');
        routeId = const Uuid().v4();
        locationService = LocationService(db: db, routeId: routeId!);
        setState(() {
          _isInitialized = true;
          _permissionError = null;
        });
      } else {
        print('Permissions not granted');
        setState(() {
          _isInitialized = true;
          _permissionError =
              'Location permissions are required to track your route.';
        });
      }
    } catch (e) {
      print('Error during initialization: $e');
      setState(() {
        _isInitialized = true;
        _permissionError = 'Error initializing app: $e';
      });
    }
  }

  Future<void> _retryPermissions() async {
    setState(() {
      _permissionError = null;
    });
    await _init();
  }

  Future<void> _startTracking() async {
    if (locationService != null && !_isTracking) {
      try {
        await locationService!.startForegroundTracking();
        setState(() {
          _isTracking = true;
        });
      } catch (e) {
        print('Error starting tracking: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting tracking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopTracking() async {
    if (locationService != null && _isTracking) {
      try {
        await locationService!.stopForegroundTracking();
        setState(() {
          _isTracking = false;
        });
      } catch (e) {
        print('Error stopping tracking: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error stopping tracking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openHistory() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => LocationHistoryScreen(database: db),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    locationService?.stopForegroundTracking();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Restart tracking if it was active
      if (_isTracking && locationService != null) {
        locationService!.startForegroundTracking();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Background Geolocation Tracker',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      navigatorKey: _navigatorKey,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Live Route Tracker'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          actions: [
            if (_isInitialized)
              IconButton(
                icon: const Icon(Icons.history),
                onPressed: _openHistory,
                tooltip: 'View History',
              ),
            if (_isInitialized && locationService != null)
              IconButton(
                icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
                onPressed: _isTracking ? _stopTracking : _startTracking,
                tooltip: _isTracking ? 'Stop Tracking' : 'Start Tracking',
              ),
          ],
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (!_isInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initializing...'),
          ],
        ),
      );
    }

    if (_permissionError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_off, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Location Permission Required',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _permissionError!,
                style: const TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _retryPermissions,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry Permissions'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () async {
                  await PermissionHelper.openAppSettings();
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open App Settings'),
              ),
            ],
          ),
        ),
      );
    }

    if (locationService == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Location service not available',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Please restart the app', textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Status bar
        Container(
          padding: const EdgeInsets.all(16),
          color: _isTracking ? Colors.green.shade100 : Colors.grey.shade100,
          child: Row(
            children: [
              Icon(
                _isTracking ? Icons.location_on : Icons.location_off,
                color: _isTracking ? Colors.green : Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                _isTracking ? 'Tracking Active' : 'Tracking Stopped',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isTracking
                      ? Colors.green.shade700
                      : Colors.grey.shade700,
                ),
              ),
              const Spacer(),
              if (_isTracking)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Map view
        Expanded(
          child: routeId != null
              ? GoogleMapWidget(pointsStream: db.watchPointsByRoute(routeId!))
              : const Center(child: Text('No route data')),
        ),
      ],
    );
  }
}
//main.dart