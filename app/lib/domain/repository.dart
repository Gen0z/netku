import 'models.dart';

/// Kontrak data. UI dan Cubit hanya bergantung pada abstraksi ini.
abstract class CustomerRepository {
  Future<bool> restoreSession();
  Future<void> login(String email, String password);
  Future<void> logout();
  Future<Plan> plan();
  Future<List<Invoice>> invoices();
  Future<List<Ticket>> tickets();
  Future<void> createTicket(String subject, String description);
}
