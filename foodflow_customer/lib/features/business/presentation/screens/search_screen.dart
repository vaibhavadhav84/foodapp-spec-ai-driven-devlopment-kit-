import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/constants/app_strings.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/menu_repository.dart';
import '../../../business/domain/models/business_model.dart';
import '../../../product/domain/models/product_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MenuRepository _menuRepo = MenuRepository();
  late var _catalog = _menuRepo.watchCatalog();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    final term = query.trim().toLowerCase();
    setState(() {
      if (_query.isEmpty && term.isNotEmpty) _catalog = _menuRepo.watchCatalog();
      _query = term;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: AppStrings.searchHint,
            border: InputBorder.none,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          onChanged: _search,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _searchController.clear();
                _search('');
              },
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_query.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_rounded,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Search for food or restaurants',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return StreamBuilder<(List<BusinessModel>, List<ProductModel>)>(
      stream: _catalog,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: TextButton(
            onPressed: () => setState(() => _catalog = _menuRepo.watchCatalog()),
            child: const Text('Could not load search results. Try again'),
          ));
        }
        final catalog = snapshot.data;
        if (catalog == null) return const Center(child: CircularProgressIndicator());
        final businesses = catalog.$1.where((b) =>
            b.name.toLowerCase().contains(_query) || b.businessType.label.toLowerCase().contains(_query));
        final products = catalog.$2.where((p) =>
            p.name.toLowerCase().contains(_query) || p.description.toLowerCase().contains(_query));
        return _results(businesses, products);
      },
    );
  }

  Widget _results(Iterable<BusinessModel> businesses, Iterable<ProductModel> products) {
    if (businesses.isEmpty && products.isEmpty) {
      return const EmptyState(icon: Icons.search_off_rounded, title: 'No results found', subtitle: 'Try a different search term');
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (businesses.isNotEmpty) ...[
          Text('Restaurants & Businesses', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          ...businesses.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SearchBusinessTile(business: b),
            ),
          ),
          const SizedBox(height: 20),
        ],
        if (products.isNotEmpty) ...[
          Text('Food Items', style: AppTextStyles.h4),
          const SizedBox(height: 12),
          ...products.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _SearchProductTile(product: p),
            ),
          ),
        ],
      ],
    );
  }
}

class _SearchBusinessTile extends StatelessWidget {
  const _SearchBusinessTile({required this.business});
  final BusinessModel business;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.business, arguments: business),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  business.businessType.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(business.name, style: AppTextStyles.labelLarge),
                  Text(
                    business.businessType.label,
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchProductTile extends StatelessWidget {
  const _SearchProductTile({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.product, arguments: product),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: product.image != null
                  ? CachedNetworkImage(
                      imageUrl: product.image!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => Container(
                        width: 56,
                        height: 56,
                        color: AppColors.surfaceVariant,
                        child: const Center(
                          child: Text('🍽️', style: TextStyle(fontSize: 28)),
                        ),
                      ),
                    )
                  : Container(
                      width: 56,
                      height: 56,
                      color: AppColors.surfaceVariant,
                      child: const Center(
                        child: Text('🍽️', style: TextStyle(fontSize: 28)),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: AppTextStyles.labelLarge),
                  Text(product.priceDisplay, style: AppTextStyles.price),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
