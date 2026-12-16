import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Pretvara tehničke greške u razumljive poruke za korisnika.
String authErrorMessage(Object error) {
  if (error is AuthException) {
    final message = error.message.toLowerCase();

    if (message.contains('invalid login credentials')) {
      return 'Pogrešan email ili lozinka.';
    }
    if (message.contains('already registered') ||
        message.contains('already been registered')) {
      return 'Nalog sa ovom email adresom već postoji.';
    }
    if (message.contains('email not confirmed')) {
      return 'Email adresa nije potvrđena. Proveri svoj inbox.';
    }
    if (message.contains('rate limit') || message.contains('too many')) {
      return 'Previše pokušaja. Sačekaj malo pa pokušaj ponovo.';
    }
    if (message.contains('password')) {
      return 'Lozinka ne ispunjava uslove. Probaj jaču lozinku.';
    }
    return 'Došlo je do greške. Pokušaj ponovo.';
  }

  if (error is SocketException) {
    return 'Nema internet veze. Proveri mrežu i pokušaj ponovo.';
  }

  return 'Došlo je do neočekivane greške. Pokušaj ponovo.';
}