import '../models/lesson_model.dart' show kLanguageOrder;
import '../models/talking_model.dart';

/// The 8 Live Talking scenarios with scripted conversations.
///
/// Row format (one row = one exchange):
///   bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja   where every cell is
///   "what the tutor says~what the learner should answer".
///
/// * Every scenario has 10 exchanges (80 in total) in English and Bangla.
/// * The first 3 exchanges of every scenario are also available in all other
///   languages. Rows 4-10 only contain the bn and en cells.
/// * Translations shown to the learner are English (Bangla for the English
///   course), taken from the en / bn cells of the same row.
class TalkingScenarios {
  TalkingScenarios._();

  static final List<TalkingScenario> all = <TalkingScenario>[
    _build('airport', 'At Airport', '✈️', 'Check in, luggage and boarding', _airport),
    _build('restaurant', 'At Restaurant', '🍽️', 'Order food and pay the bill', _restaurant),
    _build('shopping', 'Shopping', '🛍️', 'Find clothes, ask prices, pay', _shopping),
    _build('interview', 'Job Interview', '💼', 'Introduce yourself to an employer', _interview),
    _build('friends', 'Making Friends', '🤝', 'Chat with someone new', _friends),
    _build('doctor', 'At Doctor', '🩺', 'Describe how you feel', _doctor),
    _build('daily', 'Daily Conversation', '💬', 'Everyday small talk', _daily),
    _build('travel', 'Travel', '🧳', 'Hotel, directions and tips', _travel),
  ];

  static TalkingScenario byId(String id) =>
      all.firstWhere((TalkingScenario s) => s.id == id, orElse: () => all.first);

  /// Questions the tutor asks in Free Talk mode, in the target language.
  static List<FreeTalkPrompt> freeTalkFor(String languageId) {
    final int index = kLanguageOrder.indexOf(languageId);
    final List<FreeTalkPrompt> out = <FreeTalkPrompt>[];
    if (index < 0) return out;
    for (final String row in _freeTalk) {
      final List<String> cells = row.split('|');
      if (cells.length <= index) continue;
      final String translation = languageId == 'en' ? cells[0] : cells[1];
      out.add(FreeTalkPrompt(text: cells[index].trim(), translation: translation.trim()));
    }
    return out;
  }

  static TalkingScenario _build(
    String id,
    String title,
    String emoji,
    String description,
    List<String> rows,
  ) {
    final Map<String, List<DialogueTurn>> map = <String, List<DialogueTurn>>{
      for (final String lang in kLanguageOrder) lang: <DialogueTurn>[],
    };
    for (final String row in rows) {
      final List<String> cells = row.split('|');
      if (cells.length < 2) continue;
      final List<String> bn = cells[0].split('~');
      final List<String> en = cells[1].split('~');
      if (bn.length < 2 || en.length < 2) continue;
      for (int i = 0; i < kLanguageOrder.length && i < cells.length; i++) {
        final String lang = kLanguageOrder[i];
        final List<String> pair = cells[i].split('~');
        if (pair.length < 2) continue;
        final List<String> tr = lang == 'en' ? bn : en;
        map[lang]!.add(DialogueTurn(
          aiText: pair[0].trim(),
          aiTranslation: tr[0].trim(),
          expected: pair[1].trim(),
          expectedTranslation: tr[1].trim(),
        ));
      }
    }
    return TalkingScenario(
      id: id,
      title: title,
      emoji: emoji,
      description: description,
      turnsByLanguage: map,
    );
  }

  // ------------------------------------------------------------ free talk
  // Row: bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja (one question per language).
  static const List<String> _freeTalk = <String>[
    "আপনার নাম কী?|What is your name?|Wie heißt du?|Comment tu t'appelles ?|Como te chamas?|¿Cómo te llamas?|이름이 뭐예요?|तुम्हारा नाम क्या है?|تمہارا نام کیا ہے؟|ما اسمك؟|你叫什么名字？|お名前は何ですか？",
    "আপনি কোথা থেকে এসেছেন?|Where are you from?|Woher kommst du?|D'où viens-tu ?|De onde és?|¿De dónde eres?|어디에서 왔어요?|तुम कहाँ से हो?|تم کہاں سے ہو؟|من أين أنت؟|你来自哪里？|どこから来ましたか？",
    "আজ আপনি কেমন আছেন?|How are you today?|Wie geht es dir heute?|Comment vas-tu aujourd'hui ?|Como estás hoje?|¿Cómo estás hoy?|오늘 어떻게 지내요?|आज तुम कैसे हो?|آج تم کیسے ہو؟|كيف حالك اليوم؟|你今天好吗？|今日はお元気ですか？",
    "আপনি কী কাজ করেন?|What do you do for work?|Was machst du beruflich?|Que fais-tu comme travail ?|O que fazes profissionalmente?|¿A qué te dedicas?|무슨 일을 해요?|तुम क्या काम करते हो?|تم کیا کام کرتے ہو؟|ماذا تعمل؟|你做什么工作？|お仕事は何ですか？",
    "আপনার প্রিয় খাবার কী?|What is your favorite food?|Was ist dein Lieblingsessen?|Quel est ton plat préféré ?|Qual é a tua comida preferida?|¿Cuál es tu comida favorita?|제일 좋아하는 음식이 뭐예요?|तुम्हारा पसंदीदा खाना क्या है?|تمہارا پسندیدہ کھانا کیا ہے؟|ما هو طعامك المفضل؟|你最喜欢的食物是什么？|好きな食べ物は何ですか？",
    "আপনি কি গান পছন্দ করেন?|Do you like music?|Magst du Musik?|Aimes-tu la musique ?|Gostas de música?|¿Te gusta la música?|음악을 좋아해요?|क्या तुम्हें संगीत पसंद है?|کیا تمہیں موسیقی پسند ہے؟|هل تحب الموسيقى؟|你喜欢音乐吗？|音楽は好きですか？",
    "গতকাল আপনি কী করেছিলেন?|What did you do yesterday?|Was hast du gestern gemacht?|Qu'as-tu fait hier ?|O que fizeste ontem?|¿Qué hiciste ayer?|어제 뭐 했어요?|तुमने कल क्या किया?|تم نے کل کیا کیا؟|ماذا فعلت أمس؟|你昨天做了什么？|昨日は何をしましたか？",
    "আগামীকাল আপনার পরিকল্পনা কী?|What are your plans for tomorrow?|Was hast du morgen vor?|Quels sont tes projets pour demain ?|Quais são os teus planos para amanhã?|¿Qué planes tienes para mañana?|내일 계획이 뭐예요?|कल के लिए तुम्हारी क्या योजना है?|کل کے لیے تمہارا کیا منصوبہ ہے؟|ما خططك لغد؟|你明天有什么计划？|明日の予定は何ですか？",
  ];

