import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/robot_provider.dart';
import 'robot_map_screen.dart';
import 'command_control_panel.dart';
import 'area_selection_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final robotProvider = Provider.of<RobotProvider>(context);
    final robotIds = robotProvider.robotIds;
    final selectedRobot = robotProvider.selectedRobot;
    final statusMap = robotProvider.robotStatus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ZUNO Robot Control'),
        centerTitle: true,
        actions: [
          if (robotIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: DropdownButton<String>(
                value: selectedRobot,
                underline: const SizedBox(),
                onChanged: (id) {
                  if (id != null) robotProvider.selectRobot(id);
                },
                items: robotIds.map((id) {
                  final online = statusMap[id]?['online'] == true;
                  return DropdownMenuItem(
                    value: id,
                    child: Row(
                      children: [
                        Icon(Icons.circle, color: online ? Colors.green : Colors.red, size: 12),
                        const SizedBox(width: 6),
                        Text(id),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          if (selectedRobot != null)
            IconButton(
              icon: const Icon(Icons.location_on),
              tooltip: 'Send to Area',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AreaSelectionScreen(robotId: selectedRobot),
                  ),
                );
              },
            ),
        ],
      ),
      body: selectedRobot == null
          ? const Center(child: Text('No robots available'))
          : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 700) {
                  // Tablet/Desktop: side-by-side
                  return Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: RobotMapScreen(robotId: selectedRobot),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: CommandControlPanel(robotId: selectedRobot),
                        ),
                      ),
                    ],
                  );
                } else {
                  // Mobile: stacked
                  return Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: RobotMapScreen(robotId: selectedRobot),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: CommandControlPanel(robotId: selectedRobot),
                      ),
                    ],
                  );
                }
              },
            ),
    );
  }
} 