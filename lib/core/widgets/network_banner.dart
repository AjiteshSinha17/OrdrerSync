import 'package:flutter/material.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/services/network_manager.dart';

class NetworkBanner extends StatelessWidget {
  const NetworkBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sl<NetworkManager>(),
      builder: (context, child) {
        final network = sl<NetworkManager>();

        // When online and not syncing, do not show any banner
        if (network.state == NetworkState.online) {
          return const SizedBox.shrink();
        }

        Color backgroundColor;
        String message;
        IconData icon;

        switch (network.state) {
          case NetworkState.offline:
            backgroundColor = const Color(0xffef4444); // Red
            message = "You're Offline - Working Offline";
            icon = Icons.cloud_off;
          case NetworkState.syncing:
            backgroundColor = const Color(0xff3b82f6); // Blue
            message = 'Syncing Changes...';
            icon = Icons.sync;
          case NetworkState.online:
          default:
            backgroundColor = const Color(0xff22c55e); // Green
            message = 'Connected';
            icon = Icons.cloud_done;
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          color: backgroundColor,
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
