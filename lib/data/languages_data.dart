import 'dart:ui' show Color;

import '../models/language_model.dart';

/// The 12 languages of Learnify with their complete alphabets.
///
/// Alphabet lines use the format:  letter|sound|example word|English meaning
class LanguagesData {
  LanguagesData._();

  static Language byId(String id) =>
      all.firstWhere((Language l) => l.id == id, orElse: () => all.first);

  static final List<Language> all = <Language>[
    Language(
      id: 'bn',
      name: 'Bangla',
      nativeName: 'বাংলা',
      code: 'bn-BD',
      flag: '🇧🇩',
      scriptName: 'Bengali Script',
      ttsLocale: 'bn-BD',
      sttLocale: 'bn_BD',
      color: const Color(0xFF58CC02),
      alphabet: _parse(_bn),
    ),
    Language(
      id: 'en',
      name: 'English',
      nativeName: 'English',
      code: 'en-US',
      flag: '🇬🇧',
      scriptName: 'Latin Script',
      ttsLocale: 'en-US',
      sttLocale: 'en_US',
      color: const Color(0xFF1CB0F6),
      alphabet: _parse(_en),
    ),
    Language(
      id: 'de',
      name: 'German',
      nativeName: 'Deutsch',
      code: 'de-DE',
      flag: '🇩🇪',
      scriptName: 'Latin Script',
      ttsLocale: 'de-DE',
      sttLocale: 'de_DE',
      color: const Color(0xFFFFC800),
      alphabet: _parse(_de),
    ),
    Language(
      id: 'fr',
      name: 'French',
      nativeName: 'Français',
      code: 'fr-FR',
      flag: '🇫🇷',
      scriptName: 'Latin Script',
      ttsLocale: 'fr-FR',
      sttLocale: 'fr_FR',
      color: const Color(0xFF5B7CFA),
      alphabet: _parse(_fr),
    ),
    Language(
      id: 'pt',
      name: 'Portuguese',
      nativeName: 'Português',
      code: 'pt-PT',
      flag: '🇵🇹',
      scriptName: 'Latin Script',
      ttsLocale: 'pt-PT',
      sttLocale: 'pt_PT',
      color: const Color(0xFFFF9600),
      alphabet: _parse(_pt),
    ),
    Language(
      id: 'es',
      name: 'Spanish',
      nativeName: 'Español',
      code: 'es-ES',
      flag: '🇪🇸',
      scriptName: 'Latin Script',
      ttsLocale: 'es-ES',
      sttLocale: 'es_ES',
      color: const Color(0xFFFF4B4B),
      alphabet: _parse(_es),
    ),
    Language(
      id: 'ko',
      name: 'Korean',
      nativeName: '한국어',
      code: 'ko-KR',
      flag: '🇰🇷',
      scriptName: 'Hangul',
      ttsLocale: 'ko-KR',
      sttLocale: 'ko_KR',
      color: const Color(0xFFCE82FF),
      alphabet: _parse(_ko),
    ),
    Language(
      id: 'hi',
      name: 'Hindi',
      nativeName: 'हिन्दी',
      code: 'hi-IN',
      flag: '🇮🇳',
      scriptName: 'Devanagari',
      ttsLocale: 'hi-IN',
      sttLocale: 'hi_IN',
      color: const Color(0xFFFF86D0),
      alphabet: _parse(_hi),
    ),
    Language(
      id: 'ur',
      name: 'Urdu',
      nativeName: 'اردو',
      code: 'ur-PK',
      flag: '🇵🇰',
      scriptName: 'Nastaliq (Arabic script)',
      ttsLocale: 'ur-PK',
      sttLocale: 'ur_PK',
      isRtl: true,
      color: const Color(0xFF00CD9C),
      alphabet: _parse(_ur),
    ),
    Language(
      id: 'ar',
      name: 'Arabic',
      nativeName: 'العربية',
      code: 'ar-SA',
      flag: '🇸🇦',
      scriptName: 'Arabic Script',
      ttsLocale: 'ar-SA',
      sttLocale: 'ar_SA',
      isRtl: true,
      color: const Color(0xFF2BB673),
      alphabet: _parse(_ar),
    ),
    Language(
      id: 'zh',
      name: 'Chinese',
      nativeName: '中文',
      code: 'zh-CN',
      flag: '🇨🇳',
      scriptName: 'Hanzi',
      ttsLocale: 'zh-CN',
      sttLocale: 'zh_CN',
      color: const Color(0xFFEA2B2B),
      alphabet: _parse(_zh),
    ),
    Language(
      id: 'ja',
      name: 'Japanese',
      nativeName: '日本語',
      code: 'ja-JP',
      flag: '🇯🇵',
      scriptName: 'Hiragana + Katakana',
      ttsLocale: 'ja-JP',
      sttLocale: 'ja_JP',
      color: const Color(0xFFFF6B8A),
      alphabet: _parse(_ja),
    ),
  ];

