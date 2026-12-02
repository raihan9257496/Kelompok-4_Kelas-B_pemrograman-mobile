/// State layar generik: memuat, berhasil, atau gagal.
sealed class UiState<T> {
  const UiState();

  T? get dataOrNull => switch (this) {
    UiSuccess(:final data) => data,
    _ => null,
  };
}

final class UiLoading<T> extends UiState<T> {
  const UiLoading();
}

final class UiSuccess<T> extends UiState<T> {
  const UiSuccess(this.data);

  final T data;
}

final class UiError<T> extends UiState<T> {
  const UiError(this.pesan);

  final String pesan;
}
