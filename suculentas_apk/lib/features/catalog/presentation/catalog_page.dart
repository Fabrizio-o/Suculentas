import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/plant_model.dart';
import '../data/catalog_repository.dart';
import 'plant_detail_page.dart';
import 'add_plant_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final CatalogRepository _repository = CatalogRepository();
  List<Plant>? _plants;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({bool refresh = false}) async {
    setState(() => _isLoading = true);
    final data = await _repository.getPlants(forceRefresh: refresh);
    if (mounted) {
      setState(() {
        _plants = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _goToAddPage() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddPlantPage()),
    );
    if (result == true) _loadData(); // Refrescar lista si se agregó una planta
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo Botánico'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Sincronizar con la nube',
            onPressed: () => _loadData(refresh: true),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToAddPage,
        backgroundColor: AppColors.primaryDark,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Agregar', style: TextStyle(color: Colors.white)),
      ),
      body: _isLoading && (_plants == null || _plants!.isEmpty)
          ? const Center(child: SpinKitFadingCircle(color: AppColors.primaryDark))
          : RefreshIndicator(
              onRefresh: () => _loadData(refresh: true),
              child: _plants!.isEmpty ? _buildEmpty() : _buildList(),
            ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.eco_outlined, size: 80, color: AppColors.accentSoft),
          const SizedBox(height: 20),
          const Text('Tu catálogo está vacío.', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _goToAddPage,
            icon: const Icon(Icons.add),
            label: const Text('Agregar tu primera planta'),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return AnimationLimiter(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
        itemCount: _plants!.length,
        itemBuilder: (context, index) {
          final plant = _plants![index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 375),
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: _PlantCard(
                  plant: plant,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PlantDetailPage(plant: plant)),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  final Plant plant;
  final VoidCallback onTap;
  const _PlantCard({required this.plant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Ícono
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: plant.imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(plant.imageUrl, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.eco, color: AppColors.accentStrong)),
                      )
                    : const Icon(Icons.eco, color: AppColors.accentStrong, size: 28),
              ),
              const SizedBox(width: 16),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (plant.scientificName.isNotEmpty)
                      Text(
                        plant.scientificName,
                        style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey.shade500),
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.water_drop, size: 14, color: Colors.blue.shade300),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            plant.watering,
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.accentSoft),
            ],
          ),
        ),
      ),
    );
  }
}