  /// Turns the compact multi-line alphabet text into [AlphabetLetter]s.
  static List<AlphabetLetter> _parse(String data) {
    final List<AlphabetLetter> out = <AlphabetLetter>[];
    for (final String raw in data.split('\n')) {
      final String line = raw.trim();
      if (line.isEmpty) continue;
      final List<String> p = line.split('|');
      if (p.length < 4) continue;
      out.add(AlphabetLetter(
        letter: p[0].trim(),
        pronunciation: p[1].trim(),
        exampleWord: p[2].trim(),
        exampleMeaning: p[3].trim(),
      ));
    }
    return out;
  }

  // ------------------------------------------------------------------ Bangla
  static const String _bn = '''
অ|o|অনেক|many
আ|aa|আম|mango
ই|i|ইট|brick
ঈ|ee|ঈগল|eagle
উ|u|উট|camel
ঊ|oo|ঊর্মি|wave
ঋ|ri|ঋষি|sage
এ|e|এক|one
ঐ|oi|ঐশ্বর্য|wealth
ও|o|ওজন|weight
ঔ|ou|ঔষধ|medicine
ক|ko|কলম|pen
খ|kho|খাতা|notebook
গ|go|গরু|cow
ঘ|gho|ঘর|house
ঙ|ngo|বাংলা|Bangla
চ|cho|চাঁদ|moon
ছ|chho|ছাতা|umbrella
জ|jo|জল|water
ঝ|jho|ঝড়|storm
ঞ|no|মিঞা|sir
ট|to|টাকা|money
ঠ|tho|ঠোঁট|lip
ড|do|ডিম|egg
ঢ|dho|ঢাক|drum
ণ|no|বাণী|message
ত|to|তারা|star
থ|tho|থালা|plate
দ|do|দুধ|milk
ধ|dho|ধান|rice plant
ন|no|নদী|river
প|po|পাখি|bird
ফ|pho|ফুল|flower
ব|bo|বই|book
ভ|bho|ভাত|rice
ম|mo|মাছ|fish
য|jo|যাত্রা|journey
র|ro|রং|colour
ল|lo|লাল|red
শ|sho|শিশু|child
ষ|sho|ষাঁড়|bull
স|sho|সূর্য|sun
হ|ho|হাত|hand
ড়|ro|বড়|big
ঢ়|rho|আষাঢ়|Ashar month
য়|yo|ময়ূর|peacock
ৎ|t|বিদ্যুৎ|electricity
ং|ng|বাংলা|Bangla
ঃ|h|দুঃখ|sorrow
ঁ|n|চাঁদ|moon
''';

  // ----------------------------------------------------------------- English
  static const String _en = '''
A|ay|Apple|apple
B|bee|Ball|ball
C|see|Cat|cat
D|dee|Dog|dog
E|ee|Egg|egg
F|eff|Fish|fish
G|gee|Goat|goat
H|aitch|Hat|hat
I|eye|Ice|ice
J|jay|Juice|juice
K|kay|Key|key
L|ell|Lion|lion
M|em|Moon|moon
N|en|Nest|nest
O|oh|Orange|orange
P|pee|Pen|pen
Q|cue|Queen|queen
R|ar|Rain|rain
S|ess|Sun|sun
T|tee|Tree|tree
U|you|Umbrella|umbrella
V|vee|Violin|violin
W|double-you|Water|water
X|ex|Xylophone|xylophone
Y|why|Yellow|yellow
Z|zee|Zebra|zebra
''';

