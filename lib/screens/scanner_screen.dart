import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../theme/app_theme.dart';
import '../utils/permission_helper.dart';
import 'result_screen.dart';

/// スキャンモード
enum ScanMode {
  qrCode,
  barcode,
}

/// スキャン画面 - カメラでQRコード/バーコードをスキャン
class ScannerScreen extends StatefulWidget {
  final ScanMode scanMode;

  const ScannerScreen({
    super.key,
    required this.scanMode,
  });

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  MobileScannerController? _controller;
  bool _hasPermission = false;
  bool _isPermissionChecked = false;
  bool _isScanning = true;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final hasPermission = await PermissionHelper.requestCameraPermission();
    setState(() {
      _hasPermission = hasPermission;
      _isPermissionChecked = true;
    });

    if (hasPermission) {
      _initializeScanner();
    }
  }

  void _initializeScanner() {
    _controller = MobileScannerController(
      formats: _getScanFormats(),
      detectionSpeed: DetectionSpeed.normal,
    );
  }

  List<BarcodeFormat> _getScanFormats() {
    if (widget.scanMode == ScanMode.qrCode) {
      return [BarcodeFormat.qrCode];
    } else {
      return [
        BarcodeFormat.ean8,
        BarcodeFormat.ean13,
        BarcodeFormat.code128,
        BarcodeFormat.code39,
        BarcodeFormat.code93,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
      ];
    }
  }

  String get _screenTitle {
    return widget.scanMode == ScanMode.qrCode ? 'QRコードスキャン' : 'バーコードスキャン';
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() {
      _isScanning = false;
    });

    // 結果画面へ遷移
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          scanResult: barcode!.rawValue!,
          scanType: widget.scanMode == ScanMode.qrCode ? 'QRコード' : 'バーコード',
          barcodeFormat: barcode.format.name,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        actions: [
          if (_hasPermission && _controller != null)
            IconButton(
              icon: const Icon(Icons.flash_on),
              onPressed: () => _controller?.toggleTorch(),
              tooltip: 'フラッシュ切替',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // 権限チェック中
    if (!_isPermissionChecked) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // 権限がない場合
    if (!_hasPermission) {
      return _buildPermissionDenied();
    }

    // スキャナー表示
    return Stack(
      children: [
        // カメラプレビュー
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
        ),
        // スキャン枠オーバーレイ
        _buildScanOverlay(),
        // ガイドテキスト
        _buildGuideText(),
      ],
    );
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 80,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 24),
            Text(
              'カメラへのアクセスが必要です',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'スキャン機能を使用するには、設定からカメラへのアクセスを許可してください。',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                await PermissionHelper.openSettings();
              },
              child: const Text('設定を開く'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanOverlay() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scanAreaSize = constraints.maxWidth * 0.7;
        final isQrCode = widget.scanMode == ScanMode.qrCode;
        final scanAreaHeight = isQrCode ? scanAreaSize : scanAreaSize * 0.4;

        return Stack(
          children: [
            // 暗いオーバーレイ
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.black.withValues(alpha: 0.5),
                BlendMode.srcOut,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.transparent,
                      backgroundBlendMode: BlendMode.dstOut,
                    ),
                  ),
                  Center(
                    child: Container(
                      width: scanAreaSize,
                      height: scanAreaHeight,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // スキャン枠
            Center(
              child: Container(
                width: scanAreaSize,
                height: scanAreaHeight,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.accentColor,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGuideText() {
    final guideText = widget.scanMode == ScanMode.qrCode
        ? 'QRコードを枠内に合わせてください'
        : 'バーコードを枠内に合わせてください';

    return Positioned(
      left: 0,
      right: 0,
      bottom: 100,
      child: Text(
        guideText,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          shadows: [
            Shadow(
              blurRadius: 4,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
  }
}
