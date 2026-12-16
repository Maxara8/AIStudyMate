import 'dart:io';

/// Pretvara tehničku grešku u poruku razumljivu korisniku.
String errorMessage(Object error) {
  if (error is SocketException) {
    return 'Nema internet veze. Proveri mrežu i pokušaj ponovo.';
  }
  return 'Došlo je do greške. Pokušaj ponovo.';
}