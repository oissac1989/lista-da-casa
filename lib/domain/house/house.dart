/// Convite ativo de uma casa.
class Invite {
  const Invite({required this.codigo, required this.expiraEm});

  final String codigo;
  final DateTime expiraEm;

  bool validoEm(DateTime agora) => agora.isBefore(expiraEm);
}

class Member {
  const Member({required this.uid, required this.nome, this.entrouEm});

  final String uid;
  final String nome;

  /// Nulo enquanto o servidor não confirmou a entrada (criada sem internet).
  final DateTime? entrouEm;

  /// Por `runes`: cortar por posição partiria um emoji ao meio.
  String get inicial => nome.trim().isEmpty
      ? '?'
      : String.fromCharCode(nome.trim().runes.first).toUpperCase();
}

/// A casa: quem participa e o convite ativo. Domínio puro.
class House {
  const House({
    required this.id,
    required this.nome,
    required this.donoUid,
    required this.membros,
    this.convite,
  });

  static const maxNameLength = 40;

  final String id;
  final String nome;
  final String donoUid;
  final List<Member> membros;
  final Invite? convite;

  bool isOwner(String uid) => uid == donoUid;

  /// Quem pode receber a posse quando [uid] sai.
  List<Member> others(String uid) => [
    for (final m in membros)
      if (m.uid != uid) m,
  ];

  /// Dono primeiro, depois por ordem de entrada; quem ainda não tem data
  /// (esperando o servidor) vai para o fim.
  static List<Member> sortMembers(Iterable<Member> members, String donoUid) {
    final far = DateTime.utc(9999);
    return members.toList()..sort((a, b) {
      if (a.uid == donoUid) return -1;
      if (b.uid == donoUid) return 1;
      return (a.entrouEm ?? far).compareTo(b.entrouEm ?? far);
    });
  }
}

/// O que o app sabe sobre a casa de quem está logado.
sealed class HouseState {
  const HouseState();
}

/// Cache vazio e o servidor ainda não respondeu: não dá para afirmar que a
/// pessoa não tem casa.
final class HouseUnknown extends HouseState {
  const HouseUnknown();
}

final class NoHouse extends HouseState {
  const NoHouse();
}

final class InHouse extends HouseState {
  const InHouse(this.house);
  final House house;
}
