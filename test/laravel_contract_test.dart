import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usermanager/core/network/api_exception.dart';
import 'package:usermanager/core/network/api_response.dart';
import 'package:usermanager/models/login_result.dart';
import 'package:usermanager/models/user_model.dart';

void main() {
  test('parses a Laravel user resource', () {
    final user = UserModel.fromJson({
      'id': '12',
      'name': 'Ada Lovelace',
      'email': 'ada@example.com',
      'email_verified_at': '2026-01-02T03:04:05.000000Z',
      'created_at': '2026-01-01T00:00:00.000000Z',
    });

    expect(user.id, 12);
    expect(user.name, 'Ada Lovelace');
    expect(user.email, 'ada@example.com');
    expect(user.emailVerifiedAt, isNotNull);
    expect(user.toJson()['email'], 'ada@example.com');
  });

  test('reads a user from the data envelope', () {
    final response = ApiResponse.fromJson({
      'status': true,
      'message': 'OK',
      'data': {'id': 3, 'name': 'Grace', 'email': 'grace@example.com'},
    }, UserModel.fromJson);

    expect(response.status, isTrue);
    expect(response.message, 'OK');
    expect(response.data?.name, 'Grace');
    expect(ApiResponse.isSuccessStatus('success'), isTrue);
    expect(ApiResponse.isSuccessStatus(false), isFalse);
    expect(ApiResponse.isSuccessStatus(null), isTrue);
  });

  test('reads a Sanctum login payload', () {
    final result = LoginResult.fromJson({
      'token': '1|abc',
      'user': {'id': 1, 'name': 'Ada', 'email': 'ada@example.com'},
    });

    expect(result.token, '1|abc');
    expect(result.user.email, 'ada@example.com');
  });

  test('rejects a login payload with no token', () {
    expect(
      () => LoginResult.fromJson({
        'user': {'id': 1, 'name': 'Ada', 'email': 'ada@example.com'},
      }),
      throwsA(isA<ApiException>()),
    );
  });

  test('maps Laravel 422 errors onto fields', () {
    final request = RequestOptions(path: '/api/login');
    final exception = ApiException.fromDio(
      DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: request,
          statusCode: 422,
          data: {
            'message': 'The given data was invalid.',
            'errors': {
              'email': ['The email field is required.'],
            },
          },
        ),
      ),
    );

    expect(exception.isValidation, isTrue);
    expect(exception.message, 'The given data was invalid.');
    expect(exception.errors['email'], ['The email field is required.']);
  });

  test('names connection failures', () {
    final exception = ApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/api/login'),
        type: DioExceptionType.connectionError,
      ),
    );

    expect(exception.message, contains('Could not reach the server'));
  });
}
