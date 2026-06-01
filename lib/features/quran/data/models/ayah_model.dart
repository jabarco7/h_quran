import '../../domain/entities/ayah.dart';

class AyahModel extends Ayah {
  const AyahModel({
    required super.id,
    required super.verseNumber,
    required super.text,
    required super.surahId,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json, int surahId) {
    return AyahModel(
      id: json['id'],
      verseNumber: int.parse(json['verse_key'].split(':').last),
      text: json['text_uthmani'],
      surahId: surahId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'verse_key': '$surahId:$verseNumber',
      'text_uthmani': text,
    };
  }
}
