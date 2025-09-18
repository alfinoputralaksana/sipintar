# Format Data Makanan - Sipintar App

## Struktur Tabel menu_makanan

Tabel `menu_makanan` berisi semua informasi nutrisi dan metadata untuk makanan dan minuman dalam aplikasi Sipintar.

### Daftar Kolom Lengkap

| Nama Kolom | Tipe Data | Wajib | Deskripsi |
|------------|-----------|-------|-----------|
| `id` | UUID | Ya | Primary key, auto-generated |
| `nama_makanan` | TEXT | Ya | Nama makanan/minuman |
| `kategori` | TEXT | Tidak | Kategori: 'makanan' atau 'minuman' (default: 'makanan') |
| `foto` | TEXT | Tidak | URL gambar makanan |
| `deskripsi_menu` | TEXT | Tidak | Deskripsi detail makanan |
| `komposisi` | TEXT | Tidak | Bahan-bahan penyusun |
| `berat_g` | DECIMAL(10,2) | Tidak | Berat dalam gram |
| `energi_kkal` | DECIMAL(10,2) | Ya | Kalori dalam kkal |
| `protein_gram` | DECIMAL(10,2) | Ya | Protein dalam gram |
| `lemak_gram` | DECIMAL(10,2) | Ya | Lemak dalam gram |
| `karbohidrat_gram` | DECIMAL(10,2) | Ya | Karbohidrat dalam gram |
| `gula_gram` | DECIMAL(10,2) | Tidak | Gula dalam gram |
| `natrium_mg` | DECIMAL(10,2) | Tidak | Natrium dalam mg |
| `serat_gram` | DECIMAL(10,2) | Tidak | Serat dalam gram |
| `zat_besi_mg` | DECIMAL(10,2) | Tidak | Zat besi dalam mg |
| `kalsium_mg` | DECIMAL(10,2) | Tidak | Kalsium dalam mg |
| `skor_zat_gizi` | INTEGER | Tidak | Skor kualitas gizi (1-100) |
| `protein_persen` | INTEGER | Tidak | Persentase protein harian |
| `lemak_persen` | INTEGER | Tidak | Persentase lemak harian |
| `gula_persen` | INTEGER | Tidak | Persentase gula harian |
| `garam_persen` | INTEGER | Tidak | Persentase garam harian |
| `serat_persen` | INTEGER | Tidak | Persentase serat harian |
| `zat_besi_persen` | INTEGER | Tidak | Persentase zat besi harian |
| `kalsium_persen` | INTEGER | Tidak | Persentase kalsium harian |
| `is_active` | BOOLEAN | Tidak | Status aktif (default: true) |
| `created_at` | TIMESTAMP | Ya | Waktu pembuatan (auto) |
| `updated_at` | TIMESTAMP | Ya | Waktu update (auto) |

## Format CSV Import

### Header CSV yang Benar
```csv
nama_makanan,foto,deskripsi_menu,komposisi,berat_g,energi_kkal,protein_gram,lemak_gram,karbohidrat_gram,gula_gram,natrium_mg,serat_gram,zat_besi_mg,kalsium_mg,protein_persen,lemak_persen,gula_persen,garam_persen,serat_persen,zat_besi_persen,kalsium_persen,skor_zat_gizi,kategori
```

### Contoh Data CSV yang Benar
```csv
"Nasi Chicken Katsu","https://drive.google.com/file/d/1vc3h_mG997XoQbBMY4YlYxaTGd0f6z2q/view?usp=drive_link","Nasi disajikan dengan ayam fillet yang digoreng tepung.","Nasi, Daging Ayam Fillet, Tepung Terigu, Tepung Panir, Garam, Saus Sambal, Saus Mayonnaise, Saus Barbeque, Minyak",280,610.9,15.6,22.4,84.9,0,291.2,0.8,1.9,72.5,10,0,10,10,0,0,0,30,Makanan
"Ketan Susu Tiramisu Keju","https://drive.google.com/file/d/1vTU0KP3-cIJtre1YZjfHq_D3tTmLNUtX/view?usp=drive_link","Ketan yang disajikan dengan susu kental manis selai rasa tiramisu dan parutan keju.","Beras Ketan, Santan, Garam, Air, Daun Pandan, Selai Tiramisu, Keju, Susu Kental Manis",90,210.7,4.4,6.9,32.4,4.3,402.2,0.7,0.9,83.3,3,0,3,0,0,0,10,16,Makanan
"Es Cappucino","https://drive.google.com/file/d/1fQ5chQnz8OgcM0MoPTP7wXiML-n2kobP/view?usp=drive_link","Minuman kopi dingin dengan perpaduan sempurna antara espresso gula dan es batu","Bubuk Cappucino, Gula, Air",55,228.1,1,2.5,49.2,45.1,10.3,1,0,1.5,0,10,0,0,0,0,0,10,Minuman
```

