import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String id;
  final String businessId;
  final String name;
  final String description;
  final String? image;
  final int sortOrder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CategoryModel({
    required this.id,
    required this.businessId,
    required this.name,
    required this.description,
    this.image,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      businessId: data['businessId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      image: data['image'] as String?,
      sortOrder: data['sortOrder'] as int? ?? 0,
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'businessId': businessId,
        'name': name,
        'description': description,
        'image': image,
        'sortOrder': sortOrder,
        'isActive': isActive,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  CategoryModel copyWith({
    String? name,
    String? description,
    String? image,
    int? sortOrder,
    bool? isActive,
    DateTime? updatedAt,
  }) =>
      CategoryModel(
        id: id,
        businessId: businessId,
        name: name ?? this.name,
        description: description ?? this.description,
        image: image ?? this.image,
        sortOrder: sortOrder ?? this.sortOrder,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
