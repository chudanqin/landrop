import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class SendPage extends StatefulWidget {

  final String? initialPath;

  final String? mimeType;

  const SendPage({super.key, this.initialPath, this.mimeType});

  @override
  State<SendPage> createState() => _SendPageState();

}

class _SendPageState extends State<SendPage> {

  HttpServer? _server;

  String? _url;

  File? _file;

  // bool get _isReady => _file != null && _url != null;

  @override
  void dispose() {
    _server?.close(force: true);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _startServer();
    String? path = widget.initialPath;
    if (path != null) {
      setState(() {
        _file = File(path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send over LAN')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(
              onPressed: _pickAndShare,
              child: const Text('Pick file and share'),
            ),
            const SizedBox(height: 24),
            if (_url != null && _file != null) ...[
              Text('File: ${_file!.path}', textAlign: TextAlign.left),
              const SizedBox(height: 8),
              Text(
                'Receiver should open this URL in the app:',
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 8),
              SelectableText(_url!),
              const SizedBox(height: 16),
              QrImageView(data: _url!, size: 200),
              const SizedBox(height: 8),
              const Text('Or scan this QR code'),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndShare() async {
    final result = await FilePicker.platform.pickFiles(
      withData: false,
      allowMultiple: true,
    );
    if (result == null || result.files.single.path == null) return;
    setState(() {
      _file = File(result.files.single.path!);
    });
  }

  Future<void> _startServer() async {
    // Bind to any free port on IPv4
    final server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    _server = server;
    final token = _randomToken(8);
    final port = server.port;
    final ip = await _findWifiIp() ?? '0.0.0.0';
    final mimeType = widget.mimeType;
    server.listen((HttpRequest request) async {
      if (_file != null &&
          await _file!.exists() &&
          request.method == 'GET' &&
          request.uri.path == '/file/$token') {
        final file = _file!;
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = (mimeType == null || mimeType.isEmpty) ? ContentType.binary : ContentType.parse(mimeType)
          ..headers.set(
            'content-disposition',
            'attachment; filename="${Uri.encodeComponent(file.uri.pathSegments.last)}"',
          )
          ..headers.set('X-Original-Charset', 'utf-8')
          ..headers.set(HttpHeaders.contentLengthHeader, await file.length());
        await file.openRead().pipe(request.response);
      } else {
        request.response
          ..statusCode = HttpStatus.notFound
          ..write('Not found');
        await request.response.close();
      }
    });

    setState(() {
      _url = 'http://$ip:$port/file/$token';
    });
  }

  Future<String?> _findWifiIp() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    for (final iface in interfaces) {
      for (final addr in iface.addresses) {
        // crude filter: skip link-local etc.
        if (addr.address.startsWith('192.') ||
            addr.address.startsWith('10.') ||
            addr.address.startsWith('172.')) {
          return addr.address;
        }
      }
    }
    return null;
  }

  String _randomToken(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random.secure();
    return List.generate(
      length,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();
  }
}
