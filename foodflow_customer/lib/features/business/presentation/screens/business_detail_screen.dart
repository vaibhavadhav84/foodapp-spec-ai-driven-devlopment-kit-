import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_strings.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/menu_repository.dart';
import '../../domain/models/business_model.dart';
import '../../data/business_repository.dart';
import '../../../../core/widgets/catalog_detail.dart';
import '../../../menu/domain/models/category_model.dart';
import '../../../product/domain/models/product_model.dart';

class BusinessDetailScreen extends StatelessWidget {
  const BusinessDetailScreen({super.key});
  @override
  Widget build(BuildContext context) => CatalogDetail<BusinessModel>(
    id: CatalogDetail.routeId<BusinessModel>((business) => business.id),
    watch: BusinessRepository().watchBusiness,
    unavailable: 'This store is unavailable.',
    builder: (business) => _BusinessMenu(business: business),
  );
}

class _BusinessMenu extends StatefulWidget {
  const _BusinessMenu({required this.business});
  final BusinessModel business;
  @override
  State<_BusinessMenu> createState() => _BusinessMenuState();
}

class _BusinessMenuState extends State<_BusinessMenu> {
  final MenuRepository _menuRepo = MenuRepository();
  late final _categories = _menuRepo.watchCategories(business.id);
  late final _products = _menuRepo.watchProducts(business.id);
  String? _selectedCategoryId;
  BusinessModel get business => widget.business;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<List<CategoryModel>>(
        stream: _categories,
        builder: (context, catSnap) {
          final categories = catSnap.data ?? [];

          return StreamBuilder<List<ProductModel>>(
            stream: _products,
            builder: (context, prodSnap) {
              final allProducts = prodSnap.data ?? [];

              final filteredProducts = _selectedCategoryId == null
                  ? allProducts
                  : allProducts
                      .where((p) => p.categoryId == _selectedCategoryId)
                      .toList();

              return CustomScrollView(
                slivers: [
                  _buildHeroAppBar(),
                  _buildBusinessInfo(),
                  if (categories.isNotEmpty)
                    _buildCategoryTabs(categories),
                  _buildProductGrid(filteredProducts,
                      prodSnap.connectionState == ConnectionState.waiting),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeroAppBar() {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: AppColors.surface,
      leading: GestureDetector(
        onTap: () => Get.back(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
              ),
            ],
          ),
          child: const Icon(Icons.arrow_back_ios_new,
              color: AppColors.textPrimary, size: 18),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Cover image
            business.coverImage != null
                ? CachedNetworkImage(
                    imageUrl: business.coverImage!,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      child: Center(
                        child: Text(
                          business.businessType.emoji,
                          style: const TextStyle(fontSize: 80),
                        ),
                      ),
                    ),
                  )
                : Container(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    child: Center(
                      child: Text(
                        business.businessType.emoji,
                        style: const TextStyle(fontSize: 80),
                      ),
                    ),
                  ),
            // Gradient overlay
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessInfo() {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(business.name, style: AppTextStyles.h1),
                      const SizedBox(height: 4),
                      Text(
                        business.businessType.label,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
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
                    style: AppTextStyles.labelMedium.copyWith(
                      color: business.isOpen
                          ? AppColors.success
                          : AppColors.textTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                StarRating(
                  rating: business.rating,
                  reviewCount: business.reviewCount,
                  size: 16,
                ),
                const SizedBox(width: 16),
                const Icon(Icons.access_time,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '${business.openingTime} - ${business.closingTime}',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
            if (business.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                business.description,
                style: AppTextStyles.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs(List<CategoryModel> categories) {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.only(bottom: 4),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // "All" tab
              _CategoryChip(
                label: 'All',
                isSelected: _selectedCategoryId == null,
                onTap: () => setState(() => _selectedCategoryId = null),
              ),
              const SizedBox(width: 8),
              ...categories.map((cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CategoryChip(
                      label: cat.name,
                      isSelected: _selectedCategoryId == cat.id,
                      onTap: () =>
                          setState(() => _selectedCategoryId = cat.id),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductGrid(List<ProductModel> products, bool isLoading) {
    if (isLoading) {
      return SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (_, i) => const ShimmerBox(
              width: double.infinity,
              height: 180,
              borderRadius: 16,
            ),
            childCount: 6,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.8,
          ),
        ),
      );
    }

    if (products.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: Text('No items available')),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, i) => _MenuProductCard(product: products[i]),
          childCount: products.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.78,
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color:
                isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _MenuProductCard extends StatelessWidget {
  const _MenuProductCard({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.product, arguments: product),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: product.image != null
                    ? CachedNetworkImage(
                        imageUrl: product.image!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => Container(
                          color: AppColors.surfaceVariant,
                          child: const Center(
                            child: Text('🍽️',
                                style: TextStyle(fontSize: 40)),
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.surfaceVariant,
                        child: const Center(
                          child: Text('🍽️',
                              style: TextStyle(fontSize: 40)),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(product.priceDisplay,
                          style: AppTextStyles.price),
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: product.isAvailable
                              ? AppColors.primary
                              : AppColors.textTertiary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 16,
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
