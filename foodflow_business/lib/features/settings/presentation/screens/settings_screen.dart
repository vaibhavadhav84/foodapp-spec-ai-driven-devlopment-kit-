import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../business/presentation/controllers/business_controller.dart';
import 'edit_business_profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final businessController = Get.find<BusinessController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Store & Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Business Card
            Obx(() {
              final business = businessController.currentBusiness.value;
              final user = authController.session.value.profile;

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3730A3), AppColors.primary],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: Text(
                        business?.name.isNotEmpty == true
                            ? business!.name[0].toUpperCase()
                            : 'B',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            business?.name ?? 'My Business',
                            style: AppTextStyles.h3.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${business?.businessType.emoji} ${business?.businessType.label}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? '',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: () =>
                          Get.to(() => const EditBusinessProfileScreen()),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),

            // Store Preferences
            _SettingsSection(
              title: 'Store Operations',
              items: [
                _SettingsTile(
                  icon: Icons.store_mall_directory_outlined,
                  title: 'Edit Store Details',
                  subtitle: 'Name, phone, address, timings',
                  onTap: () => Get.to(() => const EditBusinessProfileScreen()),
                ),
                _SettingsTile(
                  icon: Icons.access_time_rounded,
                  title: 'Operating Hours',
                  subtitle: 'Configure daily kitchen opening hours',
                  onTap: () => Get.to(() => const EditBusinessProfileScreen()),
                ),
                _SettingsTile(
                  icon: Icons.delivery_dining_outlined,
                  title: 'Order Types Supported',
                  subtitle: 'Pickup / In-store takeaway',
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Help & Account
            _SettingsSection(
              title: 'Account & Support',
              items: [
                _SettingsTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Order Alerts & Chimes',
                  subtitle: 'Sound alerts for incoming orders',
                  trailing: Switch(
                    value: true,
                    activeThumbColor: AppColors.primary,
                    onChanged: (val) {},
                  ),
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Partner Support',
                  subtitle: 'Contact FoodFlow platform support',
                  onTap: () {
                    Get.snackbar(
                      'Partner Support',
                      'Support line available 24/7 at support@foodflow.com',
                      backgroundColor: AppColors.primarySurface,
                      colorText: AppColors.primary,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  title: 'Sign Out',
                  titleColor: AppColors.error,
                  iconColor: AppColors.error,
                  onTap: () => _confirmSignOut(context, authController),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context, AuthController authController) {
    Get.dialog(
      AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of the Business App?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Get.back();
              authController.signOut();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> items;

  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: AppTextStyles.labelMedium),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              final isLast = index == items.length - 1;
              return Column(
                children: [
                  items[index],
                  if (!isLast) const Divider(height: 1),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.iconColor,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? AppColors.primary).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(
          color: titleColor ?? AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.bodySmall)
          : null,
      trailing: trailing ??
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textTertiary, size: 20),
      onTap: onTap,
    );
  }
}
