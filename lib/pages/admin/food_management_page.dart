import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import '../../models/food.dart';
import '../../services/supabase_food_service.dart';
import '../../services/supabase_core_service.dart';
import '../../widgets/rotating_logo.dart';

class FoodManagementPage extends StatefulWidget {
  const FoodManagementPage({super.key});

  @override
  State<FoodManagementPage> createState() => _FoodManagementPageState();
}

class _FoodManagementPageState extends State<FoodManagementPage> {
  final foodService = SupabaseFoodService();
  List<Food> _foodList = [];
  List<Food> _filteredFoodList = [];
  bool _isLoading = true;
  bool _isProcessing = false;
  String _searchQuery = '';
  
  // Filter food list based on search query
  void _filterFoodList() {
    if (_searchQuery.isEmpty) {
      _filteredFoodList.clear();
      _filteredFoodList.addAll(_foodList);
    } else {
      _filteredFoodList.clear();
      _filteredFoodList.addAll(_foodList.where((food) {
        final nameMatch = food.namaMakanan?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false;
        final descMatch = food.deskripsiMenu?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false;
        // Removed kategori field from search
        final catMatch = false;
        return nameMatch || descMatch || catMatch;
      }));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadFoodData();
  }

  // Metode untuk mengunduh template CSV
  Future<void> _downloadSampleCSV() async {
    try {
      setState(() {
        _isProcessing = true;
      });

      // Baca file sample_food_import.csv dari assets
      final String csvContent = await DefaultAssetBundle.of(context)
          .loadString('assets/sample_food_import.csv');

      // Konversi string ke bytes untuk FilePicker
      final Uint8List csvBytes = Uint8List.fromList(utf8.encode(csvContent));

      // Coba simpan file menggunakan FilePicker dengan bytes
      try {
        String? outputFile = await FilePicker.platform.saveFile(
          dialogTitle: 'Simpan Template CSV',
          fileName: 'sample_food_import.csv',
          type: FileType.custom,
          allowedExtensions: ['csv'],
          bytes: csvBytes, // Tambahkan bytes untuk kompatibilitas web
        );

        if (outputFile != null) {
          // Tampilkan pesan sukses
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Template CSV berhasil disimpan di: $outputFile'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 5),
                action: SnackBarAction(
                  label: 'Buka File',
                  textColor: Colors.white,
                  onPressed: () {
                    // Buka file dengan aplikasi default
                    _openFile(outputFile!);
                  },
                ),
              ),
            );
          }
          return; // Keluar dari fungsi jika berhasil
        }
      } catch (fileError) {
        print('FilePicker error: $fileError');
        // Lanjutkan ke fallback clipboard
      }

