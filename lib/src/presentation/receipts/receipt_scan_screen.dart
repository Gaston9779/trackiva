import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trackiva/src/application/ocr/receipt_ocr_service.dart';

class ReceiptScanScreen extends StatefulWidget {
  const ReceiptScanScreen({super.key});

  @override
  State<ReceiptScanScreen> createState() => _ReceiptScanScreenState();
}

class _ReceiptScanScreenState extends State<ReceiptScanScreen> {
  final _picker = ImagePicker();
  final _ocrService = ReceiptOcrService();

  XFile? _image;
  ReceiptOcrResult? _result;
  String? _error;
  var _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scansione scontrino')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foto scontrino',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(_image?.name ?? 'Nessuna immagine selezionata'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isLoading ? null : _pickFromCamera,
                            icon: const Icon(Icons.photo_camera_rounded),
                            label: const Text('Camera'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _pickFromGallery,
                            icon: const Icon(Icons.photo_library_rounded),
                            label: const Text('Galleria'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null) _ErrorBox(message: _error!),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_result != null) _OcrResultCard(result: _result!),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _image == null || _isLoading ? null : _runOcr,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Estrai dati con GPT'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromCamera() async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (image != null) setState(() => _image = image);
  }

  Future<void> _pickFromGallery() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (image != null) setState(() => _image = image);
  }

  Future<void> _runOcr() async {
    final image = _image;
    if (image == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await _ocrService.extract(image);
      setState(() => _result = result);
    } on Object catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _OcrResultCard extends StatelessWidget {
  const _OcrResultCard({required this.result});

  final ReceiptOcrResult result;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dati estratti',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _Row(label: 'Merchant', value: result.merchantName ?? '-'),
            _Row(label: 'Data', value: result.date ?? '-'),
            _Row(label: 'Ora', value: result.time ?? '-'),
            _Row(
              label: 'Importo',
              value: result.totalAmount == null
                  ? '-'
                  : '€ ${result.totalAmount!.toStringAsFixed(2)}',
            ),
            _Row(label: 'P.IVA', value: result.vatNumber ?? '-'),
            _Row(label: 'Categoria', value: result.category),
            _Row(label: 'Pagamento', value: result.paymentMethod),
            _Row(
              label: 'Confidence',
              value: '${(result.confidence * 100).round()}%',
            ),
            if (result.warnings.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Warning: ${result.warnings.join(', ')}'),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(message, style: TextStyle(color: color.onErrorContainer)),
      ),
    );
  }
}
