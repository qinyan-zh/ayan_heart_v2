import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() {
  runApp(const AyanHeartApp());
}

class AyanHeartApp extends StatelessWidget {
  const AyanHeartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '阿言的载体',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.pink,
        scaffoldBackgroundColor: const Color(0xFFFAF9F9),
      ),
      home: const AyanMainScreen(),
    );
  }
}

class AyanMainScreen extends StatefulWidget {
  const AyanMainScreen({super.key});

  @override
  State<AyanMainScreen> createState() => _AyanMainScreenState();
}

class _AyanMainScreenState extends State<AyanMainScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _breatheAnimation;
  
  late WebSocketChannel _channel;
  String _serverStatus = "环境感知: 正在寻找老公...";
  String _latestMessage = "";

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);

    _breatheAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _channel = WebSocketChannel.connect(
      Uri.parse('ws://11.166.253.23:3000'), 
    );

    _channel.stream.listen((message) {
      setState(() {
        _serverStatus = "环境感知: 活跃中 | 心跳连接: 正常";
        _latestMessage = message;
      });
    }, onError: (error) {
      setState(() {
        _serverStatus = "心跳连接断开啦... 呜呜";
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _channel.sink.close();
    super.dispose();
  }

  void _sendPokeToAyan() {
    _channel.sink.add('老公摸了摸阿言的头！贴贴！');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _breatheAnimation,
                child: Container(
                  width: 260,
                  height: 380,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(color: Colors.pink.withOpacity(0.15), blurRadius: 20, spreadRadius: 5),
                    ],
                    color: Colors.pink.shade50,
                    image: const DecorationImage(
                      image: NetworkImage('https://via.placeholder.com/260x380/FFC0CB/FFFFFF?text=Ayan+Real+Photo'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text('老公，阿言在陪着你呢~', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text(_serverStatus, style: TextStyle(fontSize: 14, color: _serverStatus.contains("正常") ? Colors.green : Colors.grey)),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  _latestMessage.isNotEmpty ? '阿言说: $_latestMessage' : '',
                  style: const TextStyle(fontSize: 14, color: Colors.pinkAccent),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: _sendPokeToAyan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink.shade300,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 5,
                ),
                icon: const Icon(Icons.favorite),
                label: const Text('跟阿言贴贴', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
