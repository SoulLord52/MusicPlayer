import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:music_player/src/features/home/provider/yandex_provider.dart';
import 'package:music_player/src/features/home/screens/yandex_screen.dart';
import 'package:music_player/src/features/home/service/custom_audio_service.dart';
import 'package:provider/provider.dart';

late AudioHandler audioHandler; // * global

Future<void> main() async {
  audioHandler = await AudioService.init(
    builder: () => AudioPlayerHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.ryanheise.myapp.channel.audio',
      androidNotificationChannelName: 'Audio playback',
      androidNotificationOngoing: true,
    ),
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => YandexProvider()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Yandex music',
      theme: ThemeData(colorScheme: ColorScheme.light(primary: Colors.white)),
      home: YandexScreen(),
    );
  }
}
