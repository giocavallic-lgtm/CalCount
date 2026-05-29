import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../models/meal_entry.dart';
import '../../models/meal_type.dart';
import '../../providers/meal_provider.dart';
import '../../services/gemini_service.dart';

class AddMealScreen extends StatefulWidget {
  final DateTime date;
  final MealType mealType;
  final MealEntry? editEntry;

  const AddMealScreen({
    super.key,
    required this.date,
    required this.mealType,
    this.editEntry,
  });

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  final _formKey = GlobalKey<FormState>();
  final _foodNameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _sugarController = TextEditingController();
  final _fiberController = TextEditingController();
  final _servingController = TextEditingController();

  bool _isAnalyzing = false;
  bool _isListening = false;
  File? _imageFile;
  final _speech = SpeechToText();
  final _picker = ImagePicker();
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    if (widget.editEntry != null) {
      final e = widget.editEntry!;
      _foodNameController.text = e.foodName;
      _caloriesController.text = e.calories.toStringAsFixed(0);
      _proteinController.text = e.protein.toStringAsFixed(1);
      _carbsController.text = e.carbs.toStringAsFixed(1);
      _fatController.text = e.fat.toStringAsFixed(1);
      _sugarController.text = e.sugar.toStringAsFixed(1);
      _fiberController.text = e.fiber.toStringAsFixed(1);
      _servingController.text = e.servingSize ?? '';
    }
  }

  @override
  void dispose() {
    _foodNameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _sugarController.dispose();
    _fiberController.dispose();
    _servingController.dispose();
    super.dispose();
  }

  void _pickImage(ImageSource source) async {
    final xFile = await _picker.pickImage(source: source, maxWidth: 1024);
    if (xFile != null) {
      setState(() => _imageFile = File(xFile.path));
      _analyzeImage();
    }
  }

  Future<void> _analyzeImage() async {
    if (_imageFile == null) return;
    setState(() => _isAnalyzing = true);
    try {
      final result = await GeminiService().recognizeFoodFromImage(_imageFile!);
      _populateFromResult(result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error analizando imagen: $e')),
        );
      }
    }
    setState(() => _isAnalyzing = false);
  }

  Future<void> _startListening() async {
    final available = await _speech.initialize();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reconocimiento de voz no disponible')),
        );
      }
      return;
    }
    setState(() => _isListening = true);
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          _analyzeAudio(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(localeId: 'es_ES'),
    );
  }

  Future<void> _analyzeAudio(String transcript) async {
    setState(() => _isAnalyzing = true);
    try {
      final result = await GeminiService().recognizeFoodFromAudio(transcript);
      _populateFromResult(result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error analizando audio: $e')),
        );
      }
    }
    setState(() => _isAnalyzing = false);
  }

  void _populateFromResult(dynamic result) {
    _foodNameController.text = result.foodName;
    _caloriesController.text = result.calories.toStringAsFixed(0);
    _proteinController.text = result.protein.toStringAsFixed(1);
    _carbsController.text = result.carbs.toStringAsFixed(1);
    _fatController.text = result.fat.toStringAsFixed(1);
    _sugarController.text = result.sugar.toStringAsFixed(1);
    _fiberController.text = result.fiber.toStringAsFixed(1);
    _servingController.text = result.servingSize ?? '';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final dateStr = DateFormat('yyyy-MM-dd').format(widget.date);
    final now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final entry = MealEntry(
      id: widget.editEntry?.id ?? _uuid.v4(),
      date: dateStr,
      mealTypeId: widget.mealType.id!,
      foodName: _foodNameController.text.trim(),
      calories: double.tryParse(_caloriesController.text) ?? 0,
      protein: double.tryParse(_proteinController.text) ?? 0,
      carbs: double.tryParse(_carbsController.text) ?? 0,
      fat: double.tryParse(_fatController.text) ?? 0,
      sugar: double.tryParse(_sugarController.text) ?? 0,
      fiber: double.tryParse(_fiberController.text) ?? 0,
      servingSize: _servingController.text.isNotEmpty ? _servingController.text : null,
      imagePath: _imageFile?.path,
      createdAt: widget.editEntry?.createdAt ?? now,
    );

    final provider = context.read<MealProvider>();
    if (widget.editEntry != null) {
      provider.updateEntry(entry);
    } else {
      provider.addEntry(entry);
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.editEntry != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar comida' : 'Añadir a ${widget.mealType.name}'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_isAnalyzing)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text('Analizando con IA...', style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            if (!isEditing) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Foto'),
                      onPressed: () => _pickImage(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galería'),
                      onPressed: () => _pickImage(ImageSource.gallery),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                      label: Text(_isListening ? 'Escuchando...' : 'Voz'),
                      onPressed: _isListening ? null : _startListening,
                    ),
                  ),
                ],
              ),
              if (_imageFile != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_imageFile!, height: 200, width: double.infinity, fit: BoxFit.cover),
                ),
              ],
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
            ],
            TextFormField(
              controller: _foodNameController,
              decoration: const InputDecoration(labelText: 'Comida', prefixIcon: Icon(Icons.restaurant)),
              validator: (v) => v == null || v.trim().isEmpty ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _caloriesController,
                    decoration: const InputDecoration(labelText: 'Calorías', prefixIcon: Icon(Icons.local_fire_department), suffixText: 'kcal'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servingController,
                    decoration: const InputDecoration(labelText: 'Porción', prefixIcon: Icon(Icons.straighten)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextFormField(
                  controller: _proteinController,
                  decoration: const InputDecoration(labelText: 'Proteína', suffixText: 'g'),
                  keyboardType: TextInputType.number,
                )),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(
                  controller: _carbsController,
                  decoration: const InputDecoration(labelText: 'Carbs', suffixText: 'g'),
                  keyboardType: TextInputType.number,
                )),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextFormField(
                  controller: _fatController,
                  decoration: const InputDecoration(labelText: 'Grasas', suffixText: 'g'),
                  keyboardType: TextInputType.number,
                )),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(
                  controller: _sugarController,
                  decoration: const InputDecoration(labelText: 'Azúcar', suffixText: 'g'),
                  keyboardType: TextInputType.number,
                )),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _fiberController,
              decoration: const InputDecoration(labelText: 'Fibra', prefixIcon: Icon(Icons.grass), suffixText: 'g'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: Icon(isEditing ? Icons.save : Icons.add),
              label: Text(isEditing ? 'Guardar cambios' : 'Añadir comida'),
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
