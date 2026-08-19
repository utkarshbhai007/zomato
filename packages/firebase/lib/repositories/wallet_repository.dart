import 'package:core/core.dart';
import 'package:models/models.dart';

abstract class WalletRepository {
  Future<Result<WalletModel, AppException>> getWallet(String userId);
  Future<Result<WalletModel, AppException>> topUpWallet(String userId, int amountMinor);
  Future<Result<WalletModel, AppException>> payWithWallet(String userId, int amountMinor, String orderId);
}

class MockWalletRepository implements WalletRepository {
  WalletModel _wallet = WalletModel(
    userId: 'user_demo',
    balanceMinor: 100000, // ₹1,000.00 initial wallet balance
    transactions: [
      WalletTransactionModel(
        id: 'tx_1',
        userId: 'user_demo',
        amountMinor: 100000,
        type: 'credit',
        description: 'Welcome Bonus Credited',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  );

  @override
  Future<Result<WalletModel, AppException>> getWallet(String userId) async {
    return Success(_wallet);
  }

  @override
  Future<Result<WalletModel, AppException>> topUpWallet(String userId, int amountMinor) async {
    final newBalance = _wallet.balanceMinor + amountMinor;
    final newTx = WalletTransactionModel(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      amountMinor: amountMinor,
      type: 'credit',
      description: 'Wallet Top-Up via UPI',
      timestamp: DateTime.now(),
    );

    _wallet = WalletModel(
      userId: userId,
      balanceMinor: newBalance,
      transactions: [newTx, ..._wallet.transactions],
    );

    return Success(_wallet);
  }

  @override
  Future<Result<WalletModel, AppException>> payWithWallet(String userId, int amountMinor, String orderId) async {
    if (_wallet.balanceMinor < amountMinor) {
      return const Failure(PaymentException('Insufficient wallet balance. Please top up or choose another payment method.'));
    }

    final newBalance = _wallet.balanceMinor - amountMinor;
    final newTx = WalletTransactionModel(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      amountMinor: -amountMinor,
      type: 'debit',
      description: 'Paid for Order #$orderId',
      orderId: orderId,
      timestamp: DateTime.now(),
    );

    _wallet = WalletModel(
      userId: userId,
      balanceMinor: newBalance,
      transactions: [newTx, ..._wallet.transactions],
    );

    return Success(_wallet);
  }
}
