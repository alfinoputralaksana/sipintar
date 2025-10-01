import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import '../services/supabase_service.dart';
import '../widgets/background_container.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _favorites = [];
  bool _isLoading = true;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _showDetailedNutrition = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    
    _loadFavorites();
  }

  // Chip nutrisi ringkas di header modal favorit
  Widget _buildHeaderNutritionChipsFav(Map<String, dynamic> food) {
    final List<_HeaderChip> chips = [
      _HeaderChip('Protein', food['protein_persen'] ?? 0),
      _HeaderChip('Lemak', food['lemak_persen'] ?? 0),
      _HeaderChip('Gula', food['gula_persen'] ?? 0),
      _HeaderChip('Garam', food['garam_persen'] ?? 0),
      _HeaderChip('Serat', food['serat_persen'] ?? 0),
      _HeaderChip('Zat Besi', food['zat_besi_persen'] ?? 0),
      _HeaderChip('Kalsium', food['kalsium_persen'] ?? 0),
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

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final currentUser = SupabaseService.getCurrentUser();
    if (currentUser == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final favorites = await SupabaseService.getUserFavorites(currentUser.id);
      print('Favorites loaded in page: $favorites'); // Debug log
      
      // Ambil data lengkap untuk setiap makanan favorit
      List<Map<String, dynamic>> detailedFavorites = [];
      for (var favorite in favorites) {
        try {
          // Ambil data lengkap makanan dari tabel menu_makanan
          final food = await SupabaseService.getFoodById(favorite['food_id']);
          if (food != null) {
            // Gabungkan data favorit dengan data makanan
            Map<String, dynamic> detailedFavorite = {...favorite};
            detailedFavorite['nama_makanan'] = food.namaMakanan;
            detailedFavorite['komposisi'] = food.komposisi;
            detailedFavorite['kategori'] = food.kategori?.toLowerCase();
            detailedFavorite['weight'] = food.beratG;
            detailedFavorite['energy'] = food.energiKkal;
            detailedFavorite['protein'] = food.proteinGram;
            detailedFavorite['fat'] = food.lemakGram;
            detailedFavorite['carbs'] = food.karbohidratGram;
            detailedFavorite['sugar'] = food.gulaGram;
            detailedFavorite['sodium'] = food.natriumMg;
            detailedFavorite['fiber'] = food.seratGram;
            detailedFavorite['iron'] = food.zatBesiMg;
            detailedFavorite['calcium'] = food.kalsiumMg;
            detailedFavorite['protein_persen'] = food.proteinPersen;
            detailedFavorite['lemak_persen'] = food.lemakPersen;
            detailedFavorite['gula_persen'] = food.gulaPersen;
            detailedFavorite['garam_persen'] = food.natriumPersen;
            detailedFavorite['serat_persen'] = food.seratPersen;
            detailedFavorite['zat_besi_persen'] = food.zatBesiPersen;
            detailedFavorite['kalsium_persen'] = food.kalsiumPersen;
            detailedFavorites.add(detailedFavorite);
          }
        } catch (e) {
          print('Error getting food details: $e');
        }
      }
      
      setState(() {
        _favorites = detailedFavorites;
        _isLoading = false;
      });
      
      // Start animations
      _fadeController.forward();
      _slideController.forward();
    } catch (e) {
      print('Error loading favorites: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  Widget _buildDetailedNutritionSection(Map<String, dynamic> food) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF004030).withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF004030).withOpacity(0.2)),
          ),
          child: const Row(
            children: [
              Icon(Icons.analytics, color: Color(0xFF004030), size: 24),
              SizedBox(width: 12),
              Expanded(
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
        const Text(
          'Detail Penjumlahan Skor Zat Gizi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004030),
          ),
        ),
        const SizedBox(height: 12),
        _buildNutritionScoreBreakdown(food),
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

  Widget _buildNutritionScoreBreakdown(Map<String, dynamic> food) {
    final nutritionScores = [
      {'name': 'Protein', 'score': food['protein_persen'] ?? 0, 'icon': Icons.fitness_center},
      {'name': 'Lemak', 'score': food['lemak_persen'] ?? 0, 'icon': Icons.opacity},
      {'name': 'Gula', 'score': food['gula_persen'] ?? 0, 'icon': Icons.cake},
      {'name': 'Natrium', 'score': food['garam_persen'] ?? 0, 'icon': Icons.water_drop},
      {'name': 'Serat', 'score': food['serat_persen'] ?? 0, 'icon': Icons.grass},
      {'name': 'Zat Besi', 'score': food['zat_besi_persen'] ?? 0, 'icon': Icons.iron},
      {'name': 'Kalsium', 'score': food['kalsium_persen'] ?? 0, 'icon': Icons.brightness_1},
    ];

    int totalScore = nutritionScores.fold<int>(0, (sum, item) => sum + (item['score'] as int));

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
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
          ...nutritionScores.map((item) => _buildNutritionScoreRow(
                item['name'] as String,
                item['score'] as int,
                item['icon'] as IconData,
              )),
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
                      Icon(Icons.calculate, color: Color(0xFF004030), size: 20),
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
    final Color scoreColor = _getScoreColor(score);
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
                Icon(icon, color: const Color(0xFF004030), size: 20),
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
    if (score == 3) return const Color.fromARGB(255, 241, 169, 131);
    if (score == 7) return Colors.yellow.shade700;
    if (score == 10) return Colors.green;
    return Colors.grey;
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
          ...guidelines.map((g) => _buildGuidelineRow(
                g['range'] as String,
                g['category'] as String,
                g['description'] as String,
                g['icon'] as IconData,
                g['color'] as Color,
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
                    Icon(icon, color: color, size: 20),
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
  void _viewFoodDetail(Map<String, dynamic> food) {
    HapticFeedback.lightImpact();
    _showFoodDetailBottomSheet(food);
  }
  
  Future<void> _removeFromFavorites(Map<String, dynamic> favorite) async {
    HapticFeedback.mediumImpact();
    
    // Show confirmation dialog
    final shouldRemove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete_outline, color: Colors.red, size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Hapus dari Favorit',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF004030),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${favorite['food_name']}" dari daftar favorit?',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    
    if (shouldRemove != true) return;
    
    try {
      final currentUser = SupabaseService.getCurrentUser();
      if (currentUser == null) return;
      
      await SupabaseService.removeFromFavorites(
        userId: currentUser.id,
        foodId: favorite['food_id'],
      );
      
      // Refresh daftar favorit
      _loadFavorites();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text('${favorite['food_name']} dihapus dari favorit'),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    } catch (e) {
      print('Error removing from favorites: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              const Text('Gagal menghapus dari favorit'),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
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
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
  
  // Fungsi untuk menghitung skor nutrisi
  int _calculateNutritionScore(int proteinPersen, int lemakPersen, int gulaPersen, 
      int garamPersen, int seratPersen, int zatBesiPersen, int kalsiumPersen) {
    int score = 0;
    
    // Menghitung skor berdasarkan nilai persentase nutrisi
    // Nilai ini diambil dari parameter penilaian yang diberikan
    
    // Protein
    score += proteinPersen;
    
    // Lemak
    score += lemakPersen;
    
    // Gula
    score += gulaPersen;
    
    // Garam (Natrium)
    score += garamPersen;
    
    // Serat
    score += seratPersen;
    
    // Zat Besi
    score += zatBesiPersen;
    
    // Kalsium
    score += kalsiumPersen;
    
    return score;
  }
  
  // Fungsi untuk menghitung dan menampilkan kesimpulan nutrisi
  Widget _buildNutritionSummary(Map<String, dynamic> food, {VoidCallback? onToggle, bool? showDetailedOverride}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Mengambil nilai nutrisi dari food
        int proteinPersen = food['protein_persen'] ?? 0;
        int lemakPersen = food['lemak_persen'] ?? 0;
        int gulaPersen = food['gula_persen'] ?? 0;
        int garamPersen = food['garam_persen'] ?? 0;
        int seratPersen = food['serat_persen'] ?? 0;
        int zatBesiPersen = food['zat_besi_persen'] ?? 0;
        int kalsiumPersen = food['kalsium_persen'] ?? 0;
        final String jenisMenu = (food['kategori'] == 'minuman') ? 'minuman' : 'makanan';
        
        // Menghitung skor total berdasarkan parameter penilaian
        int totalScore = _calculateNutritionScore(proteinPersen, lemakPersen, gulaPersen, garamPersen, seratPersen, zatBesiPersen, kalsiumPersen);
        
        // Menentukan kategori berdasarkan total skor (samakan dgn Makanan & Minuman)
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
        
        // Responsive sizing based on screen width
        final isSmallScreen = constraints.maxWidth < 360;
        final isMediumScreen = constraints.maxWidth < 600;
        
        final double titleFontSize = isSmallScreen ? 14 : isMediumScreen ? 16 : 18;
        final double scoreFontSize = isSmallScreen ? 12 : isMediumScreen ? 14 : 16;
        final double descriptionFontSize = isSmallScreen ? 11 : isMediumScreen ? 12 : 14;
        final double interpretationFontSize = isSmallScreen ? 12 : isMediumScreen ? 14 : 16;
        final double interpretationTitleFontSize = isSmallScreen ? 13 : isMediumScreen ? 15 : 16;
        
        final double containerPadding = isSmallScreen ? 8 : isMediumScreen ? 10 : 12;
        final double iconSize = isSmallScreen ? 16 : isMediumScreen ? 18 : 20;
        final double spacing = isSmallScreen ? 6 : isMediumScreen ? 8 : 12;
        
        return Column(  
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(containerPadding),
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
                        size: iconSize
                      ),
                      SizedBox(width: spacing),
                      Expanded(
                        child: Text(
                          'Skor Zat Gizi: $totalScore',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: categoryColor,
                            fontSize: scoreFontSize,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: spacing),
                  Text(
                    category,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: categoryColor,
                      fontSize: titleFontSize,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: spacing),
                  Text(
                    'Berdasarkan kandungan Zat Gizi, $jenisMenu ini termasuk dalam kategori "$category".',
                    style: TextStyle(fontSize: descriptionFontSize, color: categoryColor.withOpacity(0.8)),
                    overflow: TextOverflow.visible,
                    maxLines: 3,
                  ),
                  
                  // Tombol toggle detail seperti di makanan/minuman
                  SizedBox(height: spacing * 2),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (onToggle != null) {
                          onToggle();
                        } else {
                          setState(() {
                            _showDetailedNutrition = !_showDetailedNutrition;
                          });
                        }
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
                          Icon((showDetailedOverride ?? _showDetailedNutrition) ? Icons.expand_less : Icons.expand_more, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            (showDetailedOverride ?? _showDetailedNutrition) ? 'Sembunyikan Detail' : 'Lihat Detail',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Detail penjumlahan & pedoman skoring
                  if ((showDetailedOverride ?? _showDetailedNutrition)) ...[
                    const SizedBox(height: 16),
                    _buildDetailedNutritionSection(food),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildScoreInterpretationRow(String score, String interpretation, IconData icon, Color color, bool isSmallScreen, double fontSize) {
    return Row(
      children: [
        Container(
          width: isSmallScreen ? 60 : 80,
          child: Text(
            score,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: fontSize,
              color: color,
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Icon(icon, color: color, size: isSmallScreen ? 16 : 20),
              SizedBox(width: isSmallScreen ? 6 : 8),
              Expanded(
                child: Text(
                  interpretation,
                  style: TextStyle(
                    fontSize: fontSize,
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  void _showFoodDetailBottomSheet(Map<String, dynamic> food) {
    final imageUrl = _getImageUrl(food['image_url']);
    bool showDetailed = false;
    
    // Tambahkan ke riwayat
    final currentUser = SupabaseService.getCurrentUser();
    if (currentUser != null) {
      try {
        SupabaseService.addToHistory(
          userId: currentUser.id,
          foodId: food['food_id'],
          foodName: food['food_name'],
          imageUrl: food['image_url'],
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
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
            
            // Food Image
            imageUrl.isNotEmpty
                ? Container(
                    height: 200,
                    width: double.infinity,
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: const Color(0xFFE0E0E0),
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                    : null,
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF004030)),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFE0E0E0),
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.restaurant, size: 48, color: Colors.grey),
                                  SizedBox(height: 8),
                                  Text('Tidak ada gambar', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
            
            // Food Details
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food['nama_makanan'] ?? food['food_name'],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004030),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Nutrient chips ringkas di bawah judul
                    _buildHeaderNutritionChipsFav(food),
                    const SizedBox(height: 12),
                    
                    // Informasi Makanan
                    const Text(
                      'Informasi Makanan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004030),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Makanan ini telah Anda tambahkan ke favorit.',
                      style: const TextStyle(fontSize: 16),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Komposisi
                    if (food['komposisi'] != null) ...[  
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
                        food['komposisi'],
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                    ],
                    
                    // Kandungan Gizi Per Porsi
                    const Text(
                      'Kandungan Gizi Per Porsi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004030),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Berat Per Porsi (dipindahkan ke atas tabel)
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
                              food['weight'] != null ? '${food['weight']} g' : 'Tidak tersedia',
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
                          _buildNutritionTableRow('Energi', food['energy'] != null ? '${food['energy']} kkal' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Protein', food['protein'] != null ? '${food['protein']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Lemak', food['fat'] != null ? '${food['fat']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Karbohidrat', food['carbs'] != null ? '${food['carbs']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Gula', food['sugar'] != null ? '${food['sugar']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Natrium', food['sodium'] != null ? '${food['sodium']} mg' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Serat', food['fiber'] != null ? '${food['fiber']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Zat Besi', food['iron'] != null ? '${food['iron']} mg' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Kalsium', food['calcium'] != null ? '${food['calcium']} mg' : 'Tidak tersedia'),
                        ],
                      ),
                    ),
                    

                    
                    // Kesimpulan dihilangkan
                  ],
                ),
              ),
            ),
              ],
            ));
            
            
          },
        );
      },
    );
  }
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header shimmer
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 24,
                        width: 200,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 16,
                        width: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // List shimmer
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 6,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      // Image shimmer
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Content shimmer
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 20,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 16,
                              width: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 16,
                              width: 80,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Action buttons shimmer
                      Column(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return '';
    }
    return SupabaseService.convertGoogleDriveUrl(imageUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundContainer(
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return _buildShimmerLoading();
    }

    if (_favorites.isEmpty) {
      return FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE91E63).withOpacity(0.1),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE91E63).withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite_border,
                      size: 80,
                      color: Color(0xFFE91E63),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Belum Ada Favorit',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004030),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Anda belum menambahkan makanan favorit.\nMulai jelajahi makanan dan tambahkan ke favorit!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),

                ],
              ),
            ),
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE91E63).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE91E63).withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Color(0xFFE91E63),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Makanan & Minuman Favorit',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF004030),
                          ),
                        ),
                        Text(
                          '${_favorites.length} makanan & minuman favorit',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Favorites List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _favorites.length,
                itemBuilder: (context, index) {
                  final favorite = _favorites[index];
                  final imageUrl = _getImageUrl(favorite['image_url']);
                  
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 400 + (index * 150)),
                    margin: const EdgeInsets.only(bottom: 16),
                    curve: Curves.easeOutCubic,
                    child: Card(
                      elevation: 6,
                      shadowColor: Colors.black.withOpacity(0.15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: InkWell(
                        onTap: () => _viewFoodDetail(favorite),
                        borderRadius: BorderRadius.circular(16),
                        splashColor: const Color(0xFF004030).withOpacity(0.1),
                        highlightColor: const Color(0xFF004030).withOpacity(0.05),
                                                                                                    child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          child: Row(
                            children: [
                              // Food Image
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                  ),
                                  child: imageUrl != null && imageUrl.isNotEmpty
                                      ? Image.network(
                                          imageUrl,
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              width: 100,
                                              height: 100,
                                              color: Colors.grey.shade200,
                                              child: const Icon(
                                                Icons.restaurant,
                                                color: Colors.grey,
                                                size: 32,
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          width: 100,
                                          height: 100,
                                          color: Colors.grey.shade200,
                                          child: const Icon(
                                            Icons.restaurant,
                                            color: Colors.grey,
                                            size: 32,
                                          ),
                                        ),
                                ),
                              ),
                              
                              // Food Info
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        favorite['food_name'] ?? 'Makanan',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF004030),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE91E63).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: const Color(0xFFE91E63).withOpacity(0.3),
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.favorite,
                                                  size: 12,
                                                  color: Color(0xFFE91E63),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Favorit',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: const Color(0xFFE91E63),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            _formatDate(favorite['created_at']),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              
                              // Action Buttons
                              Column(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF004030).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF004030).withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.visibility,
                                        color: Color(0xFF004030),
                                        size: 20,
                                      ),
                                      onPressed: () => _viewFoodDetail(favorite),
                                      tooltip: 'Lihat Detail',
                                      splashRadius: 20,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.red.withOpacity(0.1),
                                          blurRadius: 4,
                                          offset: const Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                      onPressed: () => _removeFromFavorites(favorite),
                                      tooltip: 'Hapus dari Favorit',
                                      splashRadius: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);
      
      if (difference.inDays == 0) {
        return 'Hari ini';
      } else if (difference.inDays == 1) {
        return 'Kemarin';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} hari yang lalu';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return '';
    }
  }
}

class _HeaderChip {
  final String label;
  final int score;
  _HeaderChip(this.label, this.score);
}