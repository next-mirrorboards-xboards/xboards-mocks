# xboards-mocks

Klikalne makiety tablic: wspólny standard i aplikacja z rejestrem. Dane są zmyślone, nie ma serwera.

- `standard/`: co makieta musi podać (`BoardMock`), wygląd, części ekranów i sprawdzenia
- `app/`: aplikacja, która łączy makiety tablic: pulpit osoby, wspólne menu i demo

Sama makieta leży przy swojej tablicy, na przykład w `../xnotariat/xnotariat-mockup`.
Żaden produkt nie używa tego repozytorium; gdy makieta staje się prawdziwą aplikacją, o przeniesieniu
jej części do biblioteki `reflection` decyduje się osobno.

## Uruchomienie

W katalogu `app`, Flutterem w wersji z `.fvmrc` w korzeniu workspace'u:

```
fvm flutter run -d chrome --no-web-resources-cdn
```

Aplikacja zaczyna od pulpitu osoby, a każda tablica ma własny adres, na przykład `#/xnotariat`.

## Jak dodać tablicę

1. W repozytorium tablicy załóż pakiet `<tablica>_mockup`, który zależy od `xboards_mocks_standard`.
2. Napisz klasę pochodną `MockSession`: dane, działania i osoby (`MockPerson`) z ich zakładkami.
3. Każdy ekran to `MockScreen`, który zwraca `MockPage`. Układ na telefon, tablet i komputer wybiera
   ramka. Podaj `detailHint`, gdy lista ma na komputerze stać obok otwartej pozycji.
4. Wystaw jedną stałą `BoardMock` i dopisz ją w `app/lib/registry.dart` oraz w `app/pubspec.yaml`.
5. Dopisz pakiet do `pubspec.yaml` w korzeniu workspace'u.

`BoardMock` ma dwa początki: `start` z przykładami i `startEmpty` bez nich, dla dema. Osoba, której na pustej
tablicy jeszcze nie ma, mówi o tym w `isPresent`.

Działania zmieniają dane zwykłymi metodami. Przyciski same odświeżają ekran i zaznaczają „nowe”
osobom, u których coś się zmieniło.

## Jedna osoba na kilku tablicach

Menu na górze jest wspólne: wybiera się w nim osobę, jej pulpit albo tablicę. Osoba, która ma na dwóch
tablicach to samo `account`, przechodzi między nimi jako ta sama osoba. Aplikacja trzyma
wszystkie tablice otwarte obok siebie, więc po powrocie każda jest tam, gdzie została, a zmiana na jednej
zaznacza „nowe” na drugiej. „Od nowa” zaczyna wszystkie naraz, bo mają wspólne sprawy.

Tablice nie zależą od siebie. Prowadzi między nimi `BoardPlace`: nazwa tablicy, oznaczenie rzeczy i dane,
których druga tablica jeszcze nie ma. Tablica, do której można wejść, dodaje w swojej `MockSession`:

- `openPlace`: otwiera tę rzecz albo wypełniony formularz, gdy jej nie ma
- `describePlace`: jedno zdanie o niej dla drugiej tablicy

## Osobna opowieść

Tablica z `storyLabel` ma własne osoby i własny początek, na przykład zakładanie konta i firmy. Wchodzi się do niej
przyciskiem w menu albo wybierając jej osobę. Nie ma jej na przełączniku innych tablic, bo ich osoby do niej nie należą.

## Pulpit

Każda osoba podaje w `dashboard` swój `Dashboard`: zadania od najpilniejszego i najważniejsze liczby. Skróty do
zakładek dodaje ramka. Osoba z kilku tablic ma jeden pulpit, na którym jest wszystko razem.

## Historia przeglądarki

Każde przejście to osobny wpis w historii, więc gesty „wstecz” i „dalej” w telefonie działają jak na zwykłej stronie,
a „Wróć” na ekranie cofa tę samą historię. Wysłany formularz i zamknięty komunikat są przy cofaniu pomijane.
Całe demo to jeden wpis. Po odświeżeniu strony zostaje sam adres tablicy. Robi to `app/lib/browser_history.dart`.

## Dostęp do tablic

Osoba wchodzi tylko na tablice, na których ma swoje `account`. Pozostałe mają w menu kłódkę, a ich adres prowadzi na
pulpit.

## Wybór osoby

Kółko z imieniem w menu otwiera okienko ze wszystkimi osobami. Każda osoba podaje w `team` swój `MockTeam`: nazwę
i kolor. Osoby z tym samym zespołem stoją razem, także gdy pochodzą z różnych tablic.

## Demo

`Demo` to lista kroków `DemoStep`: czyimi oczami patrzymy, co pokazać (`show`) i co się dzieje, zanim pokażemy
następny krok (`finish`). Demo leci samo: `acts` to ruchy, które widoczny palec wykonuje na prawdziwych ekranach
(`DemoTap` naciska przycisk z podanym napisem, `DemoType` pisze w polu). Gdy zmieni się osoba, demo ją przedstawia,
a krok z `isOnPhone` pokazuje telefon. Dotknięcie ekranu zatrzymuje demo. Każda tablica opisuje swoją część w `lib/demo.dart`, a `app/lib/sale_demo.dart` składa je
w całość. Przed każdym krokiem tablice ruszają od pustych i powtarzają wcześniejsze kroki, więc `Wstecz` i klikanie
w ekrany niczego nie psują.

## Sprawdzenia

`standard/lib/checks.dart` otwiera makietę w pięciu wielkościach okna i losowo w nią klika: ekran ma się
zmieścić, tekst nie może być zepsuty, a osoba nie może zobaczyć cudzych danych. Uruchom `flutter test`
w `app` i w pakiecie każdej tablicy.
