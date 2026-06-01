import 'package:equatable/equatable.dart';

class Verse extends Equatable {
  final int id;
  final String text;

  const Verse({required this.id, required this.text});

  @override
  List<Object?> get props => [id, text];
}
