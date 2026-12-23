import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

/// Screen 7: shopping checklist persisted in SQLite.
class ShoppingScreen extends StatefulWidget {
  const ShoppingScreen({super.key});

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  final _controller = TextEditingController();
  String? _error;
  List<ShoppingItem> _items = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final items = await DbHelper.instance.getShoppingItems();
    if (mounted) setState(() => _items = items);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Please type an item name');
      return;
    }
    if (_items.any((i) => i.name.toLowerCase() == text.toLowerCase())) {
      setState(() => _error = 'This item is already on the list');
      return;
    }
    await DbHelper.instance.addShoppingItem(text);
    _controller.clear();
    setState(() => _error = null);
    await _refresh();
  }

  Future<void> _toggle(ShoppingItem item) async {
    await DbHelper.instance.toggleShoppingItem(item);
    await _refresh();
  }

  Future<void> _clearChecked() async {
    await DbHelper.instance.clearCheckedShoppingItems();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _items.where((i) => i.done).length;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        children: [
          ScreenHeader(
            eyebrow: '${_items.length} items \u2022 $doneCount done',
            title: 'Shopping list',
            trailing: doneCount > 0
                ? TextButton(
                    onPressed: _clearChecked,
                    child: const Text('Clear checked',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                  )
                : null,
          ),
          const SizedBox(height: Sp.lg),
          AppCard(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _controller,
                    hint: 'Add an item',
                    errorText: _error,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: Sp.sm),
                InlineAddButton(onPressed: _add),
              ],
            ),
          ),
          const SizedBox(height: Sp.md),
          if (_items.isEmpty)
            const EmptyState(
              art: Art.potTile,
              title: 'Your list is empty',
              message: 'Open a recipe and tap "Add ingredients to shopping list" or type an item above.',
            )
          else
            ..._items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: Sp.sm),
                child: ShoppingTile(
                  name: item.name,
                  done: item.done,
                  onTap: () => _toggle(item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
