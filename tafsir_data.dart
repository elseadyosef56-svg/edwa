class TafsirAyah {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String ayahText;
  final String tafsirText;

  const TafsirAyah({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.ayahText,
    required this.tafsirText,
  });
}

class TafsirData {
  static TafsirAyah? getTafsirForAyah(int surahNumber, int ayahNumber) {
    try {
      return _data.firstWhere(
        (t) => t.surahNumber == surahNumber && t.ayahNumber == ayahNumber,
      );
    } catch (_) {
      return TafsirAyah(
        surahNumber: surahNumber,
        surahName: 'سورة $surahNumber',
        ayahNumber: ayahNumber,
        ayahText: 'النص القرآني - سيتم تحميله من قاعدة البيانات',
        tafsirText:
            'تفسير هذه الآية سيكون متاحاً في الإصدار الكامل من التطبيق، حيث يتضمن التطبيق قاعدة بيانات شاملة لتفسير القرآن الكريم برواية قالون عن نافع وفق منهج التفسير الصحيح.',
      );
    }
  }

  static const List<TafsirAyah> _data = [
    TafsirAyah(
      surahNumber: 1,
      surahName: 'الفاتحة',
      ayahNumber: 1,
      ayahText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      tafsirText:
          '''البسملة: هي مفتاح القرآن الكريم، وهي آية مستقلة باتفاق العلماء.

الله: اسم علم على الذات الإلهية المقدسة، وهو الاسم الجامع لجميع صفات الكمال.

الرحمن: صفة مشبهة تدل على كثرة الرحمة وشمولها لجميع الخلق في الدنيا.

الرحيم: صفة تدل على ثبوت الرحمة وديمومتها للمؤمنين في الآخرة.

ومعنى الآية: أبدأ بذكر اسم الله متبركاً به، ومستعيناً بالواسع الرحمة للجميع في الدنيا، الرحيم بعباده المؤمنين في الآخرة.''',
    ),
    TafsirAyah(
      surahNumber: 1,
      surahName: 'الفاتحة',
      ayahNumber: 2,
      ayahText: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      tafsirText:
          '''الحمد: هو الثناء باللسان على الجميل الاختياري، وهو أعم من الشكر.

لله: اللام للاستحقاق والاختصاص، أي الحمد كله مستحق لله وحده.

رب العالمين: الرب هو السيد والمالك والمربي، والعالمون جمع عالَم، وهو كل ما سوى الله.

المعنى: كل حمد وثناء فهو لله المالك لجميع ما سواه، الذي يدبر أمور خلقه جميعاً ويربيهم بنعمه.''',
    ),
    TafsirAyah(
      surahNumber: 2,
      surahName: 'البقرة',
      ayahNumber: 1,
      ayahText: 'الم',
      tafsirText:
          '''الحروف المقطعة: هي أسرار من أسرار القرآن الكريم، والأرجح أنها للتنبيه والإشارة إلى إعجاز القرآن.

وقيل: إنها تنبيه للسامع، وقيل: أسماء للسور، وقيل: أسماء الله.

والمختار أن المراد بها التنبيه على أن هذا الكتاب العظيم المتحدى به مؤلف من هذه الحروف التي يعرفونها، ومع ذلك عجزوا عن معارضته.''',
    ),
  ];
}
