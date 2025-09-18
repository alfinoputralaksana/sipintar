# Sipintar - Sistem Aplikasi Pilihan Pangan Lebih Sehat Pada Remaja

## Fitur Caching Gambar

Aplikasi ini telah dioptimalkan dengan sistem caching gambar untuk mempercepat loading dan mengurangi penggunaan data internet.

### Komponen Caching

1. **ImageCacheService** (`lib/services/image_cache_service.dart`)
   - Mengelola cache gambar dengan konfigurasi yang dioptimalkan
   - Cache disimpan selama 30 hari
   - Maksimal 1000 gambar di cache
   - Preload gambar untuk mempercepat loading

2. **CachedImageWidget** (`lib/widgets/cached_image_widget.dart`)
   - Widget khusus untuk menampilkan gambar dengan cache
   - FoodCachedImage: untuk gambar makanan
   - ProfileCachedImage: untuk gambar profil
   - ShimmerCachedImage: dengan efek shimmer loading

### Cara Penggunaan

```dart
// Menggunakan widget cache gambar
FoodCachedImage(
  imageUrl: food.foto ?? '',
  width: 200,
  height: 150,
  fit: BoxFit.cover,
)

// Preload gambar
ImageCacheService.preloadImage(imageUrl);

// Preload multiple images
ImageCacheService.preloadImages(imageUrls);

// Clear cache
ImageCacheService.clearCache();
```

### Keuntungan

1. **Loading Lebih Cepat**: Gambar yang sudah di-cache akan langsung ditampilkan
2. **Menghemat Data**: Tidak perlu download ulang gambar yang sudah ada
3. **Pengalaman Pengguna Lebih Baik**: Loading indicator yang smooth
4. **Error Handling**: Fallback untuk gambar yang gagal dimuat

### Konfigurasi Cache

- **Stale Period**: 30 hari
- **Max Objects**: 1000 gambar
- **Storage**: Menggunakan flutter_cache_manager
- **Compression**: Otomatis untuk menghemat storage

## Struktur Aplikasi

### Services
- `supabase_core_service.dart`: Layanan inti Supabase
- `supabase_food_service.dart`: Layanan untuk data makanan dengan caching
- `supabase_auth_service.dart`: Layanan autentikasi
- `supabase_user_service.dart`: Layanan pengguna
- `supabase_admin_service.dart`: Layanan admin
- `image_cache_service.dart`: Layanan caching gambar

### Widgets
- `cached_image_widget.dart`: Widget untuk gambar dengan cache
- `auth_wrapper.dart`: Wrapper untuk autentikasi
- `background_container.dart`: Container dengan background

### Pages
- `landing_page.dart`: Halaman landing
- `login_page.dart`: Halaman login
- `register_page.dart`: Halaman registrasi
- `main_app.dart`: Aplikasi utama
- `food_page.dart`: Halaman makanan (dengan caching)
- `favorites_page.dart`: Halaman favorit
- `history_page.dart`: Halaman riwayat
- `profile_page.dart`: Halaman profil
- `admin/`: Halaman admin

### Models
- `food.dart`: Model makanan
- `user.dart`: Model pengguna
- `admin.dart`: Model admin
- `favorite.dart`: Model favorit
- `history.dart`: Model riwayat

## Error Handling

Aplikasi telah diperbaiki dengan error handling yang lebih baik:

1. **Supabase Initialization**: Aplikasi tetap bisa berjalan meski Supabase gagal diinisialisasi
2. **Deep Link Handling**: Error handling untuk deep link
3. **Image Loading**: Fallback untuk gambar yang gagal dimuat
4. **Navigation**: Error handling untuk navigasi

## Performance Optimizations

1. **Image Caching**: Menggunakan cached_network_image dan flutter_cache_manager
2. **Preloading**: Gambar di-preload untuk mempercepat loading
3. **Lazy Loading**: Gambar dimuat sesuai kebutuhan
4. **Memory Management**: Cache dibatasi untuk menghemat memori

## Build Configuration

Aplikasi telah dikonfigurasi dengan:
- MultiDex enabled
- Optimized packaging options
- Error handling di MainActivity
- Debug dan release configurations 