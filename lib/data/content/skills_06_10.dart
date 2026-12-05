import '../../models/lesson_model.dart';

// Content lines: bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja
// In phrases the word to hide is written in [square brackets].

const List<SkillSeed> kSeeds06to10 = <SkillSeed>[
  // ------------------------------------------------- 6 Describing People
  SkillSeed(6, <String>[
    "লম্বা|Tall|Groß|Grand|Alto|Alto|키가 큰|लंबा|لمبا|طويل|高|背が高い",
    "খাটো|Short|Klein|Petit|Baixo|Bajo|키가 작은|नाटा|پستہ قد|قصير|矮|背が低い",
    "তরুণ|Young|Jung|Jeune|Jovem|Joven|젊은|जवान|جوان|شاب|年轻|若い",
    "বৃদ্ধ|Old|Alt|Vieux|Velho|Viejo|늙은|बूढ़ा|بوڑھا|عجوز|老|年寄り",
    "সুন্দর|Beautiful|Schön|Beau|Bonito|Hermoso|아름다운|सुंदर|خوبصورت|جميل|美丽|美しい",
    "দয়ালু|Kind|Freundlich|Gentil|Gentil|Amable|친절한|दयालु|مہربان|لطيف|善良|親切な",
    "খুশি|Happy|Glücklich|Heureux|Feliz|Feliz|행복한|खुश|خوش|سعيد|开心|幸せ",
    "বুদ্ধিমান|Smart|Klug|Intelligent|Inteligente|Inteligente|똑똑한|बुद्धिमान|ذہین|ذكي|聪明|賢い",
    "শক্তিশালী|Strong|Stark|Fort|Forte|Fuerte|강한|मज़बूत|مضبوط|قوي|强壮|強い",
    "মজার|Funny|Lustig|Drôle|Engraçado|Gracioso|웃긴|मज़ेदार|مزاحیہ|مضحك|有趣|面白い",
    "বন্ধু|Friend|Freund|Ami|Amigo|Amigo|친구|दोस्त|دوست|صديق|朋友|友達",
    "পুরুষ|Man|Mann|Homme|Homem|Hombre|남자|आदमी|آدمی|رجل|男人|男の人",
    "মহিলা|Woman|Frau|Femme|Mulher|Mujer|여자|औरत|عورت|امرأة|女人|女の人",
  ], <String>[
    "আমার বন্ধু [লম্বা]|My friend is [tall]|Mein Freund ist [groß]|Mon ami est [grand]|O meu amigo é [alto]|Mi amigo es [alto]|제 친구는 키가 [커요]|मेरा दोस्त [लंबा] है|میرا دوست [لمبا] ہے|صديقي [طويل]|我的朋友很[高]|私の友達は背が[高い]です",
    "সে খুব [দয়ালু]|She is very [kind]|Sie ist sehr [freundlich]|Elle est très [gentille]|Ela é muito [gentil]|Ella es muy [amable]|그녀는 아주 [친절해요]|वह बहुत [दयालु] है|وہ بہت [مہربان] ہے|هي [لطيفة] جداً|她很[善良]|彼女はとても[親切]です",
    "বৃদ্ধ লোকটি [খুশি]|The old man is [happy]|Der alte Mann ist [glücklich]|Le vieil homme est [heureux]|O velho está [feliz]|El viejo está [feliz]|할아버지는 [행복해요]|बूढ़ा आदमी [खुश] है|بوڑھا آدمی [خوش] ہے|الرجل العجوز [سعيد]|老人很[开心]|おじいさんは[幸せ]です",
  ]),

  // ---------------------------------------------------- 7 Food & Vegetables
  SkillSeed(7, <String>[
    "পানি|Water|Wasser|Eau|Água|Agua|물|पानी|پانی|ماء|水|水",
    "রুটি|Bread|Brot|Pain|Pão|Pan|빵|रोटी|روٹی|خبز|面包|パン",
    "ভাত|Rice|Reis|Riz|Arroz|Arroz|밥|चावल|چاول|أرز|米饭|ご飯",
    "আপেল|Apple|Apfel|Pomme|Maçã|Manzana|사과|सेब|سیب|تفاحة|苹果|りんご",
    "কলা|Banana|Banane|Banane|Banana|Plátano|바나나|केला|کیلا|موز|香蕉|バナナ",
    "দুধ|Milk|Milch|Lait|Leite|Leche|우유|दूध|دودھ|حليب|牛奶|牛乳",
    "ডিম|Egg|Ei|Œuf|Ovo|Huevo|달걀|अंडा|انڈا|بيضة|鸡蛋|卵",
    "মাংস|Meat|Fleisch|Viande|Carne|Carne|고기|मांस|گوشت|لحم|肉|肉",
    "মাছ|Fish|Fisch|Poisson|Peixe|Pescado|생선|मछली|مچھلی|سمك|鱼|魚",
    "আলু|Potato|Kartoffel|Pomme de terre|Batata|Patata|감자|आलू|آلو|بطاطس|土豆|じゃがいも",
    "টমেটো|Tomato|Tomate|Tomate|Tomate|Tomate|토마토|टमाटर|ٹماٹر|طماطم|西红柿|トマト",
    "পেঁয়াজ|Onion|Zwiebel|Oignon|Cebola|Cebolla|양파|प्याज़|پیاز|بصل|洋葱|玉ねぎ",
  ], <String>[
    "আমি [রুটি] খাই|I eat [bread]|Ich esse [Brot]|Je mange du [pain]|Eu como [pão]|Yo como [pan]|저는 [빵]을 먹어요|मैं [रोटी] खाता हूँ|میں [روٹی] کھاتا ہوں|أنا آكل [الخبز]|我吃[面包]|私は[パン]を食べます",
    "আমি [পানি] পান করি|I drink [water]|Ich trinke [Wasser]|Je bois de l'[eau]|Eu bebo [água]|Yo bebo [agua]|저는 [물]을 마셔요|मैं [पानी] पीता हूँ|میں [پانی] پیتا ہوں|أنا أشرب [الماء]|我喝[水]|私は[水]を飲みます",
    "আপেলটি [লাল]|The apple is [red]|Der Apfel ist [rot]|La pomme est [rouge]|A maçã é [vermelha]|La manzana es [roja]|사과는 [빨개요]|सेब [लाल] है|سیب [لال] ہے|التفاحة [حمراء]|苹果是[红色]的|りんごは[赤い]です",
  ]),

  // ------------------------------------------------ 8 At Restaurant & Drink
  SkillSeed(8, <String>[
    "মেনু|Menu|Speisekarte|Menu|Menu|Menú|메뉴|मेनू|مینو|قائمة الطعام|菜单|メニュー",
    "কফি|Coffee|Kaffee|Café|Café|Café|커피|कॉफ़ी|کافی|قهوة|咖啡|コーヒー",
    "চা|Tea|Tee|Thé|Chá|Té|차|चाय|چائے|شاي|茶|お茶",
    "জুস|Juice|Saft|Jus|Sumo|Zumo|주스|जूस|جوس|عصير|果汁|ジュース",
    "স্যুপ|Soup|Suppe|Soupe|Sopa|Sopa|수프|सूप|سوپ|شوربة|汤|スープ",
    "সালাদ|Salad|Salat|Salade|Salada|Ensalada|샐러드|सलाद|سلاد|سلطة|沙拉|サラダ",
    "টেবিল|Table|Tisch|Table|Mesa|Mesa|테이블|मेज़|میز|طاولة|桌子|テーブル",
    "বিলটা দিন|The bill, please|Die Rechnung, bitte|L'addition, s'il vous plaît|A conta, por favor|La cuenta, por favor|계산서 주세요|बिल दीजिए|بل دیجیے|الحساب من فضلك|请结账|お会計をお願いします",
    "সুস্বাদু|Delicious|Lecker|Délicieux|Delicioso|Delicioso|맛있어요|स्वादिष्ट|مزیدار|لذيذ|好吃|おいしい",
    "ক্ষুধার্ত|Hungry|Hungrig|Affamé|Com fome|Hambriento|배고파요|भूखा|بھوکا|جائع|饿|お腹が空いた",
    "তৃষ্ণার্ত|Thirsty|Durstig|Assoiffé|Com sede|Sediento|목말라요|प्यासा|پیاسا|عطشان|渴|のどが渇いた",
    "ওয়েটার|Waiter|Kellner|Serveur|Empregado|Camarero|웨이터|वेटर|ویٹر|نادل|服务员|ウェイター",
  ], <String>[
    "আমি একটি [কফি] চাই|I would like a [coffee]|Ich möchte einen [Kaffee]|Je voudrais un [café]|Eu queria um [café]|Quisiera un [café]|[커피] 한 잔 주세요|मुझे एक [कॉफ़ी] चाहिए|مجھے ایک [کافی] چاہیے|أريد [قهوة]|我想要一杯[咖啡]|[コーヒー]をお願いします",
    "স্যুপটি [সুস্বাদু]|The soup is [delicious]|Die Suppe ist [lecker]|La soupe est [délicieuse]|A sopa está [deliciosa]|La sopa está [deliciosa]|수프가 [맛있어요]|सूप [स्वादिष्ट] है|سوپ [مزیدار] ہے|الشوربة [لذيذة]|汤很[好吃]|スープは[おいしい]です",
    "দুই জনের জন্য একটি [টেবিল] দিন|A [table] for two, please|Einen [Tisch] für zwei, bitte|Une [table] pour deux, s'il vous plaît|Uma [mesa] para dois, por favor|Una [mesa] para dos, por favor|두 명 [테이블] 부탁합니다|दो लोगों के लिए एक [मेज़] चाहिए|دو لوگوں کے لیے ایک [میز] چاہیے|[طاولة] لشخصين من فضلك|请给我们两位的[桌子]|二人用の[テーブル]をお願いします",
  ]),

  // ----------------------------------------------------- 9 Home & Rooms
  SkillSeed(9, <String>[
    "বাড়ি|House|Haus|Maison|Casa|Casa|집|घर|گھر|بيت|房子|家",
    "ঘর|Room|Zimmer|Pièce|Divisão|Habitación|방|कमरा|کمرہ|غرفة|房间|部屋",
    "রান্নাঘর|Kitchen|Küche|Cuisine|Cozinha|Cocina|부엌|रसोई|باورچی خانہ|مطبخ|厨房|台所",
    "বাথরুম|Bathroom|Badezimmer|Salle de bain|Casa de banho|Baño|화장실|स्नानघर|غسل خانہ|حمام|浴室|お風呂",
    "শোবার ঘর|Bedroom|Schlafzimmer|Chambre|Quarto|Dormitorio|침실|शयनकक्ष|خواب گاہ|غرفة نوم|卧室|寝室",
    "দরজা|Door|Tür|Porte|Porta|Puerta|문|दरवाज़ा|دروازہ|باب|门|ドア",
    "জানালা|Window|Fenster|Fenêtre|Janela|Ventana|창문|खिड़की|کھڑکی|نافذة|窗户|窓",
    "বিছানা|Bed|Bett|Lit|Cama|Cama|침대|बिस्तर|بستر|سرير|床|ベッド",
    "চেয়ার|Chair|Stuhl|Chaise|Cadeira|Silla|의자|कुर्सी|کرسی|كرسي|椅子|椅子",
    "বাগান|Garden|Garten|Jardin|Jardim|Jardín|정원|बगीचा|باغ|حديقة|花园|庭",
    "চাবি|Key|Schlüssel|Clé|Chave|Llave|열쇠|चाबी|چابی|مفتاح|钥匙|鍵",
    "বাতি|Lamp|Lampe|Lampe|Candeeiro|Lámpara|전등|लैंप|لیمپ|مصباح|灯|ランプ",
  ], <String>[
    "বাড়িটি [বড়]|The house is [big]|Das Haus ist [groß]|La maison est [grande]|A casa é [grande]|La casa es [grande]|집이 [커요]|घर [बड़ा] है|گھر [بڑا] ہے|البيت [كبير]|房子很[大]|家は[大きい]です",
    "চাবিটি [টেবিলের] উপরে আছে|The key is on the [table]|Der Schlüssel liegt auf dem [Tisch]|La clé est sur la [table]|A chave está na [mesa]|La llave está en la [mesa]|열쇠는 [테이블] 위에 있어요|चाबी [मेज़] पर है|چابی [میز] پر ہے|المفتاح على [الطاولة]|钥匙在[桌子]上|鍵は[テーブル]の上にあります",
    "আমি [রান্নাঘরে] আছি|I am in the [kitchen]|Ich bin in der [Küche]|Je suis dans la [cuisine]|Estou na [cozinha]|Estoy en la [cocina]|저는 [부엌]에 있어요|मैं [रसोई] में हूँ|میں [کچن] میں ہوں|أنا في [المطبخ]|我在[厨房]|私は[台所]にいます",
  ]),

  // ------------------------------------------------------ 10 Daily Routine
  SkillSeed(10, <String>[
    "ঘুম থেকে ওঠা|Wake up|Aufwachen|Se réveiller|Acordar|Despertarse|일어나다|जागना|جاگنا|يستيقظ|醒来|起きる",
    "ঘুমানো|Sleep|Schlafen|Dormir|Dormir|Dormir|자다|सोना|سونا|ينام|睡觉|寝る",
    "খাওয়া|Eat|Essen|Manger|Comer|Comer|먹다|खाना|کھانا|يأكل|吃|食べる",
    "পান করা|Drink|Trinken|Boire|Beber|Beber|마시다|पीना|پینا|يشرب|喝|飲む",
    "কাজ করা|Work|Arbeiten|Travailler|Trabalhar|Trabajar|일하다|काम करना|کام کرنا|يعمل|工作|働く",
    "পড়াশোনা করা|Study|Lernen|Étudier|Estudar|Estudiar|공부하다|अध्ययन करना|پڑھائی کرنا|يدرس|学习|勉強する",
    "হাঁটা|Walk|Gehen|Marcher|Andar|Caminar|걷다|चलना|چلنا|يمشي|走路|歩く",
    "গোসল করা|Take a shower|Duschen|Prendre une douche|Tomar banho|Ducharse|샤워하다|नहाना|نہانا|يستحم|洗澡|シャワーを浴びる",
    "পড়া|Read|Lesen|Lire|Ler|Leer|읽다|पढ़ना|پڑھنا|يقرأ|读|読む",
    "রান্না করা|Cook|Kochen|Cuisiner|Cozinhar|Cocinar|요리하다|पकाना|پکانا|يطبخ|做饭|料理する",
    "বাড়ি যাওয়া|Go home|Nach Hause gehen|Rentrer à la maison|Ir para casa|Ir a casa|집에 가다|घर जाना|گھر جانا|يذهب إلى البيت|回家|家に帰る",
    "দাঁত ব্রাশ করা|Brush teeth|Zähne putzen|Se brosser les dents|Escovar os dentes|Cepillarse los dientes|양치하다|दाँत साफ़ करना|دانت صاف کرنا|ينظف أسنانه|刷牙|歯を磨く",
  ], <String>[
    "আমি প্রতিদিন [কাজে] যাই|I go to [work] every day|Ich gehe jeden Tag zur [Arbeit]|Je vais au [travail] tous les jours|Eu vou para o [trabalho] todos os dias|Voy al [trabajo] todos los días|저는 매일 [회사]에 가요|मैं हर दिन [काम] पर जाता हूँ|میں ہر روز [کام] پر جاتا ہوں|أذهب إلى [العمل] كل يوم|我每天去[上班]|私は毎日[仕事]に行きます",
    "আমি রাতে [ঘুমাই]|I [sleep] at night|Ich [schlafe] nachts|Je [dors] la nuit|Eu [durmo] à noite|[Duermo] por la noche|저는 밤에 [자요]|मैं रात को [सोता] हूँ|میں رات کو [سوتا] ہوں|أنا [أنام] في الليل|我晚上[睡觉]|私は夜に[寝ます]",
    "আমি প্রতি সন্ধ্যায় বই [পড়ি]|I [read] a book every evening|Ich [lese] jeden Abend ein Buch|Je [lis] un livre chaque soir|Eu [leio] um livro todas as noites|[Leo] un libro cada noche|저는 매일 저녁 책을 [읽어요]|मैं हर शाम एक किताब [पढ़ता] हूँ|میں ہر شام ایک کتاب [پڑھتا] ہوں|أنا [أقرأ] كتاباً كل مساء|我每天晚上[读]书|私は毎晩本を[読みます]",
  ]),
];
