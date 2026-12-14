import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/models/business_model.dart';

import '../../../core/mock/mock_data.dart';

class BusinessRepository {
  final FirebaseFirestore _firestore;

  BusinessRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<BusinessModel?> watchBusiness(String businessId) {
    if (businessId.isEmpty) {
      return Stream.value(MockData.business);
    }
    return _firestore
        .collection(FirebaseCollections.businesses)
        .doc(businessId)
        .snapshots()
        .map((doc) => doc.exists ? BusinessModel.fromFirestore(doc) : MockData.business)
        .handleError((_) => MockData.business);
  }

  Future<void> updateStoreStatus(String businessId, bool isOpen) async {
    await _firestore
        .collection(FirebaseCollections.businesses)
        .doc(businessId)
        .update({
      'isOpen': isOpen,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateBusinessDetails({
    required String businessId,
    required String name,
    required String description,
    required String phone,
    required BusinessAddress address,
    required String openingTime,
    required String closingTime,
  }) async {
    await _firestore
        .collection(FirebaseCollections.businesses)
        .doc(businessId)
        .update({
      'name': name,
      'description': description,
      'phone': phone,
      'address': address.toMap(),
      'openingTime': openingTime,
      'closingTime': closingTime,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
