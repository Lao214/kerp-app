import 'package:flutter/material.dart';
import 'utils/http_client.dart';
import 'pages/login_page.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HttpClient.init(); // 初始化 Dio 拦截器
  runApp(
      MultiProvider(providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
          child: const MyApp(),
      )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'K-ERP',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}