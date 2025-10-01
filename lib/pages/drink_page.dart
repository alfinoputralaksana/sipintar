import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../widgets/background_container.dart';
import '../widgets/cached_image_widget.dart';
import '../models/food.dart';

class DrinkPage extends StatefulWidget {
  const DrinkPage({super.key});

  @override
  State<DrinkPage> createState() => _DrinkPageState();
}

class _DrinkPageState extends State<DrinkPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Food> _allDrinks = [];
  List<Food> _filteredDrinks = [];
  bool _isLoading = true;
  String _selectedCategory = 'Semua';
  bool _showDetailedNutrition = false;
  
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Semua', 'color': Colors.grey},
    {'name': 'Lebih Sehat', 'color': Colors.green},
    {'name': 'Cukup Sehat', 'color': Colors.yellow},
    {'name': 'Butuh Perbaikan', 'color': Colors.orange},
    {'name': 'Tidak Sehat', 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _loadDrinkData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDrinkData() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final allFoods = await SupabaseService.getFoodDataList();
      final drinks = allFoods.where((food) => 
        (food.kategori?.toLowerCase() ?? 'minuman') == 'minuman'
      ).toList();
      
      setState(() {
        _allDrinks = drinks;
        _filteredDrinks = drinks;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading drink data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterDrinks() {
    final searchQuery = _searchController.text.toLowerCase().trim();

    setState(() {
      _filteredDrinks = _allDrinks.where((drink) {
        final nameMatch = drink.namaMakanan?.toLowerCase().contains(searchQuery) ?? false;
        final categoryMatch = _filterByCategory(drink);
        
        return nameMatch && categoryMatch;
      }).toList();
    });
  }

  bool _filterByCategory(Food drink) {
    if (_selectedCategory == 'Semua') return true;
    
    int totalScore = _calculateNutritionScore(
      drink.proteinPersen ?? 0,
      drink.lemakPersen ?? 0,
      drink.gulaPersen ?? 0,
      drink.natriumPersen ?? 0,
      drink.seratPersen ?? 0,
      drink.zatBesiPersen ?? 0,
      drink.kalsiumPersen ?? 0,
    );
    
    switch (_selectedCategory) {
      case 'Lebih Sehat':
        return totalScore >= 50;
      case 'Cukup Sehat':
        return totalScore >= 40 && totalScore < 50;
      case 'Butuh Perbaikan':
        return totalScore >= 30 && totalScore < 40;
      case 'Tidak Sehat':
        return totalScore < 30;
      default:
        return true;
    }
  }

  int _calculateNutritionScore(int proteinPersen, int lemakPersen, int gulaPersen, 
      int natriumPersen, int seratPersen, int zatBesiPersen, int kalsiumPersen) {
    return proteinPersen + lemakPersen + gulaPersen + natriumPersen + seratPersen + zatBesiPersen + kalsiumPersen;
  }

  String _getImageUrl(String? fotoUrl) {
    if (fotoUrl == null || fotoUrl.isEmpty) {
      return '';
    }
    return SupabaseService.convertGoogleDriveUrl(fotoUrl);
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundContainer(
      child: Column(
        children: [
          _buildPanduanImage(),
          _buildHeaderSection(),
          _buildContentSection(),
        ],
      ),
    );
  }

  Widget _buildPanduanImage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF004030),
      ),
      child: Image.asset(
        'assets/images/panduan.png',
        width: double.infinity,
        fit: BoxFit.fitWidth,
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          _buildCategoryFilter(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Cari minuman...',
          prefixIcon: Icon(Icons.search, color: Color(0xFF004030)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (value) => _filterDrinks(),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category['name'];
          
          return Container(
            margin: EdgeInsets.only(
              right: index < _categories.length - 1 ? 8 : 0,
            ),
            child: _buildFilterChip(
              label: category['name'],
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  _selectedCategory = category['name'];
                });
                _filterDrinks();
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    // Tentukan warna berdasarkan label kategori
    Color getCategoryColor() {
      switch (label) {
        case 'Semua':
          return Colors.grey;
        case 'Lebih Sehat':
          return Colors.green;
        case 'Cukup Sehat':
          return Colors.yellow;
        case 'Butuh Perbaikan':
          return Colors.orange;
        case 'Tidak Sehat':
          return Colors.red;
        default:
          return const Color(0xFF004030);
      }
    }

    final categoryColor = getCategoryColor();
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? categoryColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: categoryColor,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected) ...[
                Icon(
                  Icons.check_circle,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : categoryColor,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentSection() {
    return Expanded(
      child: _isLoading
          ? _buildLoadingState()
          : _filteredDrinks.isEmpty
              ? _buildEmptyState()
              : _buildDrinkList(),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF004030)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_drink,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Tidak ada minuman ditemukan',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrinkList() {
    return Column(
      children: [
        _buildFilterIndicator(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadDrinkData,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredDrinks.length,
              itemBuilder: (context, index) {
                final drink = _filteredDrinks[index];
                return _buildDrinkCard(drink);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterIndicator() {
    final hasActiveFilters = _selectedCategory != 'Semua' || 
                           _searchController.text.isNotEmpty;
    
    if (!hasActiveFilters) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.filter_list,
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            'Menampilkan ${_filteredDrinks.length} dari ${_allDrinks.length} minuman',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: _resetFilters,
            child: const Text(
              'Reset',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF004030),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'Semua';
      _searchController.clear();
    });
    _filterDrinks();
  }

  Widget _buildDrinkCard(Food drink) {
    final imageUrl = _getImageUrl(drink.foto);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              _buildDrinkImage(imageUrl),
            ],
          ),
          _buildDrinkInfo(drink),
        ],
      ),
    );
  }

  Widget _buildDrinkImage(String imageUrl) {
    if (imageUrl.isNotEmpty) {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: FoodCachedImage(
            imageUrl: imageUrl,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      return Container(
        height: 200,
        width: double.infinity,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          color: Color(0xFFE0E0E0),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.local_drink,
                size: 64,
                color: Colors.grey,
              ),
              SizedBox(height: 8),
              Text(
                'Tidak ada gambar',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildCategoryBadge(Food drink) {
    int totalScore = _calculateNutritionScore(
      drink.proteinPersen ?? 0,
      drink.lemakPersen ?? 0,
      drink.gulaPersen ?? 0,
      drink.natriumPersen ?? 0,
      drink.seratPersen ?? 0,
      drink.zatBesiPersen ?? 0,
      drink.kalsiumPersen ?? 0,
    );
    
    String category;
    Color color;
    IconData icon;
    
    if (totalScore >= 50) {
      category = 'Sehat';
      color = Colors.green;
      icon = Icons.check_circle;
    } else if (totalScore >= 40) {
      category = 'Cukup';
      color = Colors.yellow.shade700;
      icon = Icons.thumb_up;
    } else if (totalScore >= 30) {
      category = 'Perbaikan';
      color = Colors.orange;
      icon = Icons.warning;
    } else {
      category = 'Tidak Sehat';
      color = Colors.red;
      icon = Icons.cancel;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            category,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrinkInfo(Food drink) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            drink.namaMakanan ?? 'Nama Minuman',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF004030),
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          const SizedBox(height: 8),
          // Ringkasan kategori singkat (ikon + label)
          _buildCategorySummaryRow(drink),
          const SizedBox(height: 12),
          // Ajakan dengan logo Sipintar
          _buildInlineCategoryRow(drink),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _showDrinkDetail(drink),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF004030),
                    foregroundColor: const Color(0xFFFFF9E5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Lihat Detail',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _addToFavorites(drink),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF004030),
                    side: const BorderSide(color: Color(0xFF004030)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Favorit',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Ringkasan kategori singkat (ikon + label warna) untuk kartu minuman
  Widget _buildCategorySummaryRow(Food drink) {
    final int totalScore = _calculateNutritionScore(
      drink.proteinPersen ?? 0,
      drink.lemakPersen ?? 0,
      drink.gulaPersen ?? 0,
      drink.natriumPersen ?? 0,
      drink.seratPersen ?? 0,
      drink.zatBesiPersen ?? 0,
      drink.kalsiumPersen ?? 0,
    );

    String label;
    Color color;
    IconData icon;

    if (totalScore >= 50) {
      label = 'Lebih Sehat';
      color = Colors.green;
      icon = Icons.check_circle;
    } else if (totalScore >= 40) {
      label = 'Cukup Sehat';
      color = Colors.yellow.shade700;
      icon = Icons.thumb_up;
    } else if (totalScore >= 30) {
      label = 'Butuh Perbaikan';
      color = Colors.orange;
      icon = Icons.warning_amber;
    } else {
      label = 'Tidak Sehat';
      color = Colors.red;
      icon = Icons.dangerous;
    }

    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  // Baris ajakan dengan logo Sipintar + teks panduan
  Widget _buildInlineCategoryRow(Food drink) {
    return Row(
      children: [
        Image.asset(
          'assets/images/logosipintar.png',
          height: 18,
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'Mau tahu profil gizi nya? Klik Lihat Detail',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF004030),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildNutritionChips(Food drink) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 360;
        // Singkatkan tampilan: tidak menampilkan baris tombol kategori di kartu minuman
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildNutritionChip(String label, int value, bool isSmallScreen) {
    Color color = _getNutritionColor(label, value);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 10 : 12,
        vertical: isSmallScreen ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isSmallScreen ? 11 : 12,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Color _getNutritionColor(String label, int value) {
    switch (label) {
      case 'Protein':
      case 'Lemak':
      case 'Gula':
      case 'Garam':
      case 'Serat':
      case 'Zat Besi':
      case 'Kalsium':
        if (value == 0) return Colors.red;
        else if (value == 3) return const Color.fromARGB(255, 241, 169, 131);
        else if (value == 7) return Colors.yellow.shade700;
        else if (value == 10) return Colors.green;
        else return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Map<int, List<Map<String, String>>> _groupNutrientsByColor(Food drink) {
    final entries = <Map<String, String>>[
      {
        'label': 'Protein',
        'score': (drink.proteinPersen ?? 0).toString(),
        'amount': '${drink.proteinPersen ?? 0}',
      },
      {
        'label': 'Lemak',
        'score': (drink.lemakPersen ?? 0).toString(),
        'amount': '${drink.lemakPersen ?? 0}',
      },
      {
        'label': 'Gula',
        'score': (drink.gulaPersen ?? 0).toString(),
        'amount': '${drink.gulaPersen ?? 0}',
      },
      {
        'label': 'Garam',
        'score': (drink.natriumPersen ?? 0).toString(),
        'amount': '${drink.natriumPersen ?? 0}',
      },
      {
        'label': 'Serat',
        'score': (drink.seratPersen ?? 0).toString(),
        'amount': '${drink.seratPersen ?? 0}',
      },
      {
        'label': 'Zat Besi',
        'score': (drink.zatBesiPersen ?? 0).toString(),
        'amount': '${drink.zatBesiPersen ?? 0}',
      },
      {
        'label': 'Kalsium',
        'score': (drink.kalsiumPersen ?? 0).toString(),
        'amount': '${drink.kalsiumPersen ?? 0}',
      },
    ];

    final Map<int, List<Map<String, String>>> groups = {0: [], 3: [], 7: [], 10: []};
    for (final e in entries) {
      final score = int.tryParse(e['score']!) ?? 0;
      if (groups.containsKey(score)) {
        groups[score]!.add({'label': e['label']!, 'amount': e['amount']!});
      }
    }
    return groups;
  }

  Widget _buildColorButton({
    required String label,
    required Color color,
    required int count,
    required bool isSmallScreen,
    required VoidCallback onTap,
  }) {
    final double h = isSmallScreen ? 28 : 32;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        height: h,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 8 : 12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$label ($count)',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            style: TextStyle(
              fontSize: isSmallScreen ? 11 : 12,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  void _showColorGroupPopup(_ColorGroup group, List<Map<String, String>> items) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: group.color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text('Zat Gizi ${group.name}')
          ],
        ),
        content: items.isEmpty
            ? const Text('Tidak ada zat gizi pada kategori ini.')
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: items
                    .map((e) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('${e['label']} • ${e['amount']}'),
                        ))
                    .toList(),
              ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _showDrinkDetail(Food drink) async {
    final imageUrl = _getImageUrl(drink.foto);
    
    // Add to history
    final currentUser = SupabaseService.getCurrentUser();
    if (currentUser != null) {
      try {
        await SupabaseService.addToHistory(
          userId: currentUser.id,
          foodId: drink.id!,
          foodName: drink.namaMakanan!,
          imageUrl: drink.foto,
          activityType: 'view',
        );
      } catch (e) {
        print('Error adding to history: $e');
      }
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DrinkDetailModal(
        drink: drink,
        imageUrl: imageUrl,
        onAddToFavorites: () => _addToFavorites(drink),
      ),
    );
  }

  Future<void> _addToFavorites(Food drink) async {
    final currentUser = SupabaseService.getCurrentUser();
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu untuk menambahkan ke favorit'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    try {
      // Check if drink is already favorited
      final isFavorited = await SupabaseService.isFoodFavorited(
        userId: currentUser.id,
        foodId: drink.id!,
      );

      if (isFavorited) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${drink.namaMakanan} sudah ada di favorit'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }

      // Add to favorites
      await SupabaseService.addToFavorites(
        userId: currentUser.id,
        foodId: drink.id!,
        foodName: drink.namaMakanan!,
        imageUrl: drink.foto,
      );

      // Add to history
      await SupabaseService.addToHistory(
        userId: currentUser.id,
        foodId: drink.id!,
        foodName: drink.namaMakanan!,
        imageUrl: drink.foto,
        activityType: 'favorite',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${drink.namaMakanan} ditambahkan ke favorit'),
          backgroundColor: const Color(0xFF004030),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('Error adding to favorites: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menambahkan ke favorit'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}

class DrinkDetailModal extends StatefulWidget {
  final Food drink;
  final String imageUrl;
  final VoidCallback onAddToFavorites;

  const DrinkDetailModal({
    super.key,
    required this.drink,
    required this.imageUrl,
    required this.onAddToFavorites,
  });

  @override
  State<DrinkDetailModal> createState() => _DrinkDetailModalState();
}

class _DrinkDetailModalState extends State<DrinkDetailModal> {
  bool _showDetailedNutrition = false;

  int _calculateNutritionScore(int proteinPersen, int lemakPersen, int gulaPersen, 
      int natriumPersen, int seratPersen, int zatBesiPersen, int kalsiumPersen) {
    return proteinPersen + lemakPersen + gulaPersen + natriumPersen + seratPersen + zatBesiPersen + kalsiumPersen;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Drink Image
          if (widget.imageUrl.isNotEmpty)
            Container(
              height: 200,
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: FoodCachedImage(
                  imageUrl: widget.imageUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          
          // Drink Details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.drink.namaMakanan ?? 'Nama Minuman',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004030),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildHeaderNutritionChips(),
                  const SizedBox(height: 12),
                  
                  if (widget.drink.deskripsiMenu != null) ...[
                    Text(
                      widget.drink.deskripsiMenu!,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  if (widget.drink.komposisi != null) ...[  
                    const Text(
                      'Komposisi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004030),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.drink.komposisi!,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                  ],
                  
                  // Nutrition Details
                  const Text(
                    'Kandungan Gizi Per Porsi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004030),
                    ),
                  ),
                  const SizedBox(height: 12),
                   
                  // Weight per serving
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          flex: 2,
                          child: Text(
                            'Berat Per Porsi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF004030),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            '${widget.drink.beratG?.toStringAsFixed(0) ?? '0'} g',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                   
                  // Nutrition Table
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        // Table Header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF004030).withOpacity(0.1),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Zat Gizi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF004030),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Jumlah',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF004030),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Table Rows
                        _buildNutritionTableRow('Energi', '${widget.drink.energiKkal?.toStringAsFixed(0) ?? '0'} kkal'),
                        _buildNutritionTableRow('Protein', '${widget.drink.proteinGram?.toStringAsFixed(1) ?? '0'} g'),
                        _buildNutritionTableRow('Lemak', '${widget.drink.lemakGram?.toStringAsFixed(1) ?? '0'} g'),
                        _buildNutritionTableRow('Karbohidrat', '${widget.drink.karbohidratGram?.toStringAsFixed(1) ?? '0'} g'),
                        _buildNutritionTableRow('Gula', '${widget.drink.gulaGram?.toStringAsFixed(1) ?? '0'} g'),
                        _buildNutritionTableRow('Natrium', '${widget.drink.natriumMg?.toStringAsFixed(0) ?? '0'} mg'),
                        _buildNutritionTableRow('Serat', '${widget.drink.seratGram?.toStringAsFixed(1) ?? '0'} g'),
                        _buildNutritionTableRow('Zat Besi', '${widget.drink.zatBesiMg?.toStringAsFixed(1) ?? '0'} mg'),
                        _buildNutritionTableRow('Kalsium', '${widget.drink.kalsiumMg?.toStringAsFixed(0) ?? '0'} mg'),
                      ],
                    ),
                  ),
                  
                  // Bagian kesimpulan dihilangkan
                  
                  
                ],
              ),
            ),
          ),
          
          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onAddToFavorites();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF004030),
                      foregroundColor: const Color(0xFFFFF9E5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Tambah ke Favorit',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Chip nutrisi ringkas di header modal minuman
  Widget _buildHeaderNutritionChips() {
    final List<_HeaderChip> chips = [
      _HeaderChip('Protein', widget.drink.proteinPersen ?? 0),
      _HeaderChip('Lemak', widget.drink.lemakPersen ?? 0),
      _HeaderChip('Gula', widget.drink.gulaPersen ?? 0),
      _HeaderChip('Garam', widget.drink.natriumPersen ?? 0),
      _HeaderChip('Serat', widget.drink.seratPersen ?? 0),
      _HeaderChip('Zat Besi', widget.drink.zatBesiPersen ?? 0),
      _HeaderChip('Kalsium', widget.drink.kalsiumPersen ?? 0),
    ];

    Color scoreToColor(int score) {
      if (score == 0) return Colors.red;
      if (score == 3) return const Color.fromARGB(255, 241, 169, 131);
      if (score == 7) return Colors.yellow.shade700;
      if (score == 10) return Colors.green;
      return Colors.grey;
    }

    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isSmall = screenWidth < 380;
    final double hPad = isSmall ? 8 : 12;
    final double vPad = isSmall ? 6 : 8;
    final double dot = isSmall ? 7 : 8.5;
    final double font = isSmall ? 12 : 13.5;
    final double radius = isSmall ? 16 : 18;

    return Wrap(
      spacing: isSmall ? 8 : 12,
      runSpacing: isSmall ? 6 : 8,
      children: chips.map((c) {
        final Color cColor = scoreToColor(c.score);
        return Container(
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
          decoration: BoxDecoration(
            color: cColor.withOpacity(cColor == Colors.yellow.shade700 ? 0.18 : 0.12),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: cColor.withOpacity(0.25), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: dot,
                height: dot,
                decoration: BoxDecoration(color: cColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                c.label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: cColor,
                  fontSize: font,
                  height: 1.05,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNutritionTableRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionSummary() {
    int totalScore = _calculateNutritionScore(
      widget.drink.proteinPersen ?? 0,
      widget.drink.lemakPersen ?? 0,
      widget.drink.gulaPersen ?? 0,
      widget.drink.natriumPersen ?? 0,
      widget.drink.seratPersen ?? 0,
      widget.drink.zatBesiPersen ?? 0,
      widget.drink.kalsiumPersen ?? 0,
    );
    
    String category;
    Color categoryColor;
    
    if (totalScore >= 50) {
      category = 'Lebih Sehat';
      categoryColor = Colors.green;
    } else if (totalScore >= 40) {
      category = 'Cukup Sehat';
      categoryColor = Colors.yellow.shade700;
    } else if (totalScore >= 30) {
      category = 'Butuh Perbaikan';
      categoryColor = Colors.orange;
    } else {
      category = 'Tidak Sehat';
      categoryColor = Colors.red;
    }
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: categoryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: categoryColor.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                totalScore >= 50 ? Icons.check_circle :
                totalScore >= 40 ? Icons.thumb_up :
                totalScore >= 30 ? Icons.warning_amber :
                Icons.dangerous,
                color: categoryColor,
                size: 20
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Skor Zat Gizi: $totalScore',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: categoryColor,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            category,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: categoryColor,
              fontSize: 18,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            'Berdasarkan kandungan Zat Gizi, minuman ini termasuk dalam kategori "$category".',
            style: const TextStyle(fontSize: 14),
            overflow: TextOverflow.visible,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _showDetailedNutrition = !_showDetailedNutrition;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF004030),
                foregroundColor: const Color(0xFFFFF9E5),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _showDetailedNutrition ? Icons.expand_less : Icons.expand_more,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _showDetailedNutrition ? 'Sembunyikan Detail' : 'Lihat Detail',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          
          // Detailed nutrition section
          if (_showDetailedNutrition) ...[
            const SizedBox(height: 16),
            _buildDetailedNutritionSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailedNutritionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF004030).withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF004030).withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.analytics,
                color: Color(0xFF004030),
                size: 24,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Detail Penjumlahan Zat Gizi & Pedoman Skoring',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004030),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Detail Penjumlahan Skor Zat Gizi
        const Text(
          'Detail Penjumlahan Skor Zat Gizi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004030),
          ),
        ),
        const SizedBox(height: 12),
        _buildNutritionScoreBreakdown(),
        
        // Pedoman Skoring
        const SizedBox(height: 20),
        const Text(
          'Pedoman Skoring Akhir Sipintar',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004030),
          ),
        ),
        const SizedBox(height: 12),
        _buildScoringGuidelines(),
      ],
    );
  }

  Widget _buildNutritionScoreBreakdown() {
    final nutritionScores = [
      {'name': 'Protein', 'score': widget.drink.proteinPersen ?? 0, 'icon': Icons.fitness_center},
      {'name': 'Lemak', 'score': widget.drink.lemakPersen ?? 0, 'icon': Icons.opacity},
      {'name': 'Gula', 'score': widget.drink.gulaPersen ?? 0, 'icon': Icons.cake},
      {'name': 'Natrium', 'score': widget.drink.natriumPersen ?? 0, 'icon': Icons.water_drop},
      {'name': 'Serat', 'score': widget.drink.seratPersen ?? 0, 'icon': Icons.grass},
      {'name': 'Zat Besi', 'score': widget.drink.zatBesiPersen ?? 0, 'icon': Icons.iron},
      {'name': 'Kalsium', 'score': widget.drink.kalsiumPersen ?? 0, 'icon': Icons.brightness_1},
    ];

    int totalScore = nutritionScores.fold<int>(0, (sum, item) => sum + (item['score'] as int));

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF004030).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Zat Gizi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004030),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Skor',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004030),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          // Nutrition items
          ...nutritionScores.map((item) => _buildNutritionScoreRow(
            item['name'] as String,
            item['score'] as int,
            item['icon'] as IconData,
          )),
          // Total score
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF004030).withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              border: Border(
                top: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Icon(
                        Icons.calculate,
                        color: Color(0xFF004030),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Total Skor',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004030),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF004030),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$totalScore',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionScoreRow(String name, int score, IconData icon) {
    Color scoreColor = _getScoreColor(score);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF004030),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: scoreColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: scoreColor.withOpacity(0.3)),
              ),
              child: Text(
                '$score',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score == 0) return Colors.red;
    else if (score == 3) return const Color.fromARGB(255, 241, 169, 131);
    else if (score == 7) return Colors.yellow.shade700;
    else if (score == 10) return Colors.green;
    else return Colors.grey;
  }

  Widget _buildScoringGuidelines() {
    final guidelines = [
      {
        'range': '60 - 70',
        'category': 'Pilihan jajanan lebih sehat',
        'description': 'Paling baik, sesuai rekomendasi',
        'icon': Icons.check_circle,
        'color': Colors.green,
      },
      {
        'range': '40 - 59',
        'category': 'Cukup sehat',
        'description': 'Cukup baik, masih dalam batas wajar',
        'icon': Icons.thumb_up,
        'color': Colors.yellow.shade700,
      },
      {
        'range': '30 - 39',
        'category': 'Butuh perbaikan',
        'description': 'Perlu diperhatikan, batas toleransi',
        'icon': Icons.warning_amber,
        'color': Colors.orange,
      },
      {
        'range': '< 30',
        'category': 'Tidak sehat',
        'description': 'Paling buruk, tidak sesuai rekomendasi',
        'icon': Icons.dangerous,
        'color': Colors.red,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF004030).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Text(
                    'Rentang Skor',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004030),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Kategori & Deskripsi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004030),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Guidelines
          ...guidelines.map((guideline) => _buildGuidelineRow(
            guideline['range'] as String,
            guideline['category'] as String,
            guideline['description'] as String,
            guideline['icon'] as IconData,
            guideline['color'] as Color,
          )),
        ],
      ),
    );
  }

  Widget _buildGuidelineRow(String range, String category, String description, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Text(
                range,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      color: color,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        category,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: color.withOpacity(0.8),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorGroup {
  final String name;
  final Color color;
  final int score;
  _ColorGroup(this.name, this.color, this.score);
}

class _HeaderChip {
  final String label;
  final int score;
  _HeaderChip(this.label, this.score);
}
