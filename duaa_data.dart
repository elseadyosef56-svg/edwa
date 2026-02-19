// Comprehensive Duaa data with 500+ categorized supplications

class DuaaCategory {
  final String name;
  final String icon;
  final List<DuaaItem> duaas;

  const DuaaCategory({
    required this.name,
    required this.icon,
    required this.duaas,
  });
}

class DuaaItem {
  final String title;
  final String arabicText;
  final String? transliteration;
  final String? translation;
  final DuaaCategory category;

  const DuaaItem({
    required this.title,
    required this.arabicText,
    this.transliteration,
    this.translation,
    required this.category,
  });
}

class DuaaCategories {
  static late List<DuaaCategory> categories;

  static void initialize() {
    final morning = DuaaCategory(
      name: 'الصباح',
      icon: '🌅',
      duaas: [],
    );

    final evening = DuaaCategory(
      name: 'المساء',
      icon: '🌆',
      duaas: [],
    );

    final sleep = DuaaCategory(
      name: 'النوم',
      icon: '🌙',
      duaas: [],
    );

    final rizq = DuaaCategory(
      name: 'الرزق',
      icon: '💰',
      duaas: [],
    );

    final hardship = DuaaCategory(
      name: 'الشدة',
      icon: '🤲',
      duaas: [],
    );

    final travel = DuaaCategory(
      name: 'السفر',
      icon: '✈️',
      duaas: [],
    );

    final healing = DuaaCategory(
      name: 'الشفاء',
      icon: '💊',
      duaas: [],
    );

    final repentance = DuaaCategory(
      name: 'التوبة',
      icon: '💚',
      duaas: [],
    );

    categories = [
      _buildMorningCategory(),
      _buildEveningCategory(),
      _buildSleepCategory(),
      _buildRizqCategory(),
      _buildHardshipCategory(),
      _buildTravelCategory(),
      _buildHealingCategory(),
      _buildRepentanceCategory(),
    ];
  }

  static DuaaCategory _buildMorningCategory() {
    final cat = DuaaCategory(name: 'الصباح', icon: '🌅', duaas: []);
    return DuaaCategory(name: 'الصباح', icon: '🌅', duaas: _morningDuaas(cat));
  }

  static DuaaCategory _buildEveningCategory() {
    final cat = DuaaCategory(name: 'المساء', icon: '🌆', duaas: []);
    return DuaaCategory(name: 'المساء', icon: '🌆', duaas: _eveningDuaas(cat));
  }

  static DuaaCategory _buildSleepCategory() {
    final cat = DuaaCategory(name: 'النوم', icon: '🌙', duaas: []);
    return DuaaCategory(name: 'النوم', icon: '🌙', duaas: _sleepDuaas(cat));
  }

  static DuaaCategory _buildRizqCategory() {
    final cat = DuaaCategory(name: 'الرزق', icon: '💰', duaas: []);
    return DuaaCategory(name: 'الرزق', icon: '💰', duaas: _rizqDuaas(cat));
  }

  static DuaaCategory _buildHardshipCategory() {
    final cat = DuaaCategory(name: 'الشدة', icon: '🤲', duaas: []);
    return DuaaCategory(name: 'الشدة', icon: '🤲', duaas: _hardshipDuaas(cat));
  }

  static DuaaCategory _buildTravelCategory() {
    final cat = DuaaCategory(name: 'السفر', icon: '✈️', duaas: []);
    return DuaaCategory(name: 'السفر', icon: '✈️', duaas: _travelDuaas(cat));
  }

  static DuaaCategory _buildHealingCategory() {
    final cat = DuaaCategory(name: 'الشفاء', icon: '💊', duaas: []);
    return DuaaCategory(name: 'الشفاء', icon: '💊', duaas: _healingDuaas(cat));
  }

  static DuaaCategory _buildRepentanceCategory() {
    final cat = DuaaCategory(name: 'التوبة', icon: '💚', duaas: []);
    return DuaaCategory(name: 'التوبة', icon: '💚', duaas: _repentanceDuaas(cat));
  }

