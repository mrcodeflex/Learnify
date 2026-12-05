import '../../models/lesson_model.dart';

// Content lines: bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja
// In phrases the word to hide is written in [square brackets].

const List<SkillSeed> kSeeds01to05 = <SkillSeed>[
  // ---------------------------------------------------------- 1 Greetings
  SkillSeed(1, <String>[
    "হ্যালো|Hello|Hallo|Bonjour|Olá|Hola|안녕하세요|नमस्ते|السلام علیکم|مرحبا|你好|こんにちは",
    "সুপ্রভাত|Good morning|Guten Morgen|Bonjour|Bom dia|Buenos días|좋은 아침이에요|सुप्रभात|صبح بخیر|صباح الخير|早上好|おはようございます",
    "শুভ সন্ধ্যা|Good evening|Guten Abend|Bonsoir|Boa tarde|Buenas tardes|좋은 저녁이에요|शुभ संध्या|شام بخیر|مساء الخير|晚上好|こんばんは",
    "শুভ রাত্রি|Good night|Gute Nacht|Bonne nuit|Boa noite|Buenas noches|안녕히 주무세요|शुभ रात्रि|شب بخیر|تصبح على خير|晚安|おやすみなさい",
    "আপনি কেমন আছেন?|How are you?|Wie geht es dir?|Comment allez-vous ?|Como está?|¿Cómo estás?|어떻게 지내세요?|आप कैसे हैं?|آپ کیسے ہیں؟|كيف حالك؟|你好吗？|お元気ですか？",
    "আমি ভালো আছি|I am fine|Mir geht es gut|Je vais bien|Estou bem|Estoy bien|저는 잘 지내요|मैं ठीक हूँ|میں ٹھیک ہوں|أنا بخير|我很好|元気です",
    "আপনার সঙ্গে দেখা হয়ে ভালো লাগলো|Nice to meet you|Freut mich|Enchanté|Prazer em conhecê-lo|Mucho gusto|만나서 반갑습니다|आपसे मिलकर खुशी हुई|آپ سے مل کر خوشی ہوئی|تشرفنا|很高兴认识你|はじめまして",
    "স্বাগতম|Welcome|Willkommen|Bienvenue|Bem-vindo|Bienvenido|환영합니다|स्वागत है|خوش آمدید|أهلاً وسهلاً|欢迎|ようこそ",
    "আপনার নাম কী?|What is your name?|Wie heißt du?|Comment vous appelez-vous ?|Como se chama?|¿Cómo te llamas?|이름이 뭐예요?|आपका नाम क्या है?|آپ کا نام کیا ہے؟|ما اسمك؟|你叫什么名字？|お名前は何ですか？",
    "হ্যাঁ|Yes|Ja|Oui|Sim|Sí|네|हाँ|جی ہاں|نعم|是|はい",
    "না|No|Nein|Non|Não|No|아니요|नहीं|نہیں|لا|不|いいえ",
  ], <String>[
    "আমি [ভালো] আছি|I am [fine]|Mir geht es [gut]|Je vais [bien]|Estou [bem]|Estoy [bien]|저는 잘 [지내요]|मैं [ठीक] हूँ|میں [ٹھیک] ہوں|أنا [بخير]|我[很好]|[元気]です",
    "হ্যালো, আপনি [কেমন] আছেন?|Hello, how [are] you?|Hallo, wie [geht] es dir?|Bonjour, comment [allez]-vous ?|Olá, como [está]?|Hola, ¿cómo [estás]?|안녕하세요, [어떻게] 지내세요?|नमस्ते, आप [कैसे] हैं?|السلام علیکم، آپ [کیسے] ہیں؟|مرحبا، [كيف] حالك؟|你好，你[好吗]？|こんにちは、[お元気]ですか？",
    "আমার [নাম] সারা|My [name] is Sara|Mein [Name] ist Sara|Je m'[appelle] Sara|O meu [nome] é Sara|Me [llamo] Sara|제 [이름]은 사라예요|मेरा [नाम] सारा है|میرا [نام] سارہ ہے|[اسمي] سارة|我[叫]萨拉|私の[名前]はサラです",
  ]),

  // ------------------------------------------------- 2 Goodbye & Politeness
  SkillSeed(2, <String>[
    "বিদায়|Goodbye|Auf Wiedersehen|Au revoir|Adeus|Adiós|안녕히 가세요|अलविदा|خدا حافظ|مع السلامة|再见|さようなら",
    "পরে দেখা হবে|See you later|Bis später|À plus tard|Até logo|Hasta luego|나중에 봐요|फिर मिलेंगे|بعد میں ملتے ہیں|أراك لاحقاً|回头见|またね",
    "কাল দেখা হবে|See you tomorrow|Bis morgen|À demain|Até amanhã|Hasta mañana|내일 봐요|कल मिलते हैं|کل ملتے ہیں|أراك غداً|明天见|また明日",
    "দয়া করে|Please|Bitte|S'il vous plaît|Por favor|Por favor|제발|कृपया|براہ مہربانی|من فضلك|请|お願いします",
    "ধন্যবাদ|Thank you|Danke|Merci|Obrigado|Gracias|감사합니다|धन्यवाद|شکریہ|شكراً|谢谢|ありがとう",
    "আপনাকে স্বাগতম|You are welcome|Gern geschehen|De rien|De nada|De nada|천만에요|कोई बात नहीं|کوئی بات نہیں|عفواً|不客气|どういたしまして",
    "দুঃখিত|Sorry|Entschuldigung|Désolé|Desculpe|Lo siento|죄송합니다|माफ़ कीजिए|معذرت|آسف|对不起|ごめんなさい",
    "মাফ করবেন|Excuse me|Entschuldigen Sie|Excusez-moi|Com licença|Disculpe|실례합니다|क्षमा करें|معاف کیجیے|لو سمحت|打扰一下|すみません",
    "অভিনন্দন|Congratulations|Herzlichen Glückwunsch|Félicitations|Parabéns|Felicidades|축하합니다|बधाई हो|مبارک ہو|مبروك|恭喜|おめでとう",
    "শুভ দিন|Have a nice day|Schönen Tag|Bonne journée|Tenha um bom dia|Que tengas un buen día|좋은 하루 보내세요|आपका दिन शुभ हो|آپ کا دن اچھا گزرے|أتمنى لك يوماً سعيداً|祝你有美好的一天|良い一日を",
    "শুভকামনা|Good luck|Viel Glück|Bonne chance|Boa sorte|Buena suerte|행운을 빌어요|शुभकामनाएँ|نیک تمنائیں|حظاً سعيداً|祝你好运|頑張って",
  ], <String>[
    "অনেক [ধন্যবাদ]|Thank you very [much]|Vielen [Dank]|[Merci] beaucoup|Muito [obrigado]|[Muchas] gracias|[정말] 감사합니다|आपका [बहुत] धन्यवाद|[بہت] شکریہ|شكراً [جزيلاً]|非常[感谢]|[どうも]ありがとう",
    "দুঃখিত, আমার [দেরি] হয়ে গেছে|Sorry, I am [late]|Entschuldigung, ich bin [spät]|Désolé, je suis en [retard]|Desculpe, estou [atrasado]|Lo siento, llego [tarde]|죄송합니다, 제가 [늦었습니다]|माफ़ कीजिए, मुझे [देर] हो गई|معذرت، مجھے [دیر] ہو گئی|آسف، أنا [متأخر]|对不起，我[迟到]了|ごめんなさい、[遅れて]しまいました",
    "শুভকামনা, আমার [বন্ধু]|Good luck, my [friend]|Viel Glück, mein [Freund]|Bonne chance, mon [ami]|Boa sorte, meu [amigo]|Buena suerte, mi [amigo]|행운을 빌어요, 내 [친구]|शुभकामनाएँ, मेरे [दोस्त]|نیک تمنائیں، میرے [دوست]|حظاً سعيداً يا [صديقي]|祝你好运，我的[朋友]|頑張って、私の[友達]",
  ]),

  // ------------------------------------------------------ 3 Numbers 1-100
  SkillSeed(3, <String>[
    "এক|One|Eins|Un|Um|Uno|하나|एक|ایک|واحد|一|一",
    "দুই|Two|Zwei|Deux|Dois|Dos|둘|दो|دو|اثنان|二|二",
    "তিন|Three|Drei|Trois|Três|Tres|셋|तीन|تین|ثلاثة|三|三",
    "চার|Four|Vier|Quatre|Quatro|Cuatro|넷|चार|چار|أربعة|四|四",
    "পাঁচ|Five|Fünf|Cinq|Cinco|Cinco|다섯|पाँच|پانچ|خمسة|五|五",
    "ছয়|Six|Sechs|Six|Seis|Seis|여섯|छह|چھ|ستة|六|六",
    "সাত|Seven|Sieben|Sept|Sete|Siete|일곱|सात|سات|سبعة|七|七",
    "আট|Eight|Acht|Huit|Oito|Ocho|여덟|आठ|آٹھ|ثمانية|八|八",
    "নয়|Nine|Neun|Neuf|Nove|Nueve|아홉|नौ|نو|تسعة|九|九",
    "দশ|Ten|Zehn|Dix|Dez|Diez|열|दस|دس|عشرة|十|十",
    "বিশ|Twenty|Zwanzig|Vingt|Vinte|Veinte|스물|बीस|بیس|عشرون|二十|二十",
    "পঞ্চাশ|Fifty|Fünfzig|Cinquante|Cinquenta|Cincuenta|쉰|पचास|پچاس|خمسون|五十|五十",
    "একশো|One hundred|Hundert|Cent|Cem|Cien|백|सौ|سو|مئة|一百|百",
  ], <String>[
    "আমার [তিন] ভাই আছে|I have [three] brothers|Ich habe [drei] Brüder|J'ai [trois] frères|Tenho [três] irmãos|Tengo [tres] hermanos|저는 형제가 [세] 명 있어요|मेरे [तीन] भाई हैं|میرے [تین] بھائی ہیں|عندي [ثلاثة] إخوة|我有[三]个兄弟|私には[三]人の兄弟がいます",
    "আমার কাছে [পাঁচটি] আপেল আছে|I have [five] apples|Ich habe [fünf] Äpfel|J'ai [cinq] pommes|Tenho [cinco] maçãs|Tengo [cinco] manzanas|저는 사과가 [다섯] 개 있어요|मेरे पास [पाँच] सेब हैं|میرے پاس [پانچ] سیب ہیں|عندي [خمس] تفاحات|我有[五]个苹果|りんごが[五]つあります",
    "আমার বয়স [বিশ] বছর|I am [twenty] years old|Ich bin [zwanzig] Jahre alt|J'ai [vingt] ans|Tenho [vinte] anos|Tengo [veinte] años|저는 [스무] 살이에요|मेरी उम्र [बीस] साल है|میری عمر [بیس] سال ہے|عمري [عشرون] سنة|我[二十]岁|私は[二十]歳です",
  ]),

  // ----------------------------------------------- 4 Days, Months, Time
  SkillSeed(4, <String>[
    "সোমবার|Monday|Montag|Lundi|Segunda-feira|Lunes|월요일|सोमवार|پیر|الاثنين|星期一|月曜日",
    "মঙ্গলবার|Tuesday|Dienstag|Mardi|Terça-feira|Martes|화요일|मंगलवार|منگل|الثلاثاء|星期二|火曜日",
    "বুধবার|Wednesday|Mittwoch|Mercredi|Quarta-feira|Miércoles|수요일|बुधवार|بدھ|الأربعاء|星期三|水曜日",
    "শুক্রবার|Friday|Freitag|Vendredi|Sexta-feira|Viernes|금요일|शुक्रवार|جمعہ|الجمعة|星期五|金曜日",
    "রবিবার|Sunday|Sonntag|Dimanche|Domingo|Domingo|일요일|रविवार|اتوار|الأحد|星期天|日曜日",
    "আজ|Today|Heute|Aujourd'hui|Hoje|Hoy|오늘|आज|آج|اليوم|今天|今日",
    "আগামীকাল|Tomorrow|Morgen|Demain|Amanhã|Mañana|내일|कल|کل|غداً|明天|明日",
    "গতকাল|Yesterday|Gestern|Hier|Ontem|Ayer|어제|बीता हुआ कल|گزشتہ کل|أمس|昨天|昨日",
    "জানুয়ারি|January|Januar|Janvier|Janeiro|Enero|1월|जनवरी|جنوری|يناير|一月|一月",
    "ডিসেম্বর|December|Dezember|Décembre|Dezembro|Diciembre|12월|दिसंबर|دسمبر|ديسمبر|十二月|十二月",
    "এখন কয়টা বাজে?|What time is it?|Wie spät ist es?|Quelle heure est-il ?|Que horas são?|¿Qué hora es?|지금 몇 시예요?|अभी क्या समय हुआ है?|ابھی کیا وقت ہوا ہے؟|كم الساعة؟|现在几点？|今何時ですか？",
    "সপ্তাহ|Week|Woche|Semaine|Semana|Semana|주|हफ़्ता|ہفتہ|أسبوع|星期|週",
  ], <String>[
    "আজ [সোমবার]|Today is [Monday]|Heute ist [Montag]|Aujourd'hui, c'est [lundi]|Hoje é [segunda-feira]|Hoy es [lunes]|오늘은 [월요일]이에요|आज [सोमवार] है|آج [پیر] ہے|اليوم هو [الاثنين]|今天是[星期一]|今日は[月曜日]です",
    "আমার জন্মদিন [ডিসেম্বর] মাসে|My birthday is in [December]|Mein Geburtstag ist im [Dezember]|Mon anniversaire est en [décembre]|O meu aniversário é em [dezembro]|Mi cumpleaños es en [diciembre]|제 생일은 [12월]이에요|मेरा जन्मदिन [दिसंबर] में है|میری سالگرہ [دسمبر] میں ہے|عيد ميلادي في [ديسمبر]|我的生日在[十二月]|私の誕生日は[十二月]です",
    "এখন কয়টা [বাজে]?|What [time] is it?|Wie [spät] ist es?|Quelle [heure] est-il ?|Que [horas] são?|¿Qué [hora] es?|지금 [몇] 시예요?|अभी क्या [समय] हुआ है?|ابھی کیا [وقت] ہوا ہے؟|كم [الساعة]؟|现在[几点]？|今[何時]ですか？",
  ]),

  // ------------------------------------------------------ 5 Family Members
  SkillSeed(5, <String>[
    "মা|Mother|Mutter|Mère|Mãe|Madre|어머니|माँ|ماں|أم|妈妈|母",
    "বাবা|Father|Vater|Père|Pai|Padre|아버지|पिता|باپ|أب|爸爸|父",
    "ভাই|Brother|Bruder|Frère|Irmão|Hermano|형제|भाई|بھائی|أخ|兄弟|兄弟",
    "বোন|Sister|Schwester|Sœur|Irmã|Hermana|자매|बहन|بہن|أخت|姐妹|姉妹",
    "ঠাকুমা|Grandmother|Großmutter|Grand-mère|Avó|Abuela|할머니|दादी|دادی|جدة|奶奶|祖母",
    "ঠাকুরদা|Grandfather|Großvater|Grand-père|Avô|Abuelo|할아버지|दादा|دادا|جد|爷爷|祖父",
    "ছেলে|Son|Sohn|Fils|Filho|Hijo|아들|बेटा|بیٹا|ابن|儿子|息子",
    "মেয়ে|Daughter|Tochter|Fille|Filha|Hija|딸|बेटी|بیٹی|ابنة|女儿|娘",
    "স্বামী|Husband|Ehemann|Mari|Marido|Marido|남편|पति|شوہر|زوج|丈夫|夫",
    "স্ত্রী|Wife|Ehefrau|Femme|Esposa|Esposa|아내|पत्नी|بیوی|زوجة|妻子|妻",
    "চাচা|Uncle|Onkel|Oncle|Tio|Tío|삼촌|चाचा|چچا|عم|叔叔|おじ",
    "পরিবার|Family|Familie|Famille|Família|Familia|가족|परिवार|خاندان|عائلة|家庭|家族",
  ], <String>[
    "ইনি আমার [মা]|This is my [mother]|Das ist meine [Mutter]|C'est ma [mère]|Esta é a minha [mãe]|Esta es mi [madre]|이분은 제 [어머니]예요|यह मेरी [माँ] हैं|یہ میری [ماں] ہیں|هذه [أمي]|这是我的[妈妈]|こちらは私の[母]です",
    "আমি আমার [পরিবারকে] ভালোবাসি|I love my [family]|Ich liebe meine [Familie]|J'aime ma [famille]|Eu amo a minha [família]|Amo a mi [familia]|저는 제 [가족]을 사랑해요|मैं अपने [परिवार] से प्यार करता हूँ|مجھے اپنے [خاندان] سے محبت ہے|أنا أحب [عائلتي]|我爱我的[家庭]|私は[家族]が大好きです",
    "আমার [ঠাকুরদা] বয়স্ক|My [grandfather] is old|Mein [Großvater] ist alt|Mon [grand-père] est âgé|O meu [avô] é velho|Mi [abuelo] es mayor|제 [할아버지]는 나이가 많으세요|मेरे [दादा] बूढ़े हैं|میرے [دادا] بوڑھے ہیں|[جدي] كبير في السن|我的[爷爷]年纪大了|私の[祖父]は年寄りです",
  ]),
];
