import '../../domain/entities/verse.dart';

class VerseModel extends Verse {
  const VerseModel({required super.id, required super.text});

  factory VerseModel.fromJson(Map<String, dynamic> json) {
    return VerseModel(
      id: json['id'],
      text: json['text'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
    };
  }
}
