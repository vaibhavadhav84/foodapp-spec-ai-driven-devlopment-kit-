import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/business_model.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_enums.dart';

class BusinessRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Stream of all active businesses
  Stream<List<BusinessModel>> watchActiveBusinesses() {
    return _firestore
        .collection(FirebaseCollections.businesses)
        .where('status', isEqualTo: BusinessStatus.active.value)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => BusinessModel.fromFirestore(d)).toList());
  }

  /// Get a single business
  Future<BusinessModel?> getBusiness(String businessId) async {
    final doc = await _firestore
        .collection(FirebaseCollections.businesses)
        .doc(businessId)
        .get();
    if (!doc.exists) return null;
    return BusinessModel.fromFirestore(doc);
  }

  /// Stream businesses by type
  Stream<List<BusinessModel>> watchByType(BusinessType type) {
    return _firestore
        .collection(FirebaseCollections.businesses)
        .where('status', isEqualTo: BusinessStatus.active.value)
        .where('businessType', isEqualTo: type.value)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => BusinessModel.fromFirestore(d)).toList());
  }

  /// Search businesses by name (client-side filtering for MVP)
  Future<List<BusinessModel>> searchBusinesses(String query) async {
    final snap = await _firestore
        .collection(FirebaseCollections.businesses)
        .where('status', isEqualTo: BusinessStatus.active.value)
        .get();

    return snap.docs
        .map((d) => BusinessModel.fromFirestore(d))
        .where((b) =>
            b.name.toLowerCase().contains(query.toLowerCase()) ||
            b.businessType.label.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}
