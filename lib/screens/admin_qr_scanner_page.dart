import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../bloc/qr_validation/qr_validation_bloc.dart';
import '../bloc/qr_validation/qr_validation_event.dart';
import '../bloc/qr_validation/qr_validation_state.dart';

class QrScannerPage extends StatelessWidget {
  const QrScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => QrValidationBloc(), child: const QrScannerView());
  }
}

class QrScannerView extends StatefulWidget {
  const QrScannerView({super.key});

  @override
  State<QrScannerView> createState() => _QrScannerViewState();
}

class _QrScannerViewState extends State<QrScannerView> {
  final MobileScannerController scannerController = MobileScannerController();
  final AudioPlayer player = AudioPlayer();
  bool isProcessing = false;

  void resetScanner() {
    setState(() {
      isProcessing = false;
    });
    context.read<QrValidationBloc>().add(ResetQrValidation());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Escáner de Tickets")),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: MobileScanner(
              controller: scannerController,
              onDetect: (barcodeCapture) {
                if (isProcessing) return;
                setState(() => isProcessing = true);

                final List<Barcode> barcodes = barcodeCapture.barcodes;
                if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                  player.play(AssetSource("sounds/scan.mp3"));
                  String qrData = barcodes.first.rawValue!;
                  List<String> ids = qrData.split('^');

                  if (ids.length == 2) {
                    context.read<QrValidationBloc>().add(ValidateQrCode(ids[0], ids[1]));
                  } else {
                    context.read<QrValidationBloc>().add(ErrorQrValidation());
                  }
                }
              },
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BlocBuilder<QrValidationBloc, QrValidationState>(
                  builder: (context, state) {
                    if (state is QrValidationLoading) {
                      return _buildMessage("⏳ Validando ticket...", Colors.blue);
                    } else if (state is QrValidationSuccess) {
                      return _buildMessage("🎟️ Ticket Válido", Colors.green);
                    } else if (state is QrValidationAlreadyRead) {
                      return _buildMessage("⚠️ Este ticket ya fue leído", Colors.orange);
                    } else if (state is QrValidationFailure) {
                      return _buildMessage("❌ Este ticket no es válido", Colors.red);
                    }
                    return _buildMessage("Escanea un ticket", Colors.grey);
                  },
                ),
                const SizedBox(height: 15),
                ElevatedButton.icon(
                  onPressed: resetScanner,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text(
                    "Escanear nuevamente",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    backgroundColor: Colors.blue, // Color de fondo del botón
                    foregroundColor: Colors.white, // Color del texto e ícono
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
