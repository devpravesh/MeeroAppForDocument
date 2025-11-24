
class ErrorModel {
  final String message;
  final int code;

  ErrorModel(this.message, this.code);
  @override
  String errorMessage() {
    return 'Message: $message (Code: $code)';
  }
}
