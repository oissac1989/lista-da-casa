import 'package:lista_da_casa/domain/house/house_failure.dart';

/// Texto para a tela, sem jargão e dizendo o que fazer.
String houseMessage(Object error) => switch (error) {
  HouseOffline() => 'Sem internet. Conecte-se e tente de novo.',
  InvalidInvite() =>
    'Esse convite não vale. Confira o código ou peça um novo para quem '
        'convidou.',
  HouseChanged() =>
    'A casa mudou agora há pouco. Confira os membros e tente '
        'de novo.',
  _ => 'Não deu certo agora. Tente de novo.',
};
