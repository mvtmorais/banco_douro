import 'package:dart_assincronismo/models/account.dart';

class InsufficientFundsException {
  String message;
  Account cause;
  double amount;
  double taxes;

  InsufficientFundsException({
    this.message = "Saldo insuficiente para completar a operação.",
    required this.cause,
    required this.amount,
    required this.taxes,
  });
}

class SenderNotExistsException {
  String message;

  SenderNotExistsException({
    this.message = "O remetente da operação não existe.",
  });
}

class ReceiverNotExistsException {
  String message;

  ReceiverNotExistsException({
    this.message = "O destinatário da operação não existe.",
  });
}
