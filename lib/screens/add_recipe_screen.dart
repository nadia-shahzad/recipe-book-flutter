import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../database/db_helper.dart';
import '../models/recipe.dart';
import '../services/cover_photo_store.dart';
import '../services/recipe_cleaner.dart';
import '../services/recipe_scanner.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

/// Screen 6: Create or Edit a recipe with gallery photo upload,
/// offline recipe scanning (ML Kit OCR), Smart Clean-up, validation and SQLite persistence.
class AddRecipeScreen extends StatefulWidget {
  final Recipe? existingRecipe;
  const AddRecipeScreen({super.key, this.existingRecipe});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  static const _categories = ['Breakfast', 'Dessert', 'Main Course', 'Rice', 'Snack'];

  late final TextEditingController _name;
  late final TextEditingController _time;
  late final TextEditingController _servings;
  late final TextEditingController _steps;
  late final List<List<TextEditingController>> _rows;

  String? _category;
  String? _imagePath;
  String? _error;
  bool _refining = false;
  bool _saved = false;
  final List<String> _unsavedCovers = []; // photos copied during this visit
  bool _scanning = false;
  List<String> _aiNotes = [];
  List<String> _scanNotes = [];
  String? _scannedRaw;

  bool get _isEditing => widget.existingRecipe != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existingRecipe;
    _name = TextEditingController(text: r?.name ?? '');
    _time = TextEditingController(text: r != null ? '${r.minutes}' : '');
    _servings = TextEditingController(text: r != null ? '${r.servings}' : '');
    _steps = TextEditingController(text: r != null ? r.steps.join('\n') : '');
    _category = r?.category;
    _imagePath = r?.imagePath;

    if (r != null && r.ingredients.isNotEmpty) {
      _rows = r.ingredients
          .map((ing) => [
        TextEditingController(text: ing.name),
        TextEditingController(text: ing.qty == 0 ? '' : _formatQty(ing.qty)),
        TextEditingController(text: ing.unit),
      ])
          .toList();
    } else {
      _rows = [
        [TextEditingController(), TextEditingController(), TextEditingController()],
        [TextEditingController(), TextEditingController(), TextEditingController()],
      ];
    }

