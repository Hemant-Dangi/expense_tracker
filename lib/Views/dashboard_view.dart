// lib/views/dashboard_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import '../viewmodels/transaction_viewmodel.dart';
import '../widgets/charts/pie_chart_widget.dart';
import '../models/category.dart';
import 'add_edit_transaction_view.dart';
import 'package:intl/intl.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  Set<String> selectedIds = {};
  String searchQuery = "";
  String? selectedCategory;
  DateTimeRange? selectedDateRange;

  @override
  Widget build(BuildContext context) {
    final txVM = context.watch<TransactionViewModel>();
    final dashboardVM = context.watch<DashboardViewModel>();

    // ✅ Apply filters
    var filteredTx = txVM.transactions;

    if (searchQuery.isNotEmpty) {
      filteredTx = filteredTx
          .where((t) => t.description.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }

    if (selectedCategory != null) {
      filteredTx = filteredTx.where((t) => t.categoryId == selectedCategory).toList();
    }

    if (selectedDateRange != null) {
      filteredTx = filteredTx.where((t) =>
      t.date.isAfter(selectedDateRange!.start.subtract(const Duration(days: 1))) &&
          t.date.isBefore(selectedDateRange!.end.add(const Duration(days: 1)))
      ).toList();
    }

    final totalIncome = dashboardVM.totalIncome;
    final totalExpense = dashboardVM.totalExpense;
    final balance = dashboardVM.balance;
    final breakdown = dashboardVM.categoryExpenseBreakdown();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "ExpenseWise",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                for (var id in selectedIds) {
                  await txVM.deleteTransaction(id);
                }
                setState(() => selectedIds.clear());
              },
            ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Search / Category Filter / Date Filter row
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  // Search
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: "Search description...",
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => searchQuery = v),
                    ),
                  ),
                  const SizedBox(width: 8),

                  //  Category
                  DropdownButton<String>(
                    hint: const Text("Category"),
                    value: selectedCategory,
                    items: demoCategories.values.map((c) {
                      return DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => selectedCategory = v),
                  ),
                  const SizedBox(width: 8),

                  //  Date Filter
                  IconButton(
                    icon: const Icon(Icons.calendar_month),
                    onPressed: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2022),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => selectedDateRange = picked);
                    },
                  ),
                ],
              ),
            ),

            //  Active filter chip bar
            if (selectedCategory != null || selectedDateRange != null || searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Wrap(
                  spacing: 6,
                  children: [
                    if (searchQuery.isNotEmpty)
                      Chip(
                        label: Text("Search: $searchQuery"),
                        onDeleted: () => setState(() => searchQuery = ""),
                      ),
                    if (selectedCategory != null)
                      Chip(
                        label: Text("Category: ${demoCategories[selectedCategory]!.name}"),
                        onDeleted: () => setState(() => selectedCategory = null),
                      ),
                    if (selectedDateRange != null)
                      Chip(
                        label: Text(
                          "${DateFormat('MM/dd').format(selectedDateRange!.start)} - "
                              "${DateFormat('MM/dd').format(selectedDateRange!.end)}",
                        ),
                        onDeleted: () => setState(() => selectedDateRange = null),
                      ),
                  ],
                ),
              ),

            //  Balance Card (untouched original)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(offset: Offset(0, 30 * (1 - value)), child: child),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: const [
                        Icon(Icons.account_balance_wallet, color: Colors.white),
                        SizedBox(width: 8),
                        Text("Balance", style: TextStyle(fontSize: 18, color: Colors.white))
                      ]),
                      const SizedBox(height: 8),
                      Text(balance.toStringAsFixed(2),
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 10),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text("Income: +${totalIncome.toStringAsFixed(2)}",
                            style: const TextStyle(color: Colors.white)),
                        Text("Expense: -${totalExpense.toStringAsFixed(2)}",
                            style: const TextStyle(color: Colors.white)),
                      ])
                    ],
                  ),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text("Spending by category", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            SizedBox(
              height: 220,
              child: PieChartWidget(
                data: breakdown.map((k, v) => MapEntry(demoCategories[k]?.name ?? k, v)),
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 0, 4),
              child: Text("Recent Transactions",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),

            Expanded(
              child: ListView.builder(
                itemCount: filteredTx.length,
                itemBuilder: (ctx, i) {
                  final t = filteredTx[i];
                  final selected = selectedIds.contains(t.id);

                  return GestureDetector(
                    onTap: () {
                      if (selectedIds.isNotEmpty) {
                        setState(() => selected ? selectedIds.remove(t.id) : selectedIds.add(t.id));
                      } else {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => AddEditTransactionView(transaction: t),
                        ));
                      }
                    },
                    onLongPress: () =>
                        setState(() => selected ? selectedIds.remove(t.id) : selectedIds.add(t.id)),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: selected ? Colors.red.withOpacity(0.1) : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        leading: Icon(
                          t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                          color: t.isIncome ? Colors.green : Colors.red,
                        ),
                        title: Text(t.description),
                        subtitle: Text('${t.date.toLocal()}'.split(' ')[0]),
                        trailing: Text(t.amount.toStringAsFixed(2)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
