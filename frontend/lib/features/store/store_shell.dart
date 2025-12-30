import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';
import 'package:soapp/widgets/animated_background.dart';
import 'package:soapp/widgets/glassmorphic_card.dart';
import 'package:soapp/services/auth_storage.dart';

class StoreShell extends StatelessWidget {
  const StoreShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STORE MANAGER',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.gold,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'Inventory Hub',
                          style: AppTextStyles.heading.copyWith(fontSize: 28),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () async {
                        await AuthStorage.clearToken();
                        if (context.mounted) {
                          Navigator.of(context).pushReplacementNamed('/');
                        }
                      },
                      icon: const Icon(Icons.logout, color: AppColors.gold),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                GlassmorphicCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.storefront, size: 60, color: AppColors.gold),
                      const SizedBox(height: 16),
                      Text(
                        'Store Operations',
                        style: AppTextStyles.subheading,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Placeholder for inventory management, order fulfillment, and store metrics.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
