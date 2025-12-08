import 'package:device_apps/device_apps.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:isar/isar.dart';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../models/selected_app.dart';

class AppsController extends GetxController {
  final RxList<Application> installedApps = <Application>[].obs;
  final RxList<String> whitelistedPackages = <String>[].obs;
  final RxBool isLoading = true.obs;
  final RxList<Application> filteredApps = <Application>[].obs;
  final TextEditingController searchController = TextEditingController();

  // Derived lists for UI optimization
  final RxList<Application> selectedAppsList = <Application>[].obs;
  final RxList<Application> unselectedAppsList = <Application>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (kDebugMode) {
      print("AppsController onInit");
    }

    // Optimize: Update derived lists when source data changes
    everAll([filteredApps, whitelistedPackages], (_) => _updateDerivedLists());

    loadApps();
    searchController.addListener(() {
      filterApps(searchController.text);
    });
  }

  void _updateDerivedLists() {
    final selected = <Application>[];
    final unselected = <Application>[];
    final whitelistSet = whitelistedPackages.toSet(); // O(1) lookup

    for (var app in filteredApps) {
      if (whitelistSet.contains(app.packageName)) {
        selected.add(app);
      } else {
        unselected.add(app);
      }
    }
    selectedAppsList.assignAll(selected);
    unselectedAppsList.assignAll(unselected);
  }

  void filterApps(String query) {
    if (query.isEmpty) {
      filteredApps.assignAll(installedApps);
    } else {
      filteredApps.assignAll(
        installedApps.where((app) {
          return app.appName.toLowerCase().contains(query.toLowerCase()) ||
              app.packageName.toLowerCase().contains(query.toLowerCase());
        }).toList(),
      );
    }
  }

  Future<void> loadApps() async {
    isLoading.value = true;

    // Load whitelist from Isar
    final notifService = Get.find<NotificationService>();
    final savedApps = await notifService.isar.selectedApps.where().findAll();
    whitelistedPackages.assignAll(savedApps.map((e) => e.packageName).toList());

    // Load installed apps (with icons)
    // CRASH FIX: includeAppIcons: false initially to save memory,
    // or handle large lists better. But user wants icons.
    // Let's try to catch errors.
    try {
      final apps = await DeviceApps.getInstalledApplications(
        includeAppIcons: true,
        includeSystemApps: false,
        onlyAppsWithLaunchIntent: false,
      );

      // Cleanup: Remove uninstalled apps from whitelist
      final installedPackageNames = apps.map((e) => e.packageName).toSet();
      final appsToRemove = whitelistedPackages
          .where((pkg) => !installedPackageNames.contains(pkg))
          .toList();

      if (appsToRemove.isNotEmpty) {
        if (kDebugMode) {
          print("Removing uninstalled apps from whitelist: $appsToRemove");
        }
        whitelistedPackages.removeWhere((pkg) => appsToRemove.contains(pkg));
        await notifService.isar.writeTxn(() async {
          await notifService.isar.selectedApps
              .filter()
              .anyOf(appsToRemove, (q, String pkg) => q.packageNameEqualTo(pkg))
              .deleteAll();
        });
      }

      // Sort: Selected first, then A-Z
      apps.sort((a, b) {
        final aSelected = whitelistedPackages.contains(a.packageName);
        final bSelected = whitelistedPackages.contains(b.packageName);
        if (aSelected && !bSelected) return -1;
        if (!aSelected && bSelected) return 1;
        return a.appName.compareTo(b.appName);
      });

      installedApps.assignAll(apps);
      filteredApps.assignAll(apps);
    } catch (e) {
      if (kDebugMode) {
        print("Error loading apps: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }

  void toggleApp(String packageName) async {
    final notifService = Get.find<NotificationService>();

    if (whitelistedPackages.contains(packageName)) {
      whitelistedPackages.remove(packageName);
      await notifService.isar.writeTxn(() async {
        await notifService.isar.selectedApps
            .filter()
            .packageNameEqualTo(packageName)
            .deleteAll();
      });
      Get.snackbar(
        'App Removed',
        '$packageName removed from selection',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    } else {
      whitelistedPackages.add(packageName);
      final newSelection = SelectedApp()..packageName = packageName;
      await notifService.isar.writeTxn(() async {
        await notifService.isar.selectedApps.put(newSelection);
      });
      Get.snackbar(
        'App Added',
        '$packageName added to selection',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    }

    // Force UI update if needed, though RxList should handle it.
    // whitelistedPackages.refresh();
  }
}
