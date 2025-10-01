import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/supabase_service.dart';
import '../services/supabase_core_service.dart';
import '../widgets/background_container.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;
  bool _showDetailedNutrition = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  // Chip nutrisi ringkas di header modal riwayat
  Widget _buildHeaderNutritionChipsHistory(Map<String, dynamic> item) {
    final List<_HeaderChip> chips = [
      _HeaderChip('Protein', item['protein_persen'] ?? 0),
      _HeaderChip('Lemak', item['lemak_persen'] ?? 0),
      _HeaderChip('Gula', item['gula_persen'] ?? 0),
      _HeaderChip('Garam', item['garam_persen'] ?? 0),
      _HeaderChip('Serat', item['serat_persen'] ?? 0),
      _HeaderChip('Zat Besi', item['zat_besi_persen'] ?? 0),
      _HeaderChip('Kalsium', item['kalsium_persen'] ?? 0),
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
      children: chips.map<Widget>((c) {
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

  Future<void> _loadHistory() async {
    final currentUser = SupabaseService.getCurrentUser();
    if (currentUser == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final history = await SupabaseService.getUserHistory(currentUser.id);
      
      // Ambil data lengkap untuk setiap makanan di riwayat
      List<Map<String, dynamic>> detailedHistory = [];
      for (var item in history) {
        try {
          // Ambil data lengkap makanan dari tabel menu_makanan
          final food = await SupabaseService.getFoodById(item['food_id']);
          if (food != null) {
            // Gabungkan data riwayat dengan data makanan
            Map<String, dynamic> detailedItem = {...item};
            detailedItem['komposisi'] = food.komposisi;
            detailedItem['weight'] = food.beratG;
            detailedItem['energi'] = food.energiKkal;
            detailedItem['protein'] = food.proteinGram;
            detailedItem['lemak'] = food.lemakGram;
            detailedItem['karbohidrat'] = food.karbohidratGram;
            detailedItem['gula'] = food.gulaGram;
            detailedItem['serat'] = food.seratGram;
            detailedItem['natrium'] = food.natriumMg;
    
            detailedItem['kalsium'] = food.kalsiumMg;
            detailedItem['zat_besi'] = food.zatBesiMg;
            detailedItem['protein_persen'] = food.proteinPersen;
            detailedItem['lemak_persen'] = food.lemakPersen;
            detailedItem['gula_persen'] = food.gulaPersen;
            detailedItem['garam_persen'] = food.natriumPersen;
            detailedItem['serat_persen'] = food.seratPersen;
            detailedItem['zat_besi_persen'] = food.zatBesiPersen;
            detailedItem['kalsium_persen'] = food.kalsiumPersen;
            detailedHistory.add(detailedItem);
          } else {
            detailedHistory.add(item);
          }
        } catch (e) {
          print('Error getting food details: $e');
          detailedHistory.add(item);
        }
      }
      
      setState(() {
        _history = detailedHistory;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading history: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearHistory() async {
    final currentUser = SupabaseService.getCurrentUser();
    if (currentUser == null) return;

    try {
      await SupabaseService.clearHistory(currentUser.id);
      setState(() {
        _history = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Riwayat aktivitas berhasil dihapus'),
          backgroundColor: Color(0xFF004030),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('Error clearing history: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus riwayat aktivitas'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _removeHistoryItem(int historyId) async {
    try {
      await SupabaseService.removeHistoryItem(historyId);
      setState(() {
        _history.removeWhere((item) => item['id'] == historyId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item riwayat berhasil dihapus'),
          backgroundColor: Color(0xFF004030),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('Error removing history item: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus item riwayat'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _viewFoodDetail(Map<String, dynamic> historyItem) {
    // Tampilkan detail makanan menggunakan bottom sheet
    _showFoodDetailBottomSheet(historyItem);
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
  Widget _buildNutritionSummary(
    Map<String, dynamic> food, {
    VoidCallback? onToggle,
    bool? showDetailedOverride,
  }) {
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
        // Unused sizing presets removed to satisfy linter
        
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
                    'Berdasarkan kandungan Zat Gizi, makanan ini termasuk dalam kategori "$category".',
                    style: TextStyle(fontSize: descriptionFontSize),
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
  
  // Removed unused _buildScoreInterpretationRow to satisfy linter
  
  void _showFoodDetailBottomSheet(Map<String, dynamic> historyItem) {
    final imageUrl = _getImageUrl(historyItem['image_url']);
    
    // Tambahkan ke riwayat jika user login
    final currentUser = SupabaseService.getCurrentUser();
    if (currentUser != null) {
      try {
        SupabaseService.addToHistory(
          userId: currentUser.id,
          foodId: historyItem['food_id'],
          foodName: historyItem['food_name'],
          imageUrl: historyItem['image_url'],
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
        bool showDetailed = false;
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
            if (imageUrl.isNotEmpty)
              Container(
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
                                ? loadingProgress.cumulativeBytesLoaded / 
                                  loadingProgress.expectedTotalBytes!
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
                              Icon(
                                Icons.restaurant,
                                size: 48,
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
                    },
                  ),
                ),
              ),
            
            // Food Details
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      historyItem['food_name'],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004030),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildHeaderNutritionChipsHistory(historyItem),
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
                      'Aktivitas: ${historyItem['activity_type'] == 'view' ? 'Dilihat' : 'Difavoritkan'}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      'Waktu: ${DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(historyItem['created_at']))}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Komposisi
                    if (historyItem['komposisi'] != null && historyItem['komposisi'].toString().isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Komposisi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF004030),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              historyItem['komposisi'],
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    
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
                              historyItem['weight'] != null ? '${historyItem['weight']} g' : 'Tidak tersedia',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Tabel Nutrisi
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          _buildNutritionTableRow('Energi', historyItem['energi'] != null ? '${historyItem['energi']} kkal' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Protein', historyItem['protein'] != null ? '${historyItem['protein']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Lemak', historyItem['lemak'] != null ? '${historyItem['lemak']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Karbohidrat', historyItem['karbohidrat'] != null ? '${historyItem['karbohidrat']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Gula', historyItem['gula'] != null ? '${historyItem['gula']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Serat', historyItem['serat'] != null ? '${historyItem['serat']} g' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Natrium', historyItem['natrium'] != null ? '${historyItem['natrium']} mg' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Kalium', historyItem['kalium'] != null ? '${historyItem['kalium']} mg' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Kalsium', historyItem['kalsium'] != null ? '${historyItem['kalsium']} mg' : 'Tidak tersedia'),
                          _buildNutritionTableRow('Zat Besi', historyItem['zat_besi'] != null ? '${historyItem['zat_besi']} mg' : 'Tidak tersedia'),
                        ],
                      ),
                                         ),
                     
                    // Kesimpulan dihilangkan
                   ],
                 ),
               ),
             ),
               ],
             ),
           );
          },
        );
      },
    );
  }

  String _getImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return '';
    }
    return SupabaseService.convertGoogleDriveUrl(imageUrl);
  }

  String _getActivityIcon(String activityType) {
    switch (activityType) {
      case 'view':
        return '👁️';
      case 'favorite':
        return '❤️';
      case 'unfavorite':
        return '💔';
      default:
        return '📝';
    }
  }

  Color _getActivityColor(String activityType) {
    switch (activityType) {
      case 'view':
        return Colors.blue;
      case 'favorite':
        return Colors.red;
      case 'unfavorite':
        return Colors.grey;
      default:
        return const Color(0xFF004030);
    }
  }

  String _getActivityDescription(String activityType, String foodName) {
    switch (activityType) {
      case 'view':
        return 'Melihat detail $foodName';
      case 'favorite':
        return 'Menambahkan $foodName ke favorit';
      case 'unfavorite':
        return 'Menghapus $foodName dari favorit';
      default:
        return 'Aktivitas pada $foodName';
    }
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
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF004030)),
      );
    }

    if (_history.isEmpty) {
      return Center(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.history,
                size: 80,
                color: Color(0xFFFF9800),
              ),
              const SizedBox(height: 24),
              const Text(
                'Belum Ada Riwayat',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF004030),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Anda belum memiliki riwayat aktivitas',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Modern Header with Clear All Button
        LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxWidth < 360;
            final isMediumScreen = constraints.maxWidth < 600;
            
            return Container(
              padding: EdgeInsets.all(isSmallScreen ? 16.0 : 20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Riwayat Aktivitas',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 22 : isMediumScreen ? 26 : 28,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF004030),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_history.length} aktivitas terakhir',
                              style: TextStyle(
                                fontSize: isSmallScreen ? 12 : 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_history.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6B6B).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _clearHistory,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isSmallScreen ? 12 : 16,
                                  vertical: isSmallScreen ? 8 : 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.delete_sweep,
                                      color: Colors.white,
                                      size: isSmallScreen ? 16 : 18,
                                    ),
                                    SizedBox(width: isSmallScreen ? 4 : 6),
                                    Text(
                                      isSmallScreen ? 'Hapus' : 'Hapus Semua',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: isSmallScreen ? 12 : 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        
        // Modern Activity List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _history.length,
            itemBuilder: (context, index) {
              final historyItem = _history[index];
              final imageUrl = historyItem['image_url'] != null ? 
                  SupabaseCoreService.convertGoogleDriveUrl(historyItem['image_url']) : null;
              final activityType = historyItem['activity_type'] ?? 'view';
              final foodName = historyItem['food_name'] ?? 'Makanan';
              
              return LayoutBuilder(
                builder: (context, constraints) {
                  final isSmallScreen = constraints.maxWidth < 360;
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _viewFoodDetail(historyItem),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                          child: Row(
                            children: [
                              // Modern Food Image
                              Container(
                                width: isSmallScreen ? 60 : 70,
                                height: isSmallScreen ? 60 : 70,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.grey.shade100,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: imageUrl != null && imageUrl.isNotEmpty
                                      ? Image.network(
                                          imageUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade200,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                Icons.restaurant,
                                                color: Colors.grey,
                                                size: isSmallScreen ? 20 : 24,
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            Icons.restaurant,
                                            color: Colors.grey,
                                            size: isSmallScreen ? 20 : 24,
                                          ),
                                        ),
                                ),
                              ),
                              
                              SizedBox(width: isSmallScreen ? 12 : 16),
                              
                              // Activity Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(isSmallScreen ? 4 : 6),
                                          decoration: BoxDecoration(
                                            color: _getActivityColor(activityType).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            _getActivityIcon(activityType),
                                            style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                                          ),
                                        ),
                                        SizedBox(width: isSmallScreen ? 8 : 12),
                                        Expanded(
                                          child: Text(
                                            _getActivityDescription(activityType, foodName),
                                            style: TextStyle(
                                              fontSize: isSmallScreen ? 14 : 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey.shade800,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: isSmallScreen ? 6 : 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          size: isSmallScreen ? 12 : 14,
                                          color: Colors.grey.shade500,
                                        ),
                                        SizedBox(width: isSmallScreen ? 3 : 4),
                                        Expanded(
                                          child: Text(
                                            _formatDate(historyItem['created_at']),
                                            style: TextStyle(
                                              fontSize: isSmallScreen ? 11 : 13,
                                              color: Colors.grey.shade600,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Modern Action Buttons
                              Column(
                                children: [
                                  // Delete button
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.delete_outline,
                                        size: isSmallScreen ? 16 : 18,
                                        color: Colors.red.shade400,
                                      ),
                                      onPressed: () => _removeHistoryItem(historyItem['id']),
                                      tooltip: 'Hapus item',
                                      padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
                                      constraints: const BoxConstraints(),
                                    ),
                                  ),
                                  SizedBox(height: isSmallScreen ? 6 : 8),
                                  // View button
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF004030).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.arrow_forward_ios,
                                        size: isSmallScreen ? 14 : 16,
                                        color: const Color(0xFF004030),
                                      ),
                                      onPressed: () => _viewFoodDetail(historyItem),
                                      tooltip: 'Lihat detail',
                                      padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
                                      constraints: const BoxConstraints(),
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
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }
}

class _HeaderChip {
  final String label;
  final int score;
  const _HeaderChip(this.label, this.score);
}