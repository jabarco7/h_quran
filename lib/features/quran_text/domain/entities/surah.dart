import 'package:equatable/equatable.dart';
import 'verse.dart';

class Surah extends Equatable {
  final int id;
  final String name;
  final String nameAr;
  final int totalVerses;
  final List<Verse> verses;

  const Surah({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.totalVerses,
    required this.verses,
  });

  @override
  List<Object?> get props => [id, name, nameAr, totalVerses, verses];
}
