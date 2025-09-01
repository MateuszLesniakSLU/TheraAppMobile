# TheraApp

TheraApp to mobilna aplikacja wspierająca pacjentów w monitorowaniu samopoczucia i terapii. Umożliwia codzienne wypełnianie ankiet dotyczących nastroju, przyjmowania leków i skutków ubocznych oraz zapisywanie historii wpisów. Dane mogą być edytowane, eksportowane do plików JSON/CSV i udostępniane lekarzowi.

## 📱 Funkcje
- Rejestracja i logowanie użytkowników (Firebase Auth)
- Ankieta dzienna (nastrój, leki, skutki uboczne, notatki, podsumowanie dnia)
- Historia wpisów z możliwością edycji i usuwania
- Przypomnienia o lekach i wypełnianiu ankiety
- Eksport danych do JSON i CSV
- Obsługa Android, iOS oraz Web

## 🛠 Technologie
- **Flutter (Dart)** – frontend aplikacji
- **Firebase** – autoryzacja, baza danych (Cloud Firestore), przechowywanie plików
- **Cloud Firestore** – zapisywanie i synchronizacja wpisów
- **Share Plus, CSV, JSON** – eksport i udostępnianie danych
- **Local Notifications** – powiadomienia systemowe