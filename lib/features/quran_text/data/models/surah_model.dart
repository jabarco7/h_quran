import '../../domain/entities/surah.dart';
import 'verse_model.dart';

class SurahModel extends Surah {
  const SurahModel({
    required super.id,
    required super.name,
    required super.nameAr,
    required super.totalVerses,
    required super.verses,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) {
    final versesData = json['verses'];
    List<VerseModel> versesList = [];

    if (versesData != null && versesData is List) {
      versesList = (versesData)
          .map((v) => VerseModel.fromJson(v))
          .toList();
    }

    return SurahModel(
      id: json['id'],
      name: json['name'],
      nameAr: json['name_ar'],
      totalVerses: json['total_verses'],
      verses: versesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      'total_verses': totalVerses,
      'verses': verses.map((v) => (v as VerseModel).toJson()).toList(),
    };
  }
}
