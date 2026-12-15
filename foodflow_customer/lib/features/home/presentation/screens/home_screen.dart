import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/menu_repository.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../business/data/business_repository.dart';
import '../../../business/domain/models/business_model.dart';
import '../../../cart/presentation/controllers/cart_controller.dart';
import '../../../product/domain/models/product_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final BusinessRepository _businessRepo = BusinessRepository();
  final MenuRepository _menuRepo = MenuRepository();
  late var _featured = _menuRepo.watchFeaturedProducts();
  late var _businesses = _businessRepo.watchActiveBusinesses();
  int _selectedCategoryIndex = 0;

  final List<Map<String, String>> _quickCategories = [
    {'label': 'Meals', 'emoji': '🍱'},
    {'label': 'Café', 'emoji': '☕'},
    {'label': 'Waffle', 'emoji': '🧇'},
    {'label': 'Cake', 'emoji': '🎂'},
    {'label': 'Snacks', 'emoji': '🍿'},
    {'label': 'Drinks', 'emoji': '🥤'},
  ];

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.goodMorning;
    if (hour < 17) return AppStrings.goodAfternoon;
    return AppStrings.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(auth),
          _buildSearchBar(),
          _buildCategoriesSection(),
          _buildFeaturedProducts(),
          _buildBusinessesSection(),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildAppBar(AuthController auth) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      snap: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      titleSpacing: 16,
      title: Obx(() {
        final user = auth.currentUser;
        return Row(
          children: [
            const FoodFlowLogo(size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_getGreeting()} 👋',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    user?.name.split(' ').first ?? 'Foodie',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.h3,
                  ),
                ],
              ),
            ),
            // Cart icon with badge
            Stack(
              children: [
                GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.cart),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                ),
                Obx(() {
                  final count = Get.find<CartController>().itemCount;
                  if (count == 0) return const SizedBox();
                  return Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          count > 9 ? '9+' : count.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSearchBar() {
    return SliverToBoxAdapter(
      child: GestureDetector(
        onTap: () => Get.toNamed(AppRoutes.search),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded,
                  color: AppColors.textTertiary, size: 22),
              const SizedBox(width: 12),
              Text(
                AppStrings.searchHint,
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(AppStrings.categories, style: AppTextStyles.h3),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final cat = _quickCategories[i];
                final isSelected = _selectedCategoryIndex == i;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedCategoryIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 72,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primary
                                    .withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          cat['emoji']!,
                          style: const TextStyle(fontSize: 28),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cat['label']!,
                          style: AppTextStyles.caption.copyWith(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildFeaturedProducts() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: AppStrings.popularNearYou,
            onSeeAll: () {},
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 220,
            child: StreamBuilder<List<ProductModel>>(
              stream: _featured,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildFeaturedShimmer();
                }
                if (snapshot.hasError) {
                  return Center(child: TextButton(
                    onPressed: () => setState(() => _featured = _menuRepo.watchFeaturedProducts()),
                    child: const Text('Could not load featured items. Try again'),
                  ));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox();
                }
                final products = snapshot.data!;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) =>
                      _FeaturedProductCard(product: products[i]),
                );
              },
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildFeaturedShimmer() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(width: 14),
      itemBuilder: (_, __) => const ShimmerBox(width: 160, height: 220),
    );
  }

  Widget _buildBusinessesSection() {
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: AppStrings.recommendedBusinesses,
            onSeeAll: () {},
          ),
          const SizedBox(height: 14),
          StreamBuilder<List<BusinessModel>>(
            stream: _businesses,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: List.generate(
                      3,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: ShimmerBox(
                          width: double.infinity,
                          height: 100,
                          borderRadius: 16,
                        ),
                      ),
                    ),
                  ),
                );
              }
              if (snapshot.hasError) {
                return Center(child: TextButton(
                  onPressed: () => setState(() => _businesses = _businessRepo.watchActiveBusinesses()),
                  child: const Text('Could not load stores. Try again'),
                ));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No businesses available yet.'),
                );
              }
              return Column(
                children: snapshot.data!
                    .map((b) => Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: _BusinessCard(business: b),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --------------- Sub-widgets ---------------

class _FeaturedProductCard extends StatelessWidget {
  const _FeaturedProductCard({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.product, arguments: product),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: product.image != null
                  ? CachedNetworkImage(
                      imageUrl: product.image!,
                      width: 160,
                      height: 120,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          const ShimmerBox(width: 160, height: 120),
                      errorWidget: (_, __, ___) => _PlaceholderImage(
                        emoji: '🍽️',
                        width: 160,
                        height: 120,
                      ),
                    )
                  : _PlaceholderImage(emoji: '🍽️', width: 160, height: 120),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.labelLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(product.priceDisplay, style: AppTextStyles.price),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BusinessCard extends StatelessWidget {
  const _BusinessCard({required this.business});
  final BusinessModel business;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Get.toNamed(AppRoutes.business, arguments: business),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            // Logo
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: business.logo != null
                  ? CachedNetworkImage(
                      imageUrl: business.logo!,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _BusinessLogoPlaceholder(
                        type: business.businessType,
                      ),
                    )
                  : _BusinessLogoPlaceholder(type: business.businessType),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(business.name, style: AppTextStyles.h4),
                  const SizedBox(height: 3),
                  Text(
                    business.businessType.label,
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StarRating(
                        rating: business.rating,
                        reviewCount: business.reviewCount,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: business.isOpen
                              ? AppColors.successLight
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          business.isOpen
                              ? AppStrings.openNow
                              : AppStrings.closed,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: business.isOpen
                                ? AppColors.success
                                : AppColors.textTertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage({
    required this.emoji,
    required this.width,
    required this.height,
  });

  final String emoji;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.surfaceVariant,
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 40))),
    );
  }
}

class _BusinessLogoPlaceholder extends StatelessWidget {
  const _BusinessLogoPlaceholder({required this.type});
  final BusinessType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      color: AppColors.primary.withValues(alpha: 0.1),
      child: Center(
        child: Text(type.emoji, style: const TextStyle(fontSize: 32)),
      ),
    );
  }
}