  // -------------------------------------------------------------- airport
  static const List<String> _airport = <String>[
    "শুভ সকাল। আমি কি আপনার পাসপোর্টটি দেখতে পারি?~এই যে আমার পাসপোর্ট।|Good morning. May I see your passport?~Here is my passport.|Guten Morgen. Darf ich Ihren Reisepass sehen?~Hier ist mein Reisepass.|Bonjour. Puis-je voir votre passeport ?~Voici mon passeport.|Bom dia. Posso ver o seu passaporte?~Aqui está o meu passaporte.|Buenos días. ¿Puedo ver su pasaporte?~Aquí está mi pasaporte.|안녕하세요. 여권을 보여 주시겠어요?~여기 제 여권이에요.|नमस्ते। क्या मैं आपका पासपोर्ट देख सकता हूँ?~यह रहा मेरा पासपोर्ट।|صبح بخیر۔ کیا میں آپ کا پاسپورٹ دیکھ سکتا ہوں؟~یہ میرا پاسپورٹ ہے۔|صباح الخير. هل يمكنني رؤية جواز سفرك؟~تفضل، هذا جواز سفري.|早上好。我可以看看您的护照吗？~这是我的护照。|おはようございます。パスポートを見せていただけますか？~はい、これが私のパスポートです。",
    "আপনি আজ কোথায় যাচ্ছেন?~আমি প্যারিসে যাচ্ছি।|Where are you traveling today?~I am traveling to Paris.|Wohin reisen Sie heute?~Ich reise nach Paris.|Où voyagez-vous aujourd'hui ?~Je voyage à Paris.|Para onde viaja hoje?~Viajo para Paris.|¿A dónde viaja hoy?~Viajo a París.|오늘 어디로 여행하세요?~저는 파리로 여행해요.|आप आज कहाँ जा रहे हैं?~मैं पेरिस जा रहा हूँ।|آپ آج کہاں سفر کر رہے ہیں؟~میں پیرس جا رہا ہوں۔|إلى أين تسافر اليوم؟~أنا مسافر إلى باريس.|您今天去哪里？~我要去巴黎。|今日はどちらへ行かれますか？~パリへ行きます。",
    "আপনার কি কোনো মালপত্র আছে?~হ্যাঁ, আমার একটি স্যুটকেস আছে।|Do you have any luggage?~Yes, I have one suitcase.|Haben Sie Gepäck?~Ja, ich habe einen Koffer.|Avez-vous des bagages ?~Oui, j'ai une valise.|Tem bagagem?~Sim, tenho uma mala.|¿Tiene equipaje?~Sí, tengo una maleta.|짐이 있으세요?~네, 여행 가방이 하나 있어요.|क्या आपके पास कोई सामान है?~हाँ, मेरे पास एक सूटकेस है।|کیا آپ کے پاس کوئی سامان ہے؟~جی ہاں، میرے پاس ایک سوٹ کیس ہے۔|هل لديك أمتعة؟~نعم، لدي حقيبة سفر واحدة.|您有行李吗？~有，我有一个行李箱。|荷物はありますか？~はい、スーツケースが一つあります。",
    "এটি কি আপনার প্রথম সফর?~না, আমি আগেও এখানে এসেছি।|Is this your first visit?~No, I have been here before.",
    "দয়া করে আপনার ব্যাগটি ওজন মেশিনে রাখুন।~অবশ্যই, এই যে।|Please place your bag on the scale.~Sure, here it is.",
    "আপনি জানালার পাশে নাকি করিডোরের পাশে বসতে চান?~আমি জানালার পাশে বসতে চাই।|Would you like a window or an aisle seat?~I would like a window seat, please.",
    "আপনার ফ্লাইট বারো নম্বর গেট থেকে ছাড়বে।~ধন্যবাদ। বারো নম্বর গেট কোথায়?|Your flight leaves from gate twelve.~Thank you. Where is gate twelve?",
    "বোর্ডিং ত্রিশ মিনিটের মধ্যে শুরু হবে।~ঠিক আছে, আমি গেটের কাছে অপেক্ষা করব।|Boarding starts in thirty minutes.~Great, I will wait near the gate.",
    "আপনার কাছে কি ঘোষণা করার মতো কিছু আছে?~না, আমার কাছে ঘোষণা করার মতো কিছু নেই।|Do you have anything to declare?~No, I have nothing to declare.",
    "আপনার যাত্রা শুভ হোক।~আপনার সাহায্যের জন্য অনেক ধন্যবাদ।|Have a pleasant flight.~Thank you very much for your help.",
  ];

