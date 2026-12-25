// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Supported interface languages for Phase 1 onboarding and dashboard.
enum AppLanguage {
  en('English', 'English', 'en'),
  hi('Hindi', 'हिन्दी', 'hi');

  const AppLanguage(this.englishName, this.nativeName, this.code);
  final String englishName;
  final String nativeName;
  final String code;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}

/// User farming context selected during onboarding.
enum FarmingProfile {
  homeGarden(
    'home_garden',
    'Home garden',
    'होम गार्डन',
    'Backyard beds, kitchen herbs & seasonal vegetables',
    'घर का बगीचा, सब्ज़ियाँ और औषधीय पौधे',
    Icons.yard_outlined,
  ),
  pottedPlants(
    'potted_plants',
    'Plants in pots',
    'गमले में पौधे',
    'Balcony containers, terrace pots & indoor foliage',
    'बालकनी, छत के गमले और इनडोर पौधे',
    Icons.local_florist_outlined,
  ),
  fieldFarming(
    'field_farming',
    'Field farming',
    'खेत की खेती',
    'Open-field crops, orchards & commercial plots',
    'खेत, बाग़ और व्यावसायिक फसलें',
    Icons.agriculture_outlined,
  );

  const FarmingProfile(
    this.storageValue,
    this.titleEn,
    this.titleHi,
    this.subtitleEn,
    this.subtitleHi,
    this.icon,
  );

  final String storageValue;
  final String titleEn;
  final String titleHi;
  final String subtitleEn;
  final String subtitleHi;
  final IconData icon;

  String title(AppLanguage lang) => lang == AppLanguage.hi ? titleHi : titleEn;
  String subtitle(AppLanguage lang) =>
      lang == AppLanguage.hi ? subtitleHi : subtitleEn;

  static FarmingProfile? fromStorage(String? value) {
    if (value == null) return null;
    for (final p in FarmingProfile.values) {
      if (p.storageValue == value) return p;
    }
    return null;
  }
}

/// Crop catalog entry distinguishing real 38-class ML-supported crops
/// from informational-only reference crops.
class CropInfo {
  const CropInfo({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.isMlSupported,
    required this.modelClassPrefix,
    required this.modelClasses,
    required this.icon,
    required this.tint,
    required this.growingTipEn,
    required this.growingTipHi,
    this.imageAsset,
  });

  final String id;
  final String nameEn;
  final String nameHi;

  /// True ONLY when this crop exists in the bundled 38-class PlantVillage model.
  final bool isMlSupported;

  /// Prefix matching `assets/ml/labels.txt` entries (empty for info-only crops).
  final String modelClassPrefix;

  /// Exact label strings from `assets/ml/labels.txt` (empty for info-only crops).
  final List<String> modelClasses;

  final IconData icon;
  final Color tint;
  final String growingTipEn;
  final String growingTipHi;

  /// Optional local bundled photograph path (e.g. `assets/images/crops/rice.jpg`).
  final String? imageAsset;

  String displayName(AppLanguage lang) =>
      lang == AppLanguage.hi ? nameHi : nameEn;

  String growingTip(AppLanguage lang) =>
      lang == AppLanguage.hi ? growingTipHi : growingTipEn;
}

/// General pest/disease educational reference tied to real model conditions.
class PestDiseaseGuide {
  const PestDiseaseGuide({
    required this.id,
    required this.title,
    required this.cropName,
    required this.category,
    required this.symptoms,
    required this.prevention,
    required this.icon,
  });

  final String id;
  final String title;
  final String cropName;
  final String category;
  final String symptoms;
  final String prevention;
  final IconData icon;
}

/// General cultivation best-practice tip (non-fabricated reference guidance).
class CultivationTip {
  const CultivationTip({
    required this.titleEn,
    required this.titleHi,
    required this.bodyEn,
    required this.bodyHi,
    required this.icon,
  });

  final String titleEn;
  final String titleHi;
  final String bodyEn;
  final String bodyHi;
  final IconData icon;

  String title(AppLanguage lang) => lang == AppLanguage.hi ? titleHi : titleEn;
  String body(AppLanguage lang) => lang == AppLanguage.hi ? bodyHi : bodyEn;
}

