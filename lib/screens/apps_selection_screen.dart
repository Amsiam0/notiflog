import 'package:device_apps/device_apps.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:device_apps/device_apps.dart';
import '../controllers/apps_controller.dart';

class AppsSelectionScreen extends StatelessWidget {
  const AppsSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AppsController());

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Select Apps'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Selected'),
              Tab(text: 'Unselected'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: controller.searchController,
                decoration: const InputDecoration(
                  labelText: 'Search',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                return TabBarView(
                  children: [
                    // Selected Apps Tab
                    _buildAppList(controller, controller.selectedAppsList),
                    // Unselected Apps Tab
                    _buildAppList(controller, controller.unselectedAppsList),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppList(
    AppsController controller,
    RxList<Application> appsList,
  ) {
    return Obx(() {
      if (appsList.isEmpty) {
        return const Center(child: Text('No apps found'));
      }

      return ListView.builder(
        itemCount: appsList.length,
        itemBuilder: (context, index) {
          final app = appsList[index];

          Widget? icon;
          if (app is ApplicationWithIcon) {
            icon = Image.memory(app.icon, width: 40, height: 40);
          } else {
            icon = const Icon(Icons.android);
          }

          return Obx(() {
            final isSelected = controller.whitelistedPackages.contains(
              app.packageName,
            );
            return CheckboxListTile(
              value: isSelected,
              onChanged: (_) => controller.toggleApp(app.packageName),
              title: Text(app.appName),
              subtitle: Text(app.packageName),
              secondary: icon,
            );
          });
        },
      );
    });
  }
}