  // ------------------------------------------------------------ restaurant
  static const List<String> _restaurant = <String>[
    "স্বাগতম! আপনার কি রিজার্ভেশন আছে?~না, দুই জনের জন্য একটি টেবিল দিন।|Welcome! Do you have a reservation?~No, a table for two, please.|Willkommen! Haben Sie reserviert?~Nein, einen Tisch für zwei, bitte.|Bienvenue ! Avez-vous réservé ?~Non, une table pour deux, s'il vous plaît.|Bem-vindo! Tem reserva?~Não, uma mesa para dois, por favor.|¡Bienvenido! ¿Tiene reserva?~No, una mesa para dos, por favor.|어서 오세요! 예약하셨어요?~아니요, 두 명 자리 부탁합니다.|स्वागत है! क्या आपने बुकिंग की है?~नहीं, दो लोगों के लिए एक मेज़ चाहिए।|خوش آمدید! کیا آپ نے بکنگ کی ہے؟~نہیں، دو لوگوں کے لیے ایک میز چاہیے۔|أهلاً وسهلاً! هل لديك حجز؟~لا، طاولة لشخصين من فضلك.|欢迎光临！您预订了吗？~没有，请给我们两位的桌子。|いらっしゃいませ！ご予約はありますか？~いいえ、二人用のテーブルをお願いします。",
    "এই নিন মেনু। আপনি কী পান করবেন?~আমি এক গ্লাস পানি চাই।|Here is the menu. What would you like to drink?~I would like a glass of water.|Hier ist die Speisekarte. Was möchten Sie trinken?~Ich möchte ein Glas Wasser.|Voici le menu. Que désirez-vous boire ?~Je voudrais un verre d'eau.|Aqui está o menu. O que gostaria de beber?~Queria um copo de água.|Aquí tiene el menú. ¿Qué desea beber?~Quisiera un vaso de agua.|메뉴 여기 있습니다. 음료는 무엇으로 드릴까요?~물 한 잔 주세요.|यह रहा मेनू। आप क्या पीना चाहेंगे?~मुझे एक गिलास पानी चाहिए।|یہ رہا مینو۔ آپ کیا پینا پسند کریں گے؟~مجھے ایک گلاس پانی چاہیے۔|تفضل القائمة. ماذا تريد أن تشرب؟~أريد كوباً من الماء.|这是菜单。您想喝点什么？~我想要一杯水。|こちらがメニューです。お飲み物は何になさいますか？~お水を一杯お願いします。",
    "আপনি কি অর্ডার দিতে প্রস্তুত?~হ্যাঁ, আমি স্যুপ নিতে চাই।|Are you ready to order?~Yes, I would like the soup.|Sind Sie bereit zu bestellen?~Ja, ich möchte die Suppe.|Êtes-vous prêt à commander ?~Oui, je voudrais la soupe.|Está pronto para pedir?~Sim, queria a sopa.|¿Está listo para pedir?~Sí, quisiera la sopa.|주문하시겠어요?~네, 수프로 주세요.|क्या आप ऑर्डर देने के लिए तैयार हैं?~हाँ, मुझे सूप चाहिए।|کیا آپ آرڈر دینے کے لیے تیار ہیں؟~جی ہاں، مجھے سوپ چاہیے۔|هل أنت مستعد للطلب؟~نعم، أريد الشوربة.|您准备好点餐了吗？~好了，我想要汤。|ご注文はお決まりですか？~はい、スープをお願いします。",
    "আর কিছু লাগবে?~না, ধন্যবাদ। এটুকুই।|Would you like anything else?~No, thank you. That is all.",
    "আপনার স্টেক কেমন সিদ্ধ চান?~মাঝারি, দয়া করে।|How would you like your steak?~Medium, please.",
    "আপনি কি মিষ্টির মেনু দেখতে চান?~হ্যাঁ, আপনি কী সুপারিশ করেন?|Would you like to see the dessert menu?~Yes, what do you recommend?",
    "চকলেট কেক খুব জনপ্রিয়।~দারুণ, আমি এক টুকরো নেব।|The chocolate cake is very popular.~Great, I will have a slice.",
    "আপনার খাবার কেমন ছিল?~সবকিছু সুস্বাদু ছিল, ধন্যবাদ।|How was your meal?~Everything was delicious, thank you.",
    "আপনি কি বিল চান?~হ্যাঁ, বিলটা দিন।|Would you like the bill?~Yes, the bill, please.",
    "আপনি নগদে নাকি কার্ডে দেবেন?~আমি ক্রেডিট কার্ডে দেব।|Will you pay by cash or card?~I will pay by credit card.",
  ];

