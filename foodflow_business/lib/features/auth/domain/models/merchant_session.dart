import 'user_model.dart';

enum MerchantAccess {
  loading,
  signedOut,
  incomplete,
  pending,
  rejected,
  suspended,
  active,
  unavailable,
  unauthorized,
}

class MerchantSession {
  const MerchantSession(this.access, {this.profile, this.reason});

  final MerchantAccess access;
  final UserModel? profile;
  final String? reason;

  String? get activeBusinessId =>
      access == MerchantAccess.active ? profile?.businessId : null;
}