    // Check if Android killed the activity while the camera was open
    _checkLostData();
  }

  Future<void> _checkLostData() async {
    try {
      final LostDataResponse response = await ImagePicker().retrieveLostData();
      if (response.isEmpty || response.file == null || !mounted) return;

      setState(() => _scanning = true);
      final result = await RecipeScanner.scan(response.file!.path);
      if (!mounted) return;
      setState(() => _scanning = false);

      if (result.rawText.isEmpty || result.recipe.isEmpty) {
        _toast('No recipe text found. Try a sharper, well-lit photo of the page.');
        return;
      }
      if (_formHasContent && !await _confirmReplace()) return;
      await _applyScan(result);
    } catch (e) {
      debugPrint('LOST DATA ERROR: $e');
      if (mounted) setState(() => _scanning = false);
      _toast('Scan error: $e');
    }
  }

  @override
  void dispose() {
    if (!_saved) {
      // Leaving without saving: remove photos copied during this visit.
      for (final path in _unsavedCovers) {
        CoverPhotoStore.delete(path);
      }
    }
    for (final c in [_name, _time, _servings, _steps]) {
      c.dispose();
    }
    for (final row in _rows) {
      for (final c in row) {
        c.dispose();
      }
    }
    super.dispose();
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(text,
        style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.label)),
  );

  int? _number(String text) =>
      int.tryParse(RegExp(r'\d+').firstMatch(text)?.group(0) ?? '');

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1000);
      if (picked == null) return;
      // Copy into permanent app storage so the cover survives cache clearing.
      final stored = await CoverPhotoStore.save(picked.path);
      if (!mounted) {
        await CoverPhotoStore.delete(stored);
        return;
      }
      final previous = _imagePath;
      setState(() => _imagePath = stored);
      if (previous != null && _unsavedCovers.remove(previous)) {
        await CoverPhotoStore.delete(previous); // replaced before saving
      }
      _unsavedCovers.add(stored);
    } catch (e) {
      debugPrint('PHOTO PICK ERROR: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open gallery on this device')),
      );
    }
  }

  Future<void> _smartCleanUp() async {
    if (_name.text.trim().isEmpty && _steps.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type a recipe name or rough steps first to clean up')),
      );
      return;
    }

    setState(() {
      _refining = true;
      _aiNotes = [];
    });

    final ingNames = _rows
        .map((r) => r[0].text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final result = await RecipeCleaner.clean(
      rawTitle: _name.text,
      rawSteps: _steps.text,
      ingredientNames: ingNames,
    );

    if (!mounted) return;
    setState(() {
      _refining = false;
      if (result.title.isNotEmpty) _name.text = result.title;
      if (result.stepsText.isNotEmpty) _steps.text = result.stepsText;
      if (_category == null && result.suggestedCategory != null) {
        _category = result.suggestedCategory;
      }
      if (_time.text.trim().isEmpty && result.suggestedMinutes != null) {
        _time.text = '${result.suggestedMinutes}';
      }
      _aiNotes = result.improvements;
      _error = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recipe text cleaned up')),
    );
  }

  // ------------------------------------------------------------ scanning

  bool get _formHasContent =>
      _name.text.trim().isNotEmpty ||
          _steps.text.trim().isNotEmpty ||
          _rows.any((r) => r[0].text.trim().isNotEmpty);

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirmReplace() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Replace what you typed?'),
        content: const Text(
            'The scanned recipe will replace the name, ingredients and steps currently in the form.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Replace')),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _scanRecipe() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Take a photo of the recipe'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose a photo from gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
    } catch (e) {
      debugPrint('SCAN PICKER ERROR: $e');
      _toast('Could not open the camera or gallery: $e');
      return;
    }
    if (picked == null || !mounted) return;

    setState(() => _scanning = true);
    RecipeScanResult result;
    try {
      result = await RecipeScanner.scan(picked.path);
    } catch (e, stack) {
      debugPrint('OCR ERROR: $e\n$stack');
      if (mounted) setState(() => _scanning = false);
      _toast('Scan error: $e');
      return;
    }
    if (!mounted) return;
    setState(() => _scanning = false);

    if (result.rawText.isEmpty || result.recipe.isEmpty) {
      _toast('No recipe text found. Try a sharper, well-lit photo of the page.');
      return;
    }
    if (_formHasContent && !await _confirmReplace()) return;
    await _applyScan(result);
  }

  String _formatQty(double qty) =>
      qty == qty.roundToDouble() ? qty.round().toString() : qty.toString();

  Future<void> _applyScan(RecipeScanResult result) async {
    final parsed = result.recipe;

    // The rule-based Smart Clean-up then tidies the scanned title and steps.
    final cleaned = await RecipeCleaner.clean(
      rawTitle: parsed.title,
      rawSteps: parsed.steps.join('\n'),
      ingredientNames: parsed.ingredients.map((i) => i.name).toList(),
    );
    if (!mounted) return;

    final newRows = parsed.ingredients
        .map((i) => [
      TextEditingController(text: i.name),
      TextEditingController(text: i.qty == 0 ? '' : _formatQty(i.qty)),
      TextEditingController(text: i.unit),
    ])
        .toList();
    while (newRows.length < 2) {
      newRows.add([TextEditingController(), TextEditingController(), TextEditingController()]);
    }
    final oldRows = List<List<TextEditingController>>.from(_rows);

    setState(() {
      _name.text = cleaned.title;
      _steps.text = cleaned.stepsText;
      final minutes = parsed.minutes ?? cleaned.suggestedMinutes;
      if (minutes != null) _time.text = '$minutes';
      if (parsed.servings != null) _servings.text = '${parsed.servings}';
      _category = cleaned.suggestedCategory ?? _category;
      _rows
        ..clear()
        ..addAll(newRows);
      _scannedRaw = result.rawText;
      _scanNotes = [
        'Found ${parsed.ingredients.length} ingredient(s) and ${parsed.steps.length} step(s)',
        if (parsed.title.isEmpty) 'No title found: please type a recipe name',
        if (parsed.servings == null) 'Servings not found: please enter them',
        if (parsed.minutes == null && cleaned.suggestedMinutes == null)
          'Prep time not found: please enter it',
      ];
      _aiNotes = [];
      _error = null;
    });

    // Dispose the replaced controllers after the form has rebuilt without them.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final row in oldRows) {
        for (final c in row) {
          c.dispose();
        }
      }
    });
  }

  String? _validate() {
    if (_name.text.trim().isEmpty) return 'Please enter a recipe name';
    if (_category == null) return 'Please choose a category';
    final minutes = _number(_time.text);
    if (minutes == null || minutes <= 0) return 'Enter the prep time in minutes, e.g. 30';
    final servings = _number(_servings.text);
    if (servings == null || servings <= 0) return 'Enter the number of servings, e.g. 4';
    if (!_rows.any((r) => r[0].text.trim().isNotEmpty)) return 'Add at least one ingredient';
    if (_steps.text.trim().isEmpty) return 'Write at least one step';
    return null;
  }

  Future<void> _save() async {
    final problem = _validate();
    if (problem != null) {
      setState(() => _error = problem);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(problem)));
      return;
    }

    final ingredients = _rows
        .where((r) => r[0].text.trim().isNotEmpty)
        .map((r) => Ingredient(r[0].text.trim().toLowerCase(),
        double.tryParse(r[1].text.trim()) ?? 0, r[2].text.trim()))
        .toList();

    final steps = _steps.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final recipeObj = Recipe(
      id: widget.existingRecipe?.id ?? 0,
      name: _name.text.trim(),
      category: _category!,
      minutes: _number(_time.text)!,
      servings: _number(_servings.text)!,
      ingredients: ingredients,
      steps: steps,
      imagePath: _imagePath,
      isFavorite: widget.existingRecipe?.isFavorite ?? false,
    );

    if (_isEditing) {
      await DbHelper.instance.updateRecipe(recipeObj);
    } else {
      await DbHelper.instance.insertRecipe(recipeObj);
    }
    _saved = true;
    final oldPhoto = widget.existingRecipe?.imagePath;
    if (oldPhoto != null && oldPhoto != _imagePath) {
      await CoverPhotoStore.delete(oldPhoto); // cover was changed
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Recipe updated!' : 'Recipe saved to SQLite!')),
    );
    Navigator.pop(context, recipeObj);
  }

  Widget _buildScanCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.soft.withAlpha(140),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.document_scanner_rounded, color: AppColors.primary),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Scan a recipe from a photo',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink)),
                    SizedBox(height: 2),
                    Text(
                        'Photograph a cookbook page, recipe card or screenshot. The text is read '
                            'on your phone (offline) and fills in the form below.',
                        style: TextStyle(fontSize: 11.5, color: AppColors.label)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _scanning ? null : _scanRecipe,
              icon: _scanning
                  ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.photo_camera_rounded, size: 18),
              label: Text(_scanning ? 'Reading photo...' : 'Scan recipe',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanResultCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Scanned from your photo. Please check every field before saving.',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)),
          const SizedBox(height: 4),
          ..._scanNotes.map((n) => Text('• $n',
              style: const TextStyle(fontSize: 11.5, color: AppColors.label))),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: const Text('Show recognised text',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              children: [
                SelectableText(_scannedRaw ?? '',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.label)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                children: [
                  Row(
                    children: [
                      RoundIconButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_isEditing ? 'Update dish' : 'Create custom dish',
                              style: AppText.eyebrow),
                          Text(_isEditing ? 'Edit recipe' : 'Add new recipe',
                              style: AppText.heading),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.lg),

                  _buildScanCard(),
                  if (_scannedRaw != null) ...[
                    const SizedBox(height: 8),
                    _buildScanResultCard(),
                  ],
                  const SizedBox(height: Sp.md),

                  // Dish Photo Picker Card
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.line),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_imagePath != null && _imagePath!.isNotEmpty)
                            RecipeImage(
                              imagePath: _imagePath,
                              category: _category ?? 'Main Course',
                              width: double.infinity,
                              height: 140,
                              borderRadius: 16,
                            )
                          else
                            const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_rounded,
                                    size: 28, color: AppColors.primary),
                                SizedBox(height: 6),
                                Text('Tap to add real food photo from gallery',
                                    style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.label)),
                              ],
                            ),
                          if (_imagePath != null && _imagePath!.isNotEmpty)
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(170),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text('Change photo',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  _label('Recipe name'),
                  AppTextField(
                    controller: _name,
                    hint: 'Recipe name',
                    errorText: _error == 'Please enter a recipe name' ? _error : null,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),

                  _label('Category'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _categories
                        .map((c) => ChoiceChipButton(
                      label: c,
                      selected: _category == c,
                      onTap: () => setState(() => _category = c),
                    ))
                        .toList(),
                  ),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Prep time'),
                            AppTextField(controller: _time, hint: 'e.g. 30 min'),
                          ],
                        ),
                      ),
                      const SizedBox(width: Sp.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Servings'),
                            AppTextField(controller: _servings, hint: 'e.g. 4 servings'),
                          ],
                        ),
                      ),
                    ],
                  ),

                  _label('Ingredients'),
                  ..._rows.map(
                        (row) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(child: AppTextField(controller: row[0], hint: 'Name')),
                          const SizedBox(width: 6),
                          Expanded(child: AppTextField(controller: row[1], hint: 'Qty')),
                          const SizedBox(width: 6),
                          Expanded(child: AppTextField(controller: row[2], hint: 'Unit')),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  OutlineAddButton(
                    label: 'Add ingredient',
                    onPressed: () => setState(() => _rows.add(
                        [TextEditingController(), TextEditingController(), TextEditingController()])),
                  ),

                  // Steps Header + Smart Clean-up Button
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 6),
                    child: Row(
                      children: [
                        const Text('Steps',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.label)),
                        const Spacer(),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.soft,
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 32),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: _refining ? null : _smartCleanUp,
                          icon: _refining
                              ? const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: AppColors.primary),
                          )
                              : const Icon(Icons.cleaning_services_rounded, size: 15),
                          label: Text(_refining ? 'Cleaning...' : 'Smart Clean-up',
                              style: const TextStyle(
                                  fontSize: 11.5, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                  TextField(
                    controller: _steps,
                    minLines: 3,
                    maxLines: 6,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.ink),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Write rough steps (e.g. boil water then add rice cook 15 min) and tap Smart Clean-up',
                      contentPadding: const EdgeInsets.all(14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
                      ),
                    ),
                  ),

                  if (_aiNotes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.soft.withAlpha(140),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withAlpha(70)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome_rounded,
                                  size: 14, color: AppColors.primary),
                              SizedBox(width: 6),
                              Text('Clean-up applied:',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ..._aiNotes.map((n) => Text('• $n',
                              style: const TextStyle(
                                  fontSize: 11.5, color: AppColors.label))),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Column(
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(_error!,
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red.shade600)),
                    ),
                  PrimaryButton(
                    label: _isEditing ? 'Save changes' : 'Save recipe',
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}