enum AsyncStatus { initial, loading, success, error }

class AsyncState<T> {
  final AsyncStatus status;
  final T? data;
  final String? errorMessage;

  const AsyncState._({required this.status, this.data, this.errorMessage});

  const AsyncState.initial() : this._(status: AsyncStatus.initial);
  const AsyncState.loading() : this._(status: AsyncStatus.loading);
  const AsyncState.success(T data) : this._(status: AsyncStatus.success, data: data);
  const AsyncState.error(String message) : this._(status: AsyncStatus.error, errorMessage: message);

  bool get isInitial => status == AsyncStatus.initial;
  bool get isLoading => status == AsyncStatus.loading;
  bool get isSuccess => status == AsyncStatus.success;
  bool get isError => status == AsyncStatus.error;

  R when<R>({
    required R Function() initial,
    required R Function() loading,
    required R Function(T data) success,
    required R Function(String message) error,
  }) {
    switch (status) {
      case AsyncStatus.initial:
        return initial();
      case AsyncStatus.loading:
        return loading();
      case AsyncStatus.success:
        return success(data as T);
      case AsyncStatus.error:
        return error(errorMessage ?? 'An error occurred');
    }
  }
}
