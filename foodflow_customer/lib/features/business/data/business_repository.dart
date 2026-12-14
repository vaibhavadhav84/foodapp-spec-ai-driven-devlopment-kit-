import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/models/business_model.dart';

class BusinessRepository {
  BusinessRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Query<Map<String, dynamic>> get _active => _firestore
      .collection(FirebaseCollections.businesses)
      .where('status', isEqualTo: BusinessStatus.active.value);

  Stream<List<BusinessModel>> watchActiveBusinesses() => _watch(_active);

  Stream<List<BusinessModel>> watchByType(BusinessType type) =>
      _watch(_active.where('businessType', isEqualTo: type.value));

  Stream<List<BusinessModel>> _watch(Query<Map<String, dynamic>> query) =>
      query.snapshots(includeMetadataChanges: true).map((snapshot) {
        if (snapshot.metadata.isFromCache ||
            snapshot.metadata.hasPendingWrites) {
          return <BusinessModel>[];
        }
        return snapshot.docs.map(BusinessModel.fromFirestore).toList();
      });

  Stream<BusinessModel?> watchBusiness(String id) {
    if (id.isEmpty) return Stream.value(null);
    return _watch(
      _active.where(FieldPath.documentId, isEqualTo: id),
    ).map((businesses) => businesses.firstOrNull);
  }
}
