import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermissionState { initial, granted, denied, permanentlyDenied }

class PermissionController extends Notifier<PermissionState> {
  @override
  PermissionState build() => PermissionState.initial;

  Future<void> checkPermission() async {
    final status = await Permission.activityRecognition.status;
    _updateState(status);
  }

  Future<void> requestPermission() async {
    final status = await Permission.activityRecognition.request();
    _updateState(status);
  }

  void _updateState(PermissionStatus status) {
    if (status.isGranted) {
      state = PermissionState.granted;
    } else if (status.isPermanentlyDenied) {
      state = PermissionState.permanentlyDenied;
    } else {
      state = PermissionState.denied;
    }
  }
}

final permissionControllerProvider =
    NotifierProvider<PermissionController, PermissionState>(() => PermissionController());

class PermissionScreen extends ConsumerStatefulWidget {
  final Widget child;

  const PermissionScreen({super.key, required this.child});

  @override
  ConsumerState<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends ConsumerState<PermissionScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => ref.read(permissionControllerProvider.notifier).checkPermission());
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = ref.watch(permissionControllerProvider);

    if (permissionState == PermissionState.initial) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (permissionState == PermissionState.granted) {
      return widget.child;
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.directions_walk_rounded,
                size: 80,
                color: Colors.blueAccent,
              ),
              const SizedBox(height: 32),
              Text(
                'Let\'s get walking!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'To track your daily steps accurately, please allow access to your physical activity data.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              if (permissionState == PermissionState.permanentlyDenied)
                Column(
                  children: [
                    const Text(
                      'Permission was denied. Please enable it in Settings.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: openAppSettings,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Open Settings'),
                    ),
                  ],
                )
              else
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(permissionControllerProvider.notifier)
                        .requestPermission();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Allow Access'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
