import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/helpers/auto_logout_handler.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';

class LinkDocumentScreen extends StatefulWidget {
  final AttenderProfile attender;
  final VoidCallback onDocumentLinked;

  const LinkDocumentScreen({
    super.key,
    required this.attender,
    required this.onDocumentLinked,
  });

  @override
  State<LinkDocumentScreen> createState() => _LinkDocumentScreenState();
}

class _LinkDocumentScreenState extends State<LinkDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  String? _validateId(String? value) {
    if (value == null || value.isEmpty) {
      return "La cédula es obligatoria";
    } else if (!RegExp(r'^\d{10}$').hasMatch(value)) {
      return "La cédula debe tener exactamente 10 dígitos numéricos";
    }
    return null;
  }

  Future<void> _linkDocument() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final apiRepository = context.read<ApiRepository>();
      final response = await apiRepository.linkDocument(idDocument: _idController.text);

      if (!mounted) return;

      // Mostrar mensaje de éxito
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Row(children: [Text('Documento Vinculado')]),
            content: Text(
              response['message'] ??
                  'Tu cédula ha sido vinculada exitosamente. Ahora puedes continuar con tu compra.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Cerrar diálogo
                  Navigator.of(
                    context,
                  ).pop(true); // Cerrar pantalla con resultado exitoso
                  widget.onDocumentLinked(); // Notificar que se vinculó el documento
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Continuar'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      AutoLogoutHandler.handleApiError(context, e);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vincular Cédula'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Icon(Icons.badge, size: 80, color: Colors.blue),
                  const SizedBox(height: 20),
                  const Text(
                    'Vincular Cédula',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.blue.shade50,
                    child: const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            'Para completar tu compra necesitamos que vincules tu número de cédula.',
                            style: TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Esta información es requerida por nuestros proveedores de pago para procesar tu transacción de forma segura.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _idController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Número de cédula',
                      prefixIcon: Icon(Icons.badge),
                      border: OutlineInputBorder(),
                      helperText: 'Ingresa tu número de cédula sin guiones ni espacios',
                    ),
                    validator: _validateId,
                  ),
                  const SizedBox(height: 24),

                  // Link Document Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _linkDocument,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child:
                          _isLoading
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                              : const Text(
                                'Vincular Cédula',
                                style: TextStyle(fontSize: 16),
                              ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cancel Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancelar', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
