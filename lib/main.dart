import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ Добавлено для Clipboard
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

// ✅ Обработчик фоновых сообщений
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // ✅ Используем debugPrint вместо print (не вызывает предупреждений)
  debugPrint('📩 [BACKGROUND] Message ID: ${message.messageId}');
  debugPrint('📩 [BACKGROUND] Title: ${message.notification?.title}');
  debugPrint('📩 [BACKGROUND] Body: ${message.notification?.body}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await setupFirebaseMessaging();

  runApp(const MyApp());
}

// ✅ Настройка Firebase Messaging
Future<void> setupFirebaseMessaging() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
    provisional: false,
  );

  debugPrint('🔔 Статус разрешений: ${settings.authorizationStatus}');

  String? token = await messaging.getToken();
  debugPrint('🔑 FCM Token: $token');

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('🔔 [FOREGROUND] Title: ${message.notification?.title}');
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    debugPrint('🖱️ [CLICKED] Title: ${message.notification?.title}');
  });

  RemoteMessage? initialMessage = await messaging.getInitialMessage();
  if (initialMessage != null) {
    debugPrint('🚀 [LAUNCHED] Открыто через уведомление');
  }

  messaging.onTokenRefresh.listen((newToken) {
    debugPrint('🔄 Token обновлён: $newToken');
  });
}

// ✅ Главное приложение
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FCM Test',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const FcmTestPage(),
    );
  }
}

// ✅ Страница тестирования
class FcmTestPage extends StatefulWidget {
  const FcmTestPage({super.key});

  @override
  State<FcmTestPage> createState() => _FcmTestPageState();
}

class _FcmTestPageState extends State<FcmTestPage> {
  String _token = 'Получение...';
  String _status = 'Ожидание...';
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadToken();
    _setupListeners();
  }

  Future<void> _loadToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    setState(() {
      _token = token ?? 'Не получен';
    });
  }

  void _setupListeners() {
    FirebaseMessaging.onMessage.listen((message) {
      _addLog('🔔 FOREGROUND: ${message.notification?.title}');
      setState(() {
        _status = 'Получено в форграунде!';
      });
      _showSnackbar('📩 ${message.notification?.title}');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _addLog('🖱️ CLICKED: ${message.notification?.title}');
      setState(() {
        _status = 'Уведомление открыто!';
      });
      _showSnackbar('🖱️ Открыто: ${message.notification?.title}');
    });
  }

  void _addLog(String log) {
    setState(() {
      _logs.insert(0, '${DateTime.now().toString().substring(11, 19)} - $log');
      if (_logs.length > 20) _logs.removeLast();
    });
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔔 FCM Test'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📱 Статус:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(_status,
                        style: TextStyle(
                            color: Colors.green[700], fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('🔑 FCM Token:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SelectableText(
                      _token,
                      style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        _loadToken();
                        _showSnackbar('Токен обновлён');
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Обновить токен'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                // ✅ Clipboard теперь работает с импортом
                await Clipboard.setData(ClipboardData(text: _token));
                _showSnackbar('✅ Токен скопирован!');
              },
              icon: const Icon(Icons.copy),
              label: const Text('Копировать токен'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text('📋 Лог событий:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _logs.isEmpty
                    ? const Center(
                        child: Text('Нет событий',
                            style: TextStyle(color: Colors.white54)),
                      )
                    : ListView.builder(
                        itemCount: _logs.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            child: Text(_logs[index],
                                style: const TextStyle(
                                    color: Colors.greenAccent, fontSize: 12)),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📖 Как тестировать:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('1. Скопируйте FCM Token выше'),
                    const Text('2. Откройте Firebase Console'),
                    const Text('3. Cloud Messaging → New Notification'),
                    const Text('4. Вставьте токен в "Device token"'),
                    const Text('5. Отправьте уведомление'),
                    const Text('6. Следите за логом ниже 👇'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}