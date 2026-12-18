import 'package:keeptrack/src/features/user/domain/performance.dart';
import 'package:keeptrack/src/features/user/domain/voiture_performance.dart';

import '../../voiture/domain/voiture.dart';
import 'objectif.dart';

class User {
  final String? id;
  final String? name;
  final String? at;
  final String? banner;
  final String? pfp;
  final List<Performance> performances;
  final List<Objectif> objectifs;

  User({
    required this.id,
    required this.name,
    required this.at,
    required this.performances,
    this.banner,
    this.pfp,
    this.objectifs = const [],
  });

  User copyWith({
    String? id,
    String? name,
    String? banner,
    String? pfp,
    List<Performance>? performances,
    List<Objectif>? objectifs,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      banner: banner ?? this.banner,
      at: at ?? at,
      pfp: pfp ?? this.pfp,
      performances: performances ?? this.performances,
      objectifs: objectifs ?? this.objectifs,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final id = json['_id'];
    if (id != null && id is! String?) {
      throw FormatException(
        "Le Json est invalide : id doit être de type String dans $json",
      );
    }

    final name = json['name'];
    if (name == null || name is! String) {
      throw FormatException(
        "Le Json est invalide : name doit être de type String dans $json",
      );
    }

    final banner = json['banner'];
    if (banner == null || banner is! String) {
      throw FormatException(
        "Le Json est invalide : banner doit être de type String dans $json",
      );
    }

    final at = json['at'];
    if (at == null || at is! String) {
      throw FormatException(
        "Le Json est invalide : at doit être de type String dans $json",
      );
    }

    final pfp = json['pfp'];
    if (pfp == null || pfp is! String) {
      throw FormatException(
        "Le Json est invalide : pfp doit être de type String dans $json",
      );
    }

    final performances = json['performances'];
    if (performances == null || performances is! List) {
      throw FormatException(
        "Le Json est invalide : performances doit être de type List dans $json",
      );
    }

    final objectifs = json['objectifs'] as List?;

    return User(
      id: id as String?,
      name: name as String?,
      banner: banner as String?,
      at: at as String?,
      pfp: pfp as String?,
      performances: performances
          .cast<Map<String, dynamic>>()
          .map((performanceData) => Performance.fromJson(performanceData))
          .toList(),
      objectifs: objectifs != null
          ? objectifs
                .cast<Map<String, dynamic>>()
                .map((objectifData) => Objectif.fromJson(objectifData))
                .toList()
          : <Objectif>[],
    );
  }

  double get nbreHeursJouees {
    int totalMs = 0;

    for (final performance in performances) {
      for (final voiturePerf in performance.voitures) {
        for (final tour in voiturePerf.temps) {
          totalMs += voiturePerf.tempsEnMs(tour);
        }
      }
    }

    return totalMs / 3600000;
  }

  int nbreToursVoiture(Voiture voiturePref) {
    int totalTours = 0;

    for (final performance in performances) {
      for (final voiturePerf in performance.voitures) {
        if (voiturePerf.voiture.name == voiturePref.name) {
          totalTours += voiturePerf.temps.length;
        }
      }
    }

    return totalTours;
  }

  Objectif? get objectifPrioritaire {
    if (objectifs.isEmpty) {
      return null;
    }
    for (final objectif in objectifs) {
      if (objectif.estPrioritaire) {
        return objectif;
      }
    }
    return objectifs.first;
  }

  List<Objectif> get objectifsSecondaires {
    final prioritaire = objectifPrioritaire;
    if (prioritaire == null) {
      return const [];
    }
    return objectifs
        .where((objectif) => !identical(objectif, prioritaire))
        .toList();
  }

  VoiturePerformance? trouverVoiturePerformance(Objectif objectif) {
    final nomCircuit = objectif.circuit?.name;
    final nomVoiture = objectif.voiture?.name;
    if (nomCircuit == null || nomVoiture == null) {
      return null;
    }
    for (final performance in performances) {
      if (performance.circuit.name == nomCircuit) {
        for (final voiturePerf in performance.voitures) {
          if (voiturePerf.voiture.name == nomVoiture) {
            return voiturePerf;
          }
        }
      }
    }
    return null;
  }

  int nbreToursCircuit(String nomCircuit) {
    int total = 0;
    for (final performance in performances) {
      if (performance.circuit.name == nomCircuit) {
        for (final voiturePerf in performance.voitures) {
          total += voiturePerf.temps.length;
        }
      }
    }
    return total;
  }

  int nbreVoituresCategorie(String? categorie) {
    final nomsDistincts = <String>{};
    final cible = categorie?.toLowerCase();
    for (final performance in performances) {
      for (final voiturePerf in performance.voitures) {
        final nom = voiturePerf.voiture.name;
        final classe = voiturePerf.voiture.classCar?.toLowerCase();
        if (nom != null && (cible == null || classe == cible)) {
          nomsDistincts.add(nom);
        }
      }
    }
    return nomsDistincts.length;
  }

  int valeurActuelleObjectif(Objectif objectif) {
    switch (objectif.type) {
      case TypeObjectif.tours:
        final nomCircuit = objectif.circuit?.name;
        return nomCircuit != null ? nbreToursCircuit(nomCircuit) : 0;
      case TypeObjectif.voitures:
        return nbreVoituresCategorie(objectif.categorieVoiture);
      case TypeObjectif.chrono:
        return 0;
    }
  }

  double progressionObjectif(Objectif objectif) {
    if (objectif.type == TypeObjectif.chrono) {
      final voiturePerf = trouverVoiturePerformance(objectif);
      if (voiturePerf == null) {
        return 0.0;
      }
      return voiturePerf.progressionObjectif(
        objectif,
        voiturePerf.meilleurTemps,
      );
    }

    final cible = objectif.valeurCible;
    if (cible == null || cible <= 0) {
      return 0.0;
    }
    return (valeurActuelleObjectif(objectif) / cible).clamp(0.0, 1.0);
  }
}
