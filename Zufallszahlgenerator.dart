import 'dart:io';   // für Input/Output (Eingaben & Ausgaben)
import 'dart:math'; // für Zufallszahlen

void main() {
  // 1. Den User nach einer Zahl fragen
  stdout.write("Denk dir eine Zahl von 1 bis 10 und gib sie ein: ");
  String? eingabe = stdin.readLineSync(); // liest die Eingabe als Text (String)
  int? userZahl = int.tryParse(eingabe ?? ""); // wandelt den Text in eine Zahl um

  // 2. Prüfen, ob Eingabe gültig ist
  if (userZahl == null || userZahl < 1 || userZahl > 10) {
    print("❌ Ungültige Eingabe. Bitte eine Zahl von 1 bis 10 eingeben.");
    return; // Programm abbrechen
  }

  // 3. Vorbereitung für das Raten
  var random = Random(); // Zufallszahl-Generator
  int geraten = 0;       // Speicher für die aktuelle Ratezahl
  int versuche = 0;      // Zählt, wie oft geraten wurde

  print("🤖 Okay, ich versuche deine Zahl zu erraten...");

  // 4. So lange wiederholen, bis die richtige Zahl erraten wird
  while (geraten != userZahl) {
    geraten = random.nextInt(10) + 1; // Zufallszahl 1–10 erzeugen
    versuche++;                       // einen Versuch mehr zählen
    print("Versuch $versuche: Ich tippe auf $geraten");
  }

  // 5. Ausgabe, wenn Zahl erraten wurde
  print("🎉 Juhu! Ich habe deine Zahl $userZahl erraten.");
  print("Ich habe dafür $versuche Versuche gebraucht.");
}