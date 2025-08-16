// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geo_location/service/location_service.dart';
// import 'package:geo_location/database/app_db.dart';

// class LiveMapScreen extends StatefulWidget {
//   final String routeId;
//   const LiveMapScreen({super.key, required this.routeId});

//   @override
//   State<LiveMapScreen> createState() => _LiveMapScreenState();
// }

// class _LiveMapScreenState extends State<LiveMapScreen> {
//   final LocationService _locationService = LocationService();
//   late StreamSubscription<List<LocationPoint>> _pointsStream;
//   final Set<Polyline> _polylines = {};
//   List<LatLng> _polylineCoords = [];
//   GoogleMapController? _mapController;

//   @override
//   void initState() {
//     super.initState();
//     _locationService.startTracking(widget.routeId);
//     _listenToPoints();
//   }

//   void _listenToPoints() {
//     _pointsStream = _locationService.database.watchPoints(widget.routeId).listen((points) {
//       setState(() {
//         _polylineCoords = points
//             .map((e) => LatLng(e.latitude, e.longitude))
//             .toList();

//         _polylines.clear();
//         _polylines.add(Polyline(
//           polylineId: PolylineId("live_track"),
//           color: Colors.blue,
//           width: 5,
//           points: _polylineCoords,
//         ));
//       });

//       if (_polylineCoords.isNotEmpty) {
//         _mapController?.animateCamera(CameraUpdate.newLatLng(_polylineCoords.last));
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _pointsStream.cancel();
//     _locationService.stopTracking();
//     _mapController?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Live Location Tracking')),
//       body: GoogleMap(
//         initialCameraPosition: const CameraPosition(
//           target: LatLng(20.5937, 78.9629), // Default: India
//           zoom: 14,
//         ),
//         polylines: _polylines,
//         myLocationEnabled: true,
//         onMapCreated: (controller) => _mapController = controller,
//       ),
//     );
//   }
// }
