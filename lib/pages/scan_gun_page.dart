import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class ScanGunPage extends StatefulWidget {
  final String uuid; // 从二维码里解出来的 UUID

  const ScanGunPage({super.key, required this.uuid});

  @override
  State<ScanGunPage> createState() => _ScanGunPageState();
}

class _ScanGunPageState extends State<ScanGunPage> {
  WebSocketChannel? _channel;
  bool _isConnected = false;
  List<String> _history = []; // 扫码历史

  @override
  void initState() {
    super.initState();
    _connectWs();
  }

  void _connectWs() {
    // 连接到同一个 UUID 频道
    // 注意：Android 模拟器 10.0.2.2，真机用 IP
    final url = 'ws://192.168.1.5:8080/ws/scan/${widget.uuid}';
    try {
      _channel = IOWebSocketChannel.connect(Uri.parse(url));
      setState(() => _isConnected = true);
    } catch (e) {
      print("连接失败: $e");
    }
  }

  // 扫码回调
  void _onDetect(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      final code = barcode.rawValue;
      if (code != null) {
        // 🔥 发送给电脑！
        _channel?.sink.add(code);

        // UI 反馈
        if (!_history.contains(code)) {
          setState(() {
            _history.insert(0, code); // 加到顶部
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("已发送: $code"), duration: const Duration(milliseconds: 500)),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("无线扫码枪模式"),
        backgroundColor: _isConnected ? Colors.green : Colors.red,
      ),
      body: Column(
        children: [
          // 摄像头区域
          Expanded(
            flex: 1,
            child: MobileScanner(
              onDetect: _onDetect,
            ),
          ),
          // 历史记录区域
          Expanded(
            flex: 1,
            child: Container(
              color: Colors.white,
              child: ListView.builder(
                itemCount: _history.length,
                itemBuilder: (ctx, i) => ListTile(
                  leading: const Icon(Icons.qr_code),
                  title: Text(_history[i], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.check_circle, color: Colors.green),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}