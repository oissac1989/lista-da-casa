import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/auth/app_user.dart';
import 'package:lista_da_casa/domain/house/house_failure.dart';
import 'package:lista_da_casa/infrastructure/house/house_mapper.dart';

void main() {
  test('lê a casa completa', () {
    final joined = Timestamp.fromDate(DateTime(2026, 10, 12));
    final house = houseFromMap('c1', {
      'nome': 'Nossa casa',
      'donoUid': 'a',
      'membros': ['b', 'a'],
      'perfis': {
        'a': {'nome': 'Ana', 'entrouEm': joined},
        'b': {'nome': 'Beto', 'entrouEm': null},
      },
      'convite': {'codigo': 'KX7M42PQ', 'expiraEm': joined},
    });

    expect(house.nome, 'Nossa casa');
    expect(house.membros.map((m) => m.nome), ['Ana', 'Beto']);
    expect(house.membros.last.entrouEm, isNull);
    expect(house.convite?.codigo, 'KX7M42PQ');
  });

  test('documento estranho não quebra', () {
    final house = houseFromMap('c1', {
      'nome': 3,
      'membros': ['a', 7],
      'perfis': 'x',
      'convite': {'codigo': 'KX7M42PQ'},
    });

    expect(house.nome, '');
    expect(house.membros.single.uid, 'a');
    expect(house.convite, isNull);
  });

  test('nome do perfil cabe no limite da regra', () {
    expect(profileName(AppUser(uid: 'a', nome: 'x' * 90)), 'x' * 60);
    expect(profileName(const AppUser(uid: 'a')), 'você');
  });

  test('traduz os códigos do Firestore', () {
    expect(houseFailureFor('unavailable', null), isA<HouseOffline>());
    expect(
      houseFailureFor('permission-denied', null),
      isA<HouseActionFailed>(),
    );
    expect(
      houseFailureFor(
        'permission-denied',
        null,
        onDenied: const InvalidInvite(),
      ),
      isA<InvalidInvite>(),
    );
  });
}
