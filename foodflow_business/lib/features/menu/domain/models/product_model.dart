import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_enums.dart';

class ProductOptionChoice {
  final String id;
  final String name;
  final double priceModifier;

  const ProductOptionChoice({
    required this.id,
    required this.name,
    required this.priceModifier,
  });

  factory ProductOptionChoice.fromMap(Map<String, dynamic> map) =>
      ProductOptionChoice(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        priceModifier: (map['priceModifier'] as num?)?.toDouble() ?? 0.0,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'priceModifier': priceModifier,
      };

  String get priceLabel {
    if (priceModifier == 0) return name;
    final prefix = priceModifier > 0 ? '+' : '';
    return '$name ($prefix₹${priceModifier.toStringAsFixed(0)})';
  }
}

class ProductOption {
  final String id;
  final String name;
  final ProductOptionType type;
  final bool required;
  final List<ProductOptionChoice> choices;

  const ProductOption({
    required this.id,
    required this.name,
    required this.type,
    required this.required,
    required this.choices,
  });

  factory ProductOption.fromMap(Map<String, dynamic> map) => ProductOption(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        type: ProductOptionType.fromValue(map['type'] as String? ?? 'addon'),
        required: map['required'] as bool? ?? false,
        choices: (map['choices'] as List? ?? [])
            .map((c) => ProductOptionChoice.fromMap(c as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type.value,
        'required': required,
        'choices': choices.map((c) => c.toMap()).toList(),
      };
}

class ProductModel {
  final String id;
  final String businessId;
  final String categoryId;
  final String name;
  final String description;
  final String? image;
  final double price;
  final bool isAvailable;
  final bool isFeatured;
  final List<ProductOption> options;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProductModel({
    required this.id,
    required this.businessId,
    required this.categoryId,
    required this.name,
    required this.description,
    this.image,
    required this.price,
    required this.isAvailable,
    required this.isFeatured,
    required this.options,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      businessId: data['businessId'] as String? ?? '',
      categoryId: data['categoryId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      image: data['image'] as String?,
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      isAvailable: data['isAvailable'] as bool? ?? true,
      isFeatured: data['isFeatured'] as bool? ?? false,
      options: (data['options'] as List? ?? [])
          .map((o) => ProductOption.fromMap(o as Map<String, dynamic>))
          .toList(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'businessId': businessId,
        'categoryId': categoryId,
        'name': name,
        'description': description,
        'image': image,
        'price': price,
        'isAvailable': isAvailable,
        'isFeatured': isFeatured,
        'options': options.map((o) => o.toMap()).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  ProductModel copyWith({
    String? categoryId,
    String? name,
    String? description,
    String? image,
    double? price,
    bool? isAvailable,
    bool? isFeatured,
    List<ProductOption>? options,
    DateTime? updatedAt,
  }) =>
      ProductModel(
        id: id,
        businessId: businessId,
        categoryId: categoryId ?? this.categoryId,
        name: name ?? this.name,
        description: description ?? this.description,
        image: image ?? this.image,
        price: price ?? this.price,
        isAvailable: isAvailable ?? this.isAvailable,
        isFeatured: isFeatured ?? this.isFeatured,
        options: options ?? this.options,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  String get priceDisplay => '₹${price.toStringAsFixed(0)}';
  bool get hasOptions => options.isNotEmpty;
}
