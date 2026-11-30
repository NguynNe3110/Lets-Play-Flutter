import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../exception_mapper/dio_exception_mapper.dart';
import '../mapper/base/base_error_response_mapper.dart';

/// Dedicated Room transport: no legacy refresh-token flow or request/response
/// logging, because create/join return guest credentials only once.
///
/// Override the Android-emulator default using LETS_PLAY_API_BASE_URL.
@LazySingleton()
class RoomApiClient {
  RoomApiClient()
      : dio = Dio(BaseOptions(
          baseUrl: const String.fromEnvironment(
            'LETS_PLAY_API_BASE_URL',
            defaultValue: 'http://10.0.2.2:8082',
          ),
          connectTimeout: ServerTimeoutConstants.connectTimeout,
          receiveTimeout: ServerTimeoutConstants.receiveTimeout,
          sendTimeout: ServerTimeoutConstants.sendTimeout,
          contentType: Headers.jsonContentType,
        ));

  final Dio dio;

  Future<T?> request<T>({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    T? Function(Object? json)? decoder,
  }) async {
    final Response<Object?> response;
    try {
      response = await dio.request<Object?>(
        path,
        data: body,
        options: Options(method: method, headers: headers),
      );
    } catch (error) {
      throw mapError(error);
    }

    if (decoder == null) {
      return null;
    }
    try {
      return decoder(response.data);
    } catch (_) {
      // Do not attach the response: it may contain an access token.
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
  }

  Future<T?> uploadMultipart<T>({
    required String path,
    required FormData formData,
    Map<String, String>? headers,
    T? Function(Object? json)? decoder,
  }) async {
    final Response<Object?> response;
    try {
      response = await dio.request<Object?>(
        path,
        data: formData,
        options: Options(
          method: 'POST',
          headers: headers,
          contentType: Headers.multipartFormDataContentType,
        ),
      );
    } catch (error) {
      throw mapError(error);
    }

    if (decoder == null) {
      return null;
    }
    try {
      return decoder(response.data);
    } catch (_) {
      throw const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
  }

  String resolveMediaUrl(String? rawUrl) {
    final url = rawUrl?.trim() ?? '';
    if (url.isEmpty) {
      return '';
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    final baseUri = Uri.tryParse(dio.options.baseUrl);
    if (baseUri == null) {
      return url;
    }

    return baseUri.resolve(url).toString();
  }

  RemoteException mapError(Object error) {
    if (error is FormatException ||
        (error is DioException && error.error is FormatException)) {
      return const RemoteException(kind: RemoteExceptionKind.decodeError);
    }
    // Dio returns a streamed error body when opening an SSE connection.
    if (error is DioException && error.response?.data is ResponseBody) {
      return RemoteException(
        kind: RemoteExceptionKind.serverUndefined,
        httpErrorCode: error.response?.statusCode,
      );
    }
    return DioExceptionMapper(const RoomErrorResponseMapper()).map(error);
  }
}

/// The Room backend returns {code, message}, unlike the legacy nested format.
class RoomErrorResponseMapper extends BaseErrorResponseMapper<Map<String, dynamic>> {
  const RoomErrorResponseMapper();

  @override
  ServerError mapToServerError(Map<String, dynamic>? data) {
    return ServerError(
      generalServerErrorId: data?['code'] as String?,
      generalMessage: data?['message'] as String?,
    );
  }
}
