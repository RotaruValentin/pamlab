# MediCare

Aplicație Flutter pentru explorarea unui catalog de medici și organizarea consultațiilor într-o agendă locală.

## Funcționalități

- Rezervare din Acasă, Programări, Favorite, Profil și detaliile medicului.
- Calendar pentru orice zi viitoare (inclusiv weekend), fără limita veche de un an; ore de la 00:00 la 23:59, la minut.
- Reprogramare, notițe, anulare cu confirmare și rezervare din nou.
- Agenda separă programările viitoare, trecute și anulate. Pagina principală afișează următoarea consultație.
- Validarea momentelor din trecut și a două consultații programate exact la aceeași oră.
- Căutare după nume, specialitate sau locație, cu filtre dinamice și sortare după câmpurile disponibile.
- Favorite și editarea numelui din profil.
- Salvarea profilului, favoritelor și programărilor pe dispozitiv prin shared_preferences; pe web, în stocarea browserului.
- Interfață în română, temă luminoasă/întunecată conform sistemului și layout adaptabil.

Catalogul este preluat din [feed](https://test-api-jlbn.onrender.com/lab2026/v2/feed). Fișa disponibilă din pagina principală este preluată din [feed/details](https://test-api-jlbn.onrender.com/lab2026/v2/feed/details). Aplicația nu transmite rezervările unei clinici și nu încasează plăți. Pentru confirmări clinice, chat sau apeluri reale este necesar un backend și integrarea serviciilor respective. Datele locale se pierd dacă se șterg datele aplicației/browserului.

## Pornire

```sh
flutter pub get
flutter run
```

Punctul principal de intrare este `lib/main.dart`. Fișierul `main.dart` din rădăcină redirecționează către aceeași aplicație.

## Verificare

```sh
flutter analyze
flutter test
flutter build web
```

Testele verifică rezervarea la un minut arbitrar, reprogramarea, anularea, persistența la recrearea stării, păstrarea agendei în timpul căutărilor fără rezultate și navigarea/rezervarea pe ecrane de 320 și 390 px. Stocarea este substituită în teste; integrarea nativă a pluginului nu este testată pe un dispozitiv.