/// Verified catalog whose 14 ML-supported crops cover ALL 38 labels in
/// `assets/ml/labels.txt` exactly.
class CropCatalog {
  static const List<CropInfo> mlSupportedCrops = [
    CropInfo(
      id: 'apple',
      nameEn: 'Apple',
      nameHi: 'सेब',
      isMlSupported: true,
      modelClassPrefix: 'Apple___',
      modelClasses: [
        'Apple___Apple_scab',
        'Apple___Black_rot',
        'Apple___Cedar_apple_rust',
        'Apple___healthy',
      ],
      icon: Icons.eco_outlined,
      tint: Color(0xFFD1495B),
      imageAsset: 'assets/images/crops/apple.jpg',
      growingTipEn: 'Prune for open canopy airflow and remove fallen leaves.',
      growingTipHi: 'हवा के प्रवाह के लिए छंटाई करें और गिरी पत्तियाँ हटाएँ।',
    ),
    CropInfo(
      id: 'blueberry',
      nameEn: 'Blueberry',
      nameHi: 'ब्लूबेरी',
      isMlSupported: true,
      modelClassPrefix: 'Blueberry___',
      modelClasses: ['Blueberry___healthy'],
      icon: Icons.grain_outlined,
      tint: Color(0xFF4361EE),
      imageAsset: 'assets/images/crops/blueberry.jpg',
      growingTipEn:
          'Maintain acidic, well-drained soil (pH 4.5–5.5) with mulch.',
      growingTipHi: 'अम्लीय और जल-निकासी वाली मिट्टी (pH 4.5–5.5) बनाए रखें।',
    ),
    CropInfo(
      id: 'cherry',
      nameEn: 'Cherry',
      nameHi: 'चेरी',
      isMlSupported: true,
      modelClassPrefix: 'Cherry_(including_sour)___',
      modelClasses: [
        'Cherry_(including_sour)___Powdery_mildew',
        'Cherry_(including_sour)___healthy',
      ],
      icon: Icons.spa_outlined,
      tint: Color(0xFFB51748),
      imageAsset: 'assets/images/crops/cherry.jpg',
      growingTipEn: 'Ensure full sun and avoid overhead evening watering.',
      growingTipHi:
          'पर्याप्त धूप दें और शाम को पत्तियों पर पानी डालने से बचें।',
    ),
    CropInfo(
      id: 'corn',
      nameEn: 'Maize',
      nameHi: 'मक्का',
      imageAsset: 'assets/images/crops/maize.jpg',
      isMlSupported: true,
      modelClassPrefix: 'Corn_(maize)___',
      modelClasses: [
        'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot',
        'Corn_(maize)___Common_rust_',
        'Corn_(maize)___Northern_Leaf_Blight',
        'Corn_(maize)___healthy',
      ],
      icon: Icons.grass_outlined,
      tint: Color(0xFFD99B26),
      growingTipEn: 'Space rows cleanly and rotate with legumes each season.',
      growingTipHi: 'कतारों में उचित दूरी रखें और हर मौसम में फसल चक्र अपनाएँ।',
    ),
    CropInfo(
      id: 'grape',
      nameEn: 'Grape',
      nameHi: 'अंगूर',
      isMlSupported: true,
      modelClassPrefix: 'Grape___',
      modelClasses: [
        'Grape___Black_rot',
        'Grape___Esca_(Black_Measles)',
        'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)',
        'Grape___healthy',
      ],
      icon: Icons.bubble_chart_outlined,
      tint: Color(0xFF6A4C93),
      imageAsset: 'assets/images/crops/grape.jpg',
      growingTipEn: 'Train vines on trellises to keep clusters dry and sunlit.',
      growingTipHi: 'बेलों को सहारे पर चढ़ाएँ ताकि गुच्छों को धूप और हवा मिले।',
    ),
    CropInfo(
      id: 'orange',
      nameEn: 'Orange',
      nameHi: 'संतरा',
      isMlSupported: true,
      modelClassPrefix: 'Orange___',
      modelClasses: ['Orange___Haunglongbing_(Citrus_greening)'],
      icon: Icons.brightness_5_outlined,
      tint: Color(0xFFE87A1E),
      imageAsset: 'assets/images/crops/orange.jpg',
      growingTipEn:
          'Inspect new shoots regularly and water deeply at the root zone.',
      growingTipHi:
          'नई कोपलों की नियमित जाँच करें और जड़ों में गहरी सिंचाई करें।',
    ),
    CropInfo(
      id: 'peach',
      nameEn: 'Peach',
      nameHi: 'आड़ू',
      isMlSupported: true,
      modelClassPrefix: 'Peach___',
      modelClasses: [
        'Peach___Bacterial_spot',
        'Peach___healthy',
      ],
      icon: Icons.park_outlined,
      tint: Color(0xFFE07A5F),
      imageAsset: 'assets/images/crops/peach.jpg',
      growingTipEn:
          'Avoid excessive nitrogen to reduce overly soft, vulnerable foliage.',
      growingTipHi:
          'अधिक नाइट्रोजन से बचें ताकि पत्तियाँ स्वस्थ और मज़बूत रहें।',
    ),
    CropInfo(
      id: 'pepper_bell',
      nameEn: 'Capsicum & Chilli',
      nameHi: 'शिमला मिर्च व मिर्च',
      imageAsset: 'assets/images/crops/capsicum_chilli.jpg',
      isMlSupported: true,
      modelClassPrefix: 'Pepper,_bell___',
      modelClasses: [
        'Pepper,_bell___Bacterial_spot',
        'Pepper,_bell___healthy',
      ],
      icon: Icons.local_florist_outlined,
      tint: Color(0xFF2D936C),
      growingTipEn:
          'Use drip or base watering and keep foliage dry after dusk.',
      growingTipHi: 'ड्रिप या जड़ में पानी दें और शाम को पत्तियाँ सूखी रखें।',
    ),
    CropInfo(
      id: 'potato',
      nameEn: 'Potato',
      nameHi: 'आलू',
      imageAsset: 'assets/images/crops/potato.jpg',
      isMlSupported: true,
      modelClassPrefix: 'Potato___',
      modelClasses: [
        'Potato___Early_blight',
        'Potato___Late_blight',
        'Potato___healthy',
      ],
      icon: Icons.terrain_outlined,
      tint: Color(0xFF8D6E63),
      growingTipEn:
          'Hill soil around stems and watch leaves after humid weather.',
      growingTipHi:
          'तनों के पास मिट्टी चढ़ाएँ और नमी के बाद पत्तियों की जाँच करें।',
    ),
    CropInfo(
      id: 'raspberry',
      nameEn: 'Raspberry',
      nameHi: 'रसभरी',
      isMlSupported: true,
      modelClassPrefix: 'Raspberry___',
      modelClasses: ['Raspberry___healthy'],
      icon: Icons.forest_outlined,
      tint: Color(0xFFC93B5B),
      imageAsset: 'assets/images/crops/raspberry.jpg',
      growingTipEn: 'Prune spent canes promptly to reduce fungal pressure.',
      growingTipHi: 'सूखी टहनियों की समय पर छंटाई करें ताकि फफूंद न फैले।',
    ),
    CropInfo(
      id: 'soybean',
      nameEn: 'Soybean',
      nameHi: 'सोयाबीन',
      isMlSupported: true,
      modelClassPrefix: 'Soybean___',
      modelClasses: ['Soybean___healthy'],
      icon: Icons.energy_savings_leaf_outlined,
      tint: Color(0xFF558B2F),
      imageAsset: 'assets/images/crops/soybean.jpg',
      growingTipEn:
          'Maintain good drainage and monitor lower leaves during flowering.',
      growingTipHi: 'जल निकासी अच्छी रखें और फूल आने पर निचली पत्तियाँ देखें।',
    ),
    CropInfo(
      id: 'squash',
      nameEn: 'Squash',
      nameHi: 'कद्दू / स्क्वैश',
      isMlSupported: true,
      modelClassPrefix: 'Squash___',
      modelClasses: ['Squash___Powdery_mildew'],
      icon: Icons.nature_outlined,
      tint: Color(0xFFD9822B),
      imageAsset: 'assets/images/crops/squash.jpg',
      growingTipEn:
          'Give vines generous spacing to prevent powdery mildew spread.',
      growingTipHi:
          'पाउडरी मिल्ड्यू रोकने के लिए बेलों में पर्याप्त दूरी रखें।',
    ),
    CropInfo(
      id: 'strawberry',
      nameEn: 'Strawberry',
      nameHi: 'स्ट्रॉबेरी',
      isMlSupported: true,
      modelClassPrefix: 'Strawberry___',
      modelClasses: [
        'Strawberry___Leaf_scorch',
        'Strawberry___healthy',
      ],
      icon: Icons.favorite_border_rounded,
      tint: Color(0xFFD62828),
      imageAsset: 'assets/images/crops/strawberry.jpg',
      growingTipEn:
          'Mulch beneath plants to keep fruit and lower leaves off damp soil.',
      growingTipHi: 'गीली मिट्टी से बचाने के लिए पौधों के नीचे मल्च बिछाएँ।',
    ),
    CropInfo(
      id: 'tomato',
      nameEn: 'Tomato',
      nameHi: 'टमाटर',
      imageAsset: 'assets/images/crops/tomato.jpg',
      isMlSupported: true,
      modelClassPrefix: 'Tomato___',
      modelClasses: [
        'Tomato___Bacterial_spot',
        'Tomato___Early_blight',
        'Tomato___Late_blight',
        'Tomato___Leaf_Mold',
        'Tomato___Septoria_leaf_spot',
        'Tomato___Spider_mites Two-spotted_spider_mite',
        'Tomato___Target_Spot',
        'Tomato___Tomato_Yellow_Leaf_Curl_Virus',
        'Tomato___Tomato_mosaic_virus',
        'Tomato___healthy',
      ],
      icon: Icons.wb_sunny_outlined,
      tint: Color(0xFFC83E37),
      growingTipEn:
          'Stake vines, remove lower soil-touching leaves, and water at the base.',
      growingTipHi: 'पौधे को सहारा दें, मिट्टी छूने वाली निचली पत्तियाँ हटाएँ।',
    ),
  ];

