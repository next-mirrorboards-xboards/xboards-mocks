import 'package:xboards_mocks_standard/xboards_mocks_standard.dart';
import 'package:xestates_mockup/demo.dart';
import 'package:xnotariat_mockup/demo.dart';

/// Jedna sprzedaż mieszkania od pustej tablicy do aktu. Każda tablica opowiada swoją część.
final saleDemo = Demo(
  title: 'Sprzedaż mieszkania od początku do końca',
  description: 'Jeden proces oczami pięciu osób, od pustej tablicy do podpisanego aktu.',
  steps: [...saleInAgencySteps, ...saleAtNotarySteps, saleAfterNotaryStep],
);