  // ------------------------------------------------------------------ German
  static const String _de = '''
A|ah|Apfel|apple
B|beh|Banane|banana
C|tseh|Computer|computer
D|deh|Dach|roof
E|eh|Esel|donkey
F|eff|Fisch|fish
G|geh|Garten|garden
H|hah|Haus|house
I|ee|Igel|hedgehog
J|yot|Jacke|jacket
K|kah|Katze|cat
L|ell|Lampe|lamp
M|emm|Milch|milk
N|enn|Nase|nose
O|oh|Orange|orange
P|peh|Pizza|pizza
Q|koo|Quelle|spring
R|err|Regen|rain
S|ess|Sonne|sun
T|teh|Tisch|table
U|oo|Uhr|clock
V|fow|Vogel|bird
W|veh|Wasser|water
X|iks|Xylofon|xylophone
Y|ypsilon|Yoga|yoga
Z|tset|Zug|train
Ä|eh (umlaut)|Äpfel|apples
Ö|er (umlaut)|Öl|oil
Ü|ue (umlaut)|Übung|exercise
ß|ess-tset|Straße|street
''';

  // ------------------------------------------------------------------ French
  static const String _fr = '''
A|a|Avion|plane
B|bé|Bateau|boat
C|cé|Chat|cat
D|dé|Dent|tooth
E|e|Eau|water
F|effe|Fleur|flower
G|gé|Gâteau|cake
H|ache|Hôtel|hotel
I|i|Île|island
J|ji|Jardin|garden
K|ka|Kiwi|kiwi
L|elle|Lune|moon
M|emme|Maison|house
N|enne|Nuit|night
O|o|Oiseau|bird
P|pé|Pain|bread
Q|ku|Quatre|four
R|erre|Rouge|red
S|esse|Soleil|sun
T|té|Table|table
U|u|Usine|factory
V|vé|Vélo|bicycle
W|double vé|Wagon|wagon
X|iks|Xylophone|xylophone
Y|i grec|Yaourt|yogurt
Z|zède|Zèbre|zebra
é|é (acute)|Été|summer
è|è (grave)|Mère|mother
ê|ê (circumflex)|Fête|party
à|à (grave)|Là|there
â|â (circumflex)|Âge|age
ç|ç (cedilla)|Français|French
ô|ô (circumflex)|Côte|coast
ù|ù (grave)|Où|where
û|û (circumflex)|Sûr|sure
ë|ë (diaeresis)|Noël|Christmas
ï|ï (diaeresis)|Maïs|corn
œ|œ (ligature)|Œuf|egg
''';

  // -------------------------------------------------------------- Portuguese
  static const String _pt = '''
A|a|Amigo|friend
B|bê|Bola|ball
C|cê|Casa|house
D|dê|Dedo|finger
E|é|Escola|school
F|efe|Faca|knife
G|gê|Gato|cat
H|agá|Hotel|hotel
I|i|Ilha|island
J|jota|Janela|window
K|cá|Kiwi|kiwi
L|ele|Lua|moon
M|eme|Mesa|table
N|ene|Navio|ship
O|o|Olho|eye
P|pê|Pão|bread
Q|quê|Queijo|cheese
R|erre|Rio|river
S|esse|Sol|sun
T|tê|Terra|earth
U|u|Uva|grape
V|vê|Vaca|cow
W|dáblio|Whisky|whisky
X|xis|Xícara|cup
Y|ípsilon|Yoga|yoga
Z|zê|Zebra|zebra
á|á (acute)|Árvore|tree
â|â (circumflex)|Lâmpada|lamp
ã|ã (tilde)|Mãe|mother
ç|ç (cedilla)|Coração|heart
é|é (acute)|Café|coffee
ê|ê (circumflex)|Você|you
í|í (acute)|Saída|exit
ó|ó (acute)|Avó|grandmother
ô|ô (circumflex)|Avô|grandfather
õ|õ (tilde)|Limões|lemons
ú|ú (acute)|Último|last
''';

