import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/business_model.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/mock/mock_data.dart';

class BusinessRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream of all active businesses
  Stream<List<BusinessModel>> watchActiveBusinesses() {
    return _firestore
        .collection(FirebaseCollections.businesses)
        .where('status', isEqualTo: BusinessStatus.active.value)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => BusinessModel.fromFirestore(d)).toList();
          return list.isNotEmpty ? list : MockData.businesses;
        })
        .handleError((_) => MockData.businesses);
  }

  /// Get a single business
  Future<BusinessModel?> getBusiness(String businessId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.businesses)
          .doc(businessId)
          .get();
      if (doc.exists) return BusinessModel.fromFirestore(doc);
    } catch (_) {}
    return MockData.businesses.firstWhereOrNull((b) => b.id == businessId) ??
        MockData.businesses.first;
  }

  /// Stream businesses by type
  Stream<List<BusinessModel>> watchByType(BusinessType type) {
    return _firestore
        .collection(FirebaseCollections.businesses)
        .where('status', isEqualTo: BusinessStatus.active.value)
        .where('businessType', isEqualTo: type.value)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => BusinessModel.fromFirestore(d)).toList();
          if (list.isNotEmpty) return list;
          return MockData.businesses.where((b) => b.businessType == type).toList();
        })
        .handleError((_) => MockData.businesses.where((b) => b.businessType == type).toList());
  }

  /// Search businesses by name (client-side filtering for MVP)
  Future<List<BusinessModel>> searchBusinesses(String query) async {
    try {
      final snap = await _firestore
          .collection(FirebaseCollections.businesses)
          .where('status', isEqualTo: BusinessStatus.active.value)
          .get();

      final list = snap.docs
          .map((d) => BusinessModel.fromFirestore(d))
          .where((b) =>
              b.name.toLowerCase().contains(query.toLowerCase()) ||
              b.businessType.label.toLowerCase().contains(query.toLowerCase()))
          .toList();

      if (list.isNotEmpty) return list;
    } catch (_) {}

    return MockData.businesses
        .where((b) =>
            b.name.toLowerCase().contains(query.toLowerCase()) ||
            b.businessType.label.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

extension _ListExt<T> on List<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
