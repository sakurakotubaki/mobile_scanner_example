import 'package:flutter/material.dart';
import '../widgets/scan_button.dart';
import 'scanner_screen.dart';

/// ホーム画面 - QRコードとバーコードのスキャンボタンを表示
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('スキャナー'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              // 説明テキスト
              Text(
                'スキャンタイプを選択',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'QRコードまたはバーコードをスキャンします',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              // QRコードボタン
              ScanButton(
                title: 'QRコード',
                subtitle: 'QRコードをカメラでスキャン',
                icon: Icons.qr_code_scanner,
                onTap: () => _navigateToScanner(context, ScanMode.qrCode),
              ),
              const SizedBox(height: 16),
              // バーコードボタン
              ScanButton(
                title: 'バーコード',
                subtitle: '商品バーコードをカメラでスキャン',
                icon: Icons.barcode_reader,
                onTap: () => _navigateToScanner(context, ScanMode.barcode),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToScanner(BuildContext context, ScanMode mode) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScannerScreen(scanMode: mode),
      ),
    );
  }
}