      // Fallback: Salin ke clipboard jika save file gagal
      await Clipboard.setData(ClipboardData(text: csvContent));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Template CSV telah disalin ke clipboard. Silakan paste ke file CSV baru.'),
            backgroundColor: Colors.blue,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      print('Error downloading CSV: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengunduh template: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // Metode untuk membuka file
  Future<void> _openFile(String filePath) async {
    try {
      final Uri uri = Uri.file(filePath);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak dapat membuka file. File tersimpan di direktori aplikasi.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      print('Error opening file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka file. File tersimpan di direktori aplikasi.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // Metode untuk mengimpor data makanan dari file CSV
  Future<void> _importCSV() async {
    try {
      setState(() {
        _isProcessing = true;
      });
      
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      
      if (result != null) {
        
        bool? confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Konfirmasi Import'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pastikan format CSV sesuai dengan struktur database:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('File: ${result.files.single.name}'),
                  const SizedBox(height: 16),
                  const Text(
                    'Format kolom yang diperlukan:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('- nama_makanan (text, wajib)'),
                        Text('- kategori (text, opsional, default: makanan)'),
                        Text('- foto (URL gambar, opsional)'),
                        Text('- deskripsi_menu (text, opsional)'),
                        Text('- komposisi (text, opsional)'),
                        Text('- berat_g (number, opsional)'),
                        Text('- energi_kkal (number, wajib)'),
                        Text('- protein_gram (number, wajib)'),
                        Text('- lemak_gram (number, wajib)'),
                        Text('- karbohidrat_gram (number, wajib)'),
                        Text('- gula_gram (number, opsional)'),
                        Text('- natrium_mg (number, opsional)'),
                        Text('- serat_gram (number, opsional)'),
                        Text('- zat_besi_mg (number, opsional)'),
                        Text('- kalsium_mg (number, opsional)'),
                        Text('- skor_zat_gizi (number, opsional)'),
                        Text('- protein_persen (number, opsional)'),
                        Text('- lemak_persen (number, opsional)'),
                        Text('- gula_persen (number, opsional)'),
                        Text('- garam_persen (number, opsional)'),
                        Text('- serat_persen (number, opsional)'),
                        Text('- zat_besi_persen (number, opsional)'),
                        Text('- kalsium_persen (number, opsional)'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Catatan: Baris pertama CSV harus berisi nama kolom yang sesuai.',
                    style: TextStyle(fontStyle: FontStyle.italic, color: Colors.red),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF004030),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Import'),
              ),
            ],
          ),
        );
        
        if (confirm == true) {
          setState(() {
            _isProcessing = true;
          });
          
          try {
            final foodService = SupabaseFoodService();
            final platformFile = result.files.single;
            String? csvData;
            
            if (platformFile.bytes != null) {
              csvData = utf8.decode(platformFile.bytes!);
            } else if (platformFile.readStream != null) {
              final List<int> allBytes = <int>[];
              await for (final chunk in platformFile.readStream!) {
                allBytes.addAll(chunk);
              }
              csvData = utf8.decode(allBytes);
            } else if (platformFile.path != null) {
              csvData = await File(platformFile.path!).readAsString();
            }
            
            if (csvData == null || csvData.trim().isEmpty) {
              throw Exception('Tidak dapat membaca isi file CSV. Coba pilih file lain.');
            }
            await foodService.importFoodsFromCsv(csvData);
            
            await _loadFoodData();
            
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Berhasil mengimpor data makanan'),
                backgroundColor: Colors.green,
              ),
            );
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal mengimpor CSV: ${e.toString()}'),
                backgroundColor: Colors.red,
              ),
            );
          } finally {
            if (mounted) {
              setState(() {
                _isProcessing = false;
              });
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal import CSV: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _loadFoodData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final foodData = await foodService.getFoodDataList();
      setState(() {
        _foodList = foodData;
        _filteredFoodList = List.from(foodData);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading food data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteFood(String id) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      await foodService.deleteFood(id);
      await _loadFoodData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Makanan berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting food: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }
  
  // Fungsi untuk menghapus semua makanan
  Future<void> _deleteAllFood() async {
    if (_foodList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada makanan untuk dihapus'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    setState(() {
      _isProcessing = true;
    });

    try {
      await foodService.deleteAllFood();
      
      await _loadFoodData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semua makanan berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error menghapus semua makanan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showFoodForm({Food? food}) {
    showDialog(
      context: context,
      builder: (context) => FoodFormDialog(
        food: food,
        onSave: () {
          _loadFoodData();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  // Widget untuk menampilkan filter dan pencarian
  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                                        hintText: 'Cari makanan atau minuman...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF004030)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _filterFoodList();
                });
              },
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list, color: Color(0xFF004030)),
              onPressed: () {
                // Implementasi filter dapat ditambahkan di sini
              },
              tooltip: 'Filter',
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk menampilkan item makanan dalam bentuk list sederhana
  Widget _buildSimpleFoodItem(Food food) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showFoodDetail(food),
        child: Row(
          children: [
            // Gambar makanan
            Container(
              width: 80,
              height: 80,
              child: food.foto != null && food.foto!.isNotEmpty
                ? Image.network(
                    SupabaseCoreService.convertGoogleDriveUrl(food.foto!),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.broken_image, size: 30, color: Color(0xFF004030)),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, size: 30, color: Color(0xFF004030)),
                  ),
            ),
            // Informasi makanan
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  food.namaMakanan ?? 'Tidak ada nama',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            // Tombol aksi
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    color: Colors.blue,
                    onPressed: () => _showFoodForm(food: food),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20),
                    color: Colors.red,
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Konfirmasi'),
                          content: Text(
                            'Apakah Anda yakin ingin menghapus ${food.namaMakanan}?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Batal'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteFood(food.id!);
                              },
                              child: const Text(
                                'Hapus',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Menampilkan detail makanan dalam dialog
  void _showFoodDetail(Food food) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header dengan tombol tutup
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Detail Makanan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF004030),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Konten detail makanan
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Gambar makanan
                        if (food.foto != null && food.foto!.isNotEmpty)
                          Container(
                            height: 200,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                SupabaseCoreService.convertGoogleDriveUrl(food.foto!),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        // Nama makanan
                        Text(
                          food.namaMakanan ?? 'Tidak ada nama',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF004030),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Kategori removed as requested by user
                        // Deskripsi
                        if (food.deskripsiMenu != null && food.deskripsiMenu!.isNotEmpty) ...[  
                          const Text(
                            'Deskripsi',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF004030),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            food.deskripsiMenu!,
                            style: TextStyle(color: Colors.grey[700], fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                        ],
                        // Informasi nutrisi
                        const Text(
                          'Informasi Nutrisi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF004030),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Tabel nutrisi
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              _buildNutritionRow('Energi', '${food.energiKkal ?? 0} kkal'),
                              _buildNutritionRow('Protein', '${food.proteinGram ?? 0} g'),
                              _buildNutritionRow('Lemak', '${food.lemakGram ?? 0} g'),
                              _buildNutritionRow('Karbohidrat', '${food.karbohidratGram ?? 0} g'),
                              if (food.gulaGram != null) _buildNutritionRow('Gula', '${food.gulaGram} g'),
                              if (food.seratGram != null) _buildNutritionRow('Serat', '${food.seratGram} g'),
                              if (food.natriumMg != null) _buildNutritionRow('Natrium', '${food.natriumMg} mg'),
                      
                              if (food.zatBesiMg != null) _buildNutritionRow('Zat Besi', '${food.zatBesiMg} mg'),
                              if (food.kalsiumMg != null) _buildNutritionRow('Kalsium', '${food.kalsiumMg} mg'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Komposisi
                        if (food.komposisi != null && food.komposisi!.isNotEmpty) ...[  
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
                            food.komposisi!,
                            style: TextStyle(color: Colors.grey[700], fontSize: 16),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget untuk menampilkan baris nutrisi dalam detail makanan
  Widget _buildNutritionRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tampilkan loading jika sedang memuat data
                if (_isLoading || _isProcessing) ...[
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF004030)),
                      ),
                    ),
                  ),
                ],
                if (!_isLoading && !_isProcessing) ...[  
                  // Header dengan logo dan judul
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const RotatingLogo(size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Kelola Makanan',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004030),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  // Tombol aksi dengan layout yang responsive
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final double width = constraints.maxWidth;
                      final bool isSmallScreen = width < 600;
                      
                      if (isSmallScreen) {
                        // Layout untuk layar kecil - tombol vertikal
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.add, size: 16),
                                    label: const Text('Tambah Makanan/Minuman', style: TextStyle(fontSize: 12)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF004030),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: () => _showFoodForm(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: _isProcessing 
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : const Icon(Icons.download, size: 16),
                                    label: _isProcessing 
                                        ? const Text('Mengunduh...', style: TextStyle(fontSize: 12))
                                        : const Text('Template CSV', style: TextStyle(fontSize: 12)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue[700],
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: _isProcessing ? null : _downloadSampleCSV,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.upload_file, size: 16),
                                    label: const Text('Import CSV', style: TextStyle(fontSize: 12)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amber[700],
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: _importCSV,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.delete_forever, size: 16),
                                    label: const Text('Hapus Semua', style: TextStyle(fontSize: 12)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: () {
                                      if (_foodList.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Tidak ada makanan atau minuman untuk dihapus'),
                                            backgroundColor: Colors.orange,
                                          ),
                                        );
                                        return;
                                      }
                                    
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Konfirmasi'),
                                          content: const Text(
                                            'Apakah Anda yakin ingin menghapus SEMUA makanan? Tindakan ini tidak dapat dibatalkan.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context),
                                              child: const Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                                _deleteAllFood();
                                              },
                                              child: const Text(
                                                'Hapus Semua',
                                                style: TextStyle(color: Colors.red),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      } else {
                        // Layout untuk layar besar - tombol horizontal
                        return Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text('Tambah Makanan/Minuman', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF004030),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () => _showFoodForm(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: _isProcessing 
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Icon(Icons.download, size: 16),
                                label: _isProcessing 
                                    ? const Text('Mengunduh...', style: TextStyle(fontSize: 12))
                                    : const Text('Template CSV', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue[700],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: _isProcessing ? null : _downloadSampleCSV,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.upload_file, size: 16),
                                label: const Text('Import CSV', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.amber[700],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: _importCSV,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.delete_forever, size: 16),
                                label: const Text('Hapus Semua', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () {
                                  if (_foodList.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Tidak ada makanan atau minuman untuk dihapus'),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                    return;
                                  }
                                
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Konfirmasi'),
                                      content: const Text(
                                        'Apakah Anda yakin ingin menghapus SEMUA makanan dan minuman? Tindakan ini tidak dapat dibatalkan.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Batal'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _deleteAllFood();
                                          },
                                          child: const Text(
                                            'Hapus Semua',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Search and filter
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _buildSearchAndFilter(),
                  ),
                  const SizedBox(height: 16),
                  
                  // Food list
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadFoodData,
                      child: _foodList.isEmpty
                          ? ListView(
                              children: [
                                const SizedBox(height: 64),
                                Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.no_food,
                                        size: 80,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Belum ada data makanan atau minuman',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      ElevatedButton(
                                        onPressed: () => _showFoodForm(),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF004030),
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Tambah Makanan/Minuman Sekarang'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              itemCount: _filteredFoodList.isEmpty ? _foodList.length : _filteredFoodList.length,
                              itemBuilder: (context, index) {
                                final food = _filteredFoodList.isEmpty ? _foodList[index] : _filteredFoodList[index];
                                return _buildSimpleFoodItem(food);
                              },
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        _isProcessing
          ? Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF004030)),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Sedang memproses data...',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          : const SizedBox.shrink(),
      ],
    );
  }
}

// FoodFormDialog class (simplified version)
class FoodFormDialog extends StatefulWidget {
  final Food? food;
  final VoidCallback onSave;

  const FoodFormDialog({
    super.key,
    this.food,
    required this.onSave,
  });

  @override
  State<FoodFormDialog> createState() => _FoodFormDialogState();
}

class _FoodFormDialogState extends State<FoodFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Field sesuai dengan database schema
  final _nameController = TextEditingController();
  final _photoUrlController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _compositionController = TextEditingController();
  final _weightController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _fatController = TextEditingController();
  final _carbController = TextEditingController();
  final _sugarController = TextEditingController();
  final _sodiumController = TextEditingController();
  final _fiberController = TextEditingController();
  final _ironController = TextEditingController();
  final _calciumController = TextEditingController();
  final _proteinPctController = TextEditingController();
  final _fatPctController = TextEditingController();
  final _sugarPctController = TextEditingController();
  final _saltPctController = TextEditingController();
  final _fiberPctController = TextEditingController();
  final _ironPctController = TextEditingController();
  final _calciumPctController = TextEditingController();
  final _skorZatGiziController = TextEditingController();
  
     // Kategori dropdown
   String _selectedKategori = 'Makanan';
  
  final foodService = SupabaseFoodService();

  File? _imageFile;
  String? _imageUrl;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    if (widget.food != null) {
      _nameController.text = widget.food!.namaMakanan ?? '';
      _photoUrlController.text = widget.food!.foto ?? '';
      _descriptionController.text = widget.food!.deskripsiMenu ?? '';
      _compositionController.text = widget.food!.komposisi ?? '';
      _weightController.text = widget.food!.beratG?.toString() ?? '';
      _caloriesController.text = widget.food!.energiKkal?.toString() ?? '';
      _proteinController.text = widget.food!.proteinGram?.toString() ?? '';
      _fatController.text = widget.food!.lemakGram?.toString() ?? '';
      _carbController.text = widget.food!.karbohidratGram?.toString() ?? '';
      _sugarController.text = widget.food!.gulaGram?.toString() ?? '';
      _sodiumController.text = widget.food!.natriumMg?.toString() ?? '';
      _fiberController.text = widget.food!.seratGram?.toString() ?? '';
      _ironController.text = widget.food!.zatBesiMg?.toString() ?? '';
      _calciumController.text = widget.food!.kalsiumMg?.toString() ?? '';
      _proteinPctController.text = widget.food!.proteinPersen?.toString() ?? '';
      _fatPctController.text = widget.food!.lemakPersen?.toString() ?? '';
      _sugarPctController.text = widget.food!.gulaPersen?.toString() ?? '';
      _saltPctController.text = widget.food!.natriumPersen?.toString() ?? '';
      _fiberPctController.text = widget.food!.seratPersen?.toString() ?? '';
      _ironPctController.text = widget.food!.zatBesiPersen?.toString() ?? '';
      _calciumPctController.text = widget.food!.kalsiumPersen?.toString() ?? '';
             _skorZatGiziController.text = widget.food!.skorZatGizi?.toString() ?? '';
       _selectedKategori = widget.food!.kategori ?? 'Makanan';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _photoUrlController.dispose();
    _descriptionController.dispose();
    _compositionController.dispose();
    _weightController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _fatController.dispose();
    _carbController.dispose();
    _sugarController.dispose();
    _sodiumController.dispose();
    _fiberController.dispose();
    _ironController.dispose();
    _calciumController.dispose();
    _proteinPctController.dispose();
    _fatPctController.dispose();
    _sugarPctController.dispose();
    _saltPctController.dispose();
    _fiberPctController.dispose();
    _ironPctController.dispose();
    _calciumPctController.dispose();
    _skorZatGiziController.dispose();
    super.dispose();
  }

  Future<void> _saveFood() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isProcessing = true;
      });

      try {
        final normalizedUrl = SupabaseCoreService.convertGoogleDriveUrl(_photoUrlController.text.trim());
        if (normalizedUrl.isNotEmpty) {
          _imageUrl = normalizedUrl;
        }
        
        final food = Food(
          id: widget.food?.id ?? 'temp-id',
          namaMakanan: _nameController.text,
          foto: _photoUrlController.text.trim().isEmpty ? null : _photoUrlController.text.trim(),
          deskripsiMenu: _descriptionController.text.trim().isNotEmpty ? _descriptionController.text.trim() : null,
          komposisi: _compositionController.text.trim().isNotEmpty ? _compositionController.text.trim() : null,
          beratG: double.tryParse(_weightController.text),
          energiKkal: double.tryParse(_caloriesController.text) ?? 0,
          proteinGram: double.tryParse(_proteinController.text) ?? 0,
          lemakGram: double.tryParse(_fatController.text) ?? 0,
          karbohidratGram: double.tryParse(_carbController.text) ?? 0,
          gulaGram: double.tryParse(_sugarController.text),
          natriumMg: double.tryParse(_sodiumController.text),
          seratGram: double.tryParse(_fiberController.text),
          zatBesiMg: double.tryParse(_ironController.text),
          kalsiumMg: double.tryParse(_calciumController.text),
          proteinPersen: int.tryParse(_proteinPctController.text),
          lemakPersen: int.tryParse(_fatPctController.text),
          gulaPersen: int.tryParse(_sugarPctController.text),
          natriumPersen: int.tryParse(_saltPctController.text),
          seratPersen: int.tryParse(_fiberPctController.text),
          zatBesiPersen: int.tryParse(_ironPctController.text),
          kalsiumPersen: int.tryParse(_calciumPctController.text),
          skorZatGizi: int.tryParse(_skorZatGiziController.text),
          kategori: _selectedKategori,
        );

        if (widget.food == null) {
          await foodService.createFood(food, _imageFile);
        } else {
          await foodService.updateFood(food, _imageFile);
        }

        if (mounted) {
          widget.onSave();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${_selectedKategori} berhasil disimpan'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error saving food: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
    }
  }

  String? _validateNumber(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    if (double.tryParse(value) == null) {
      return '$fieldName harus berupa angka';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.food == null ? 'Tambah Makanan/Minuman' : 'Edit Makanan/Minuman',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                                 // Informasi Dasar (sesuai urutan CSV)
                 const Text(
                   'Informasi Dasar',
                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                 ),
                 const SizedBox(height: 8),
                 
                 TextFormField(
                   controller: _nameController,
                   decoration: const InputDecoration(
                     labelText: 'Nama Makanan *',
                     border: OutlineInputBorder(),
                   ),
                   validator: (value) {
                     if (value == null || value.isEmpty) {
                       return 'Nama makanan tidak boleh kosong';
                     }
                     return null;
                   },
                 ),
                 const SizedBox(height: 12),
                 
                 TextFormField(
                   controller: _photoUrlController,
                   decoration: const InputDecoration(
                     labelText: 'Foto (URL gambar)',
                     border: OutlineInputBorder(),
                   ),
                 ),
                 const SizedBox(height: 12),
                 
                 TextFormField(
                   controller: _descriptionController,
                   decoration: const InputDecoration(
                     labelText: 'Deskripsi Menu',
                     border: OutlineInputBorder(),
                   ),
                   maxLines: 3,
                 ),
                 const SizedBox(height: 12),
                 
                 TextFormField(
                   controller: _compositionController,
                   decoration: const InputDecoration(
                     labelText: 'Komposisi',
                     border: OutlineInputBorder(),
                   ),
                   maxLines: 3,
                 ),
                 const SizedBox(height: 12),
                

                                 const SizedBox(height: 16),
                 
                 // Kategori dropdown (sesuai urutan CSV - di akhir)
                 DropdownButtonFormField<String>(
                   value: _selectedKategori,
                   decoration: const InputDecoration(
                     labelText: 'Kategori *',
                     border: OutlineInputBorder(),
                   ),
                   items: const [
                     DropdownMenuItem(
                       value: 'Makanan',
                       child: Row(
                         children: [
                           Icon(Icons.restaurant, size: 16),
                           SizedBox(width: 8),
                           Text('Makanan'),
                         ],
                       ),
                     ),
                     DropdownMenuItem(
                       value: 'Minuman',
                       child: Row(
                         children: [
                           Icon(Icons.local_drink, size: 16),
                           SizedBox(width: 8),
                           Text('Minuman'),
                         ],
                       ),
                     ),
                   ],
                   onChanged: (value) {
                     setState(() {
                       _selectedKategori = value!;
                     });
                   },
                   validator: (value) {
                     if (value == null || value.isEmpty) {
                       return 'Kategori tidak boleh kosong';
                     }
                     return null;
                   },
                 ),
                 const SizedBox(height: 16),
                 
                 // Informasi Berat dan Kalori
                 const Text(
                   'Informasi Berat dan Kalori',
                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                 ),
                const SizedBox(height: 8),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _weightController,
                        decoration: const InputDecoration(
                          labelText: 'Berat',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _caloriesController,
                        decoration: const InputDecoration(
                          labelText: 'Kalori',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, 'Kalori'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Makronutrien (gram)
                const Text(
                  'Makronutrien (gram)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _proteinController,
                        decoration: const InputDecoration(
                          labelText: 'Protein',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, 'Protein'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _fatController,
                        decoration: const InputDecoration(
                          labelText: 'Lemak',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, 'Lemak'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _carbController,
                        decoration: const InputDecoration(
                          labelText: 'Karbohidrat',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) => _validateNumber(value, 'Karbohidrat'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _sugarController,
                        decoration: const InputDecoration(
                          labelText: 'Gula',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Mineral dan Vitamin (mg)
                const Text(
                  'Mineral dan Vitamin (mg)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _sodiumController,
                        decoration: const InputDecoration(
                          labelText: 'Natrium',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _fiberController,
                        decoration: const InputDecoration(
                          labelText: 'Serat',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ironController,
                        decoration: const InputDecoration(
                          labelText: 'Zat Besi',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _calciumController,
                        decoration: const InputDecoration(
                          labelText: 'Kalsium',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                                 // Skor Zat Gizi (sesuai urutan CSV)
                 const Text(
                   'Skor Zat Gizi',
                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                 ),
                 const SizedBox(height: 8),
                 
                 TextFormField(
                   controller: _skorZatGiziController,
                   decoration: const InputDecoration(
                     labelText: 'Skor Zat Gizi (1-100)',
                     border: OutlineInputBorder(),
                     helperText: 'Skor untuk menilai kualitas gizi makanan',
                   ),
                   keyboardType: TextInputType.number,
                 ),
                const SizedBox(height: 16),
                
                                 // Persentase Harian (%) - sesuai urutan CSV
                 const Text(
                   'Profil Zat Gizi (Persentase Harian)',
                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                 ),
                 const SizedBox(height: 8),
                 
                 // Baris 1: Protein, Lemak, Gula, Garam
                 Row(
                   children: [
                     Expanded(
                       child: TextFormField(
                         controller: _proteinPctController,
                         decoration: const InputDecoration(
                           labelText: 'Protein (%)',
                           border: OutlineInputBorder(),
                         ),
                         keyboardType: TextInputType.number,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Expanded(
                       child: TextFormField(
                         controller: _fatPctController,
                         decoration: const InputDecoration(
                           labelText: 'Lemak (%)',
                           border: OutlineInputBorder(),
                         ),
                         keyboardType: TextInputType.number,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Expanded(
                       child: TextFormField(
                         controller: _sugarPctController,
                         decoration: const InputDecoration(
                           labelText: 'Gula (%)',
                           border: OutlineInputBorder(),
                         ),
                         keyboardType: TextInputType.number,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Expanded(
                       child: TextFormField(
                         controller: _saltPctController,
                         decoration: const InputDecoration(
                           labelText: 'Garam (%)',
                           border: OutlineInputBorder(),
                         ),
                         keyboardType: TextInputType.number,
                       ),
                     ),
                   ],
                 ),
                 const SizedBox(height: 8),
                 
                 // Baris 2: Serat, Zat Besi, Kalsium
                 Row(
                   children: [
                     Expanded(
                       child: TextFormField(
                         controller: _fiberPctController,
                         decoration: const InputDecoration(
                           labelText: 'Serat (%)',
                           border: OutlineInputBorder(),
                         ),
                         keyboardType: TextInputType.number,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Expanded(
                       child: TextFormField(
                         controller: _ironPctController,
                         decoration: const InputDecoration(
                           labelText: 'Zat Besi (%)',
                           border: OutlineInputBorder(),
                         ),
                         keyboardType: TextInputType.number,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Expanded(
                       child: TextFormField(
                         controller: _calciumPctController,
                         decoration: const InputDecoration(
                           labelText: 'Kalsium (%)',
                           border: OutlineInputBorder(),
                         ),
                         keyboardType: TextInputType.number,
                       ),
                     ),
                     const SizedBox(width: 8),
                     Expanded(
                       child: Container(), // Spacer untuk alignment
                     ),
                   ],
                 ),
                const SizedBox(height: 24),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isProcessing
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _isProcessing ? null : _saveFood,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF004030),
                        foregroundColor: Colors.white,
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Simpan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
