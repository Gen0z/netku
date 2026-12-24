import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/api_client.dart';
import '../domain/models.dart';
import '../domain/repository.dart';

class ApiCustomerRepository implements CustomerRepository {
  ApiCustomerRepository(this._api, [this._storage = const FlutterSecureStorage()]);

  static const _tokenKey = 'token';
  final ApiClient _api;
  final FlutterSecureStorage _storage;

  @override
  Future<bool> restoreSession() async {
    _api.token = await _storage.read(key: _tokenKey);
    return _api.token != null;
  }

  @override
  Future<void> login(String email, String password) async {
    final data = await _api.post('/api/login', {'email': email, 'password': password});
    _api.token = data['token'] as String;
    await _storage.write(key: _tokenKey, value: _api.token);
  }

  @override
  Future<void> logout() async {
    _api.token = null;
    await _storage.delete(key: _tokenKey);
  }

  @override
  Future<Plan> plan() async =>
      Plan.fromJson(await _api.get('/api/plan') as Map<String, dynamic>);

  @override
  Future<List<Invoice>> invoices() => _list('/api/invoices', Invoice.fromJson);

  @override
  Future<List<Ticket>> tickets() => _list('/api/tickets', Ticket.fromJson);

  @override
  Future<void> createTicket(String subject, String description) async {
    await _api.post('/api/tickets', {'subject': subject, 'description': description});
  }

  Future<List<T>> _list<T>(String path, T Function(Map<String, dynamic>) parse) async {
    final data = await _api.get(path) as List<dynamic>;
    return data.map((e) => parse(e as Map<String, dynamic>)).toList();
  }
}
