import 'package:injectable/injectable.dart';
import 'package:limitless_code_template/core/error/exceptions.dart';
import 'package:limitless_code_template/core/networking/result.dart';
import 'package:limitless_code_template/core/storage/auth_token_storage.dart';
import 'package:limitless_code_template/core/utility/logger.dart';
import 'package:limitless_code_template/features/profile/data/datasources/profile_data_source.dart';
import 'package:limitless_code_template/features/profile/data/models/profile_response_model.dart';

@lazySingleton
class ProfileRepository {
  ProfileRepository(this.profileDataSource, this.authTokenStorage);
  final ProfileDataSource profileDataSource;

  /// Cleared on logout so later requests carry no bearer token.
  final AuthTokenStorage authTokenStorage;

  /// Never throws: returns [Success] with the data or [Error] with the
  /// exception (a [ServerException] subclass).
  Future<Result<ProfileResponseModel>> getProfile() async {
    try {
      final data = await profileDataSource.getProfile();
      return Success(data);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// Never throws. Returns the uploaded photo's URL.
  Future<Result<String>> updatePhoto(String imagePath) async {
    try {
      final url = await profileDataSource.updatePhoto(imagePath);
      return Success(url);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// Never throws.
  Future<Result<void>> deletePhoto() async {
    try {
      await profileDataSource.deletePhoto();
      return const Success(null);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// Never throws. Saves the courier's language ([languageCode] is `ar` /
  /// `en`) on the server.
  Future<Result<void>> updateLanguage(String languageCode) async {
    try {
      await profileDataSource.updateLanguage(languageCode);
      return const Success(null);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }

  /// Never throws.
  Future<Result<void>> logout() async {
    try {
      await profileDataSource.logout();
      await authTokenStorage.clear();
      return const Success(null);
    } on SessionExpiredException {
      // The server already ended this session: signed out either way.
      await authTokenStorage.clear();
      return const Success(null);
    } on ServerException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(e);
    } on FormatException catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return const Error(
        BadRequestException('Invalid data received from server.'),
      );
    } on Exception catch (e, st) {
      AppLogger.instance.logError('$e\n$st');
      return Error(ServerException(e.toString()));
    }
  }
}