  // ----------------------------------------------------------------- Spanish
  static const String _es = '''
A|a|Agua|water
B|be|Barco|ship
C|ce|Casa|house
D|de|Dedo|finger
E|e|Escuela|school
F|efe|Flor|flower
G|ge|Gato|cat
H|hache|Huevo|egg
I|i|Isla|island
J|jota|Jugo|juice
K|ka|Kilo|kilo
L|ele|Luna|moon
M|eme|Mesa|table
N|ene|Nube|cloud
Ñ|eñe|Año|year
O|o|Ojo|eye
P|pe|Perro|dog
Q|cu|Queso|cheese
R|erre|Rojo|red
S|ese|Sol|sun
T|te|Tren|train
U|u|Uva|grape
V|uve|Vaca|cow
W|doble ve|Wifi|wifi
X|equis|Xilófono|xylophone
Y|i griega|Yo|I
Z|zeta|Zapato|shoe
á|á (acute)|Papá|dad
é|é (acute)|Café|coffee
í|í (acute)|Día|day
ó|ó (acute)|Canción|song
ú|ú (acute)|Menú|menu
ü|ü (diaeresis)|Pingüino|penguin
''';

  // ------------------------------------------------------------------ Korean
  static const String _ko = '''
ㄱ|g / k|가방|bag
ㄴ|n|나무|tree
ㄷ|d / t|다리|leg
ㄹ|r / l|라면|ramen
ㅁ|m|마음|heart
ㅂ|b / p|바다|sea
ㅅ|s|사과|apple
ㅇ|ng / silent|아이|child
ㅈ|j|자전거|bicycle
ㅊ|ch|치마|skirt
ㅋ|k|코|nose
ㅌ|t|토끼|rabbit
ㅍ|p|포도|grape
ㅎ|h|하늘|sky
ㄲ|kk|까치|magpie
ㄸ|tt|딸기|strawberry
ㅃ|pp|뿌리|root
ㅆ|ss|쓰레기|trash
ㅉ|jj|짜장면|jajangmyeon
ㅏ|a|아기|baby
ㅑ|ya|야구|baseball
ㅓ|eo|어머니|mother
ㅕ|yeo|여자|woman
ㅗ|o|오리|duck
ㅛ|yo|요리|cooking
ㅜ|u|우유|milk
ㅠ|yu|유리|glass
ㅡ|eu|음악|music
ㅣ|i|이름|name
ㅐ|ae|개|dog
ㅔ|e|게|crab
ㅒ|yae|얘기|talk
ㅖ|ye|예쁘다|pretty
ㅘ|wa|와인|wine
ㅙ|wae|왜|why
ㅚ|oe|외국|foreign country
ㅝ|wo|원|won
ㅞ|we|웨이터|waiter
ㅟ|wi|위|top
ㅢ|ui|의사|doctor
''';

