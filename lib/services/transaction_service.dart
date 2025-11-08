import 'dart:async';
import 'dart:convert';
import 'package:dart_assincronismo/errors/transaction_exception.dart';
import 'package:dart_assincronismo/helpers/helper_taxes.dart';
import 'package:dart_assincronismo/key_api.dart';
import 'package:dart_assincronismo/models/account.dart';
import 'package:dart_assincronismo/models/transaction.dart';
import 'package:dart_assincronismo/services/account_service.dart';
import 'package:http/http.dart';
import 'package:uuid/uuid.dart';

class TransactionService {
  final AccountService _accountService = AccountService();
  final StreamController<String> _streamController = StreamController<String>();

  String url = "https://api.github.com/gists/38062b121a3131dcec0c083c2301bb05";

  Future<List<Transaction>> getAll() async {
    Response response = await get(Uri.parse(url));

    _streamController.add("${DateTime.now()} | Requisição de leitura.");

    Map<String, dynamic> mapResponse = json.decode(response.body);
    List<dynamic> listDynamic = json.decode(
      mapResponse["files"]["transactions.json"]["content"],
    );

    List<Transaction> listTransaction = [];

    for (dynamic dyn in listDynamic) {
      Map<String, dynamic> mapTransaction = dyn as Map<String, dynamic>;
      Transaction transaction = Transaction.fromMap(mapTransaction);
      listTransaction.add(transaction);
    }

    return listTransaction;
  }

  Future<void> makeTransaction({
    required String senderId,
    required String receiverId,
    required double amount,
  }) async {
    List<Account> listAccount = await _accountService.getAll();

    if (listAccount.where((element) => element.id == senderId).isEmpty) {
      throw SenderNotExistsException();
    }

    Account senderAccount = listAccount.firstWhere(
      (element) => element.id == senderId,
    );

    if (listAccount.where((element) => element.id == receiverId).isEmpty) {
      throw ReceiverNotExistsException();
    }

    Account receiverAccount = listAccount.firstWhere(
      (element) => element.id == receiverId,
    );

    double taxes = calculateTaxesByAccount(
      sender: senderAccount,
      amount: amount,
    );

    if (senderAccount.balance < amount + taxes) {
     throw InsufficientFundsException(cause: senderAccount, amount: amount, taxes: taxes);
    }

    senderAccount.balance -= (amount + taxes);
    receiverAccount.balance += (amount);

    listAccount[listAccount.indexWhere((acc) => acc.id == senderAccount.id)] =
        senderAccount;

    listAccount[listAccount.indexWhere((acc) => acc.id == receiverAccount.id)] =
        receiverAccount;

    Transaction transaction = Transaction(
      id: Uuid().v1(),
      senderAccountId: senderAccount.id,
      receiverAccountId: receiverAccount.id,
      date: DateTime.now(),
      amount: amount,
      taxes: taxes,
    );

    await _accountService.save(listAccount);

    await addTransaction(transaction);
  }

  addTransaction(Transaction trans) async {
    List<Transaction> listTransaction = await getAll();
    listTransaction.add(trans);
    save(listTransaction);
  }

  save(List<Transaction> listTransaction) async {
    List<Map<String, dynamic>> listMaps = [];

    for (Transaction trans in listTransaction) {
      listMaps.add(trans.toMap());
    }
    String content = json.encode(listMaps);

    await post(
      Uri.parse(url),
      headers: {"Authorization": "Bearer $githubApiKey"},
      body: json.encode({
        "description": "accounts.json",
        "public": true,
        "files": {
          "transactions.json": {"content": content},
        },
      }),
    );
  }
}
