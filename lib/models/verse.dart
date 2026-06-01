class Verse {
  final int number;
  final String text;
  final int surahId;
  final int verseNumber;

  const Verse({
    required this.number,
    required this.text,
    required this.surahId,
    required this.verseNumber,
  });

  factory Verse.fromJson(Map<String, dynamic> json, int surahId) {
    return Verse(
      number: json['id'] as int,
      text: json['text'] as String,
      surahId: surahId,
      verseNumber: json['id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': number,
      'text': text,
    };
  }
}
