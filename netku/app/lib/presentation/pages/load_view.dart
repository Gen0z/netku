import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/load_cubit.dart';

/// Menampilkan loading, error (dengan tombol ulang), atau data.
class LoadView<T> extends StatelessWidget {
  const LoadView({super.key, required this.builder});

  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoadCubit<T>, LoadState<T>>(
      builder: (context, state) => switch (state) {
        Loading<T>() => const Center(child: CircularProgressIndicator()),
        Failed<T>(:final message) => Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.read<LoadCubit<T>>().load(),
                child: const Text('Coba lagi'),
              ),
            ]),
          ),
        Loaded<T>(:final data) => RefreshIndicator(
            onRefresh: () => context.read<LoadCubit<T>>().load(),
            child: builder(data),
          ),
      },
    );
  }
}
