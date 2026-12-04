import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';

/// Documento de `households` → domínio. Campo faltando ou com tipo errado
/// vira um valor neutro: a tela não pode quebrar por um documento estranho.
House houseFromMap(String id, Map<String, dynamic> data) {
  final donoUid = _string(data['donoUid']);
  final perfis = _map(data['perfis']);
  final convite = _map(data['convite']);
  final codigo = convite['codigo'];
  final expiraEm = convite['expiraEm'];
  final uids = data['membros'];

  return House(
    id: id,
    nome: _string(data['nome']),
    donoUid: donoUid,
    membros: House.sortMembers([
      if (uids is List)
        for (final uid in uids.whereType<String>())
          Member(
            uid: uid,
            nome: _string(_map(perfis[uid])['nome']),
            entrouEm: _date(_map(perfis[uid])['entrouEm']),
          ),
    ], donoUid),
    convite: codigo is String && expiraEm is Timestamp
        ? Invite(codigo: codigo, expiraEm: expiraEm.toDate())
        : null,
  );
}

/// Nome gravado no perfil da casa, dentro do limite da regra (60).
String profileName(AppUser user) {
  final full = user.nome?.trim() ?? '';
  final name = full.isEmpty ? user.primeiroNome : full;
  return String.fromCharCodes(name.runes.take(60)).trim();
}

HouseFailure houseFailureFor(
  String code,
  String? message, {
  HouseFailure? onDenied,
}) => switch (code) {
  'unavailable' || 'deadline-exceeded' => const HouseOffline(),
  'permission-denied' || 'not-found' when onDenied != null => onDenied,
  _ => HouseActionFailed('$code: $message'),
};

String _string(Object? value) => value is String ? value : '';

Map<String, dynamic> _map(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : const {};

DateTime? _date(Object? value) => value is Timestamp ? value.toDate() : null;
