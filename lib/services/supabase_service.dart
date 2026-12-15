import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_env.dart';

/// Inicijalizacija Supabase klijenta. Poziva se jednom pri pokretanju.
class SupabaseService {
  SupabaseService._();

  static Future<void> initialize() async {
    if (!AppEnv.isConfigured) {
      throw StateError(
        'Supabase nije konfigurisan. Pokreni aplikaciju sa '
        '--dart-define-from-file=env.json',
      );
    }

    await Supabase.initialize(
      url: AppEnv.supabaseUrl,
      anonKey: AppEnv.supabaseAnonKey,
    );
  }
}

/// Provider za pristup klijentu iz bilo kog dela aplikacije.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});