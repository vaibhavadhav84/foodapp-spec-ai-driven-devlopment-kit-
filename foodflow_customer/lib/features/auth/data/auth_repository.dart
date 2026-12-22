import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/models/user_model.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_enums.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentFirebaseUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    try {
      return await _fetchUserModel(uid);
    } catch (_) {
      if (_auth.currentUser?.uid == uid) await _auth.signOut();
      rethrow;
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
        .collection(FirebaseCollections.customers)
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
        .collection(FirebaseCollections.customers)
        .doc(uid)
        .get(const GetOptions(source: Source.server));

    if (!doc.exists || doc.data()?['role'] != UserRole.customer.value) {
      throw Exception('Customer profile not found');
    }

    return UserModel.fromFirestore(doc);
  }

  /// Get current user model (stream)
  Stream<UserModel?> userStream(String uid) {
    return _firestore
        .collection(FirebaseCollections.customers)
        .doc(uid)
        .snapshots(includeMetadataChanges: true)
        .map((doc) => !doc.metadata.isFromCache &&
                doc.data()?['role'] == UserRole.customer.value
            ? UserModel.fromFirestore(doc)
            : null);
  }

  /// Update user profile
  Future<void> updateProfile({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _firestore
        .collection(FirebaseCollections.customers)
        .doc(uid)
        .update(data);
  }

  /// Update FCM token
  Future<void> updateFcmToken(String uid, String token) async {
    await _firestore.collection(FirebaseCollections.customers).doc(uid).update({
      'fcmTokens': FieldValue.arrayUnion([token]),
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }
}