  // -------------------------------------------------------------- shopping
  static const List<String> _shopping = <String>[
    "হ্যালো! আমি কি আপনাকে সাহায্য করতে পারি?~হ্যাঁ, আমি একটি শার্ট খুঁজছি।|Hello! Can I help you?~Yes, I am looking for a shirt.|Hallo! Kann ich Ihnen helfen?~Ja, ich suche ein Hemd.|Bonjour ! Puis-je vous aider ?~Oui, je cherche une chemise.|Olá! Posso ajudá-lo?~Sim, procuro uma camisa.|¡Hola! ¿Puedo ayudarle?~Sí, busco una camisa.|안녕하세요! 도와드릴까요?~네, 셔츠를 찾고 있어요.|नमस्ते! क्या मैं आपकी मदद कर सकता हूँ?~हाँ, मैं एक कमीज़ ढूँढ रहा हूँ।|السلام علیکم! کیا میں آپ کی مدد کر سکتا ہوں؟~جی ہاں، میں ایک قمیض تلاش کر رہا ہوں۔|مرحباً! هل يمكنني مساعدتك؟~نعم، أبحث عن قميص.|您好！需要帮忙吗？~需要，我在找一件衬衫。|いらっしゃいませ！何かお探しですか？~はい、シャツを探しています。",
    "আপনার কোন সাইজ লাগবে?~আমার মাঝারি সাইজ লাগবে।|What size do you need?~I need a medium.|Welche Größe brauchen Sie?~Ich brauche Größe M.|Quelle taille vous faut-il ?~Il me faut une taille moyenne.|Que tamanho precisa?~Preciso de um tamanho médio.|¿Qué talla necesita?~Necesito una talla mediana.|어떤 사이즈가 필요하세요?~중간 사이즈가 필요해요.|आपको कौन सा साइज़ चाहिए?~मुझे मध्यम साइज़ चाहिए।|آپ کو کون سا سائز چاہیے؟~مجھے درمیانہ سائز چاہیے۔|ما المقاس الذي تحتاجه؟~أحتاج المقاس المتوسط.|您需要什么尺码？~我需要中号。|サイズはいくつですか？~中くらいのサイズが必要です。",
    "আপনি কোন রং পছন্দ করেন?~আমি নীল রং পছন্দ করি।|What color do you like?~I like blue.|Welche Farbe gefällt Ihnen?~Mir gefällt Blau.|Quelle couleur aimez-vous ?~J'aime le bleu.|De que cor gosta?~Gosto de azul.|¿Qué color le gusta?~Me gusta el azul.|어떤 색을 좋아하세요?~저는 파란색을 좋아해요.|आपको कौन सा रंग पसंद है?~मुझे नीला रंग पसंद है।|آپ کو کون سا رنگ پسند ہے؟~مجھے نیلا رنگ پسند ہے۔|ما اللون الذي تفضله؟~أحب اللون الأزرق.|您喜欢什么颜色？~我喜欢蓝色。|どんな色がお好きですか？~青が好きです。",
    "আপনি কি এটি পরে দেখতে চান?~হ্যাঁ, ট্রায়াল রুম কোথায়?|Would you like to try it on?~Yes, where is the fitting room?",
    "ট্রায়াল রুম বাম দিকে।~ধন্যবাদ। এটি ঠিকঠাক হয়েছে।|The fitting room is on the left.~Thank you. It fits well.",
    "এটি আজ ছাড়ে আছে।~এর দাম কত?|This one is on sale today.~How much is it?",
    "এর দাম বিশ ডলার।~এটা ভালো দাম। আমি এটি নেব।|It costs twenty dollars.~That is a good price. I will take it.",
    "আপনি কি একটি ব্যাগ চান?~হ্যাঁ, দয়া করে।|Would you like a bag?~Yes, please.",
    "আপনি নগদে নাকি কার্ডে দেবেন?~আমি কার্ডে দেব।|Will you pay by cash or card?~I will pay by card.",
    "এই নিন আপনার রসিদ। কেনাকাটার জন্য ধন্যবাদ।~ধন্যবাদ। আপনার দিনটি শুভ হোক।|Here is your receipt. Thank you for shopping with us.~Thank you. Have a nice day.",
  ];

