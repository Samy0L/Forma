import 'package:flutter/foundation.dart';

import 'community.dart';

/// Starea unei cereri de grup. Cele retrase nu mai apar (serverul nu le trimite).
enum GroupRequestStatus { pending, approved, rejected }

/// O cerere de grup a utilizatorului, pentru zona din profil.
@immutable
class GroupRequest {
  const GroupRequest({
    required this.id,
    required this.status,
    required this.wantsModerator,
    required this.createdAt,
    this.decidedAt,
    this.reason,
    this.seen = false,
  });

  final String id;
  final GroupRequestStatus status;

  /// „Vreau să fiu moderator local”.
  final bool wantsModerator;
  final DateTime createdAt;

  /// Când a răspuns adminul.
  final DateTime? decidedAt;

  /// Motivul respingerii, scris de admin.
  final String? reason;

  /// Utilizatorul a văzut răspunsul.
  final bool seen;

  bool get answered => status != GroupRequestStatus.pending;

  @override
  bool operator ==(Object other) =>
      other is GroupRequest &&
      other.id == id &&
      other.status == status &&
      other.wantsModerator == wantsModerator &&
      other.createdAt == createdAt &&
      other.decidedAt == decidedAt &&
      other.reason == reason &&
      other.seen == seen;

  @override
  int get hashCode => Object.hash(id, status, wantsModerator, createdAt, decidedAt, reason, seen);
}

/// Ce arată Comunitatea pentru o zonă fără grupuri.
enum GroupRequestStep {
  /// Nicio cerere în așteptare: `CerereGrup`, cu „Cere grupul”.
  canRequest,

  /// Cererea mea așteaptă răspunsul: `CerereTrimisa`.
  mine,

  /// Altcineva a cerut deja grupul: „În curs de aprobare”, fără buton.
  someoneElse,
}

/// Starea zonei din profil, așa cum o dă serverul (`my_group_request`).
@immutable
class GroupRequestState {
  const GroupRequestState({
    required this.hasGroups,
    required this.pendingByOther,
    this.mine,
    this.otherAnswer,
    this.otherArea,
  });

  /// Fără server sau cu grupuri: nimic de cerut.
  static const GroupRequestState none = GroupRequestState(hasGroups: true, pendingByOther: false);

  /// Cât timp rămâne cardul cu motivul respingerii deasupra lui `CerereGrup`.
  static const Duration rejectionShown = Duration(days: 30);

  final bool hasGroups;
  final bool pendingByOther;

  /// Cererea mea cea mai nouă pentru zonă.
  final GroupRequest? mine;

  /// Răspunsul nevăzut la o cerere pentru altă zonă decât „Acasă” (A doua comunitate), cu zona ei.
  final GroupRequest? otherAnswer;
  final CommunityZone? otherArea;

  GroupRequestStep get step {
    if (mine?.status == GroupRequestStatus.pending) return GroupRequestStep.mine;
    return pendingByOther ? GroupRequestStep.someoneElse : GroupRequestStep.canRequest;
  }

  /// Un răspuns (aprobare sau respingere) pe care utilizatorul nu l-a văzut: punctul de pe tab și
  /// foaia de la deschiderea Comunității.
  GroupRequest? get unseenAnswer {
    final request = mine;
    return request != null && request.answered && !request.seen ? request : null;
  }

  /// Respingerea mea recentă: cardul cu motivul, deasupra lui `CerereGrup`.
  GroupRequest? recentRejection(DateTime now) {
    final request = mine;
    final decided = request?.decidedAt;
    if (request == null || request.status != GroupRequestStatus.rejected || decided == null) return null;
    return now.difference(decided) < rejectionShown ? request : null;
  }

  @override
  bool operator ==(Object other) =>
      other is GroupRequestState &&
      other.hasGroups == hasGroups &&
      other.pendingByOther == pendingByOther &&
      other.mine == mine &&
      other.otherAnswer == otherAnswer &&
      other.otherArea == otherArea;

  @override
  int get hashCode => Object.hash(hasGroups, pendingByOther, mine, otherAnswer, otherArea);
}

/// De ce nu s-a putut trimite sau retrage o cerere.
enum GroupRequestFailure {
  /// Altcineva a cerut deja grupul între timp.
  pending,

  /// Zona are deja grupuri.
  groupExists,

  /// După o respingere, încă o cerere abia după 7 zile ([GroupRequestException.retryAt]).
  tooSoon,

  /// Prea multe cereri în 24 de ore.
  limit,

  /// Fără internet.
  network,

  /// Alt refuz al serverului.
  rejected,
}

class GroupRequestException implements Exception {
  const GroupRequestException(this.failure, [this.retryAt]);

  final GroupRequestFailure failure;
  final DateTime? retryAt;

  @override
  String toString() => 'GroupRequestException($failure)';
}
