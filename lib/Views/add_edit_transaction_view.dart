import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/transaction_viewmodel.dart';
import '../models/transaction.dart';
import '../models/category.dart';

class AddEditTransactionView extends StatefulWidget {
  final TransactionModel? transaction;
  const AddEditTransactionView({super.key, this.transaction});

  @override
  State<AddEditTransactionView> createState() => _AddEditTransactionViewState();
}

class _AddEditTransactionViewState extends State<AddEditTransactionView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _descCtl = TextEditingController();
  final _amountCtl = TextEditingController();

  DateTime _date = DateTime.now();
  bool _isIncome = false;
  String? _categoryId;
  bool _isSaving = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    if (widget.transaction != null) {
      final t = widget.transaction!;
      _descCtl.text = t.description;
      _amountCtl.text = t.amount.toString();
      _date = t.date;
      _isIncome = t.isIncome;
      _categoryId = t.categoryId;
    }

    _animController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _fadeAnimation =
        CurvedAnimation(parent: _animController, curve: Curves.easeIn);

    _animController.forward();
  }

  @override
  void dispose() {
    _descCtl.dispose();
    _amountCtl.dispose();
    _animController.dispose();
    super.dispose();
  }

  /// ✅ Centered animated popup that auto-closes after 2 seconds
  Future<void> _showSuccessPopup(String message) async {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return Opacity(
          opacity: animation.value,
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: Center(
              child: Container(
                width: 240,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 60),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    // wait and close automatically
    await Future.delayed(const Duration(seconds: 2));
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  /// ✅ Reset fields only when adding new transaction
  void _resetFormFields() {
    setState(() {
      _descCtl.clear();
      _amountCtl.clear();
      _date = DateTime.now();
      _isIncome = false;
      _categoryId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final txVM = context.read<TransactionViewModel>();
    final isEditing = widget.transaction != null;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(isEditing ? "Edit Transaction" : "Add Transaction"),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Delete Transaction?"),
                    content: const Text("This action cannot be undone."),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Delete",
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await txVM.deleteTransaction(widget.transaction!.id);
                  if (mounted) Navigator.pop(context, true);
                }
              },
            ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animController,
        builder: (context, _) => FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: _descCtl,
                          decoration: const InputDecoration(
                            labelText: "Description",
                            prefixIcon: Icon(Icons.text_fields),
                          ),
                          validator: (v) =>
                          (v == null || v.isEmpty) ? "Required" : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _amountCtl,
                          keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: "Amount",
                            prefixIcon: Icon(Icons.currency_rupee),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return "Required";
                            final val = double.tryParse(v);
                            if (val == null || val <= 0) {
                              return "Enter valid amount";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        const Text("Select Category",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        Wrap(
                          spacing: 8,
                          children: demoCategories.values.map((cat) {
                            return ChoiceChip(
                              label: Text(cat.name),
                              selected: _categoryId == cat.id,
                              onSelected: (_) {
                                setState(() => _categoryId = cat.id);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text("Date: ${_date.toString().split(' ')[0]}"),
                          trailing: const Icon(Icons.calendar_month),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setState(() => _date = picked);
                          },
                        ),
                        SwitchListTile(
                          title: const Text("Is Income?"),
                          value: _isIncome,
                          onChanged: (v) => setState(() => _isIncome = v),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving
                                ? null
                                : () async {
                              if (!_formKey.currentState!.validate())
                                return;

                              if (_categoryId == null) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(const SnackBar(
                                  content:
                                  Text("Please select a category."),
                                  backgroundColor: Colors.redAccent,
                                ));
                                return;
                              }

                              setState(() => _isSaving = true);
                              try {
                                if (isEditing) {
                                  await txVM.updateTransaction(
                                    TransactionModel(
                                      id: widget.transaction!.id,
                                      description: _descCtl.text,
                                      amount: double.parse(
                                          _amountCtl.text.trim()),
                                      date: _date,
                                      categoryId: _categoryId!,
                                      isIncome: _isIncome,
                                    ),
                                  );
                                } else {
                                  await txVM.addTransaction(
                                    description: _descCtl.text,
                                    amount: double.parse(
                                        _amountCtl.text.trim()),
                                    date: _date,
                                    categoryId: _categoryId!,
                                    isIncome: _isIncome,
                                  );
                                }

                                if (mounted) {
                                  await _showSuccessPopup(isEditing
                                      ? "Transaction updated successfully!"
                                      : "Transaction added successfully!");

                                  // ✅ Reset form only if adding new
                                  if (!isEditing) _resetFormFields();
                                }
                              } catch (e) {
                                print("❌ Error: $e");
                              } finally {
                                if (mounted)
                                  setState(() => _isSaving = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                                : Text(
                              isEditing
                                  ? "Update Transaction"
                                  : "Save Transaction",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
