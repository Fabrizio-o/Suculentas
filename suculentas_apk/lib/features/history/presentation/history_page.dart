import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../data/history_repository.dart';
import '../data/scan_model.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final HistoryRepository _repository = HistoryRepository();
  List<ScanModel> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _history = _repository.getHistory();
    });
  }

  Future<void> _clearAll() async {
    await _repository.clearHistory();
    _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Historial'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Borrar historial'),
                    content: const Text('¿Estás seguro de que quieres borrar todos los registros?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR')),
                      TextButton(onPressed: () { _clearAll(); Navigator.pop(context); }, child: const Text('BORRAR', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
              },
            )
        ],
      ),
      body: _history.isEmpty ? _buildEmpty() : _buildList(),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.history_rounded, size: 80, color: AppColors.accentSoft),
          const SizedBox(height: 20),
          const Text('Aún no tienes escaneos guardados.', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 10),
          Text('¡Empieza identificando una planta!', style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildList() {
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final scan = _history[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _HistoryCard(scan: scan),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ScanModel scan;
  const _HistoryCard({required this.scan});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(scan.timestamp);
    final imageFile = File(scan.imagePath);
    final imageExists = imageFile.existsSync();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 56,
            height: 56,
            child: imageExists
                ? Image.file(
                    imageFile,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.backgroundLight,
                      child: const Icon(Icons.broken_image, color: AppColors.accentSoft),
                    ),
                  )
                : Container(
                    color: AppColors.backgroundLight,
                    child: const Icon(Icons.image_not_supported_outlined, color: AppColors.accentSoft),
                  ),
          ),
        ),
        title: Text(
          scan.label.toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Confianza: ${(scan.confidence * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 13),
            ),
            Text(dateStr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.accentSoft),
      ),
    );
  }
}
