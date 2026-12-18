import 'package:keeptrack/src/features/circuit/domain/circuit.dart';
import 'package:keeptrack/src/features/voiture/domain/voiture.dart';

enum TypeObjectif { chrono, tours, voitures }

class Objectif {
  const Objectif({
    this.type = TypeObjectif.chrono,
    this.titre,
    this.estPrioritaire = false,
    this.circuit,
    this.voiture,
    this.tempsCible,
    this.tempsDepart,
    this.valeurCible,
    this.categorieVoiture,
  });

  final TypeObjectif type;
  final String? titre;
  final bool estPrioritaire;
  final Circuit? circuit;
  final Voiture? voiture;
  final String? tempsCible;
  final String? tempsDepart;
  final int? valeurCible;
  final String? categorieVoiture;

  String get libelle {
    if (titre != null && titre!.isNotEmpty) {
      return titre!;
    }
    if (type == TypeObjectif.chrono &&
        tempsCible != null &&
        circuit?.name != null) {
      return "Passer sous $tempsCible à ${circuit!.name}";
    }
    return "Objectif";
  }

  static TypeObjectif _parseType(dynamic valeur) {
    switch (valeur) {
      case 'tours':
        return TypeObjectif.tours;
      case 'voitures':
        return TypeObjectif.voitures;
      default:
        return TypeObjectif.chrono;
    }
  }

  factory Objectif.fromJson(Map<String, dynamic> json) {
    final circuitJson = json['circuit'];
    final voitureJson = json['voiture'];

    return Objectif(
      type: _parseType(json['type']),
      titre: json['titre'] as String?,
      estPrioritaire: (json['estPrioritaire'] as bool?) ?? false,
      circuit: circuitJson is Map<String, dynamic>
          ? Circuit.fromJson(circuitJson)
          : null,
      voiture: voitureJson is Map<String, dynamic>
          ? Voiture.fromJson(voitureJson)
          : null,
      tempsCible: json['tempsCible'] as String?,
      tempsDepart: json['tempsDepart'] as String?,
      valeurCible: (json['valeurCible'] as num?)?.toInt(),
      categorieVoiture: json['categorieVoiture'] as String?,
    );
  }
}
