import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/pantry_store.dart';
import '../logic/validators.dart';
import '../models/pantry_item.dart';

/// Add / Edit screen. When [item] is null it adds a new item, otherwise it
/// edits [item].
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, required this.store, this.item});

  final PantryStore store;
  final PantryItem? item;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  final _priceController = TextEditingController();

  DateTime? _expiryDate;

  /// After the first press on Save, fields are checked again while typing.
  bool _triedToSave = false;

  bool get _isAdding => widget.item == null;

  @override
  void initState() {
    super.initState();
    // When editing, fill the form with the current values.
    final item = widget.item;
    if (item != null) {
      _nameController.text = item.name;
      _priceController.text = item.price.toStringAsFixed(2);
      _setExpiryDate(item.expiryDate);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _setExpiryDate(DateTime date) {
    _expiryDate = date;
    _dateController.text = DateFormat('d MMM yyyy').format(date);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      // When adding, days before today cannot be picked.
      firstDate: _isAdding ? today : DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: _expiryDate ?? today,
      helpText: 'Expiry date',
    );
    if (picked != null) {
      setState(() => _setExpiryDate(picked));
    }
  }

  Future<void> _save() async {
    setState(() => _triedToSave = true);
    // validate() runs every validator and shows the messages; stop if any fails.
    if (!_formKey.currentState!.validate()) return;

    final item = PantryItem(
      // A new item gets a unique id from the current time.
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: _expiryDate!,
      price: parsePrice(_priceController.text)!,
      barcode: widget.item?.barcode,
    );

    if (_isAdding) {
      await widget.store.add(item);
    } else {
      await widget.store.update(item);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isAdding ? 'Add item' : 'Edit item')),
      body: Form(
        key: _formKey,
        autovalidateMode: _triedToSave
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.fastfood_outlined),
              ),
              // Shows the "x/40" counter but lets the user type more, so the
              // validator can show a clear message instead.
              maxLength: maxNameLength,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: validateName,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _dateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Expiry date',
                prefixIcon: Icon(Icons.event_outlined),
                suffixIcon: Icon(Icons.arrow_drop_down),
              ),
              validator: (_) => validateExpiry(
                _expiryDate,
                isAdding: _isAdding,
                today: DateTime.now(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixIcon: Icon(Icons.payments_outlined),
                suffixText: 'USD',
                hintText: 'e.g. 3.50',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              validator: validatePrice,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(_isAdding ? 'Save item' : 'Save changes'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
