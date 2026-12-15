import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_enums.dart';

class BusinessAddress {
  final String street;
  final String city;
  final String state;
  final String pincode;

  const BusinessAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
  });

  factory BusinessAddress.fromMap(Map<String, dynamic> map) => BusinessAddress(
        street: map['street'] as String? ?? '',
        city: map['city'] as String? ?? '',
        state: map['state'] as String? ?? '',
        pincode: map['pincode'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'street': street,
        'city': city,
        'state': state,
        'pincode': pincode,
      };

  String get formatted => '$street, $city, $state $pincode';
}

class BusinessModel {
  final String id;
  final String name;
  final String description;
  final BusinessType businessType;
  final String? logo;
  final String? coverImage;
  final BusinessAddress address;
  final String phone;
  final BusinessStatus status;
  final bool isOpen;
  final String openingTime;
  final String closingTime;
  final List<OrderType> supportedOrderTypes;
  final String ownerId;
  final double rating;
  final int reviewCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BusinessModel({
    required this.id,
    required this.name,
    required this.description,
    required this.businessType,
    this.logo,
    this.coverImage,
    required this.address,
    required this.phone,
    required this.status,
    required this.isOpen,
    required this.openingTime,
    required this.closingTime,
    required this.supportedOrderTypes,
    required this.ownerId,
    required this.rating,
    required this.reviewCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BusinessModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BusinessModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      businessType: BusinessType.fromValue(
          data['businessType'] as String? ?? 'restaurant'),
      logo: data['logo'] as String?,
      coverImage: data['coverImage'] as String?,
      address: BusinessAddress.fromMap(
          data['address'] as Map<String, dynamic>? ?? {}),
      phone: data['phone'] as String? ?? '',
      status: BusinessStatus.fromValue(data['status'] as String? ?? 'pending'),
      isOpen: data['isOpen'] as bool? ?? false,
      openingTime: data['openingTime'] as String? ?? '09:00',
      closingTime: data['closingTime'] as String? ?? '21:00',
      supportedOrderTypes: (data['supportedOrderTypes'] as List? ?? ['pickup'])
          .map((e) => OrderType.fromValue(e as String))
          .toList(),
      ownerId: data['ownerId'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: data['reviewCount'] as int? ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'description': description,
        'businessType': businessType.value,
        'logo': logo,
        'coverImage': coverImage,
        'address': address.toMap(),
        'phone': phone,
        'status': status.value,
        'isOpen': isOpen,
        'openingTime': openingTime,
        'closingTime': closingTime,
        'supportedOrderTypes': supportedOrderTypes.map((e) => e.value).toList(),
        'ownerId': ownerId,
        'rating': rating,
        'reviewCount': reviewCount,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  BusinessModel copyWith({
    String? name,
    String? description,
    BusinessType? businessType,
    String? logo,
    String? coverImage,
    BusinessAddress? address,
    String? phone,
    BusinessStatus? status,
    bool? isOpen,
    String? openingTime,
    String? closingTime,
    List<OrderType>? supportedOrderTypes,
    double? rating,
    int? reviewCount,
    DateTime? updatedAt,
  }) =>
      BusinessModel(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        businessType: businessType ?? this.businessType,
        logo: logo ?? this.logo,
        coverImage: coverImage ?? this.coverImage,
        address: address ?? this.address,
        phone: phone ?? this.phone,
        status: status ?? this.status,
        isOpen: isOpen ?? this.isOpen,
        openingTime: openingTime ?? this.openingTime,
        closingTime: closingTime ?? this.closingTime,
        supportedOrderTypes: supportedOrderTypes ?? this.supportedOrderTypes,
        ownerId: ownerId,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  bool get isActive => status == BusinessStatus.active;
  bool get supportsDelivery => supportedOrderTypes.contains(OrderType.delivery);
  bool get supportsPickup => supportedOrderTypes.contains(OrderType.pickup);
  String get ratingDisplay => rating.toStringAsFixed(1);
}
