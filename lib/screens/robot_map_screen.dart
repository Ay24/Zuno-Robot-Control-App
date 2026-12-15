import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RobotMapScreen extends StatefulWidget {
  final String robotId;
  const RobotMapScreen({super.key, required this.robotId});

  @override
  State<RobotMapScreen> createState() => _RobotMapScreenState();
}

class _RobotMapScreenState extends State<RobotMapScreen> {
  DatabaseReference? _robotRef;
  Map<String, dynamic>? _robotData;

  @override
  void initState() {
    super.initState();
    _setupListener();
  }

  @override
  void didUpdateWidget(covariant RobotMapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.robotId != widget.robotId) {
      _setupListener();
    }
  }

  void _setupListener() {
    _robotRef?.onValue.drain();
    _robotRef = FirebaseDatabase.instance.ref('robots/${widget.robotId}');
    _robotRef!.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        setState(() {
          _robotData = Map<String, dynamic>.from(data);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final location = _robotData?['location'];
    final status = _robotData?['status'];
    final lat = location?['lat']?.toDouble() ?? 12.9716;
    final lng = location?['lng']?.toDouble() ?? 77.5946;
    final online = status?['online'] == true;
    final lastSeen = status?['last_seen'];
    final task = status?['task_in_progress'] ?? 'Idle';

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: LatLng(lat, lng),
            zoom: 18,
          ),
          markers: {
            Marker(
              markerId: const MarkerId('robot'),
              position: LatLng(lat, lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                online ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
              ),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  builder: (_) => RobotDetailsSheet(data: _robotData),
                );
              },
            ),
          },
          onMapCreated: (controller) => {},
          onTap: (LatLng pos) async {
            try {
              await FirebaseDatabase.instance.ref('robots/${widget.robotId}/commands/current').set({
                'lat': pos.latitude,
                'lng': pos.longitude,
                'timestamp': DateTime.now().millisecondsSinceEpoch,
              });
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Navigation command sent!')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to send command: $e')),
                );
              }
            }
          },
        ),
        Positioned(
          top: 16,
          left: 16,
          child: Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, color: online ? Colors.green : Colors.red, size: 16),
                  const SizedBox(width: 8),
                  Text(online ? 'Online' : 'Offline', style: TextStyle(color: online ? Colors.green : Colors.red)),
                  const SizedBox(width: 16),
                  Text('Task: $task'),
                  if (lastSeen != null) ...[
                    const SizedBox(width: 16),
                    Text('Last seen: ${DateTime.fromMillisecondsSinceEpoch(lastSeen).toLocal()}'),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class RobotDetailsSheet extends StatelessWidget {
  final Map<String, dynamic>? data;
  const RobotDetailsSheet({super.key, this.data});

  @override
  Widget build(BuildContext context) {
    final status = data?['status'] ?? {};
    final network = status['network'] ?? {};
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Task: ${status['task_in_progress'] ?? 'Idle'}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Battery: ${status['battery'] ?? '--'}%'),
          const SizedBox(height: 8),
          Text('Network IP: ${network['ip'] ?? '--'}'),
          Text('Signal: ${network['signal'] ?? '--'}'),
        ],
      ),
    );
  }
} 