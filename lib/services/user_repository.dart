import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class UsersResult {
  final List<User> users;
  final bool fromCache;

  const UsersResult(this.users, {this.fromCache = false});
}

/// Завдання 3: мережа з таймаутом, перевіркою статусу та кешем.
class UserRepository {
  static const _cacheKey = 'users_cache';
  static final _url = Uri.https('jsonplaceholder.typicode.com', '/users');

  final http.Client client;

  UserRepository(this.client);

  Future<UsersResult> getUsers() async {
    final http.Response response;
    try {
      response = await client.get(_url).timeout(const Duration(seconds: 5));
    } on TimeoutException {
      return _fromCache('Сервер не відповів за 5 секунд');
    } on http.ClientException {
      return _fromCache('Немає з’єднання з мережею');
    }

    if (response.statusCode != 200) {
      throw ApiException('Помилка сервера: ${response.statusCode}');
    }

    final body = utf8.decode(response.bodyBytes);
    final users = _parse(body); // спочатку перевіряємо, потім кешуємо
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, body);
    return UsersResult(users);
  }

  Future<UsersResult> _fromCache(String error) async {
    final prefs = await SharedPreferences.getInstance();
    final body = prefs.getString(_cacheKey);
    if (body == null) throw ApiException(error);
    return UsersResult(_parse(body), fromCache: true);
  }

  List<User> _parse(String body) => (jsonDecode(body) as List<dynamic>)
      .map((e) => User.fromJson(e as Map<String, dynamic>))
      .toList();
}
