import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/models/merchant_session.dart';
import '../domain/models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  String? get signedInEmail => _auth.currentUser?.email;

  Stream<MerchantSession> watchSession() => _auth.authStateChanges().switchMap((user) {
        if (user == null) {
          return Stream.value(const MerchantSession(MerchantAccess.signedOut));
        }
        return _watchProfile(user.uid).startWith(const MerchantSession(MerchantAccess.loading));
      });

  Stream<MerchantSession> _watchProfile(String uid) {
    return _firestore.collection(FirebaseCollections.businessOwners).doc(uid)
        .snapshots(includeMetadataChanges: true).switchMap((doc) {
      if (doc.metadata.isFromCache || doc.metadata.hasPendingWrites) {
        return Stream.value(const MerchantSession(MerchantAccess.unavailable));
      }
      if (!doc.exists) {
        return _firestore.collection('customers').doc(uid)
            .snapshots(includeMetadataChanges: true)
            .map((customer) => MerchantSession(customer.metadata.isFromCache
                ? MerchantAccess.unavailable
                : customer.exists ? MerchantAccess.unauthorized : MerchantAccess.incomplete));
      }
      final role = doc.data()?['role'];
      if (role != UserRole.businessOwner.value) {
        return Stream.value(const MerchantSession(MerchantAccess.unauthorized));
      }
      final profile = UserModel.fromFirestore(doc);
      final storeId = profile.businessId;
      if (storeId == null || storeId.isEmpty) {
        return Stream.value(const MerchantSession(MerchantAccess.unavailable));
      }
      return _firestore.collection(FirebaseCollections.businesses).doc(storeId)
          .snapshots(includeMetadataChanges: true)
          // A local change to opening hours must not invalidate a confirmed session.
          .where((store) => !store.metadata.hasPendingWrites)
          .asyncMap((store) async {
        if (store.metadata.isFromCache || !store.exists) {
          return const MerchantSession(MerchantAccess.unavailable);
        }
        final data = store.data()!;
        if (data['ownerId'] != uid) {
          return const MerchantSession(MerchantAccess.unauthorized);
        }
        switch (data['status']) {
          case 'active':
            return MerchantSession(MerchantAccess.active, profile: profile);
          case 'pending':
            return const MerchantSession(MerchantAccess.pending);
          case 'rejected':
            final review = await _firestore.collection(FirebaseCollections.merchantReviews)
                .doc(storeId).get(const GetOptions(source: Source.server));
            return MerchantSession(MerchantAccess.rejected, reason: review.data()?['rejectionReason'] as String?);
          case 'suspended':
            return const MerchantSession(MerchantAccess.suspended);
          default:
            return const MerchantSession(MerchantAccess.unavailable);
        }
      });
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> registerBusinessOwner({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String businessName,
    required BusinessType businessType,
  }) async {
    final address = email.trim();
    final user = _auth.currentUser ?? (await _auth.createUserWithEmailAndPassword(
      email: address, password: password,
    )).user!;
    if (user.email?.toLowerCase() != address.toLowerCase()) {
      throw StateError('Sign in to the account associated with this application.');
    }

    final profileRef = _firestore.collection(FirebaseCollections.businessOwners).doc(user.uid);
    final storeRef = _firestore.collection(FirebaseCollections.businesses).doc(user.uid);
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(profileRef);
      if (existing.exists) {
        final data = existing.data()!;
        if (data['role'] == UserRole.businessOwner.value && data['businessId'] is String) return;
        throw StateError('This account already has a different profile.');
      }
      final timestamp = FieldValue.serverTimestamp();
      transaction.set(profileRef, {
        'name': name.trim(), 'email': user.email, 'phone': phone.trim(),
        'role': UserRole.businessOwner.value, 'businessId': storeRef.id,
        'profileImage': null, 'fcmTokens': [], 'createdAt': timestamp, 'updatedAt': timestamp,
      });
      transaction.set(storeRef, {
        'name': businessName.trim(), 'businessType': businessType.value, 'ownerId': user.uid,
        'status': BusinessStatus.pending.value, 'isOpen': false, 'phone': '',
        'createdAt': timestamp, 'updatedAt': timestamp,
      });
    });
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();
}
