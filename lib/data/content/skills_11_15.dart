import '../../models/lesson_model.dart';

// Content lines: bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja
// In phrases the word to hide is written in [square brackets].

const List<SkillSeed> kSeeds11to15 = <SkillSeed>[
  // ------------------------------------------------ 11 Travel & Directions
  SkillSeed(11, <String>[
    "বামে|Left|Links|Gauche|Esquerda|Izquierda|왼쪽|बाएँ|بائیں|يسار|左|左",
    "ডানে|Right|Rechts|Droite|Direita|Derecha|오른쪽|दाएँ|دائیں|يمين|右|右",
    "সোজা|Straight|Geradeaus|Tout droit|Em frente|Todo recto|직진|सीधा|سیدھا|مباشرة|直走|まっすぐ",
    "কোথায়?|Where?|Wo?|Où ?|Onde?|¿Dónde?|어디?|कहाँ?|کہاں؟|أين؟|哪里？|どこ？",
    "মানচিত্র|Map|Karte|Carte|Mapa|Mapa|지도|नक्शा|نقشہ|خريطة|地图|地図",
    "হোটেল|Hotel|Hotel|Hôtel|Hotel|Hotel|호텔|होटल|ہوٹل|فندق|酒店|ホテル",
    "রাস্তা|Street|Straße|Rue|Rua|Calle|거리|सड़क|سڑک|شارع|街道|通り",
    "দূরে|Far|Weit|Loin|Longe|Lejos|먼|दूर|دور|بعيد|远|遠い",
    "কাছে|Near|Nah|Près|Perto|Cerca|가까운|पास|قریب|قريب|近|近い",
    "পাসপোর্ট|Passport|Reisepass|Passeport|Passaporte|Pasaporte|여권|पासपोर्ट|پاسپورٹ|جواز سفر|护照|パスポート",
    "পর্যটক|Tourist|Tourist|Touriste|Turista|Turista|관광객|पर्यटक|سیاح|سائح|游客|観光客",
    "স্যুটকেস|Suitcase|Koffer|Valise|Mala|Maleta|여행 가방|सूटकेस|سوٹ کیس|حقيبة سفر|行李箱|スーツケース",
  ], <String>[
    "হোটেলটি [কোথায়]?|[Where] is the hotel?|[Wo] ist das Hotel?|[Où] est l'hôtel ?|[Onde] fica o hotel?|¿[Dónde] está el hotel?|호텔이 [어디]예요?|होटल [कहाँ] है?|ہوٹل [کہاں] ہے؟|[أين] الفندق؟|酒店在[哪里]？|ホテルは[どこ]ですか？",
    "[বামে] ঘুরুন|Turn [left]|Biegen Sie [links] ab|Tournez à [gauche]|Vire à [esquerda]|Gire a la [izquierda]|[왼쪽]으로 가세요|[बाएँ] मुड़िए|[بائیں] مڑیں|انعطف [يساراً]|向[左]转|[左]に曲がってください",
    "স্টেশনটি [কাছে]|The station is [near]|Der Bahnhof ist [nah]|La gare est [proche]|A estação fica [perto]|La estación está [cerca]|역이 [가까워요]|स्टेशन [पास] है|اسٹیشن [قریب] ہے|المحطة [قريبة]|车站很[近]|駅は[近い]です",
  ]),

  // ------------------------------------------------ 12 Transport & Airport
  SkillSeed(12, <String>[
    "বাস|Bus|Bus|Bus|Autocarro|Autobús|버스|बस|بس|حافلة|公共汽车|バス",
    "ট্রেন|Train|Zug|Train|Comboio|Tren|기차|रेलगाड़ी|ٹرین|قطار|火车|電車",
    "বিমান|Airplane|Flugzeug|Avion|Avião|Avión|비행기|हवाई जहाज़|ہوائی جہاز|طائرة|飞机|飛行機",
    "গাড়ি|Car|Auto|Voiture|Carro|Coche|자동차|कार|کار|سيارة|汽车|車",
    "সাইকেল|Bicycle|Fahrrad|Vélo|Bicicleta|Bicicleta|자전거|साइकिल|سائیکل|دراجة|自行车|自転車",
    "ট্যাক্সি|Taxi|Taxi|Taxi|Táxi|Taxi|택시|टैक्सी|ٹیکسی|سيارة أجرة|出租车|タクシー",
    "টিকিট|Ticket|Fahrkarte|Billet|Bilhete|Billete|표|टिकट|ٹکٹ|تذكرة|票|切符",
    "বিমানবন্দর|Airport|Flughafen|Aéroport|Aeroporto|Aeropuerto|공항|हवाई अड्डा|ہوائی اڈہ|مطار|机场|空港",
    "স্টেশন|Station|Bahnhof|Gare|Estação|Estación|역|स्टेशन|اسٹیشن|محطة|车站|駅",
    "ফ্লাইট|Flight|Flug|Vol|Voo|Vuelo|항공편|उड़ान|پرواز|رحلة|航班|フライト",
    "মালপত্র|Luggage|Gepäck|Bagages|Bagagem|Equipaje|짐|सामान|سامان|أمتعة|行李|荷物",
    "বোর্ডিং গেট|Gate|Gate|Porte d'embarquement|Porta de embarque|Puerta de embarque|탑승구|गेट|گیٹ|بوابة|登机口|搭乗口",
  ], <String>[
    "আমি [ট্রেনে] যাই|I go by [train]|Ich fahre mit dem [Zug]|Je voyage en [train]|Eu vou de [comboio]|Voy en [tren]|저는 [기차]로 가요|मैं [रेलगाड़ी] से जाता हूँ|میں [ٹرین] سے جاتا ہوں|أنا أركب [القطار]|我坐[火车]去|私は[電車]で行きます",
    "আমার একটি [টিকিট] দরকার|I need a [ticket]|Ich brauche eine [Fahrkarte]|J'ai besoin d'un [billet]|Preciso de um [bilhete]|Necesito un [billete]|[표] 한 장이 필요해요|मुझे एक [टिकट] चाहिए|مجھے ایک [ٹکٹ] چاہیے|أحتاج إلى [تذكرة]|我需要一张[票]|[切符]が一枚必要です",
    "আমার [মালপত্র] ভারী|My [luggage] is heavy|Mein [Gepäck] ist schwer|Mes [bagages] sont lourds|A minha [bagagem] é pesada|Mi [equipaje] es pesado|제 [짐]이 무거워요|मेरा [सामान] भारी है|میرا [سامان] بھاری ہے|[أمتعتي] ثقيلة|我的[行李]很重|私の[荷物]は重いです",
  ]),

  // -------------------------------------------------- 13 Shopping & Clothes
  SkillSeed(13, <String>[
    "শার্ট|Shirt|Hemd|Chemise|Camisa|Camisa|셔츠|कमीज़|قمیض|قميص|衬衫|シャツ",
    "প্যান্ট|Trousers|Hose|Pantalon|Calças|Pantalones|바지|पैंट|پتلون|بنطال|裤子|ズボン",
    "পোশাক|Dress|Kleid|Robe|Vestido|Vestido|원피스|पोशाक|لباس|فستان|连衣裙|ワンピース",
    "জুতা|Shoes|Schuhe|Chaussures|Sapatos|Zapatos|신발|जूते|جوتے|حذاء|鞋子|靴",
    "টুপি|Hat|Hut|Chapeau|Chapéu|Sombrero|모자|टोपी|ٹوپی|قبعة|帽子|帽子",
    "ব্যাগ|Bag|Tasche|Sac|Saco|Bolsa|가방|थैला|تھیلا|حقيبة|包|かばん",
    "দোকান|Shop|Geschäft|Magasin|Loja|Tienda|가게|दुकान|دکان|متجر|商店|店",
    "বাজার|Market|Markt|Marché|Mercado|Mercado|시장|बाज़ार|بازار|سوق|市场|市場",
    "বড়|Big|Groß|Grand|Grande|Grande|큰|बड़ा|بڑا|كبير|大|大きい",
    "ছোট|Small|Klein|Petit|Pequeno|Pequeño|작은|छोटा|چھوٹا|صغير|小|小さい",
    "সস্তা|Cheap|Billig|Bon marché|Barato|Barato|싼|सस्ता|سستا|رخيص|便宜|安い",
    "দামি|Expensive|Teuer|Cher|Caro|Caro|비싼|महँगा|مہنگا|غالي|贵|高い",
  ], <String>[
    "আমি একটি [শার্ট] কিনতে চাই|I want to buy a [shirt]|Ich möchte ein [Hemd] kaufen|Je veux acheter une [chemise]|Quero comprar uma [camisa]|Quiero comprar una [camisa]|저는 [셔츠]를 사고 싶어요|मैं एक [कमीज़] खरीदना चाहता हूँ|میں ایک [قمیض] خریدنا چاہتا ہوں|أريد شراء [قميص]|我想买一件[衬衫]|[シャツ]を買いたいです",
    "এই জুতাগুলো [সস্তা]|These shoes are [cheap]|Diese Schuhe sind [billig]|Ces chaussures sont [bon marché]|Estes sapatos são [baratos]|Estos zapatos son [baratos]|이 신발은 [싸요]|ये जूते [सस्ते] हैं|یہ جوتے [سستے] ہیں|هذا الحذاء [رخيص]|这双鞋很[便宜]|この靴は[安い]です",
    "এই ব্যাগটি [দামি]|This bag is [expensive]|Diese Tasche ist [teuer]|Ce sac est [cher]|Este saco é [caro]|Este bolso es [caro]|이 가방은 [비싸요]|यह थैला [महँगा] है|یہ تھیلا [مہنگا] ہے|هذه الحقيبة [غالية]|这个包很[贵]|このかばんは[高い]です",
  ]),

  // ------------------------------------------------------- 14 Money & Price
  SkillSeed(14, <String>[
    "টাকা|Money|Geld|Argent|Dinheiro|Dinero|돈|पैसा|پیسہ|مال|钱|お金",
    "দাম|Price|Preis|Prix|Preço|Precio|가격|कीमत|قیمت|سعر|价格|値段",
    "কত?|How much?|Wie viel?|Combien ?|Quanto?|¿Cuánto?|얼마예요?|कितना?|کتنا؟|كم؟|多少钱？|いくらですか？",
    "নগদ|Cash|Bargeld|Espèces|Dinheiro vivo|Efectivo|현금|नकद|نقد|نقداً|现金|現金",
    "ক্রেডিট কার্ড|Credit card|Kreditkarte|Carte bancaire|Cartão de crédito|Tarjeta de crédito|신용카드|क्रेडिट कार्ड|کریڈٹ کارڈ|بطاقة ائتمان|信用卡|クレジットカード",
    "ছাড়|Discount|Rabatt|Réduction|Desconto|Descuento|할인|छूट|رعایت|خصم|折扣|割引",
    "টাকা দেওয়া|Pay|Zahlen|Payer|Pagar|Pagar|지불하다|भुगतान करना|ادائیگی کرنا|يدفع|付款|支払う",
    "কেনা|Buy|Kaufen|Acheter|Comprar|Comprar|사다|खरीदना|خریدنا|يشتري|买|買う",
    "বিক্রি করা|Sell|Verkaufen|Vendre|Vender|Vender|팔다|बेचना|بیچنا|يبيع|卖|売る",
    "ব্যাংক|Bank|Bank|Banque|Banco|Banco|은행|बैंक|بینک|بنك|银行|銀行",
    "খুচরা টাকা|Change|Wechselgeld|Monnaie|Troco|Cambio|거스름돈|छुट्टा|ریزگاری|الباقي|零钱|お釣り",
    "রসিদ|Receipt|Quittung|Reçu|Recibo|Recibo|영수증|रसीद|رسید|إيصال|收据|レシート",
  ], <String>[
    "এটির দাম [কত]?|How [much] is this?|Wie [viel] kostet das?|[Combien] ça coûte ?|[Quanto] custa isto?|¿[Cuánto] cuesta esto?|이것은 [얼마]예요?|यह [कितने] का है?|یہ [کتنے] کا ہے؟|[بكم] هذا؟|这个[多少钱]？|これは[いくら]ですか？",
    "আমি [নগদ] টাকায় দিই|I pay with [cash]|Ich zahle mit [Bargeld]|Je paie en [espèces]|Pago com [dinheiro]|Pago en [efectivo]|저는 [현금]으로 낼게요|मैं [नकद] में भुगतान करता हूँ|میں [نقد] ادائیگی کرتا ہوں|أدفع [نقداً]|我用[现金]付款|[現金]で払います",
    "[ছাড়] আছে|There is a [discount]|Es gibt einen [Rabatt]|Il y a une [réduction]|Há um [desconto]|Hay un [descuento]|[할인]이 있어요|[छूट] है|[رعایت] ہے|هناك [خصم]|有[折扣]|[割引]があります",
  ]),

  // ------------------------------------------------ 15 At School & Study
  SkillSeed(15, <String>[
    "স্কুল|School|Schule|École|Escola|Escuela|학교|स्कूल|سکول|مدرسة|学校|学校",
    "শিক্ষক|Teacher|Lehrer|Professeur|Professor|Profesor|선생님|शिक्षक|استاد|معلم|老师|先生",
    "ছাত্র|Student|Schüler|Élève|Aluno|Estudiante|학생|छात्र|طالب علم|طالب|学生|学生",
    "বই|Book|Buch|Livre|Livro|Libro|책|किताब|کتاب|كتاب|书|本",
    "কলম|Pen|Stift|Stylo|Caneta|Bolígrafo|펜|कलम|قلم|قلم|笔|ペン",
    "খাতা|Notebook|Heft|Cahier|Caderno|Cuaderno|공책|कॉपी|کاپی|دفتر|笔记本|ノート",
    "ক্লাস|Class|Klasse|Classe|Aula|Clase|수업|कक्षा|جماعت|صف|课|授業",
    "পরীক্ষা|Exam|Prüfung|Examen|Exame|Examen|시험|परीक्षा|امتحان|امتحان|考试|試験",
    "বাড়ির কাজ|Homework|Hausaufgabe|Devoirs|Trabalho de casa|Deberes|숙제|गृहकार्य|ہوم ورک|واجب منزلي|作业|宿題",
    "শেখা|Learn|Lernen|Apprendre|Aprender|Aprender|배우다|सीखना|سیکھنا|يتعلم|学|学ぶ",
    "ভাষা|Language|Sprache|Langue|Língua|Idioma|언어|भाषा|زبان|لغة|语言|言語",
    "প্রশ্ন|Question|Frage|Question|Pergunta|Pregunta|질문|प्रश्न|سوال|سؤال|问题|質問",
  ], <String>[
    "আমি [স্কুলে] যাই|I go to [school]|Ich gehe zur [Schule]|Je vais à l'[école]|Eu vou para a [escola]|Voy a la [escuela]|저는 [학교]에 가요|मैं [स्कूल] जाता हूँ|میں [سکول] جاتا ہوں|أنا أذهب إلى [المدرسة]|我去[学校]|私は[学校]に行きます",
    "শিক্ষকের কাছে একটি [বই] আছে|The teacher has a [book]|Der Lehrer hat ein [Buch]|Le professeur a un [livre]|O professor tem um [livro]|El profesor tiene un [libro]|선생님은 [책]이 있어요|शिक्षक के पास एक [किताब] है|استاد کے پاس ایک [کتاب] ہے|المعلم لديه [كتاب]|老师有一本[书]|先生は[本]を持っています",
    "আগামীকাল আমার [পরীক্ষা] আছে|I have an [exam] tomorrow|Ich habe morgen eine [Prüfung]|J'ai un [examen] demain|Tenho um [exame] amanhã|Tengo un [examen] mañana|저는 내일 [시험]이 있어요|मेरी कल [परीक्षा] है|میرا کل [امتحان] ہے|لدي [امتحان] غداً|我明天有[考试]|明日[試験]があります",
  ]),
];