  /// Clearly marked informational-only crops (NOT in the 38-class ML model).
  static const List<CropInfo> infoOnlyCrops = [
    CropInfo(
      id: 'rice',
      nameEn: 'Rice',
      nameHi: 'धान',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.waves_outlined,
      tint: Color(0xFF4F772D),
      imageAsset: 'assets/images/crops/rice.jpg',
      growingTipEn:
          'Maintain proper field water depth and monitor for leaf blast during humid spells.',
      growingTipHi:
          'खेत में उचित जल स्तर बनाए रखें और नमी के समय पत्तियों के झुलसा रोग पर ध्यान दें।',
    ),
    CropInfo(
      id: 'brinjal',
      nameEn: 'Brinjal',
      nameHi: 'बैंगन',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.eco_outlined,
      tint: Color(0xFF5E3577),
      imageAsset: 'assets/images/crops/brinjal.jpg',
      growingTipEn:
          'Ensure good drainage and inspect shoots regularly for borers and leaf spots.',
      growingTipHi:
          'जल निकासी अच्छी रखें और तनों व पत्तियों की कीट व धब्बों के लिए नियमित जाँच करें।',
    ),
    CropInfo(
      id: 'okra',
      nameEn: 'Okra',
      nameHi: 'भिंडी',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.eco_outlined,
      tint: Color(0xFF43803A),
      imageAsset: 'assets/images/crops/okra.jpg',
      growingTipEn:
          'Harvest tender pods regularly and watch undersides of leaves for yellow vein mosaic vectors.',
      growingTipHi:
          'कोमल फलियाँ नियमित तोड़ें और पत्तियों की निचली सतह पर कीटों की निगरानी करें।',
    ),
    CropInfo(
      id: 'cucumber',
      nameEn: 'Cucumber',
      nameHi: 'खीरा',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.spa_outlined,
      tint: Color(0xFF2E7D32),
      imageAsset: 'assets/images/crops/cucumber.jpg',
      growingTipEn:
          'Train vines for airflow and water at the soil base to reduce downy mildew.',
      growingTipHi:
          'हवा के प्रवाह के लिए बेलों को सहारा दें और फफूंद रोकने के लिए जड़ों में पानी दें।',
    ),
    CropInfo(
      id: 'bitter_gourd',
      nameEn: 'Bitter Gourd',
      nameHi: 'करेला',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.nature_outlined,
      tint: Color(0xFF33691E),
      imageAsset: 'assets/images/crops/bitter_gourd.jpg',
      growingTipEn:
          'Use a sturdy trellis to keep fruits clean and improve sunlight across the canopy.',
      growingTipHi:
          'फलों को साफ रखने और पर्याप्त धूप देने के लिए मज़बूत मचान/सहारे का उपयोग करें।',
    ),
    CropInfo(
      id: 'wheat',
      nameEn: 'Wheat',
      nameHi: 'गेहूँ',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.bakery_dining_outlined,
      tint: Color(0xFFC29B38),
      imageAsset: 'assets/images/crops/wheat.jpg',
      growingTipEn:
          'Monitor leaf rust in cool humid spells and avoid over-irrigation at grain fill.',
      growingTipHi:
          'ठंडी नमी में रतुआ की निगरानी करें और दाना भरते समय अधिक सिंचाई से बचें।',
    ),
    CropInfo(
      id: 'mango',
      nameEn: 'Mango',
      nameHi: 'आम',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.wb_twilight_outlined,
      tint: Color(0xFFEB9C35),
      imageAsset: 'assets/images/crops/mango.jpg',
      growingTipEn:
          'Prune crowded branches after harvest to support flowering airflow.',
      growingTipHi: 'तुड़ाई के बाद घनी शाखाओं की छंटाई करें ताकि हवा आ सके।',
    ),
    CropInfo(
      id: 'onion',
      nameEn: 'Onion',
      nameHi: 'प्याज़',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.circle_outlined,
      tint: Color(0xFF8E445D),
      imageAsset: 'assets/images/crops/onion.jpg',
      growingTipEn:
          'Grow in well-drained beds and stop irrigation shortly before bulb harvest.',
      growingTipHi:
          'अच्छी जल निकासी वाली क्यारियों में उगाएँ और कंद खुदाई से पहले सिंचाई बंद करें।',
    ),
    CropInfo(
      id: 'cotton',
      nameEn: 'Cotton',
      nameHi: 'कपास',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.cloud_outlined,
      tint: Color(0xFF6C757D),
      imageAsset: 'assets/images/crops/cotton.jpg',
      growingTipEn:
          'Scout undersides of leaves for sucking pests; not yet covered by on-device ML.',
      growingTipHi:
          'पत्तियों के नीचे कीटों की जाँच करें; ऑन-डिवाइस ML में अभी शामिल नहीं।',
    ),
    CropInfo(
      id: 'banana',
      nameEn: 'Banana',
      nameHi: 'केला',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.eco_rounded,
      tint: Color(0xFFB5A642),
      imageAsset: 'assets/images/crops/banana.jpg',
      growingTipEn:
          'Keep soil moist yet well-drained; remove severely yellowed old leaves.',
      growingTipHi:
          'मिट्टी नम पर जलभराव मुक्त रखें; पुरानी पीली पत्तियाँ हटाएँ।',
    ),
    CropInfo(
      id: 'citrus',
      nameEn: 'Citrus',
      nameHi: 'नींबू वर्गीय',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.brightness_5_outlined,
      tint: Color(0xFFEF7E1A),
      imageAsset: 'assets/images/crops/citrus.jpg',
      growingTipEn:
          'Inspect new shoots for leaf miners and psyllids and water deeply at the root zone.',
      growingTipHi:
          'नई कोपलों की कीटों के लिए जाँच करें और जड़ों में गहरी सिंचाई करें।',
    ),
    CropInfo(
      id: 'sugarcane',
      nameEn: 'Sugarcane',
      nameHi: 'गन्ना',
      isMlSupported: false,
      modelClassPrefix: '',
      modelClasses: [],
      icon: Icons.align_vertical_bottom_outlined,
      tint: Color(0xFF386641),
      growingTipEn:
          'Ensure balanced moisture and use healthy disease-free seed setts.',
      growingTipHi:
          'संतुलित नमी बनाए रखें और रोगमुक्त स्वस्थ बीज सेट का उपयोग करें।',
    ),
  ];

