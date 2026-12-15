import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class CommandControlPanel extends StatefulWidget {
  final String robotId;
  const CommandControlPanel({super.key, required this.robotId});

  @override
  State<CommandControlPanel> createState() => _CommandControlPanelState();
}

class _CommandControlPanelState extends State<CommandControlPanel> {
  DatabaseReference? _commandsRef;
  List<dynamic> _history = [];
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _setupListener();
  }

  @override
  void didUpdateWidget(covariant CommandControlPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.robotId != widget.robotId) {
      _setupListener();
    }
  }

  void _setupListener() {
    _commandsRef?.onValue.drain();
    _commandsRef = FirebaseDatabase.instance.ref('robots/${widget.robotId}/commands');
    _commandsRef!.child('history').onValue.listen((event) {
      final data = event.snapshot.value;
      setState(() {
        _history = data is List ? data : [];
      });
    });
  }

  Future<void> _sendPreset(String command) async {
    setState(() { _sending = true; _error = null; });
    try {
      await _commandsRef!.child('current').set({
        'command': command,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      setState(() { _sending = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: _sending ? null : () => _sendPreset('Dock'),
                icon: const Icon(Icons.home),
                label: const Text('Dock'),
              ),
              ElevatedButton.icon(
                onPressed: _sending ? null : () => _sendPreset('Pause'),
                icon: const Icon(Icons.pause),
                label: const Text('Pause'),
              ),
              ElevatedButton.icon(
                onPressed: _sending ? null : () => _sendPreset('Resume'),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Resume'),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Command History', style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: _history.isEmpty
                ? const Center(child: Text('No commands yet'))
                : ListView.builder(
                    itemCount: _history.length,
                    itemBuilder: (context, i) {
                      final cmd = _history[i];
                      return ListTile(
                        title: Text(cmd['command'] ?? 'Unknown'),
                        subtitle: Text(cmd['timestamp'] != null
                            ? DateTime.fromMillisecondsSinceEpoch(cmd['timestamp']).toLocal().toString()
                            : ''),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
} 