import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/home_controller.dart';
import 'services/notification_service.dart';
import 'screens/apps_selection_screen.dart';

import 'services/background_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Background Service
  await initializeService();

  // Initialize Services
  await Get.putAsync(() => NotificationService().init());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'NotifLog',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Get.to(() => const AppsSelectionScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              Get.defaultDialog(
                title: "Clear All?",
                middleText: "This will delete all saved notifications.",
                textConfirm: "Yes",
                textCancel: "No",
                onConfirm: () {
                  controller.clearAll();
                  Get.back();
                },
              );
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.notifications.isEmpty) {
          return const Center(
            child: Text(
              "No notifications yet.\nMake sure permission is granted.",
            ),
          );
        }
        return ListView.builder(
          itemCount: controller.notifications.length,
          itemBuilder: (context, index) {
            final notif = controller.notifications[index];

            Widget? leadingIcon;
            if (notif.icon != null) {
              try {
                final Uint8List bytes = base64Decode(notif.icon!);
                leadingIcon = Image.memory(bytes, width: 40, height: 40);
              } catch (e) {
                leadingIcon = const Icon(Icons.broken_image);
              }
            } else {
              leadingIcon = const Icon(Icons.notifications);
            }

            return Dismissible(
              key: Key(notif.id.toString()),
              onDismissed: (_) => controller.delete(notif.id),
              background: Container(color: Colors.red),
              child: ExpansionTile(
                leading: leadingIcon,
                title: Text(
                  notif.title ?? "No Title",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  "${notif.packageName} • ${notif.timestamp.toString().split('.')[0]}",
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (notif.notificationImage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Image.memory(
                              base64Decode(notif.notificationImage!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        Text(notif.content ?? 'No Content'),
                        const SizedBox(height: 8),
                        Text(
                          'Received: ${notif.timestamp}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
