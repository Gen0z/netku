import 'package:flutter_bloc/flutter_bloc.dart';

sealed class LoadState<T> {
  const LoadState();
}

class Loading<T> extends LoadState<T> {
  const Loading();
}

class Loaded<T> extends LoadState<T> {
  const Loaded(this.data);
  final T data;
}

class Failed<T> extends LoadState<T> {
  const Failed(this.message);
  final String message;
}

/// Cubit generik untuk semua halaman yang memuat data.
class LoadCubit<T> extends Cubit<LoadState<T>> {
  LoadCubit(this._loader) : super(Loading<T>());

  final Future<T> Function() _loader;

  Future<void> load() async {
    emit(Loading<T>());
    try {
      final data = await _loader();
      if (!isClosed) emit(Loaded<T>(data));
    } catch (e) {
      if (!isClosed) emit(Failed<T>('$e'));
    }
  }
}