  // ------------------------------------------------------------- interview
  static const List<String> _interview = <String>[
    "শুভ সকাল। দয়া করে বসুন।~ধন্যবাদ। শুভ সকাল।|Good morning. Please have a seat.~Thank you. Good morning.|Guten Morgen. Bitte nehmen Sie Platz.~Danke. Guten Morgen.|Bonjour. Asseyez-vous, s'il vous plaît.~Merci. Bonjour.|Bom dia. Sente-se, por favor.~Obrigado. Bom dia.|Buenos días. Siéntese, por favor.~Gracias. Buenos días.|안녕하세요. 앉으세요.~감사합니다. 안녕하세요.|सुप्रभात। कृपया बैठिए।~धन्यवाद। सुप्रभात।|صبح بخیر۔ براہ کرم تشریف رکھیں۔~شکریہ۔ صبح بخیر۔|صباح الخير. تفضل بالجلوس.~شكراً. صباح الخير.|早上好。请坐。~谢谢。早上好。|おはようございます。おかけください。~ありがとうございます。おはようございます。",
    "আপনি কি আপনার নামটি বলতে পারেন?~আমার নাম সারা।|Can you tell me your name?~My name is Sara.|Können Sie mir Ihren Namen sagen?~Mein Name ist Sara.|Pouvez-vous me dire votre nom ?~Je m'appelle Sara.|Pode dizer-me o seu nome?~O meu nome é Sara.|¿Puede decirme su nombre?~Me llamo Sara.|성함을 말씀해 주시겠어요?~제 이름은 사라예요.|क्या आप अपना नाम बता सकते हैं?~मेरा नाम सारा है।|کیا آپ اپنا نام بتا سکتے ہیں؟~میرا نام سارہ ہے۔|هل يمكنك أن تخبرني باسمك؟~اسمي سارة.|您能告诉我您的名字吗？~我叫萨拉。|お名前を教えていただけますか？~私の名前はサラです。",
    "আপনার সম্পর্কে কিছু বলুন।~আমি একজন শিক্ষক এবং আমি আমার কাজ ভালোবাসি।|Tell me about yourself.~I am a teacher and I love my job.|Erzählen Sie mir etwas über sich.~Ich bin Lehrer und ich liebe meine Arbeit.|Parlez-moi de vous.~Je suis professeur et j'aime mon travail.|Fale-me sobre si.~Sou professor e adoro o meu trabalho.|Hábleme de usted.~Soy profesor y me encanta mi trabajo.|자기소개를 해 주세요.~저는 선생님이고 제 일을 사랑해요.|अपने बारे में बताइए।~मैं एक शिक्षक हूँ और मुझे अपना काम पसंद है।|اپنے بارے میں بتائیں۔~میں ایک استاد ہوں اور مجھے اپنا کام پسند ہے۔|حدثني عن نفسك.~أنا معلم وأحب عملي.|请介绍一下你自己。~我是一名老师，我热爱我的工作。|自己紹介をお願いします。~私は先生で、仕事が大好きです。",
    "আপনি কেন এই চাকরিটি চান?~আমি শিখতে এবং এগিয়ে যেতে চাই।|Why do you want this job?~I want to learn and grow.",
    "আপনার শক্তির দিকগুলো কী?~আমি পরিশ্রমী এবং দলের সঙ্গে ভালো কাজ করি।|What are your strengths?~I am hardworking and I work well in a team.",
    "আপনার কি কোনো অভিজ্ঞতা আছে?~হ্যাঁ, আমার তিন বছরের অভিজ্ঞতা আছে।|Do you have any experience?~Yes, I have three years of experience.",
    "আপনার দুর্বলতাগুলো কী?~কখনো কখনো আমি বেশি কাজ করি।|What are your weaknesses?~Sometimes I work too much.",
    "আপনি কবে শুরু করতে পারবেন?~আমি আগামী সপ্তাহে শুরু করতে পারব।|When can you start?~I can start next week.",
    "আমাদের জন্য আপনার কোনো প্রশ্ন আছে?~কাজের সময় কী?|Do you have any questions for us?~What are the working hours?",
    "আসার জন্য ধন্যবাদ। আমরা শীঘ্রই যোগাযোগ করব।~সুযোগের জন্য ধন্যবাদ।|Thank you for coming. We will contact you soon.~Thank you for the opportunity.",
  ];

