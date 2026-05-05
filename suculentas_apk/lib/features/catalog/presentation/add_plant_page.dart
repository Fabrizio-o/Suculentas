import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/plant_model.dart';
import '../data/catalog_repository.dart';

class AddPlantPage extends StatefulWidget {
  const AddPlantPage({super.key});

  @override
  State<AddPlantPage> createState() => _AddPlantPageState();
}

class _AddPlantPageState extends State<AddPlantPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _scientificCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _waterCtrl = TextEditingController();
  final _sunCtrl = TextEditingController();
  final _tipsCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _scientificCtrl.dispose();
    _descCtrl.dispose();
    _waterCtrl.dispose();
    _sunCtrl.dispose();
    _tipsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final plant = Plant(
      id: DateTime.now().millisecondsSinceEpoch,
      name: _nameCtrl.text.trim(),
      scientificName: _scientificCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      watering: _waterCtrl.text.trim().isEmpty ? 'Moderado' : _waterCtrl.text.trim(),
      sunlight: _sunCtrl.text.trim().isEmpty ? 'Luz indirecta' : _sunCtrl.text.trim(),
      careTips: _tipsCtrl.text.trim(),
    );

    await CatalogRepository().addPlant(plant);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Planta registrada exitosamente'),
          backgroundColor: AppColors.accentStrong,
        ),
      );
      Navigator.pop(context, true); // true = se agregó una planta
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Planta')),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).padding.bottom + 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildField(
                controller: _nameCtrl,
                label: 'Nombre común *',
                hint: 'Ej: Echeveria',
                icon: Icons.eco_rounded,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              _buildField(
                controller: _scientificCtrl,
                label: 'Nombre científico',
                hint: 'Ej: Echeveria elegans',
                icon: Icons.science_rounded,
              ),
              _buildField(
                controller: _descCtrl,
                label: 'Descripción *',
                hint: 'Describe la planta...',
                icon: Icons.description_rounded,
                maxLines: 3,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null,
              ),
              _buildField(
                controller: _waterCtrl,
                label: 'Riego',
                hint: 'Ej: Cada 7-10 días',
                icon: Icons.water_drop_outlined,
              ),
              _buildField(
                controller: _sunCtrl,
                label: 'Iluminación',
                hint: 'Ej: Sol directo 6 horas',
                icon: Icons.wb_sunny_outlined,
              ),
              _buildField(
                controller: _tipsCtrl,
                label: 'Consejos de cuidado',
                hint: 'Ej: No regar las hojas...',
                icon: Icons.tips_and_updates_outlined,
                maxLines: 4,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save_rounded),
                  label: Text(_isSaving ? 'Guardando...' : 'GUARDAR PLANTA'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.accentStrong),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.accentStrong, width: 2),
          ),
        ),
      ),
    );
  }
}
