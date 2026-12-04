import 'package:flutter/material.dart';
import 'package:lista_da_casa/domain/house/invite_code.dart';
import 'package:lista_da_casa/presentation/theme/app_theme.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Lê o QR code do convite e devolve o código (já normalizado) ao fechar.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  bool _done = false;

  void _onDetect(BarcodeCapture capture) {
    // Voltando, a câmera ainda pode ler: um `pop` aqui fecharia a tela errada.
    if (_done || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    for (final barcode in capture.barcodes) {
      final code = InviteCode.tryParse(barcode.rawValue ?? '');
      if (code == null) continue;
      _done = true;
      Navigator.of(context).pop(code);
      return;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ler QR code')),
    body: SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(AppTheme.pagePadding),
            child: Text('Aponte a câmera para o QR code do convite.'),
          ),
          Expanded(
            child: MobileScanner(
              onDetect: _onDetect,
              errorBuilder: (context, error) => Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.pagePadding),
                  child: Text(
                    error.errorCode == MobileScannerErrorCode.permissionDenied
                        ? 'O app não pode usar a câmera. Libere nas '
                              'configurações do celular ou volte e digite o '
                              'código.'
                        : 'A câmera não abriu. Volte e digite o código.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
