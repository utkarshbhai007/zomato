import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:models/models.dart';
import 'package:ui/ui.dart';
import 'package:firebase/firebase.dart';

class CustomerWalletScreen extends StatefulWidget {
  const CustomerWalletScreen({super.key});

  @override
  State<CustomerWalletScreen> createState() => _CustomerWalletScreenState();
}

class _CustomerWalletScreenState extends State<CustomerWalletScreen> {
  final WalletRepository _walletRepo = MockWalletRepository();
  WalletModel? _wallet;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    final res = await _walletRepo.getWallet('user_demo');
    if (res.isSuccess) {
      setState(() {
        _wallet = res.successOrNull!;
        _isLoading = false;
      });
    }
  }

  Future<void> _topUp(int amountMinor) async {
    final res = await _walletRepo.topUpWallet('user_demo', amountMinor);
    if (res.isSuccess) {
      setState(() => _wallet = res.successOrNull!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully added ${CurrencyFormatter.formatMinor(amountMinor)} to Wallet!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My FoodExpress Wallet')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Balance Card
                  Card(
                    color: AppColors.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('CURRENT WALLET BALANCE', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                              Icon(Icons.account_balance_wallet, color: Colors.white, size: 24),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            CurrencyFormatter.formatMinor(_wallet!.balanceMinor),
                            style: AppTypography.displayLarge.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                icon: const Icon(Icons.add),
                                label: const Text('TOP UP +₹500'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primary),
                                onPressed: () => _topUp(50000),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.add),
                                label: const Text('+₹1,000'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.white24, foregroundColor: Colors.white),
                                onPressed: () => _topUp(100000),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Transaction History
                  const Text('RECENT TRANSACTIONS', style: AppTypography.titleLarge),
                  const SizedBox(height: 12),
                  if (_wallet!.transactions.isEmpty)
                    const EmptyStateWidget(
                      title: 'No Transactions',
                      description: 'Top up your wallet to pay instantly at checkout!',
                    )
                  else
                    ..._wallet!.transactions.map((tx) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              tx.type == 'credit' ? Icons.arrow_downward : Icons.arrow_upward,
                              color: tx.type == 'credit' ? AppColors.successGreen : AppColors.nonVegRed,
                            ),
                            title: Text(tx.description, style: AppTypography.titleMedium),
                            subtitle: Text(DateFormatter.formatDateTime(tx.timestamp)),
                            trailing: Text(
                              '${tx.type == 'credit' ? '+' : ''}${CurrencyFormatter.formatMinor(tx.amountMinor)}',
                              style: AppTypography.titleMedium.copyWith(
                                color: tx.type == 'credit' ? AppColors.successGreen : AppColors.nonVegRed,
                              ),
                            ),
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}
