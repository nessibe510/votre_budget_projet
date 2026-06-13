import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as fs;

import '../models/transaction.dart' as model;
import '../models/categorie.dart';

class TransactionController extends ChangeNotifier {
  // ================= FIRESTORE =================
  final fs.CollectionReference transactionsRef =
      fs.FirebaseFirestore.instance.collection('transactions');

  // ================= ETAT =================
  double _budgetTotal = 0;
  final List<model.Transaction> _transactions = [];
  String _devise = 'MRU';
  String _nom = 'Utilisateur';
  Locale _locale = const Locale('fr');
  bool _premierLancement = false;
  bool _budgetVisible = true;

  // ================= GETTERS =================
  double get budgetTotal => _budgetTotal;
  String get devise => _devise;
  String get nom => _nom;
  Locale get locale => _locale;
  bool get premierLancement => _premierLancement;
  bool get budgetVisible => _budgetVisible;

  List<model.Transaction> get transactions {
    final list = [..._transactions];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get totalDepenses =>
      _transactions.fold(0, (s, t) => s + t.montant);

  double get restant => _budgetTotal - totalDepenses;

  double get pourcentageDepense =>
      _budgetTotal == 0 ? 0 : (totalDepenses / _budgetTotal) * 100;

  double get pourcentageRestant =>
      _budgetTotal == 0 ? 0 : (restant / _budgetTotal) * 100;

  bool get budgetDepasse =>
      totalDepenses > _budgetTotal && _budgetTotal > 0;

  Map<String, double> get parCategorie {
    final map = <String, double>{};
    for (final c in Categories.all) {
      map[c.key] = 0;
    }
    for (final t in _transactions) {
      map[t.categorieKey] =
          (map[t.categorieKey] ?? 0) + t.montant;
    }
    return map;
  }

  double pourcentageCategorie(String key) {
    if (totalDepenses == 0) return 0;
    return ((parCategorie[key] ?? 0) / totalDepenses) * 100;
  }

  List<MapEntry<String, double>> get categoriesAvecDepenses {
    final entries = parCategorie.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  double get moyenneParJour {
    if (_transactions.isEmpty) return 0;
    final jours = _transactions
        .map((t) => DateTime(t.date.year, t.date.month, t.date.day))
        .toSet()
        .length;
    return jours == 0 ? 0 : totalDepenses / jours;
  }

  // ================= FIRESTORE LOAD =================
  Future<void> charger() async {
    final snapshot = await transactionsRef.get();

    _transactions
      ..clear()
      ..addAll(snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        return model.Transaction.fromJson({
          ...data,
          'id': doc.id,
        });
      }));

    notifyListeners();
  }

  // ================= CRUD =================
  Future<void> ajouter(model.Transaction t) async {
    await transactionsRef.add(t.toJson());
    await charger();
    notifyListeners();
  }

  Future<void> modifier(String id, model.Transaction maj) async {
    await transactionsRef.doc(id).update(maj.toJson());
    await charger();
    notifyListeners();
  }

  Future<void> supprimer(String id) async {
    await transactionsRef.doc(id).delete();
    await charger();
    notifyListeners();
  }

  model.Transaction? parId(String id) {
    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  // ================= SETTINGS (LOCAL) =================
  void definirBudget(double b) {
    _budgetTotal = b;
    notifyListeners();
  }

  void definirNom(String n) {
    _nom = n.trim().isEmpty ? 'Utilisateur' : n.trim();
    notifyListeners();
  }

  void definirDevise(String d) {
    _devise = d;
    notifyListeners();
  }

  void definirLangue(Locale l) {
    _locale = l;
    notifyListeners();
  }

  void basculerVisibiliteBudget() {
    _budgetVisible = !_budgetVisible;
    notifyListeners();
  }

  // ================= GROUPER =================
  Map<DateTime, List<model.Transaction>> grouperParDate() {
    final map = <DateTime, List<model.Transaction>>{};

    for (final t in transactions) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      map.putIfAbsent(d, () => []).add(t);
    }

    return map;
  }

  // ================= ONBOARDING =================
  Future<void> terminerOnboarding(String nom, double budget) async {
    _nom = nom.trim().isEmpty ? 'Utilisateur' : nom.trim();
    _budgetTotal = budget;
    _premierLancement = false;
    notifyListeners();
  }

  Future<void> reinitialiser() async {
    _transactions.clear();
    _budgetTotal = 0;
    _nom = 'Utilisateur';
    _premierLancement = true;
    notifyListeners();
  }
}