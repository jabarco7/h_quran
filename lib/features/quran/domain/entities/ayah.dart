import 'package:equatable/equatable.dart';

class Ayah extends Equatable {
  final int id;
  final int verseNumber;
  final String text;
  final int surahId;

  const Ayah({
    required this.id,
    required this.verseNumber,
    required this.text,
    required this.surahId,
  });

  @override
  List<Object?> get props => [id, verseNumber, text, surahId];
}