### ⚠️ **PENTING: Aturan Format CSV**

1. **Urutan Kolom**: Urutan kolom HARUS sesuai dengan header di atas
2. **Tanda Kutip Wajib**: Semua field yang berisi koma (,) HARUS dibungkus dengan tanda kutip ganda (")
3. **Field yang Perlu Dikutip**:
   - `nama_makanan` (jika mengandung koma)
   - `deskripsi_menu` (jika mengandung koma)
   - `komposisi` (selalu dikutip karena berisi daftar bahan)
   - `foto` (URL biasanya aman, tapi sebaiknya dikutip)
   - `kategori` (jika mengandung koma)

4. **Format Angka**:
   - **Angka Desimal**: Gunakan titik (.) bukan koma (,) untuk angka desimal
   - **Angka Bulat**: Bisa langsung tanpa tanda kutip
   - **Angka Kosong**: Biarkan kosong atau isi dengan 0

5. **Kategori**: Gunakan 'Makanan' atau 'Minuman' (huruf pertama kapital)

### Contoh Format yang SALAH ❌
```csv
nama_makanan,kategori,foto,deskripsi_menu,komposisi,berat_g,energi_kkal,protein_gram,lemak_gram,karbohidrat_gram,gula_gram,natrium_mg,serat_gram,zat_besi_mg,kalsium_mg,skor_zat_gizi,protein_persen,lemak_persen,gula_persen,garam_persen,serat_persen,zat_besi_persen,kalsium_persen
Nasi Chicken Katsu,makanan,https://example.com/nasi.jpg,Nasi disajikan dengan ayam fillet yang digoreng tepung.,Nasi, Daging Ayam Fillet, Tepung Terigu, Tepung Panir, Garam, Saus Sambal, Saus Mayonnaise, Saus Barbeque, Minyak,280,610.9,15.6,22.4,84.9,0,291.2,0.8,1.9,72.5,30,10,0,10,10,0,0,0
```

### Contoh Format yang BENAR ✅
```csv
nama_makanan,foto,deskripsi_menu,komposisi,berat_g,energi_kkal,protein_gram,lemak_gram,karbohidrat_gram,gula_gram,natrium_mg,serat_gram,zat_besi_mg,kalsium_mg,protein_persen,lemak_persen,gula_persen,garam_persen,serat_persen,zat_besi_persen,kalsium_persen,skor_zat_gizi,kategori
"Nasi Chicken Katsu","https://example.com/nasi.jpg","Nasi disajikan dengan ayam fillet yang digoreng tepung.","Nasi, Daging Ayam Fillet, Tepung Terigu, Tepung Panir, Garam, Saus Sambal, Saus Mayonnaise, Saus Barbeque, Minyak",280,610.9,15.6,22.4,84.9,0,291.2,0.8,1.9,72.5,10,0,10,10,0,0,0,30,Makanan
```

## Cara Import CSV

1. **Download Template**: Klik tombol "Template CSV" di halaman admin
2. **Edit Data**: Buka file CSV dan edit sesuai kebutuhan
3. **Upload File**: Klik tombol "Import CSV" dan pilih file yang sudah diedit
4. **Konfirmasi**: Periksa preview data sebelum import
5. **Import**: Klik "Import" untuk menyimpan ke database

## Validasi Data

- **Field Wajib**: `nama_makanan`, `energi_kkal`, `protein_gram`, `lemak_gram`, `karbohidrat_gram`
- **Format URL**: URL foto harus valid
- **Range Angka**: 
  - Persentase: 0-100
  - Skor zat gizi: 1-100
  - Berat dan nutrisi: angka positif
