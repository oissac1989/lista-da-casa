import 'package:lista_da_casa/application/house/house_repository.dart';
import 'package:share_plus/share_plus.dart';

/// Abre o "Compartilhar" do Android.
class SharePlusInviteSharer implements InviteSharer {
  const SharePlusInviteSharer();

  @override
  Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }
}