  /// Ordered IDs for the 15-crop "Popular crops" photographic selection grid.
  static const List<String> popularCropIds = [
    'rice',
    'tomato',
    'pepper_bell',
    'brinjal',
    'corn',
    'okra',
    'cucumber',
    'bitter_gourd',
    'wheat',
    'mango',
    'onion',
    'potato',
    'cotton',
    'banana',
    'citrus',
  ];

  /// The 15 popular crops displayed on the "Select your crops" screen, in order.
  static List<CropInfo> get popularCrops => [
    for (final id in popularCropIds)
      if (findById(id) != null) findById(id)!,
  ];

  static const List<CropInfo> allCrops = [
    ...mlSupportedCrops,
    ...infoOnlyCrops,
  ];

  static CropInfo? findById(String id) {
    for (final crop in allCrops) {
      if (crop.id == id) return crop;
    }
    return null;
  }

  static List<String> get allMlModelLabels => [
    for (final crop in mlSupportedCrops) ...crop.modelClasses,
  ];

  static const List<PestDiseaseGuide> pestDiseaseGuides = [
    PestDiseaseGuide(
      id: 'early_blight',
      title: 'Early Blight',
      cropName: 'Tomato & Potato',
      category: 'Fungal',
      symptoms:
          'Concentric dark brown rings on older lower leaves with yellow halos.',
      prevention:
          'Mulch soil, water at the base, remove infected lower leaves promptly.',
      icon: Icons.coronavirus_outlined,
    ),
    PestDiseaseGuide(
      id: 'powdery_mildew',
      title: 'Powdery Mildew',
      cropName: 'Squash & Cherry',
      category: 'Fungal',
      symptoms:
          'White powdery coating across upper leaf surfaces during humid days.',
      prevention:
          'Space plants for airflow and avoid excessive shade or crowding.',
      icon: Icons.grain_outlined,
    ),
    PestDiseaseGuide(
      id: 'bacterial_spot',
      title: 'Bacterial Spot',
      cropName: 'Tomato, Pepper & Peach',
      category: 'Bacterial',
      symptoms:
          'Small water-soaked spots that turn dark brown with ragged edges.',
      prevention: 'Use clean seed/tools and avoid working in wet foliage.',
      icon: Icons.blur_on_outlined,
    ),
    PestDiseaseGuide(
      id: 'spider_mites',
      title: 'Two-Spotted Spider Mites',
      cropName: 'Tomato',
      category: 'Pest',
      symptoms:
          'Fine stippling, yellowing flecks, and delicate webbing beneath leaves.',
      prevention:
          'Check leaf undersides during hot dry weather and rinse dust gently.',
      icon: Icons.bug_report_outlined,
    ),
  ];

