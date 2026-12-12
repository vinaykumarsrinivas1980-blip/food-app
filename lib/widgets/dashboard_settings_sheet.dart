// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../services/auth_service.dart';

Future<void> signOutAndResetToSplash(
  BuildContext context,
  AuthService authService,
) async {
  await authService.signOut();
  if (!context.mounted) {
    return;
  }

  Navigator.of(
    context,
  ).pushNamedAndRemoveUntil(AppRoutes.splash, (route) => false);
}

void showDashboardSettingsSheet(
  BuildContext context, {
  required AuthService authService,
}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('About'),
                subtitle: const Text('Health Tracker app information'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('About Health Tracker'),
                      content: const Text(
                        'Health Tracker helps you stay on top of your goals, '
                        'daily activity, and progress.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Logout'),
                subtitle: const Text('Sign out of this account'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  signOutAndResetToSplash(context, authService);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
