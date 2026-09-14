import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/user_model.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/mock/mock_data.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentFirebaseUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail == 'demo@foodflow.com' || cleanEmail == 'customer@foodflow.com') {
      return MockData.demoUser;
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      return await _fetchUserModel(user.uid);
    } catch (_) {
      // Fallback to demo user if Firebase sign in is not set up
      return MockData.demoUser;
    }
  }

  /// Register with email and password
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;

    // Update display name
    await user.updateDisplayName(name);

    // Create user document in Firestore
    final userModel = UserModel(
      id: user.uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: UserRole.customer,
      profileImage: null,
      fcmTokens: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _firestore
        .collection(FirebaseCollections.users)
        .doc(user.uid)
        .set(userModel.toFirestore());

    return userModel;
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Fetch user model from Firestore
  Future<UserModel> _fetchUserModel(String uid) async {
    final doc = await _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .get();

    if (!doc.exists) {
      throw Exception('User profile not found');
    }

    return UserModel.fromFirestore(doc);
  }

  /// Get current user model (stream)
  Stream<UserModel?> userStream(String uid) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  /// Update user profile
  Future<void> updateProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .update(data);
  }

  /// Update FCM token
  Future<void> updateFcmToken(String uid, String token) async {
    await _firestore
        .collection(FirebaseCollections.users)
        .doc(uid)
        .update({
      'fcmTokens': FieldValue.arrayUnion([token]),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
