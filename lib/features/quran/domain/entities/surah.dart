import 'package:equatable/equatable.dart';

class Surah extends Equatable {
  final int id;
  final String nameAr;
  final String nameEn;
  final int totalVerses;
  final String revelationPlace;

  const Surah({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.totalVerses,
    required this.revelationPlace,
  });

  @override
  List<Object?> get props => [id, nameAr, nameEn, totalVerses, revelationPlace];
}
