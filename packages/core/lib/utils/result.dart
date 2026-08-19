/// Type-safe Result wrapper for domain and repository operations.
sealed class Result<S, F> {
  const Result();

  bool get isSuccess => this is Success<S, F>;
  bool get isFailure => this is Failure<S, F>;

  S? get successOrNull => isSuccess ? (this as Success<S, F>).value : null;
  F? get failureOrNull => isFailure ? (this as Failure<S, F>).exception : null;

  T when<T>({
    required T Function(S value) onSuccess,
    required T Function(F exception) onFailure,
  }) {
    if (this is Success<S, F>) {
      return onSuccess((this as Success<S, F>).value);
    } else {
      return onFailure((this as Failure<S, F>).exception);
    }
  }
}

final class Success<S, F> extends Result<S, F> {
  final S value;
  const Success(this.value);
}

final class Failure<S, F> extends Result<S, F> {
  final F exception;
  const Failure(this.exception);
}
