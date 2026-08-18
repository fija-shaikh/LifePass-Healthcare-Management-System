import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../providers/patient_provider.dart';

class EmergencyQrScreen extends StatefulWidget {
  const EmergencyQrScreen({super.key});

  @override
  State<EmergencyQrScreen> createState() => _EmergencyQrScreenState();
}

class _EmergencyQrScreenState extends State<EmergencyQrScreen> {
  // Give _token an initial value so it is never uninitialized.
  Future<String?>? _token;

  @override
  void initState() {
    super.initState();

    // Wait until the first frame has finished building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _startLoading();
    });
  }

  void _startLoading() {
    if (!mounted) return;

    // Start the async operation first.
    final future = _load();

    // Then update the screen with the Future.
    setState(() {
      _token = future;
    });
  }

  Future<String?> _load() async {
    final provider = context.read<PatientProvider>();

    return await provider.generateQrCode();
  }

  void _retry() {
    if (!mounted) return;

    final future = _load();

    setState(() {
      _token = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    final patientProvider = context.watch<PatientProvider>();
    final hasProfile = patientProvider.patientProfile != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency QR Code'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: !hasProfile
              ? const Text(
                  'Create your health profile before generating an emergency QR code.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                  ),
                )
              : _buildQrContent(),
        ),
      ),
    );
  }

  Widget _buildQrContent() {
    // The Future has not been created yet.
    if (_token == null) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Generating your emergency QR code...',
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return FutureBuilder<String?>(
      future: _token,
      builder: (context, snapshot) {
        // Loading
        if (snapshot.connectionState == ConnectionState.waiting ||
            snapshot.connectionState == ConnectionState.active) {
          return const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Generating your emergency QR code...',
                textAlign: TextAlign.center,
              ),
            ],
          );
        }

        // Error
        if (snapshot.hasError) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 60,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Could not generate QR code.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _retry,
                child: const Text('Try Again'),
              ),
            ],
          );
        }

        // No QR token
        if (!snapshot.hasData ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.qr_code_2,
                size: 60,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'Could not generate QR code.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _retry,
                child: const Text('Try Again'),
              ),
            ],
          );
        }

        // Successfully generated QR code
        final token = snapshot.data!;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: QrImageView(
                  data: token,
                  version: QrVersions.auto,
                  size: 240,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Show this QR code in an emergency',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'It provides securely encoded emergency access for authorised staff.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[700],
              ),
            ),
          ],
        );
      },
    );
  }
}