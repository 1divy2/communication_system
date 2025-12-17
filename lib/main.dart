import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const CommApp());
}

class CommApp extends StatelessWidget {
  const CommApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Communication System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: const CommHome(),
    );
  }
}

class CommHome extends StatefulWidget {
  const CommHome({super.key});

  @override
  State<CommHome> createState() => _CommHomeState();
}

class _CommHomeState extends State<CommHome> {
  final _controller = TextEditingController();
  Map<String, String> result = {};
  bool? success;

  void processMessage() {
    final msg = _controller.text.trim();
    if (msg.isEmpty) return;

    final output = runCommunicationSystem(msg);
    setState(() {
      result = output;
      success = msg == output["Retrieved Message"];
    });
  }

  Widget buildCard(String title, String value, IconData icon) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: SelectableText(
          value,
          style: const TextStyle(fontFamily: 'Courier'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📡 Secure Communication System')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Enter Message',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: processMessage,
              child: const Text("Transmit"),
            ),
            const SizedBox(height: 20),
            if (result.isNotEmpty)
              Expanded(
                child: ListView(
                  children: [
                    Card(
                      color:
                          success == true ? Colors.green[50] : Colors.red[50],
                      child: ListTile(
                        leading: Icon(
                          success == true
                              ? Icons.check_circle
                              : Icons.error_outline,
                          color: success == true ? Colors.green : Colors.red,
                          size: 30,
                        ),
                        title: Text(
                          success == true
                              ? "✅ Message Recovered Successfully"
                              : "❌ Message Corrupted",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    buildCard(
                      "📝 Original Message",
                      result["Original Message"]!,
                      Icons.text_fields,
                    ),
                    buildCard(
                      "🔐 Source Encoded",
                      result["Source Encoded"]!,
                      Icons.lock,
                    ),
                    buildCard(
                      "📡 Channel Encoded",
                      result["Channel Encoded"]!,
                      Icons.wifi,
                    ),
                    buildCard(
                      "🌪️ Received (with noise)",
                      result["Received"]!,
                      Icons.sync_problem,
                    ),
                    buildCard(
                      "🛠️ Channel Decoded",
                      result["Channel Decoded"]!,
                      Icons.settings_backup_restore,
                    ),
                    buildCard(
                      "🔓 Retrieved Message",
                      result["Retrieved Message"]!,
                      Icons.lock_open,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Map<String, String> runCommunicationSystem(String message) {
  String sourceEncoded = huffmanEncode(message);
  String channelEncoded = hammingEncode(sourceEncoded);
  String noisyMessage = simulateNoise(channelEncoded);
  String channelDecoded = hammingDecode(noisyMessage);
  String retrievedMessage = huffmanDecode(channelDecoded);

  return {
    "Original Message": message,
    "Source Encoded": sourceEncoded,
    "Channel Encoded": channelEncoded,
    "Received": noisyMessage,
    "Channel Decoded": channelDecoded,
    "Retrieved Message": retrievedMessage,
  };
}

String huffmanEncode(String message) {
  return message.codeUnits
      .map((e) => e.toRadixString(2).padLeft(8, '0'))
      .join();
}

String huffmanDecode(String binary) {
  List<String> bytes = [];
  for (int i = 0; i + 8 <= binary.length; i += 8) {
    bytes.add(binary.substring(i, i + 8));
  }
  return String.fromCharCodes(bytes.map((e) => int.parse(e, radix: 2)));
}

String hammingEncode(String data) {
  String encoded = "";
  for (int i = 0; i < data.length; i += 4) {
    String block = data.substring(i, i + 4).padRight(4, '0');
    List<int> d = block.split('').map(int.parse).toList();
    int p1 = d[0] ^ d[1] ^ d[3];
    int p2 = d[0] ^ d[2] ^ d[3];
    int p3 = d[1] ^ d[2] ^ d[3];
    encoded += "$p1$p2${d[0]}$p3${d[1]}${d[2]}${d[3]}";
  }
  return encoded;
}

String hammingDecode(String data) {
  String decoded = "";
  for (int i = 0; i + 7 <= data.length; i += 7) {
    String block = data.substring(i, i + 7);
    List<int> b = block.split('').map(int.parse).toList();

    int p1 = b[0], p2 = b[1], d0 = b[2];
    int p3 = b[3], d1 = b[4], d2 = b[5], d3 = b[6];

    int s1 = p1 ^ d0 ^ d1 ^ d3;
    int s2 = p2 ^ d0 ^ d2 ^ d3;
    int s3 = p3 ^ d1 ^ d2 ^ d3;
    int errorPos = s1 * 1 + s2 * 2 + s3 * 4;

    if (errorPos > 0 && errorPos <= 7) {
      b[errorPos - 1] ^= 1;
    }

    decoded += "${b[2]}${b[4]}${b[5]}${b[6]}";
  }
  return decoded;
}

String simulateNoise(String data, {double errorProbability = 0.99}) {
  Random rand = Random();
  return data.split('').map((bit) {
    if (rand.nextDouble() < errorProbability) {
      return bit == '0' ? '1' : '0';
    }
    return bit;
  }).join();
}
