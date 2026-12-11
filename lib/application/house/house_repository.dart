import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house.dart';

/// A casa de quem está logado (ADR 0008). Menos [createHouse], as ações
/// exigem internet e lançam `HouseFailure`.
abstract interface class HouseRepository {
  /// A casa de [uid] e cada mudança nela. Funciona com o cache.
  Stream<HouseState> watchMyHouse(String uid);

  /// Grava no aparelho na hora; o Future só completa quando o servidor
  /// confirmar (sem internet, pode demorar). Não bloqueie a tela nele.
  Future<void> createHouse({required String nome, required AppUser owner});

  /// [code] já normalizado por `InviteCode.tryParse`.
  Future<void> joinHouse({required String code, required AppUser user});

  /// Gera um código novo; o anterior deixa de valer.
  Future<void> renewInvite(String houseId);

  Future<void> revokeInvite(String houseId);

  /// Só o dono. Também cancela o convite ativo.
  Future<void> removeMember({required String houseId, required String uid});

  /// Se [uid] é o dono e há outras pessoas, [newOwnerUid] é obrigatório.
  /// Se é a única pessoa, a casa é fechada (ADR 0009), mas só com [deleteIfAlone];
  /// se a casa mudou desde a confirmação, lança `HouseChanged`.
  Future<void> leaveHouse({
    required String houseId,
    required String uid,
    String? newOwnerUid,
    bool deleteIfAlone,
  });
}

/// Envia um texto por outro app (WhatsApp, e-mail…).
abstract interface class InviteSharer {
  Future<void> share(String text);
}

/// Ligados em `main.dart` (ou no teste) com `overrideWithValue`.
final houseRepositoryProvider = Provider<HouseRepository>(
  (ref) => throw UnimplementedError(
    'houseRepositoryProvider não foi ligado: faça o override em main.dart.',
  ),
);

final inviteSharerProvider = Provider<InviteSharer>(
  (ref) => throw UnimplementedError(
    'inviteSharerProvider não foi ligado: faça o override em main.dart.',
  ),
);

/// Escuta só enquanto alguma tela usa (ADR 0004). Sem repetição automática:
/// quem decide tentar de novo é a pessoa.
final myHouseProvider = StreamProvider.autoDispose.family<HouseState, String>(
  (ref, uid) => ref.watch(houseRepositoryProvider).watchMyHouse(uid),
  retry: (_, _) => null,
);
