import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/format.dart';
import '../../domain/models.dart';
import '../../domain/repository.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/load_cubit.dart';
import 'load_view.dart';
import 'ticket_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<CustomerRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LoadCubit<Plan>(repo.plan)..load()),
        BlocProvider(create: (_) => LoadCubit<List<Invoice>>(repo.invoices)..load()),
        BlocProvider(create: (_) => LoadCubit<List<Ticket>>(repo.tickets)..load()),
      ],
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('NetKu'), actions: [
            IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: () => context.read<AuthCubit>().logout(),
            ),
          ]),
          body: IndexedStack(index: _tab, children: [
            LoadView<Plan>(builder: _plan),
            LoadView<List<Invoice>>(builder: _invoices),
            LoadView<List<Ticket>>(builder: _tickets),
          ]),
          floatingActionButton: _tab == 2
              ? FloatingActionButton(
                  tooltip: 'Buat tiket',
                  onPressed: () => _newTicket(context),
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.wifi), label: 'Paket'),
              NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Tagihan'),
              NavigationDestination(icon: Icon(Icons.support_agent), label: 'Tiket'),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _newTicket(BuildContext context) async {
    final cubit = context.read<LoadCubit<List<Ticket>>>();
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const TicketFormPage()),
    );
    if (created == true) await cubit.load();
  }

  Widget _plan(Plan p) => ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: ListTile(
            title: Text('${p.name} · ${p.speedMbps} Mbps'),
            subtitle: Text('${rupiah(p.price)} per bulan\nAktif sampai ${p.activeUntil}'),
            isThreeLine: true,
          ),
        ),
      ]);

  Widget _invoices(List<Invoice> items) => ListView(children: [
        for (final i in items)
          ListTile(
            title: Text(i.period),
            subtitle: Text('${i.id} · ${rupiah(i.amount)}'),
            trailing: Chip(label: Text(i.paid ? 'Lunas' : 'Belum bayar')),
          ),
      ]);

  Widget _tickets(List<Ticket> items) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text('Belum ada tiket', textAlign: TextAlign.center),
            ),
          for (final t in items)
            ListTile(
              title: Text(t.subject),
              subtitle: Text(t.description),
              trailing: Text(t.status),
            ),
        ],
      );
}
