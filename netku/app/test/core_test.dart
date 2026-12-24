import 'package:flutter_test/flutter_test.dart';
import 'package:netku/core/format.dart';
import 'package:netku/domain/models.dart';
import 'package:netku/presentation/cubit/load_cubit.dart';

void main() {
  test('format rupiah', () {
    expect(rupiah(500), 'Rp500');
    expect(rupiah(250000), 'Rp250.000');
    expect(rupiah(1250000), 'Rp1.250.000');
  });

  test('Invoice.fromJson', () {
    final i = Invoice.fromJson(
        {'id': 'A', 'period': 'Des', 'amount': 1, 'paid': false});
    expect(i.paid, isFalse);
  });

  test('LoadCubit sukses dan gagal', () async {
    final ok = LoadCubit<int>(() async => 7);
    await ok.load();
    expect((ok.state as Loaded<int>).data, 7);

    final bad = LoadCubit<int>(() async => throw Exception('x'));
    await bad.load();
    expect(bad.state, isA<Failed<int>>());
  });
}
