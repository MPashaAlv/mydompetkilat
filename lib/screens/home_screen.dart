import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart'; // 1. Import package intl
import '../models/transaction_model.dart';

// 2. Fungsi bantuan pemformat Rupiah
String formatRupiah(double amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _transactionBox = Hive.box<TransactionModel>('transactions_box');

  void _addNewTransaction(String title, double amount, bool isExpense) {
    final newTx = TransactionModel(
      id: DateTime.now().toString(),
      title: title,
      amount: amount,
      date: DateTime.now(),
      isExpense: isExpense,
    );
    _transactionBox.add(newTx);
  }

  void _deleteTransaction(TransactionModel tx) {
    tx.delete(); 
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Transaksi berhasil dihapus'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
      ),
    );
  }

  void _showFormInput(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return TransactionForm(addTx: _addNewTransaction);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DompetKilat'),
        backgroundColor: Colors.blueAccent,
      ),
      body: ValueListenableBuilder(
        valueListenable: _transactionBox.listenable(),
        builder: (context, Box<TransactionModel> box, _) {
          
          final userTransactions = box.values.toList().cast<TransactionModel>().reversed.toList();

          double calculatedBalance = 0;
          for (var tx in userTransactions) {
            if (tx.isExpense) {
              calculatedBalance -= tx.amount;
            } else {
              calculatedBalance += tx.amount;
            }
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return MobileLayout(
                  transactions: userTransactions,
                  totalBalance: calculatedBalance,
                  onAddTransaction: () => _showFormInput(context),
                  onDeleteTransaction: _deleteTransaction, 
                );
              } else {
                return DesktopLayout(
                  transactions: userTransactions,
                  totalBalance: calculatedBalance,
                  onAddTransaction: () => _showFormInput(context),
                  onDeleteTransaction: _deleteTransaction,
                );
              }
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormInput(context),
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// -------------------------------------------------------------------
// WIDGET FORM INPUT TRANSAKSI (Tidak berubah)
// -------------------------------------------------------------------
class TransactionForm extends StatefulWidget {
  final Function(String, double, bool) addTx;

  const TransactionForm({super.key, required this.addTx});

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isExpense = true; 

  void _submitData() {
    final enteredTitle = _titleController.text;
    final enteredAmount = double.tryParse(_amountController.text) ?? 0.0;

    if (enteredTitle.isEmpty || enteredAmount <= 0) {
      return;
    }

    widget.addTx(enteredTitle, enteredAmount, _isExpense);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Catatan (Contoh: Beli Bensin)'),
          ),
          TextField(
            controller: _amountController,
            decoration: const InputDecoration(labelText: 'Nominal (Contoh: 20000)'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Jenis Transaksi: '),
              Switch(
                value: _isExpense,
                activeColor: Colors.red,
                inactiveThumbColor: Colors.green,
                inactiveTrackColor: Colors.green[200],
                onChanged: (val) {
                  setState(() {
                    _isExpense = val;
                  });
                },
              ),
              Text(
                _isExpense ? 'Pengeluaran' : 'Pemasukan',
                style: TextStyle(
                  color: _isExpense ? Colors.red : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submitData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan Transaksi'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------------
// WIDGET DAFTAR TRANSAKSI (Telah Diperbarui Format Uangnya)
// -------------------------------------------------------------------
class TransactionList extends StatelessWidget {
  final List<TransactionModel> transactions;
  final Function(TransactionModel) onDelete;

  const TransactionList({super.key, required this.transactions, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(child: Text('Belum ada transaksi hari ini.'));
    }

    return ListView.builder(
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        
        return Dismissible(
          key: ValueKey(tx.id), 
          direction: DismissDirection.endToStart, 
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: const Icon(Icons.delete, color: Colors.white, size: 30),
          ),
          onDismissed: (direction) => onDelete(tx),
          child: Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: tx.isExpense ? Colors.red[100] : Colors.green[100],
                child: Icon(
                  tx.isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                  color: tx.isExpense ? Colors.red : Colors.green,
                ),
              ),
              title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              
              // 3. Merapikan format tanggal juga menggunakan paket intl yang sama
              subtitle: Text(DateFormat('dd MMMM yyyy').format(tx.date)), 

              // 4. Menerapkan formatRupiah ke teks
              trailing: Text(
                tx.isExpense ? '- ${formatRupiah(tx.amount)}' : '+ ${formatRupiah(tx.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: tx.isExpense ? Colors.red : Colors.green,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// -------------------------------------------------------------------
// WIDGET UNTUK LAYAR HP (Telah Diperbarui Format Uangnya)
// -------------------------------------------------------------------
class MobileLayout extends StatelessWidget {
  final List<TransactionModel> transactions;
  final double totalBalance;
  final VoidCallback onAddTransaction;
  final Function(TransactionModel) onDeleteTransaction; 

  const MobileLayout({
    super.key, 
    required this.transactions, 
    required this.totalBalance,
    required this.onAddTransaction,
    required this.onDeleteTransaction 
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          color: Colors.blue[50],
          width: double.infinity,
          child: Column(
            children: [
              const Text('Total Saldo', style: TextStyle(fontSize: 16)),
              // 5. Menerapkan formatRupiah
              Text(formatRupiah(totalBalance), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Expanded(child: TransactionList(transactions: transactions, onDelete: onDeleteTransaction)),
      ],
    );
  }
}

// -------------------------------------------------------------------
// WIDGET UNTUK LAYAR PC / TABLET (Telah Diperbarui Format Uangnya)
// -------------------------------------------------------------------
class DesktopLayout extends StatelessWidget {
  final List<TransactionModel> transactions;
  final double totalBalance;
  final VoidCallback onAddTransaction;
  final Function(TransactionModel) onDeleteTransaction;

  const DesktopLayout({
    super.key, 
    required this.transactions, 
    required this.totalBalance,
    required this.onAddTransaction,
    required this.onDeleteTransaction
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 250,
          color: Colors.grey[200],
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Total Saldo'),
              // 6. Menerapkan formatRupiah
              Text(formatRupiah(totalBalance), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), 
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onAddTransaction,
                icon: const Icon(Icons.add),
                label: const Text('Catat Transaksi'),
              )
            ],
          ),
        ),
        Expanded(child: TransactionList(transactions: transactions, onDelete: onDeleteTransaction)),
      ],
    );
  }
}