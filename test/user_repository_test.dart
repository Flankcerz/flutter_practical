import 'dart:convert';

import 'package:flutter_practical/services/user_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('успішна відповідь повертає користувачів', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode([
          {
            'id': 1,
            'name': 'Test User',
            'email': 'test@example.com',
            'address': {'street': 'Main', 'city': 'Kyiv'},
          }
        ]),
        200,
      );
    });

    final result = await UserRepository(client).getUsers();

    expect(result.fromCache, isFalse);
    expect(result.users.single.name, 'Test User');
    expect(result.users.single.address.city, 'Kyiv');
  });

  test('статус 500 кидає ApiException', () {
    final client = MockClient((_) async => http.Response('error', 500));

    expect(UserRepository(client).getUsers(), throwsA(isA<ApiException>()));
  });
}
