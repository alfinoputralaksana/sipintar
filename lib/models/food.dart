import 'package:supabase_flutter/supabase_flutter.dart';

class Food {
  final String id;
  final String namaMakanan;
  final String? foto;
  final String? deskripsiMenu;
  final String? komposisi;
  final double? beratG;
  final double? energiKkal;
  final double? proteinGram;
  final double? lemakGram;
  final double? karbohidratGram;
  final double? gulaGram;
  final double? natriumMg;
  final double? seratGram;
  final double? zatBesiMg;
  final double? kalsiumMg;
  final int? skorZatGizi;
  final int? proteinPersen;
  final int? lemakPersen;
  final int? gulaPersen;
  final int? natriumPersen; // mapped from garam_persen in DB
  final int? seratPersen;
  final int? zatBesiPersen;
  final int? kalsiumPersen;
  final String? kategori;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Food({
    required this.id,
    required this.namaMakanan,
    this.foto,
    this.deskripsiMenu,
    this.komposisi,
    this.beratG,
    this.energiKkal,
    this.proteinGram,
    this.lemakGram,
    this.karbohidratGram,
    this.gulaGram,
    this.natriumMg,
    this.seratGram,
    this.zatBesiMg,
    this.kalsiumMg,
    this.skorZatGizi,
    this.proteinPersen,
    this.lemakPersen,
    this.gulaPersen,
    this.natriumPersen,
    this.seratPersen,
    this.zatBesiPersen,
    this.kalsiumPersen,
    this.kategori,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'] as String? ?? '',
      namaMakanan: json['nama_makanan'] as String,
      foto: json['foto'] as String?,
      deskripsiMenu: json['deskripsi_menu'] as String?,
      komposisi: json['komposisi'] as String?,
      beratG: json['berat_g'] != null ? double.parse(json['berat_g'].toString()) : null,
      energiKkal: json['energi_kkal'] != null ? double.parse(json['energi_kkal'].toString()) : null,
      proteinGram: json['protein_gram'] != null ? double.parse(json['protein_gram'].toString()) : null,
      lemakGram: json['lemak_gram'] != null ? double.parse(json['lemak_gram'].toString()) : null,
      karbohidratGram: json['karbohidrat_gram'] != null ? double.parse(json['karbohidrat_gram'].toString()) : null,
      gulaGram: json['gula_gram'] != null ? double.parse(json['gula_gram'].toString()) : null,
      natriumMg: json['natrium_mg'] != null ? double.parse(json['natrium_mg'].toString()) : null,
      seratGram: json['serat_gram'] != null ? double.parse(json['serat_gram'].toString()) : null,
      zatBesiMg: json['zat_besi_mg'] != null ? double.parse(json['zat_besi_mg'].toString()) : null,
      kalsiumMg: json['kalsium_mg'] != null ? double.parse(json['kalsium_mg'].toString()) : null,
      skorZatGizi: json['skor_zat_gizi'] as int?,
      proteinPersen: json['protein_persen'] as int?,
      lemakPersen: json['lemak_persen'] as int?,
      gulaPersen: json['gula_persen'] as int?,
      natriumPersen: json['garam_persen'] as int?,
      seratPersen: json['serat_persen'] as int?,
      zatBesiPersen: json['zat_besi_persen'] as int?,
      kalsiumPersen: json['kalsium_persen'] as int?,
      kategori: json['kategori'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id.isNotEmpty && id != 'temp-id') 'id': id,
      'nama_makanan': namaMakanan,
      if (foto != null) 'foto': foto,
      if (deskripsiMenu != null) 'deskripsi_menu': deskripsiMenu,
      if (komposisi != null) 'komposisi': komposisi,
      if (beratG != null) 'berat_g': beratG,
      if (energiKkal != null) 'energi_kkal': energiKkal,
      if (proteinGram != null) 'protein_gram': proteinGram,
      if (lemakGram != null) 'lemak_gram': lemakGram,
      if (karbohidratGram != null) 'karbohidrat_gram': karbohidratGram,
      if (gulaGram != null) 'gula_gram': gulaGram,
      if (natriumMg != null) 'natrium_mg': natriumMg,
      if (seratGram != null) 'serat_gram': seratGram,
      if (zatBesiMg != null) 'zat_besi_mg': zatBesiMg,
      if (kalsiumMg != null) 'kalsium_mg': kalsiumMg,
      if (skorZatGizi != null) 'skor_zat_gizi': skorZatGizi,
      if (proteinPersen != null) 'protein_persen': proteinPersen,
      if (lemakPersen != null) 'lemak_persen': lemakPersen,
      if (gulaPersen != null) 'gula_persen': gulaPersen,
      if (natriumPersen != null) 'garam_persen': natriumPersen,
      if (seratPersen != null) 'serat_persen': seratPersen,
      if (zatBesiPersen != null) 'zat_besi_persen': zatBesiPersen,
      if (kalsiumPersen != null) 'kalsium_persen': kalsiumPersen,
      if (kategori != null) 'kategori': kategori,
      'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  Food copyWith({
    String? id,
    String? namaMakanan,
    String? foto,
    String? deskripsiMenu,
    String? komposisi,
    double? beratG,
    double? energiKkal,
    double? proteinGram,
    double? lemakGram,
    double? karbohidratGram,
    double? gulaGram,
    double? natriumMg,
    double? seratGram,
    double? zatBesiMg,
    double? kalsiumMg,
    int? skorZatGizi,
    int? proteinPersen,
    int? lemakPersen,
    int? gulaPersen,
    int? natriumPersen,
    int? seratPersen,
    int? zatBesiPersen,
    int? kalsiumPersen,
    String? kategori,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Food(
      id: id ?? this.id,
      namaMakanan: namaMakanan ?? this.namaMakanan,
      foto: foto ?? this.foto,
      deskripsiMenu: deskripsiMenu ?? this.deskripsiMenu,
      komposisi: komposisi ?? this.komposisi,
      beratG: beratG ?? this.beratG,
      energiKkal: energiKkal ?? this.energiKkal,
      proteinGram: proteinGram ?? this.proteinGram,
      lemakGram: lemakGram ?? this.lemakGram,
      karbohidratGram: karbohidratGram ?? this.karbohidratGram,
      gulaGram: gulaGram ?? this.gulaGram,
      natriumMg: natriumMg ?? this.natriumMg,
      seratGram: seratGram ?? this.seratGram,
      zatBesiMg: zatBesiMg ?? this.zatBesiMg,
      kalsiumMg: kalsiumMg ?? this.kalsiumMg,
      skorZatGizi: skorZatGizi ?? this.skorZatGizi,
      proteinPersen: proteinPersen ?? this.proteinPersen,
      lemakPersen: lemakPersen ?? this.lemakPersen,
      gulaPersen: gulaPersen ?? this.gulaPersen,
      natriumPersen: natriumPersen ?? this.natriumPersen,
      seratPersen: seratPersen ?? this.seratPersen,
      zatBesiPersen: zatBesiPersen ?? this.zatBesiPersen,
      kalsiumPersen: kalsiumPersen ?? this.kalsiumPersen,
      kategori: kategori ?? this.kategori,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}