  static const List<CultivationTip> cultivationTips = [
    CultivationTip(
      titleEn: 'Water the roots, not the leaves',
      titleHi: 'जड़ों में पानी दें, पत्तियों पर नहीं',
      bodyEn:
          'Morning base watering keeps foliage dry and lowers fungal disease risk.',
      bodyHi:
          'सुबह जड़ों के पास पानी देने से पत्तियाँ सूखी रहती हैं और फफूंद घटती है।',
      icon: Icons.water_drop_outlined,
    ),
    CultivationTip(
      titleEn: 'Inspect undersides weekly',
      titleHi: 'सप्ताह में एक बार पत्तियों के नीचे देखें',
      bodyEn:
          'Many pests and early spots appear on the lower leaf surface first.',
      bodyHi:
          'ज़्यादातर कीट और शुरुआती धब्बे पहले पत्तियों की निचली सतह पर दिखते हैं।',
      icon: Icons.search_rounded,
    ),
    CultivationTip(
      titleEn: 'Take clear daylight scan photos',
      titleHi: 'दिन की साफ रोशनी में स्कैन फ़ोटो लें',
      bodyEn:
          'Center one leaf in bright indirect light for stronger ML & AI accuracy.',
      bodyHi:
          'बेहतर ML और AI जाँच के लिए एक पत्ती को साफ रोशनी में केंद्र में रखें।',
      icon: Icons.wb_sunny_outlined,
    ),
  ];
}
