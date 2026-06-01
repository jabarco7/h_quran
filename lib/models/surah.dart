class Surah {
  final int id;
  final String nameAr;
  final String nameEn;
  final String name;
  final String type;
  final int verses;

  const Surah({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.name = '',
    this.type = '',
    required this.verses,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: json['id'] as int,
      nameAr: json['name_ar'] as String,
      nameEn: json['name'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      verses: json['total_verses'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_ar': nameAr,
      'name': name,
      'name_en': nameEn,
      'type': type,
      'total_verses': verses,
    };
  }
}
