# xboards-mocks

Klikalne makiety tablic: wspólny standard i aplikacja z rejestrem. Dane są zmyślone, nie ma serwera.

- `standard/`: co makieta musi podać (`BoardMock`), wygląd, części ekranów i sprawdzenia
- `app/`: aplikacja, która pokazuje listę tablic i otwiera ich makiety

Sama makieta leży przy swojej tablicy, na przykład w `../xnotariat/xnotariat-mockup`.
Żaden produkt nie używa tego repozytorium; gdy makieta staje się prawdziwą aplikacją, o przeniesieniu
jej części do biblioteki `reflection` decyduje się osobno.

## Uruchomienie

W katalogu `app`, Flutterem w wersji z `.fvmrc` w korzeniu workspace'u:

```
fvm flutter run -d chrome --no-web-resources-cdn
```

Makieta ma własny adres, na przykład `#/xnotariat`.

## Jak dodać tablicę

1. W repozytorium tablicy załóż pakiet `<tablica>_mockup`, który zależy od `xboards_mocks_standard`.
2. Napisz klasę pochodną `MockSession`: dane, działania i osoby (`MockPerson`) z ich zakładkami.
3. Każdy ekran to `MockScreen`, który zwraca `MockPage`. Układ na telefon, tablet i komputer wybiera
   ramka. Podaj `detailHint`, gdy lista ma na komputerze stać obok otwartej pozycji.
4. Wystaw jedną stałą `BoardMock` i dopisz ją w `app/lib/registry.dart` oraz w `app/pubspec.yaml`.
5. Dopisz pakiet do `pubspec.yaml` w korzeniu workspace'u.

Działania zmieniają dane zwykłymi metodami. Przyciski same odświeżają ekran i zaznaczają „nowe”
osobom, u których coś się zmieniło.

## Jedna osoba na kilku tablicach

Osoba, która ma na dwóch tablicach to samo `account`, dostaje na górze przełącznik tablic. Rejestr trzyma
wszystkie tablice otwarte obok siebie, więc po powrocie każda jest tam, gdzie została, a zmiana na jednej
zaznacza „nowe” na drugiej. „Od nowa” zaczyna wszystkie naraz, bo mają wspólne sprawy.

Tablice nie zależą od siebie. Prowadzi między nimi `BoardPlace`: nazwa tablicy, oznaczenie rzeczy i dane,
których druga tablica jeszcze nie ma. Tablica, do której można wejść, dodaje w swojej `MockSession`:

- `openPlace`: otwiera tę rzecz albo wypełniony formularz, gdy jej nie ma
- `describePlace`: jedno zdanie o niej dla drugiej tablicy

## Sprawdzenia

`standard/lib/checks.dart` otwiera makietę w pięciu wielkościach okna i losowo w nią klika: ekran ma się
zmieścić, tekst nie może być zepsuty, a osoba nie może zobaczyć cudzych danych. Uruchom `flutter test`
w `app` i w pakiecie każdej tablicy.