  // ------------------------------------------------------------------- Hindi
  static const String _hi = '''
अ|a|अनार|pomegranate
आ|aa|आम|mango
इ|i|इमली|tamarind
ई|ee|ईख|sugarcane
उ|u|उल्लू|owl
ऊ|oo|ऊन|wool
ऋ|ri|ऋषि|sage
ए|e|एक|one
ऐ|ai|ऐनक|spectacles
ओ|o|ओखली|mortar
औ|au|औरत|woman
अं|an|अंगूर|grapes
अः|ah|अतः|therefore
क|ka|कमल|lotus
ख|kha|खरगोश|rabbit
ग|ga|गाय|cow
घ|gha|घर|house
ङ|nga|वाङ्मय|literature
च|cha|चम्मच|spoon
छ|chha|छतरी|umbrella
ज|ja|जहाज़|ship
झ|jha|झंडा|flag
ञ|nya|पञ्च|five
ट|ta|टमाटर|tomato
ठ|tha|ठंड|cold
ड|da|डमरू|small drum
ढ|dha|ढोल|drum
ण|na|बाण|arrow
त|ta|तारा|star
थ|tha|थैला|bag
द|da|दरवाज़ा|door
ध|dha|धनुष|bow
न|na|नल|tap
प|pa|पतंग|kite
फ|pha|फल|fruit
ब|ba|बंदर|monkey
भ|bha|भालू|bear
म|ma|मछली|fish
य|ya|यात्रा|journey
र|ra|रोटी|bread
ल|la|लड्डू|laddu
व|va|वन|forest
श|sha|शेर|lion
ष|sha|षट्कोण|hexagon
स|sa|सेब|apple
ह|ha|हाथी|elephant
क्ष|ksha|क्षमा|forgiveness
त्र|tra|त्रिशूल|trident
ज्ञ|gya|ज्ञान|knowledge
''';

  // -------------------------------------------------------------------- Urdu
  static const String _ur = '''
ا|alif|انار|pomegranate
ب|be|بطخ|duck
پ|pe|پانی|water
ت|te|تارا|star
ٹ|ṭe|ٹوپی|cap
ث|se|ثمر|fruit
ج|jeem|جہاز|ship
چ|che|چاند|moon
ح|he|حلوہ|halwa
خ|khe|خرگوش|rabbit
د|daal|دروازہ|door
ڈ|ḍaal|ڈاکٹر|doctor
ذ|zaal|ذہن|mind
ر|re|روٹی|bread
ڑ|ṛe|پہاڑ|mountain
ز|ze|زمین|earth
ژ|zhe|ژالہ|hail
س|seen|سیب|apple
ش|sheen|شیر|lion
ص|suad|صابن|soap
ض|zuad|ضرورت|need
ط|toe|طوطا|parrot
ظ|zoe|ظلم|cruelty
ع|ain|عینک|glasses
غ|ghain|غبارہ|balloon
ف|fe|فیل|elephant
ق|qaaf|قلم|pen
ک|kaaf|کتاب|book
گ|gaaf|گائے|cow
ل|laam|لڑکا|boy
م|meem|مچھلی|fish
ن|noon|ناک|nose
و|vao|وقت|time
ہ|he|ہاتھ|hand
ھ|do-chashmi he|پھل|fruit
ی|ye|یاد|memory
ے|baṛi ye|بچے|children
''';

  // ------------------------------------------------------------------ Arabic
  static const String _ar = '''
ا|alif|أسد|lion
ب|baa|باب|door
ت|taa|تفاح|apple
ث|thaa|ثعلب|fox
ج|jeem|جمل|camel
ح|haa|حصان|horse
خ|khaa|خبز|bread
د|daal|دب|bear
ذ|dhaal|ذئب|wolf
ر|raa|رجل|man
ز|zaay|زهرة|flower
س|seen|سمك|fish
ش|sheen|شمس|sun
ص|saad|صقر|falcon
ض|daad|ضفدع|frog
ط|taa (heavy)|طائر|bird
ظ|dhaa|ظرف|envelope
ع|ayn|عين|eye
غ|ghayn|غيمة|cloud
ف|faa|فيل|elephant
ق|qaaf|قمر|moon
ك|kaaf|كتاب|book
ل|laam|ليمون|lemon
م|meem|موز|banana
ن|noon|نجمة|star
ه|haa|هلال|crescent
و|waaw|ولد|boy
ي|yaa|يد|hand
''';

