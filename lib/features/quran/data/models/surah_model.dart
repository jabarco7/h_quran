import '../../domain/entities/surah.dart';

class SurahModel extends Surah {
  const SurahModel({
    required super.id,
    required super.nameAr,
    required super.nameEn,
    required super.totalVerses,
    required super.revelationPlace,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      id: json['id'],
      nameAr: json['name_arabic'],
      nameEn: json['name_simple'],
      totalVerses: json['verses_count'],
      revelationPlace: json['revelation_place'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_arabic': nameAr,
      'name_simple': nameEn,
      'verses_count': totalVerses,
      'revelation_place': revelationPlace,
    };
  }
}