  // --------------------------------------------------------------- friends
  static const List<String> _friends = <String>[
    "হাই! তোমার নাম কী?~হাই! আমার নাম সারা। তোমার সঙ্গে দেখা হয়ে ভালো লাগলো।|Hi! What is your name?~Hi! My name is Sara. Nice to meet you.|Hallo! Wie heißt du?~Hallo! Ich heiße Sara. Freut mich.|Salut ! Comment tu t'appelles ?~Salut ! Je m'appelle Sara. Enchanté.|Olá! Como te chamas?~Olá! Chamo-me Sara. Prazer em conhecer-te.|¡Hola! ¿Cómo te llamas?~¡Hola! Me llamo Sara. Mucho gusto.|안녕! 이름이 뭐야?~안녕! 내 이름은 사라야. 만나서 반가워.|हाय! तुम्हारा नाम क्या है?~हाय! मेरा नाम सारा है। तुमसे मिलकर खुशी हुई।|ہیلو! تمہارا نام کیا ہے؟~ہیلو! میرا نام سارہ ہے۔ تم سے مل کر خوشی ہوئی۔|مرحباً! ما اسمك؟~مرحباً! اسمي سارة. تشرفنا.|你好！你叫什么名字？~你好！我叫萨拉。很高兴认识你。|こんにちは！名前は何ですか？~こんにちは！私はサラです。はじめまして。",
    "তুমি কোথা থেকে এসেছ?~আমি বাংলাদেশ থেকে এসেছি।|Where are you from?~I am from Bangladesh.|Woher kommst du?~Ich komme aus Bangladesch.|D'où viens-tu ?~Je viens du Bangladesh.|De onde és?~Sou do Bangladesh.|¿De dónde eres?~Soy de Bangladés.|어디에서 왔어요?~저는 방글라데시에서 왔어요.|तुम कहाँ से हो?~मैं बांग्लादेश से हूँ।|تم کہاں سے ہو؟~میں بنگلہ دیش سے ہوں۔|من أين أنت؟~أنا من بنغلاديش.|你来自哪里？~我来自孟加拉国。|どこから来ましたか？~バングラデシュから来ました。",
    "তুমি অবসর সময়ে কী করো?~আমি বই পড়তে এবং গান শুনতে ভালোবাসি।|What do you do in your free time?~I like reading and listening to music.|Was machst du in deiner Freizeit?~Ich lese gern und höre Musik.|Que fais-tu pendant ton temps libre ?~J'aime lire et écouter de la musique.|O que fazes nos tempos livres?~Gosto de ler e ouvir música.|¿Qué haces en tu tiempo libre?~Me gusta leer y escuchar música.|여가 시간에 뭐 해요?~저는 책 읽기와 음악 듣기를 좋아해요.|तुम खाली समय में क्या करते हो?~मुझे किताबें पढ़ना और संगीत सुनना पसंद है।|تم فارغ وقت میں کیا کرتے ہو؟~مجھے کتابیں پڑھنا اور موسیقی سننا پسند ہے۔|ماذا تفعل في وقت فراغك؟~أحب القراءة والاستماع إلى الموسيقى.|你空闲时间做什么？~我喜欢看书和听音乐。|暇な時間に何をしますか？~本を読むことと音楽を聞くことが好きです。",
    "তুমি কি অন্য কোনো ভাষা বলো?~হ্যাঁ, আমি দুটি ভাষা বলি।|Do you speak any other languages?~Yes, I speak two languages.",
    "তুমি কি খেলা পছন্দ করো?~হ্যাঁ, আমি ফুটবল খুব ভালোবাসি।|Do you like sports?~Yes, I love football.",
    "আমরা কি একসঙ্গে কফি খাব?~হ্যাঁ, এটা দারুণ হবে।|Would you like to have coffee together?~Yes, that sounds great.",
    "তোমার কি ভাইবোন আছে?~হ্যাঁ, আমার একজন ভাই আছে।|Do you have any brothers or sisters?~Yes, I have one brother.",
    "তুমি কেমন খাবার পছন্দ করো?~আমি ভাত আর মাছ পছন্দ করি।|What kind of food do you like?~I like rice and fish.",
    "আমি কি তোমার ফোন নম্বর পেতে পারি?~অবশ্যই, এই যে আমার নম্বর।|Can I have your phone number?~Of course, here is my number.",
    "তোমার সঙ্গে কথা বলে ভালো লাগলো।~আমারও। শীঘ্রই দেখা হবে।|It was great talking to you.~Same here. See you soon.",
  ];

  // ---------------------------------------------------------------- doctor
  static const List<String> _doctor = <String>[
    "হ্যালো। সমস্যা কী?~আমার শরীর ভালো লাগছে না।|Hello. What is the problem?~I do not feel well.|Guten Tag. Was ist das Problem?~Mir geht es nicht gut.|Bonjour. Quel est le problème ?~Je ne me sens pas bien.|Olá. Qual é o problema?~Não me sinto bem.|Hola. ¿Cuál es el problema?~No me siento bien.|안녕하세요. 어디가 불편하세요?~몸이 안 좋아요.|नमस्ते। क्या समस्या है?~मुझे अच्छा नहीं लग रहा है।|السلام علیکم۔ کیا مسئلہ ہے؟~میری طبیعت ٹھیک نہیں ہے۔|مرحباً. ما المشكلة؟~لا أشعر أنني بخير.|您好。哪里不舒服？~我觉得不舒服。|こんにちは。どうしましたか？~具合が悪いです。",
    "কোথায় ব্যথা করছে?~আমার পেট ব্যথা করছে।|Where does it hurt?~My stomach hurts.|Wo tut es weh?~Mein Magen tut weh.|Où avez-vous mal ?~J'ai mal au ventre.|Onde lhe dói?~Dói-me o estômago.|¿Dónde le duele?~Me duele el estómago.|어디가 아프세요?~배가 아파요.|कहाँ दर्द हो रहा है?~मेरे पेट में दर्द है।|کہاں درد ہو رہا ہے؟~میرے پیٹ میں درد ہے۔|أين يؤلمك؟~معدتي تؤلمني.|哪里疼？~我的肚子疼。|どこが痛いですか？~お腹が痛いです。",
    "কতদিন ধরে এই ব্যথা হচ্ছে?~গতকাল থেকে।|How long have you had this pain?~Since yesterday.|Seit wann haben Sie diese Schmerzen?~Seit gestern.|Depuis quand avez-vous cette douleur ?~Depuis hier.|Há quanto tempo tem esta dor?~Desde ontem.|¿Desde cuándo tiene este dolor?~Desde ayer.|언제부터 아프셨어요?~어제부터요.|यह दर्द कब से हो रहा है?~कल से।|یہ درد کب سے ہو رہا ہے؟~کل سے۔|منذ متى تشعر بهذا الألم؟~منذ أمس.|这种疼痛有多久了？~从昨天开始。|いつから痛いですか？~昨日からです。",
    "আপনার কি জ্বর আছে?~হ্যাঁ, আমার জ্বর আছে।|Do you have a fever?~Yes, I have a fever.",
    "আপনার কি কোনো ওষুধে অ্যালার্জি আছে?~না, আমার অ্যালার্জি নেই।|Are you allergic to any medicine?~No, I am not allergic.",
    "আমি আপনার তাপমাত্রা মাপি।~ঠিক আছে, ধন্যবাদ ডাক্তার।|Let me check your temperature.~Okay, thank you, doctor.",
    "আপনার বিশ্রাম নিতে হবে এবং পানি পান করতে হবে।~আমি কত দিন বিশ্রাম নেব?|You need to rest and drink water.~How many days should I rest?",
    "তিন দিন বিশ্রাম নিন।~আমি কি ওষুধ খাব?|Rest for three days.~Should I take medicine?",
    "এই ওষুধ দিনে দুইবার খান।~খাবারের আগে নাকি পরে?|Take this medicine twice a day.~Before or after meals?",
    "খাবারের পরে। আরও খারাপ লাগলে ফিরে আসবেন।~ধন্যবাদ ডাক্তার। আমি আসব।|After meals. Come back if you feel worse.~Thank you, doctor. I will.",
  ];

