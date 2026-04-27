import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:nexora_app/app.dart';
import 'package:nexora_app/core/config/env.dart';
import 'package:nexora_app/core/storage/hive_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load and validate environment variables
  await dotenv.load(fileName: 'assets/env/.env');
  Env.validate();

  // 2. Initialize Hive local storage
  await HiveStorage.init();

  // 3. Enable cryptography native implementation
  FlutterCryptography.enable();

  // 4. Run app
  runApp(
    const ProviderScope(
      child: NexoraApp(),
    ),
  );
}
