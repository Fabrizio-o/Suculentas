import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'dart:io';

import '../../../core/theme/app_colors.dart';
import '../../identification/data/tflite_service.dart';
import '../../history/data/history_repository.dart';
import '../../history/data/scan_model.dart';

class ResultsPage extends StatefulWidget {
  final String imagePath;

  const ResultsPage({super.key, required this.imagePath});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _result;
  final HistoryRepository _historyRepo = HistoryRepository();

  @override
  void initState() {
    super.initState();
    _analyze();
  }

  Future<void> _analyze() async {
    final tflite = TfLiteService();
    final res = await tflite.classifyImage(File(widget.imagePath));
    
    if (mounted) {
      setState(() {
        _result = res;
        _isLoading = false;
      });
      
      // Auto-save to history
      if (res.containsKey('label')) {
        await _historyRepo.saveScan(ScanModel(
          imagePath: widget.imagePath,
          label: res['label'],
          confidence: res['confidence'] ?? 0.0,
          timestamp: DateTime.now(),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnóstico')),
      body: _isLoading ? _buildLoading() : _buildContent(),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SpinKitDoubleBounce(color: AppColors.primaryDark, size: 80),
          const SizedBox(height: 20),
          Text(
            'Analizando con IA Local...',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_result?.containsKey('error') ?? true) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.orange),
              const SizedBox(height: 16),
              Text(
                'Error: ${_result?['error'] ?? 'Desconocido'}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('VOLVER AL INICIO'),
              ),
            ],
          ),
        ),
      );
    }

    final String label = _result!['label'];
    final double confidence = _result!['confidence'] ?? 0.0;
    final bool isHealthy = label == 'Sanas';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _ImagePreview(imagePath: widget.imagePath),
          const SizedBox(height: 24),
          _ResultCard(label: label, confidence: confidence, isHealthy: isHealthy),
          const SizedBox(height: 24),
          _RecommendationsSection(isHealthy: isHealthy),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('VOLVER AL INICIO'),
            ),
          ),
          // Extra bottom padding for devices with bottom nav bars
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final String imagePath;
  const _ImagePreview({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final imageHeight = (screenHeight * 0.3).clamp(150.0, 300.0);

    return Container(
      height: imageHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.file(
          File(imagePath),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.backgroundLight,
            child: const Center(
              child: Icon(Icons.broken_image, size: 60, color: AppColors.accentSoft),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String label;
  final double confidence;
  final bool isHealthy;

  const _ResultCard({required this.label, required this.confidence, required this.isHealthy});

  @override
  Widget build(BuildContext context) {
    final cardColor = isHealthy ? Colors.green : Colors.orange;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cardColor.withOpacity(0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isHealthy ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: cardColor,
            size: 48,
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Confianza: ${(confidence * 100).toStringAsFixed(1)}%',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationsSection extends StatelessWidget {
  final bool isHealthy;
  const _RecommendationsSection({required this.isHealthy});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recomendaciones',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        if (isHealthy)
          const _RecommendationItem(
            icon: Icons.water_drop_outlined,
            title: 'Mantenimiento',
            desc: 'Tu planta está sana. Sigue regando solo cuando el sustrato esté seco.',
          )
        else
          const _RecommendationItem(
            icon: Icons.medical_services_outlined,
            title: 'Tratamiento',
            desc: 'Se detectaron síntomas. Aplica fungicida o revisa la humedad del sustrato.',
          ),
        const _RecommendationItem(
          icon: Icons.wb_sunny_outlined,
          title: 'Iluminación',
          desc: 'Asegura al menos 6 horas de luz indirecta brillante al día.',
        ),
      ],
    );
  }
}

class _RecommendationItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _RecommendationItem({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accentSoft.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.accentStrong, size: 24),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
          ),
          subtitle: Text(
            desc,
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}