  // ----------------------------------------------------------------- daily
  static const List<String> _daily = <String>[
    "সুপ্রভাত! আপনি কেমন আছেন?~সুপ্রভাত! আমি ভালো আছি, ধন্যবাদ।|Good morning! How are you?~Good morning! I am fine, thank you.|Guten Morgen! Wie geht es dir?~Guten Morgen! Mir geht es gut, danke.|Bonjour ! Comment allez-vous ?~Bonjour ! Je vais bien, merci.|Bom dia! Como está?~Bom dia! Estou bem, obrigado.|¡Buenos días! ¿Cómo está?~¡Buenos días! Estoy bien, gracias.|좋은 아침이에요! 어떻게 지내세요?~좋은 아침이에요! 잘 지내요, 감사합니다.|सुप्रभात! आप कैसे हैं?~सुप्रभात! मैं ठीक हूँ, धन्यवाद।|صبح بخیر! آپ کیسے ہیں؟~صبح بخیر! میں ٹھیک ہوں، شکریہ۔|صباح الخير! كيف حالك؟~صباح الخير! أنا بخير، شكراً.|早上好！你好吗？~早上好！我很好，谢谢。|おはようございます！お元気ですか？~おはようございます！元気です、ありがとう。",
    "আজ আবহাওয়া কেমন?~আজ রোদ ঝলমলে এবং গরম।|What is the weather like today?~It is sunny and warm.|Wie ist das Wetter heute?~Es ist sonnig und warm.|Quel temps fait-il aujourd'hui ?~Il fait soleil et chaud.|Como está o tempo hoje?~Está sol e calor.|¿Qué tiempo hace hoy?~Hace sol y calor.|오늘 날씨가 어때요?~맑고 따뜻해요.|आज मौसम कैसा है?~आज धूप है और गर्मी है।|آج موسم کیسا ہے؟~آج دھوپ ہے اور گرمی ہے۔|كيف الطقس اليوم؟~الجو مشمس ودافئ.|今天天气怎么样？~天气晴朗而且很暖和。|今日の天気はどうですか？~晴れていて暖かいです。",
    "আপনি কয়টায় ঘুম থেকে ওঠেন?~আমি সাতটায় ঘুম থেকে উঠি।|What time do you wake up?~I wake up at seven.|Um wie viel Uhr stehst du auf?~Ich stehe um sieben Uhr auf.|À quelle heure vous réveillez-vous ?~Je me réveille à sept heures.|A que horas acorda?~Acordo às sete.|¿A qué hora se despierta?~Me despierto a las siete.|몇 시에 일어나세요?~저는 일곱 시에 일어나요.|आप कितने बजे उठते हैं?~मैं सात बजे उठता हूँ।|آپ کتنے بجے اٹھتے ہیں؟~میں سات بجے اٹھتا ہوں۔|في أي ساعة تستيقظ؟~أستيقظ في الساعة السابعة.|你几点起床？~我七点起床。|何時に起きますか？~七時に起きます。",
    "আপনি সকালের নাস্তায় কী খেয়েছেন?~আমি রুটি আর ডিম খেয়েছি।|What did you eat for breakfast?~I ate bread and eggs.",
    "আপনি কীভাবে কাজে যান?~আমি বাসে যাই।|How do you go to work?~I go by bus.",
    "কাজের পরে আপনি কী করেন?~আমি রান্না করি আর টিভি দেখি।|What do you do after work?~I cook dinner and watch TV.",
    "আপনি কি ব্যায়াম করেন?~হ্যাঁ, আমি প্রতি সন্ধ্যায় হাঁটি।|Do you exercise?~Yes, I walk every evening.",
    "সপ্তাহান্তে আপনার পরিকল্পনা কী?~আমি আমার পরিবারের সঙ্গে দেখা করব।|What is your plan for the weekend?~I will visit my family.",
    "আপনার কি আপনার এলাকা পছন্দ?~হ্যাঁ, এটি শান্ত এবং বন্ধুত্বপূর্ণ।|Do you like your neighborhood?~Yes, it is quiet and friendly.",
    "আপনার সন্ধ্যা শুভ হোক।~আপনারও। কাল দেখা হবে।|Have a good evening.~You too. See you tomorrow.",
  ];

