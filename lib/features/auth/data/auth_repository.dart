import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/app_strings.dart';
import '../domain/models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  User? get currentFirebaseUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Stream<UserModel?> watchCurrentUser() {
    return authStateChanges.asyncMap((user) async {
      if (user == null) return null;
      final doc = await _firestore
          .collection(FirebaseCollections.users)
          .doc(user.uid)
          .get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;
    final doc = await _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .get();

    if (!doc.exists) {
      throw Exception('User profile not found. Please contact support.');
    }

    final user = UserModel.fromFirestore(doc);
    if (user.role != UserRole.businessOwner && user.role != UserRole.businessStaff && user.role != UserRole.admin) {
      throw Exception('Access denied. This app is for business partners only.');
    }
    return user;
  }

  Future<UserModel> registerBusinessOwner({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String businessName,
    required BusinessType businessType,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;
    final now = DateTime.now();

    // Create Business record
    final businessDoc = _firestore.collection(FirebaseCollections.businesses).doc();
    final businessId = businessDoc.id;

    await businessDoc.set({
      'name': businessName.trim(),
      'description': 'Welcome to $businessName',
      'businessType': businessType.value,
      'logo': null,
      'coverImage': null,
      'address': {
        'street': '',
        'city': '',
        'state': '',
        'pincode': '',
      },
      'phone': phone.trim(),
      'status': BusinessStatus.active.value,
      'isOpen': true,
      'openingTime': '09:00',
      'closingTime': '22:00',
      'supportedOrderTypes': ['pickup'],
      'ownerId': uid,
      'rating': 5.0,
      'reviewCount': 0,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });

    // Create User record linked to business
    final user = UserModel(
      id: uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: UserRole.businessOwner,
      businessId: businessId,
      profileImage: null,
      fcmTokens: [],
      createdAt: now,
      updatedAt: now,
    );

    await _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .set(user.toFirestore());

    return user;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
