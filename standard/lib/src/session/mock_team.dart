/// Osoby, które pracują razem albo korzystają z tej samej pracy. W przełączniku stoją obok siebie.
/// Ta sama nazwa na dwóch tablicach znaczy ten sam zespół.
class MockTeam {
  const MockTeam(this.name, this.tint);

  final String name;
  final TeamTint tint;
}

/// Kolor kółek z inicjałem.
enum TeamTint { yellow, blue, green }