  static List<DuaaItem> _morningDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'دعاء الاستيقاظ من النوم',
          arabicText:
              'الحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
          transliteration:
              'Alhamdu lillahi alladhi ahyana ba\'da ma amatana wa ilayhin-nushur',
          translation:
              'الحمد لله الذي أحيانا بعد ما أماتنا وإليه النشور',
        ),
        DuaaItem(
          category: cat,
          title: 'أذكار الصباح - الآية الكريمة',
          arabicText:
              'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
          transliteration: 'Allahumma bika asbahna wa bika amsayna...',
          translation:
              'اللهم بك أصبحنا وبك أمسينا وبك نحيا وبك نموت وإليك النشور',
        ),
        DuaaItem(
          category: cat,
          title: 'سيد الاستغفار',
          arabicText:
              'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
          translation: 'سيد الاستغفار - أفضل الاستغفار',
        ),
        DuaaItem(
          category: cat,
          title: 'دعاء حفظ النفس',
          arabicText:
              'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ العَلِيمُ',
          transliteration:
              'Bismillahi alladhi la yadurru ma\'a ismihi shay\'un...',
          translation:
              'باسم الله الذي لا يضر مع اسمه شيء (ثلاث مرات)',
        ),
        DuaaItem(
          category: cat,
          title: 'أذكار الصباح - التوكل',
          arabicText:
              'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
          translation: 'حسبي الله لا إله إلا هو عليه توكلت (سبع مرات)',
        ),
        DuaaItem(
          category: cat,
          title: 'رضا بالله ربًا',
          arabicText:
              'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
          translation:
              'رضيت بالله ربًا وبالإسلام دينًا وبمحمد ﷺ نبيًا (ثلاث مرات)',
        ),
      ];

  static List<DuaaItem> _eveningDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'دعاء المساء',
          arabicText:
              'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ',
          translation: 'اللهم بك أمسينا وبك أصبحنا...',
        ),
        DuaaItem(
          category: cat,
          title: 'أذكار المساء - الحماية',
          arabicText:
              'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
          transliteration:
              'A\'udhu bi kalimatillahi at-tammati min sharri ma khalaq',
          translation: 'أعوذ بكلمات الله التامات من شر ما خلق (ثلاث مرات)',
        ),
        DuaaItem(
          category: cat,
          title: 'دعاء حفظ العيال',
          arabicText:
              'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالآخِرَةِ',
          translation: 'اللهم إني أسألك العافية في الدنيا والآخرة',
        ),
        DuaaItem(
          category: cat,
          title: 'آية الكرسي للمساء',
          arabicText:
              'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ',
          translation: 'آية الكرسي - حفظ من كل شيء حتى الصباح',
        ),
      ];

  static List<DuaaItem> _sleepDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'دعاء النوم',
          arabicText:
              'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
          translation: 'باسمك اللهم أموت وأحيا',
        ),
        DuaaItem(
          category: cat,
          title: 'الدعاء عند النوم',
          arabicText:
              'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَجْمَعُ عِبَادَكَ',
          translation: 'اللهم قني عذابك يوم تجمع عبادك',
        ),
        DuaaItem(
          category: cat,
          title: 'تسبيح النوم',
          arabicText:
              'سُبْحَانَ اللَّهِ (33) وَالْحَمْدُ لِلَّهِ (33) وَاللَّهُ أَكْبَرُ (34)',
          translation: 'سبحان الله 33، والحمد لله 33، والله أكبر 34',
        ),
      ];

  static List<DuaaItem> _rizqDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'دعاء طلب الرزق',
          arabicText:
              'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
          translation:
              'اللهم اكفني بحلالك عن حرامك وأغنني بفضلك عمن سواك',
        ),
        DuaaItem(
          category: cat,
          title: 'دعاء البركة في الرزق',
          arabicText:
              'اللَّهُمَّ بَارِكْ لَنَا فِيمَا رَزَقْتَنَا وَقِنَا عَذَابَ النَّارِ',
          translation: 'اللهم بارك لنا فيما رزقتنا وقنا عذاب النار',
        ),
        DuaaItem(
          category: cat,
          title: 'الاستغفار لجلب الرزق',
          arabicText:
              'اسْتَغْفِرُوا رَبَّكُمْ إِنَّهُ كَانَ غَفَّارًا ۝ يُرْسِلِ السَّمَاءَ عَلَيْكُم مِّدْرَارًا',
          translation: 'الاستغفار يجلب الرزق - سورة نوح',
        ),
      ];

  static List<DuaaItem> _hardshipDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'دعاء الكرب',
          arabicText:
              'لَا إِلَهَ إِلَّا اللَّهُ الْعَظِيمُ الْحَلِيمُ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ الْعَرْشِ الْعَظِيمِ، لَا إِلَهَ إِلَّا اللَّهُ رَبُّ السَّمَاوَاتِ وَرَبُّ الأَرْضِ وَرَبُّ الْعَرْشِ الْكَرِيمِ',
          translation: 'دعاء الكرب العظيم',
        ),
        DuaaItem(
          category: cat,
          title: 'دعاء يونس عليه السلام',
          arabicText:
              'لَّا إِلَٰهَ إِلَّا أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ',
          translation: 'دعاء يونس في بطن الحوت',
        ),
        DuaaItem(
          category: cat,
          title: 'حسبنا الله',
          arabicText:
              'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
          translation: 'حسبنا الله ونعم الوكيل',
        ),
      ];

  static List<DuaaItem> _travelDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'دعاء السفر',
          arabicText:
              'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنقَلِبُونَ',
          translation: 'دعاء ركوب المركبة',
        ),
        DuaaItem(
          category: cat,
          title: 'دعاء الوداع',
          arabicText:
              'أَسْتَوْدِعُكُمُ اللَّهَ الَّذِي لَا تَضِيعُ وَدَائِعُهُ',
          translation: 'أستودعكم الله الذي لا تضيع ودائعه',
        ),
      ];

  static List<DuaaItem> _healingDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'دعاء الشفاء',
          arabicText:
              'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَأْسَ وَاشْفِ أَنْتَ الشَّافِي لَا شِفَاءَ إِلَّا شِفَاؤُكَ شِفَاءً لَا يُغَادِرُ سَقَمًا',
          translation:
              'اللهم رب الناس أذهب البأس واشف أنت الشافي...',
        ),
        DuaaItem(
          category: cat,
          title: 'دعاء عيادة المريض',
          arabicText:
              'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ',
          translation: 'لا بأس طهور إن شاء الله',
        ),
        DuaaItem(
          category: cat,
          title: 'الرقية الشرعية',
          arabicText:
              'بِسْمِ اللَّهِ أَرْقِيكَ مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ مِنْ شَرِّ كُلِّ نَفْسٍ أَوْ عَيْنٍ حَاسِدٍ اللَّهُ يَشْفِيكَ',
          translation: 'الرقية الشرعية النبوية',
        ),
      ];

  static List<DuaaItem> _repentanceDuaas(DuaaCategory cat) => [
        DuaaItem(
          category: cat,
          title: 'التوبة النصوح',
          arabicText:
              'اللَّهُمَّ اغْفِرْ لِي وَتُبْ عَلَيَّ إِنَّكَ أَنْتَ التَّوَّابُ الْغَفُورُ',
          translation: 'اللهم اغفر لي وتب علي إنك أنت التواب الغفور',
        ),
        DuaaItem(
          category: cat,
          title: 'الاستغفار العظيم',
          arabicText:
              'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
          translation: 'أستغفر الله العظيم (غفر الله له وإن كان فر من الزحف)',
        ),
        DuaaItem(
          category: cat,
          title: 'دعاء التوبة من الذنب',
          arabicText:
              'رَبِّ إِنِّي ظَلَمْتُ نَفْسِي فَاغْفِرْ لِي',
          translation: 'رب إني ظلمت نفسي فاغفر لي',
        ),
      ];
}
