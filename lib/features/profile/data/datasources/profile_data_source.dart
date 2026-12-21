import 'package:diva_driver/core/constants/app_constants.dart';
import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/error/exceptions.dart';
import 'package:diva_driver/core/networking/api_consumer.dart';
import 'package:diva_driver/core/uploads/upload_data_source.dart';
import 'package:diva_driver/features/profile/data/models/profile_response_model.dart';

/// Courier profile API (Odoo JSON-RPC, bearer token). Endpoints come from
/// `env/<flavor>.json`.
///
/// Every call is a `POST` with `{"params": {...}}` (the routes refuse GET)
/// and answers `{"result": {"success": bool, ...}}` with HTTP 200; a refused
/// call has `"result": {"success": false, "error": "<code>"}`.
class ProfileDataSource {
  ProfileDataSource(this.apiConsumer, this.uploadDataSource);
  final ApiConsumer apiConsumer;
  final UploadDataSource uploadDataSource;

  /// `{"params": {}}` → `{"result": {"success": true, "profile": {...}}}`.
  Future<ProfileResponseModel> getProfile() async {
    final response = await apiConsumer.post(
      Env.profileEndpoint,
      body: {'params': <String, dynamic>{}},
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    return ProfileResponseModel.fromJson(
      result['profile'] as Map<String, dynamic>? ?? {},
    );
  }

  /// Uploads the photo at [imagePath] ([UploadDataSource]), then sets it
  /// by its attachment id: `{"params": {"photo": 318215}}`.
  ///
  /// Returns the new `photo_url` when the API sends one, otherwise
  /// [imagePath] so the new photo shows right away (the Odoo image URL
  /// doesn't change after an upload).
  Future<String> updatePhoto(String imagePath) async {
    final attachment = await uploadDataSource.upload(imagePath);
    final response = await apiConsumer.post(
      Env.profilePhotoEndpoint,
      body: {
        'params': {'photo': attachment.id},
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
    final url = result['photo_url'];
    return url is String && url.isNotEmpty ? url : imagePath;
  }

  /// NOTE: no delete endpoint was shared. Assumes the photo endpoint clears
  /// the photo when sent `{"photo": false}` (Odoo's empty value).
  Future<void> deletePhoto() async {
    final response = await apiConsumer.post(
      Env.profilePhotoEndpoint,
      body: {
        'params': {'photo': false},
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
  }

  /// Saves the courier's language on the server: `{"params": {"lang":
  /// "ar_001" | "en_US"}}`. [languageCode] is the app's `ar` / `en`.
  Future<void> updateLanguage(String languageCode) async {
    final response = await apiConsumer.post(
      Env.profileLanguageEndpoint,
      body: {
        'params': {
          'lang': languageCode == AppConstants.arabic
              ? AppConstants.apiLangArabic
              : AppConstants.apiLangEnglish,
        },
      },
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(
        result['message'] as String? ?? result['error'] as String?,
      );
    }
  }

  /// Ends the session on the server (stops location tracking and new
  /// orders): `{"params": {}}`.
  Future<void> logout() async {
    final response = await apiConsumer.post(
      Env.logoutEndpoint,
      body: {'params': <String, dynamic>{}},
    );
    final json = response as Map<String, dynamic>? ?? {};
    final result = json['result'] as Map<String, dynamic>? ?? {};
    if (result['success'] != true) {
      throw BadRequestException(result['error'] as String?);
    }
  }
}
