import 'categorie.dart';

/// MODEL — Une transaction (dépense).
class Transaction {
  final String id;
  final String titre;
  final double montant;
  final String categorieKey;
  final DateTime date;
  final String note;

  Transaction({
    required this.id,
    required this.titre,
    required this.montant,
    required this.categorieKey,
    required this.date,
    this.note = '',
  });

  Categorie get categorie => Categories.byKey(categorieKey);

  Map<String, dynamic> toJson() => {
        'id': id,
        'titre': titre,
        'montant': montant,
        'categorieKey': categorieKey,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'],
        titre: json['titre'],
        montant: (json['montant'] as num).toDouble(),
        categorieKey: json['categorieKey'],
        date: DateTime.parse(json['date']),
        note: json['note'] ?? '',
      );

  Transaction copyWith({
    String? titre,
    double? montant,
    String? categorieKey,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: id,
      titre: titre ?? this.titre,
      montant: montant ?? this.montant,
      categorieKey: categorieKey ?? this.categorieKey,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}
