import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class AreaSelectionScreen extends StatelessWidget {
  final String robotId;
  const AreaSelectionScreen({super.key, required this.robotId});

  static const List<Map<String, dynamic>> areas = [
    {'name': 'Pharmacy', 'lat': 12.9717, 'lng': 77.5947},
    {'name': 'Ward 1', 'lat': 12.9718, 'lng': 77.5948},
    {'name': 'Lab', 'lat': 12.9719, 'lng': 77.5949},
    {'name': 'Reception', 'lat': 12.9720, 'lng': 77.5950},
  ];

  Future<void> _sendToArea(BuildContext context, Map<String, dynamic> area) async {
    try {
      await FirebaseDatabase.instance.ref('robots/$robotId/commands/current').set({
        'lat': area['lat'],
        'lng': area['lng'],
        'area': area['name'],
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sent to ${area['name']}!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Area')),
      body: ListView.separated(
        itemCount: areas.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, i) {
          final area = areas[i];
          return ListTile(
            title: Text(area['name']),
            trailing: const Icon(Icons.send),
            onTap: () => _sendToArea(context, area),
          );
        },
      ),
    );
  }
} 