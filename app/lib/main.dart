import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/api_client.dart';
import 'data/api_repository.dart';
import 'domain/repository.dart';
import 'presentation/cubit/auth_cubit.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/login_page.dart';

/// 10.0.2.2 adalah alamat komputer host dari emulator Android.
const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:8080');

void main() {
  runApp(NetKuApp(repository: ApiCustomerRepository(ApiClient(baseUrl: apiUrl))));
}

class NetKuApp extends StatelessWidget {
  const NetKuApp({super.key, required this.repository});

  final CustomerRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<CustomerRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => AuthCubit(repository)..start(),
        child: BlocBuilder<AuthCubit, AuthState>(
          // Key baru saat status login berubah agar tumpukan halaman ikut direset.
          builder: (context, state) => MaterialApp(
            key: ValueKey(state.status == AuthStatus.loggedIn),
            title: 'NetKu',
            theme: ThemeData(colorSchemeSeed: Colors.indigo),
            home: switch (state.status) {
              AuthStatus.checking =>
                const Scaffold(body: Center(child: CircularProgressIndicator())),
              AuthStatus.loggedIn => const HomePage(),
              _ => const LoginPage(),
            },
          ),
        ),
      ),
    );
  }
}