  // ---------------------------------------------------------------- travel
  static const List<String> _travel = <String>[
    "আমাদের হোটেলে স্বাগতম। আপনার কি বুকিং আছে?~হ্যাঁ, আমি দুই রাতের জন্য একটি ঘর বুক করেছি।|Welcome to our hotel. Do you have a booking?~Yes, I booked a room for two nights.|Willkommen in unserem Hotel. Haben Sie eine Reservierung?~Ja, ich habe ein Zimmer für zwei Nächte gebucht.|Bienvenue dans notre hôtel. Avez-vous une réservation ?~Oui, j'ai réservé une chambre pour deux nuits.|Bem-vindo ao nosso hotel. Tem reserva?~Sim, reservei um quarto para duas noites.|Bienvenido a nuestro hotel. ¿Tiene reserva?~Sí, reservé una habitación para dos noches.|저희 호텔에 오신 것을 환영합니다. 예약하셨나요?~네, 이틀 밤 방을 예약했어요.|हमारे होटल में स्वागत है। क्या आपकी बुकिंग है?~हाँ, मैंने दो रातों के लिए एक कमरा बुक किया है।|ہمارے ہوٹل میں خوش آمدید۔ کیا آپ کی بکنگ ہے؟~جی ہاں، میں نے دو راتوں کے لیے ایک کمرہ بک کیا ہے۔|مرحباً بكم في فندقنا. هل لديك حجز؟~نعم، حجزت غرفة لليلتين.|欢迎来到我们的酒店。您有预订吗？~有，我订了一间两晚的房间。|当ホテルへようこそ。ご予約はありますか？~はい、二泊の部屋を予約しました。",
    "এই নিন আপনার ঘরের চাবি।~ধন্যবাদ। লিফট কোথায়?|Here is your room key.~Thank you. Where is the elevator?|Hier ist Ihr Zimmerschlüssel.~Danke. Wo ist der Aufzug?|Voici la clé de votre chambre.~Merci. Où est l'ascenseur ?|Aqui está a chave do seu quarto.~Obrigado. Onde fica o elevador?|Aquí tiene la llave de su habitación.~Gracias. ¿Dónde está el ascensor?|방 열쇠 여기 있습니다.~감사합니다. 엘리베이터는 어디예요?|यह रहा आपके कमरे की चाबी।~धन्यवाद। लिफ़्ट कहाँ है?|یہ رہی آپ کے کمرے کی چابی۔~شکریہ۔ لفٹ کہاں ہے؟|تفضل مفتاح غرفتك.~شكراً. أين المصعد؟|这是您的房间钥匙。~谢谢。电梯在哪里？|こちらが部屋の鍵です。~ありがとうございます。エレベーターはどこですか？",
    "সকালের নাস্তা সাতটা থেকে দশটা পর্যন্ত।~আপনি কি একটি ভালো রেস্তোরাঁর কথা বলতে পারেন?|Breakfast is from seven to ten.~Can you recommend a good restaurant?|Das Frühstück gibt es von sieben bis zehn Uhr.~Können Sie ein gutes Restaurant empfehlen?|Le petit-déjeuner est de sept heures à dix heures.~Pouvez-vous recommander un bon restaurant ?|O pequeno-almoço é das sete às dez.~Pode recomendar um bom restaurante?|El desayuno es de siete a diez.~¿Puede recomendarme un buen restaurante?|아침 식사는 일곱 시부터 열 시까지예요.~좋은 식당을 추천해 주실 수 있나요?|नाश्ता सात बजे से दस बजे तक है।~क्या आप कोई अच्छा रेस्तराँ बता सकते हैं?|ناشتہ سات بجے سے دس بجے تک ہے۔~کیا آپ کوئی اچھا ریستوراں بتا سکتے ہیں؟|الفطور من السابعة حتى العاشرة.~هل يمكنك أن تنصحني بمطعم جيد؟|早餐时间是七点到十点。~您能推荐一家好餐厅吗？|朝食は七時から十時までです。~おいしいレストランを教えていただけますか？",
    "স্টেশনের কাছে একটি দারুণ রেস্তোরাঁ আছে।~আমি কীভাবে স্টেশনে যেতে পারি?|There is a great restaurant near the station.~How can I get to the station?",
    "সোজা যান এবং ব্যাংকের কাছে ডানে ঘুরুন।~এটি কি এখান থেকে দূরে?|Go straight and turn right at the bank.~Is it far from here?",
    "না, হেঁটে পাঁচ মিনিট লাগে।~আপনার কাছে কি শহরের মানচিত্র আছে?|No, it takes five minutes on foot.~Do you have a city map?",
    "হ্যাঁ, এই নিন একটি বিনামূল্যের মানচিত্র।~অনেক ধন্যবাদ।|Yes, here is a free map.~Thank you very much.",
    "আপনার ঘরে কোনো সমস্যা হলে আমাদের জানাবেন।~অবশ্যই, ধন্যবাদ।|Let us know if there is any problem with your room.~Of course, thank you.",
    "আপনি কি কাল সকালে ট্যাক্সি চান?~হ্যাঁ, আটটায় একটি ট্যাক্সি দিন।|Would you like a taxi tomorrow morning?~Yes, a taxi at eight o'clock, please.",
    "আপনার থাকা আনন্দদায়ক হোক।~ধন্যবাদ। শুভ রাত্রি।|Enjoy your stay.~Thank you. Good night.",
  ];
}
