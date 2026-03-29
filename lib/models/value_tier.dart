enum ValueTier {
  trinket(10, 'trinket'),
  useful(50, 'useful'),
  valuable(150, 'valuable'),
  premium(400, 'premium'),
  treasure(800, 'treasure');

  final int karmaCredits;
  final String dbValue;

  const ValueTier(this.karmaCredits, this.dbValue);

  static ValueTier fromDbValue(String value) {
    return ValueTier.values.firstWhere((e) => e.dbValue == value);
  }
}