  // ----------------------------------------------------------------- Chinese
  static const String _zh = '''
一|yī|一个|one (of something)
二|èr|二月|February
三|sān|三天|three days
四|sì|四个|four (of something)
五|wǔ|五月|May
六|liù|六点|six o'clock
七|qī|七天|seven days
八|bā|八点|eight o'clock
九|jiǔ|九月|September
十|shí|十分|ten minutes
人|rén|大人|adult
大|dà|大小|size
小|xiǎo|小狗|puppy
中|zhōng|中国|China
国|guó|国家|country
日|rì|日本|Japan
月|yuè|月亮|moon
水|shuǐ|水果|fruit
火|huǒ|火车|train
山|shān|高山|high mountain
木|mù|树木|trees
口|kǒu|人口|population
手|shǒu|手机|mobile phone
你|nǐ|你好|hello
好|hǎo|好吃|delicious
我|wǒ|我们|we
他|tā|他们|they
爱|ài|爱情|love
家|jiā|家人|family
学|xué|学生|student
吃|chī|吃饭|eat a meal
喝|hē|喝水|drink water
谢|xiè|谢谢|thank you
再|zài|再见|goodbye
是|shì|是的|yes
不|bù|不是|is not
有|yǒu|有人|someone is there
''';

  // ---------------------------------------------------------------- Japanese
  static const String _ja = '''
あ|a|あめ|rain
い|i|いぬ|dog
う|u|うみ|sea
え|e|えき|station
お|o|おちゃ|tea
か|ka|かさ|umbrella
き|ki|きのこ|mushroom
く|ku|くつ|shoes
け|ke|けむり|smoke
こ|ko|こども|child
さ|sa|さかな|fish
し|shi|しお|salt
す|su|すし|sushi
せ|se|せかい|world
そ|so|そら|sky
た|ta|たまご|egg
ち|chi|ちず|map
つ|tsu|つくえ|desk
て|te|てがみ|letter
と|to|とり|bird
な|na|なつ|summer
に|ni|にく|meat
ぬ|nu|ぬの|cloth
ね|ne|ねこ|cat
の|no|のり|seaweed
は|ha|はな|flower
ひ|hi|ひこうき|airplane
ふ|fu|ふね|ship
へ|he|へや|room
ほ|ho|ほし|star
ま|ma|まど|window
み|mi|みず|water
む|mu|むし|insect
め|me|めがね|glasses
も|mo|もり|forest
や|ya|やま|mountain
ゆ|yu|ゆき|snow
よ|yo|よる|night
ら|ra|らくだ|camel
り|ri|りんご|apple
る|ru|るす|absence
れ|re|れんこん|lotus root
ろ|ro|ろうそく|candle
わ|wa|わに|crocodile
を|o (wo)|ほんをよむ|read a book
ん|n|ほん|book
ア|a|アイス|ice cream
イ|i|インク|ink
ウ|u|ウイスキー|whisky
エ|e|エアコン|air conditioner
オ|o|オレンジ|orange
カ|ka|カメラ|camera
キ|ki|キウイ|kiwi
ク|ku|クラス|class
ケ|ke|ケーキ|cake
コ|ko|コーヒー|coffee
サ|sa|サラダ|salad
シ|shi|シャツ|shirt
ス|su|スープ|soup
セ|se|セーター|sweater
ソ|so|ソファ|sofa
タ|ta|タクシー|taxi
チ|chi|チーズ|cheese
ツ|tsu|ツアー|tour
テ|te|テレビ|television
ト|to|トマト|tomato
ナ|na|ナイフ|knife
ニ|ni|ニュース|news
ヌ|nu|ヌードル|noodle
ネ|ne|ネクタイ|necktie
ノ|no|ノート|notebook
ハ|ha|ハム|ham
ヒ|hi|ヒーター|heater
フ|fu|フォーク|fork
ヘ|he|ヘリコプター|helicopter
ホ|ho|ホテル|hotel
マ|ma|マスク|mask
ミ|mi|ミルク|milk
ム|mu|ムービー|movie
メ|me|メール|email
モ|mo|モデル|model
ヤ|ya|ヤクルト|Yakult
ユ|yu|ユーモア|humour
ヨ|yo|ヨーグルト|yogurt
ラ|ra|ラジオ|radio
リ|ri|リボン|ribbon
ル|ru|ルール|rule
レ|re|レモン|lemon
ロ|ro|ロボット|robot
ワ|wa|ワイン|wine
ヲ|o (wo)|ヲタク|otaku
ン|n|ペン|pen
''';
}
