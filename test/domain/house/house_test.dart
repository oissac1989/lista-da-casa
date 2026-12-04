import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lista_da_casa/domain/house/house.dart';
import 'package:lista_da_casa/domain/house/invite_code.dart';

void main() {
  group('InviteCode', () {
    test('gera 8 caracteres do alfabeto sem letras parecidas', () {
      final random = Random(1);
      for (var i = 0; i < 200; i++) {
        final code = InviteCode.generate(random);
        expect(InviteCode.tryParse(code), code);
        expect(code, isNot(matches(RegExp('[01OIL]'))));
      }
    });

    test('aceita minúsculas, espaços e hífen', () {
      expect(InviteCode.tryParse(' kx7m-42pq '), 'KX7M42PQ');
      expect(InviteCode.tryParse('KX7M 42PQ'), 'KX7M42PQ');
    });

    test('recusa tamanho errado e caractere fora do alfabeto', () {
      expect(InviteCode.tryParse(''), isNull);
      expect(InviteCode.tryParse('KX7M42P'), isNull);
      expect(InviteCode.tryParse('KX7M42PQR'), isNull);
      expect(InviteCode.tryParse('KX7M42P0'), isNull);
      expect(InviteCode.tryParse('https://exemplo.test'), isNull);
    });

    test('mostra em dois blocos', () {
      expect(InviteCode.format('KX7M42PQ'), 'KX7M-42PQ');
    });

    test('o alfabeto é o mesmo das Security Rules', () {
      final rules = RegExp(r'^[A-HJKMNP-Z2-9]$');
      for (var c = 33; c < 127; c++) {
        final char = String.fromCharCode(c);
        expect(
          rules.hasMatch(char),
          InviteCode.alphabet.contains(char),
          reason: char,
        );
      }
    });
  });

  group('House', () {
    test('convite vale só antes de vencer', () {
      final invite = Invite(codigo: 'x', expiraEm: DateTime(2026, 1, 10));
      expect(invite.validoEm(DateTime(2026, 1, 9)), isTrue);
      expect(invite.validoEm(DateTime(2026, 1, 10)), isFalse);
    });

    test('ordena: dono, por entrada, e sem data por último', () {
      final sorted = House.sortMembers([
        const Member(uid: 'pendente', nome: 'P'),
        Member(uid: 'novo', nome: 'N', entrouEm: DateTime(2026, 3)),
        Member(uid: 'dono', nome: 'D', entrouEm: DateTime(2026, 5)),
        Member(uid: 'antigo', nome: 'A', entrouEm: DateTime(2026)),
      ], 'dono');
      expect(sorted.map((m) => m.uid), ['dono', 'antigo', 'novo', 'pendente']);
    });

    test('inicial do membro, mesmo sem nome', () {
      expect(const Member(uid: 'a', nome: ' beto').inicial, 'B');
      expect(const Member(uid: 'a', nome: '').inicial, '?');
      expect(const Member(uid: 'a', nome: '🌸 Ana').inicial, '🌸');
    });
  });
}
