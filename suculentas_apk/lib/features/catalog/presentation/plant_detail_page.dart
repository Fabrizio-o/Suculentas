import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/plant_model.dart';

class PlantDetailPage extends StatelessWidget {
  final Plant plant;
  const PlantDetailPage({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(plant.name)),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).padding.bottom + 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con ícono grande
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: plant.imageUrl.isNotEmpty
                    ? ClipOval(
                        child: Image.network(plant.imageUrl, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.eco, size: 60, color: AppColors.accentStrong)),
                      )
                    : const Icon(Icons.eco, size: 60, color: AppColors.accentStrong),
              ),
            ),
            const SizedBox(height: 20),

            // Nombre científico
            if (plant.scientificName.isNotEmpty)
              Center(
                child: Text(
                  plant.scientificName,
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade600,
                    fontSize: 16,
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // Descripción
            _SectionCard(
              icon: Icons.info_outline_rounded,
              title: 'Descripción',
              content: plant.description,
            ),
            const SizedBox(height: 16),

            // Riego
            _SectionCard(
              icon: Icons.water_drop_outlined,
              title: 'Riego',
              content: plant.watering,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),

            // Luz
            _SectionCard(
              icon: Icons.wb_sunny_outlined,
              title: 'Iluminación',
              content: plant.sunlight,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),

            // Tips de cuidado
            if (plant.careTips.isNotEmpty)
              _SectionCard(
                icon: Icons.tips_and_updates_outlined,
                title: 'Consejos de Cuidado',
                content: plant.careTips,
                color: AppColors.accentStrong,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color color;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.content,
    this.color = AppColors.primaryDark,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text(content, style: const TextStyle(height: 1.5, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
