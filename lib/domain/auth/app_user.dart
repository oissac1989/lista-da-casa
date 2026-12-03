/// Pessoa logada no app. Domínio puro: não conhece o Firebase.
class AppUser {
  const AppUser({required this.uid, this.nome, this.email, this.fotoUrl});

  /// Identificador estável da conta (o `uid` do Firebase Auth).
  final String uid;
  final String? nome;
  final String? email;
  final String? fotoUrl;

  /// Como chamar a pessoa na tela: o primeiro nome, o e-mail ou "você".
  String get primeiroNome {
    final n = nome?.trim() ?? '';
    if (n.isNotEmpty) return n.split(RegExp(r'\s+')).first;
    final e = email?.trim() ?? '';
    if (e.isNotEmpty) return e.split('@').first;
    return 'você';
  }

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.uid == uid &&
      other.nome == nome &&
      other.email == email &&
      other.fotoUrl == fotoUrl;

  @override
  int get hashCode => Object.hash(uid, nome, email, fotoUrl);

  @override
  String toString() => 'AppUser($uid)';
}
