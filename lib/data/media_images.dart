class MediaImages {
  const MediaImages._();

  // Makanan Bulking
  static const String bulkChickenRice =
      'https://images.unsplash.com/photo-1739696570889-1c8ca51cec48?auto=format&fit=crop&w=800&q=80';
  static const String bulkMassGainer =
      'https://images.unsplash.com/photo-1553530666-ba11a7da3888?auto=format&fit=crop&w=800&q=80';
  static const String bulkBeefBowl =
      'https://images.unsplash.com/photo-1761064864532-1794a1f8f784?auto=format&fit=crop&w=800&q=80';
  static const String bulkAvocadoEggs =
      'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=800&q=80';
  static const String bulkTempehRice =
      'https://images.unsplash.com/photo-1644527199880-fcf2bb61b2b4?auto=format&fit=crop&w=800&q=80';

  // Makanan Cutting / Diet
  static const String cutChickenBroccoli =
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=800&q=80';
  static const String cutEggSpinach =
      'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=800&q=80';
  static const String cutGrilledFish =
      'https://images.unsplash.com/photo-1546069901-d5bfd2cbfb1f?auto=format&fit=crop&w=800&q=80';
  static const String cutYogurtBerries =
      'https://images.unsplash.com/photo-1501959915551-4e8d30928317?auto=format&fit=crop&w=800&q=80';
  static const String cutTofuEdamame =
      'https://images.unsplash.com/photo-1764674963000-0d113663bc0d?auto=format&fit=crop&w=800&q=80';

  // Sumber Protein & Suplemen
  static const String proteinWhey =
      'https://images.unsplash.com/photo-1648977555232-99b5a8c8c897?auto=format&fit=crop&w=800&q=80';
  static const String proteinChicken =
      'https://images.unsplash.com/photo-1544717303-eb318c892eed?auto=format&fit=crop&w=800&q=80';
  static const String proteinBoiledEggs =
      'https://images.unsplash.com/photo-1565958000469-3e8ea8c37d73?auto=format&fit=crop&w=800&q=80';
  static const String proteinTempeh =
      'https://images.unsplash.com/photo-1509470345090-3776b76a5326?auto=format&fit=crop&w=800&q=80';

  // Program & Gerakan Olahraga
  static const String workoutPush =
      'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80';
  static const String workoutPull =
      'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?auto=format&fit=crop&w=800&q=80';
  static const String workoutLegs =
      'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80';
  static const String workoutUpper =
      'https://images.unsplash.com/photo-1518310383802-640c2de311b2?auto=format&fit=crop&w=800&q=80';
  static const String workoutBench =
      'https://images.unsplash.com/photo-1723117976451-83e9d692e104?auto=format&fit=crop&w=800&q=80';
  static const String workoutBarbell =
      'https://images.unsplash.com/photo-1704223523641-db697388f7b8?auto=format&fit=crop&w=800&q=80';
  static const String workoutGymHero =
      'https://images.unsplash.com/photo-1534258936925-c58bed479fcb?auto=format&fit=crop&w=900&q=80';

  // Lain-lain: Kardio, Pemulihan, Hidrasi, Profil
  static const String cardioRunning =
      'https://images.unsplash.com/photo-1530549387789-4c1017266635?auto=format&fit=crop&w=800&q=80';
  static const String recoveryStretching =
      'https://images.unsplash.com/photo-1679500665726-89242cd70392?auto=format&fit=crop&w=800&q=80';
  static const String hydrationWater =
      'https://images.unsplash.com/photo-1548690312-e3b507d8c110?auto=format&fit=crop&w=800&q=80';
  static const String profileAvatar =
      'https://images.unsplash.com/photo-1564518440696-ef272968778e?auto=format&fit=crop&w=400&q=80';

  static String forWorkoutCategory(String category) =>
      switch (category.toLowerCase()) {
        'push' => workoutPush,
        'pull' => workoutPull,
        'legs' => workoutLegs,
        _ => workoutUpper,
      };

  static String forMealCategory(String category) =>
      switch (category.toLowerCase()) {
        'bulking' => bulkChickenRice,
        'cutting' => cutChickenBroccoli,
        'sumber protein' => proteinWhey,
        _ => cutChickenBroccoli,
      };
}
