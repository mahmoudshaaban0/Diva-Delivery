/// Session returned after a successful email login (or OTP verification).
///
/// Reads the JSON-RPC `result` object:
/// `{"success": true, "user_id": 688, "token": "42ec…"}`. [token] is sent
/// back as `Authorization: Bearer <token>`.
class AuthResponseModel {
  const AuthResponseModel({required this.token, this.userId, this.name});

  AuthResponseModel.fromJson(Map<String, dynamic> json)
    : token = json['token'] as String? ?? '',
      userId = (json['user_id'] as num?)?.toInt(),
      name = json['name'] as String?;

  final String token;
  final int? userId;
  final String? name;

  Map<String, dynamic> toJson() => {
    'token': token,
    'user_id': userId,
    'name': name,
  };
}
