import '../../models/lesson_model.dart';

// Content lines: bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja
// In phrases the word to hide is written in [square brackets].

const List<SkillSeed> kSeeds16to20 = <SkillSeed>[
  // ------------------------------------------------------ 16 Job & Office
  SkillSeed(16, <String>[
    "চাকরি|Job|Beruf|Emploi|Emprego|Trabajo|직업|नौकरी|نوکری|وظيفة|工作|仕事",
    "ডাক্তার|Doctor|Arzt|Médecin|Médico|Médico|의사|डॉक्टर|ڈاکٹر|طبيب|医生|医者",
    "প্রকৌশলী|Engineer|Ingenieur|Ingénieur|Engenheiro|Ingeniero|엔지니어|इंजीनियर|انجینئر|مهندس|工程师|エンジニア",
    "অফিস|Office|Büro|Bureau|Escritório|Oficina|사무실|कार्यालय|دفتر|مكتب|办公室|事務所",
    "বস|Boss|Chef|Patron|Chefe|Jefe|사장님|मालिक|باس|مدير|老板|上司",
    "সহকর্মী|Colleague|Kollege|Collègue|Colega|Colega|동료|सहकर्मी|ساتھی|زميل|同事|同僚",
    "সভা|Meeting|Besprechung|Réunion|Reunião|Reunión|회의|बैठक|میٹنگ|اجتماع|会议|会議",
    "কম্পিউটার|Computer|Computer|Ordinateur|Computador|Ordenador|컴퓨터|कंप्यूटर|کمپیوٹر|حاسوب|电脑|コンピューター",
    "বেতন|Salary|Gehalt|Salaire|Salário|Salario|월급|वेतन|تنخواہ|راتب|工资|給料",
    "ইমেইল|Email|E-Mail|Courriel|E-mail|Correo electrónico|이메일|ईमेल|ای میل|بريد إلكتروني|电子邮件|メール",
    "কৃষক|Farmer|Landwirt|Agriculteur|Agricultor|Agricultor|농부|किसान|کسان|مزارع|农民|農家",
    "চালক|Driver|Fahrer|Chauffeur|Motorista|Conductor|운전사|ड्राइवर|ڈرائیور|سائق|司机|運転手",
  ], <String>[
    "আমি একজন [ডাক্তার]|I am a [doctor]|Ich bin [Arzt]|Je suis [médecin]|Eu sou [médico]|Soy [médico]|저는 [의사]예요|मैं एक [डॉक्टर] हूँ|میں ایک [ڈاکٹر] ہوں|أنا [طبيب]|我是[医生]|私は[医者]です",
    "আমার [বস] সভায় আছেন|My [boss] is in the meeting|Mein [Chef] ist in der Besprechung|Mon [patron] est en réunion|O meu [chefe] está na reunião|Mi [jefe] está en la reunión|제 [사장님]은 회의 중이에요|मेरे [मालिक] बैठक में हैं|میرے [باس] میٹنگ میں ہیں|[مديري] في الاجتماع|我的[老板]在开会|私の[上司]は会議中です",
    "আমি একটি [ইমেইল] পাঠাই|I send an [email]|Ich sende eine [E-Mail]|J'envoie un [courriel]|Envio um [e-mail]|Envío un [correo]|저는 [이메일]을 보내요|मैं एक [ईमेल] भेजता हूँ|میں ایک [ای میل] بھیجتا ہوں|أنا أرسل [بريداً] إلكترونياً|我发一封[电子邮件]|私は[メール]を送ります",
  ]),

  // ------------------------------------------------------ 17 Body & Health
  SkillSeed(17, <String>[
    "মাথা|Head|Kopf|Tête|Cabeça|Cabeza|머리|सिर|سر|رأس|头|頭",
    "চোখ|Eye|Auge|Œil|Olho|Ojo|눈|आँख|آنکھ|عين|眼睛|目",
    "নাক|Nose|Nase|Nez|Nariz|Nariz|코|नाक|ناک|أنف|鼻子|鼻",
    "মুখ|Mouth|Mund|Bouche|Boca|Boca|입|मुँह|منہ|فم|嘴|口",
    "হাত|Hand|Hand|Main|Mão|Mano|손|हाथ|ہاتھ|يد|手|手",
    "পা|Leg|Bein|Jambe|Perna|Pierna|다리|पैर|ٹانگ|ساق|腿|脚",
    "পেট|Stomach|Magen|Estomac|Estômago|Estómago|배|पेट|پیٹ|معدة|肚子|お腹",
    "হৃদয়|Heart|Herz|Cœur|Coração|Corazón|심장|दिल|دل|قلب|心|心臓",
    "ওষুধ|Medicine|Medikament|Médicament|Medicamento|Medicina|약|दवा|دوا|دواء|药|薬",
    "ব্যথা|Pain|Schmerz|Douleur|Dor|Dolor|통증|दर्द|درد|ألم|疼痛|痛み",
    "জ্বর|Fever|Fieber|Fièvre|Febre|Fiebre|열|बुखार|بخار|حمى|发烧|熱",
    "হাসপাতাল|Hospital|Krankenhaus|Hôpital|Hospital|Hospital|병원|अस्पताल|ہسپتال|مستشفى|医院|病院",
  ], <String>[
    "আমার [মাথা] ব্যথা করছে|My [head] hurts|Mein [Kopf] tut weh|J'ai mal à la [tête]|Dói-me a [cabeça]|Me duele la [cabeza]|[머리]가 아파요|मेरे [सिर] में दर्द है|میرے [سر] میں درد ہے|[رأسي] يؤلمني|我的[头]疼|[頭]が痛いです",
    "আমার [জ্বর] হয়েছে|I have a [fever]|Ich habe [Fieber]|J'ai de la [fièvre]|Tenho [febre]|Tengo [fiebre]|[열]이 나요|मुझे [बुखार] है|مجھے [بخار] ہے|عندي [حمى]|我[发烧]了|[熱]があります",
    "আমাকে [হাসপাতালে] যেতে হবে|I need to go to the [hospital]|Ich muss ins [Krankenhaus]|Je dois aller à l'[hôpital]|Preciso de ir ao [hospital]|Necesito ir al [hospital]|저는 [병원]에 가야 해요|मुझे [अस्पताल] जाना है|مجھے [ہسپتال] جانا ہے|أحتاج إلى الذهاب إلى [المستشفى]|我需要去[医院]|[病院]に行かなければなりません",
  ]),

  // ------------------------------------------------ 18 Feelings & Emotions
  SkillSeed(18, <String>[
    "খুশি|Happy|Glücklich|Heureux|Feliz|Feliz|행복한|खुश|خوش|سعيد|开心|幸せ",
    "বিষণ্ণ|Sad|Traurig|Triste|Triste|Triste|슬픈|उदास|اداس|حزين|伤心|悲しい",
    "রাগান্বিত|Angry|Wütend|En colère|Zangado|Enojado|화난|गुस्सा|غصہ|غاضب|生气|怒った",
    "ক্লান্ত|Tired|Müde|Fatigué|Cansado|Cansado|피곤한|थका हुआ|تھکا ہوا|متعب|累|疲れた",
    "ভীত|Afraid|Ängstlich|Effrayé|Assustado|Asustado|무서운|डरा हुआ|ڈرا ہوا|خائف|害怕|怖い",
    "ভালোবাসা|Love|Liebe|Amour|Amor|Amor|사랑|प्यार|محبت|حب|爱|愛",
    "উত্তেজিত|Excited|Aufgeregt|Excité|Animado|Emocionado|신난|उत्साहित|پرجوش|متحمس|兴奋|わくわく",
    "অবাক|Surprised|Überrascht|Surpris|Surpreendido|Sorprendido|놀란|हैरान|حیران|متفاجئ|惊讶|驚いた",
    "চিন্তিত|Worried|Besorgt|Inquiet|Preocupado|Preocupado|걱정하는|चिंतित|پریشان|قلق|担心|心配",
    "বিরক্ত|Bored|Gelangweilt|Ennuyé|Aborrecido|Aburrido|지루한|ऊबा हुआ|بور|ملول|无聊|退屈",
    "শান্ত|Calm|Ruhig|Calme|Calmo|Tranquilo|침착한|शांत|پرسکون|هادئ|冷静|穏やか",
    "একাকী|Lonely|Einsam|Seul|Sozinho|Solo|외로운|अकेला|اکیلا|وحيد|孤独|寂しい",
  ], <String>[
    "আমি খুব [খুশি]|I am very [happy]|Ich bin sehr [glücklich]|Je suis très [heureux]|Estou muito [feliz]|Estoy muy [feliz]|저는 아주 [행복해요]|मैं बहुत [खुश] हूँ|میں بہت [خوش] ہوں|أنا [سعيد] جداً|我很[开心]|私はとても[幸せ]です",
    "সে আজ [ক্লান্ত]|She is [tired] today|Sie ist heute [müde]|Elle est [fatiguée] aujourd'hui|Ela está [cansada] hoje|Ella está [cansada] hoy|그녀는 오늘 [피곤해요]|वह आज [थकी] हुई है|وہ آج [تھکی] ہوئی ہے|هي [متعبة] اليوم|她今天很[累]|彼女は今日[疲れて]います",
    "আমি আমার বন্ধুদের [ভালোবাসি]|I [love] my friends|Ich [liebe] meine Freunde|J'[aime] mes amis|Eu [amo] os meus amigos|[Amo] a mis amigos|저는 제 친구들을 [사랑해요]|मैं अपने दोस्तों से [प्यार] करता हूँ|مجھے اپنے دوستوں سے [محبت] ہے|أنا [أحب] أصدقائي|我[爱]我的朋友们|私は友達が[大好き]です",
  ]),

  // ------------------------------------------- 19 Conversation & Questions
  SkillSeed(19, <String>[
    "কী?|What?|Was?|Quoi ?|O quê?|¿Qué?|무엇?|क्या?|کیا؟|ماذا؟|什么？|何？",
    "কে?|Who?|Wer?|Qui ?|Quem?|¿Quién?|누구?|कौन?|کون؟|من؟|谁？|誰？",
    "কখন?|When?|Wann?|Quand ?|Quando?|¿Cuándo?|언제?|कब?|کب؟|متى؟|什么时候？|いつ？",
    "কেন?|Why?|Warum?|Pourquoi ?|Porquê?|¿Por qué?|왜?|क्यों?|کیوں؟|لماذا؟|为什么？|なぜ？",
    "কীভাবে?|How?|Wie?|Comment ?|Como?|¿Cómo?|어떻게?|कैसे?|کیسے؟|كيف؟|怎么样？|どうやって？",
    "আমি বুঝতে পারছি না|I don't understand|Ich verstehe nicht|Je ne comprends pas|Não percebo|No entiendo|이해하지 못해요|मुझे समझ नहीं आया|مجھے سمجھ نہیں آیا|لا أفهم|我不明白|わかりません",
    "দয়া করে আবার বলুন|Please repeat|Bitte wiederholen|Répétez, s'il vous plaît|Repita, por favor|Repita, por favor|다시 말해 주세요|कृपया दोहराइए|براہ کرم دوبارہ کہیں|كرر من فضلك|请再说一遍|もう一度お願いします",
    "আপনি কি ইংরেজি বলেন?|Do you speak English?|Sprechen Sie Englisch?|Parlez-vous anglais ?|Fala inglês?|¿Habla inglés?|영어 할 줄 아세요?|क्या आप अंग्रेज़ी बोलते हैं?|کیا آپ انگریزی بولتے ہیں؟|هل تتكلم الإنجليزية؟|你会说英语吗？|英語を話せますか？",
    "আমি জানি না|I don't know|Ich weiß nicht|Je ne sais pas|Não sei|No sé|저는 몰라요|मुझे नहीं पता|مجھے نہیں معلوم|لا أعرف|我不知道|知りません",
    "হয়তো|Maybe|Vielleicht|Peut-être|Talvez|Quizás|아마도|शायद|شاید|ربما|也许|たぶん",
    "অবশ্যই|Of course|Natürlich|Bien sûr|Claro|Claro|물론이죠|बिलकुल|بالکل|بالطبع|当然|もちろん",
    "সাহায্য করুন!|Help!|Hilfe!|Au secours !|Socorro!|¡Ayuda!|도와주세요!|मदद कीजिए!|مدد کیجیے!|النجدة!|救命！|助けて！",
  ], <String>[
    "তুমি [কেন] মন খারাপ করে আছো?|[Why] are you sad?|[Warum] bist du traurig?|[Pourquoi] es-tu triste ?|[Porquê] estás triste?|¿[Por qué] estás triste?|[왜] 슬퍼요?|तुम [क्यों] उदास हो?|تم [کیوں] اداس ہو؟|[لماذا] أنت حزين؟|你[为什么]难过？|[なぜ]悲しいのですか？",
    "ঐ লোকটি [কে]?|[Who] is that man?|[Wer] ist dieser Mann?|[Qui] est cet homme ?|[Quem] é aquele homem?|¿[Quién] es ese hombre?|저 남자는 [누구]예요?|वह आदमी [कौन] है?|وہ آدمی [کون] ہے؟|[من] هذا الرجل؟|那个男人是[谁]？|あの男の人は[誰]ですか？",
    "দয়া করে [ধীরে] বলুন|Please speak [slowly]|Bitte sprechen Sie [langsam]|Parlez [lentement], s'il vous plaît|Fale [devagar], por favor|Hable [despacio], por favor|[천천히] 말해 주세요|कृपया [धीरे] बोलिए|براہ کرم [آہستہ] بولیں|تكلم [ببطء] من فضلك|请说得[慢]一点|[ゆっくり]話してください",
  ]),

  // ------------------------------------- 20 Exam & Advanced Sentences
  SkillSeed(20, <String>[
    "আমি একটি নতুন ভাষা শিখছি|I am learning a new language|Ich lerne eine neue Sprache|J'apprends une nouvelle langue|Estou a aprender uma nova língua|Estoy aprendiendo un nuevo idioma|저는 새로운 언어를 배우고 있어요|मैं एक नई भाषा सीख रहा हूँ|میں ایک نئی زبان سیکھ رہا ہوں|أنا أتعلم لغة جديدة|我在学一门新语言|私は新しい言語を勉強しています",
    "আজ আবহাওয়া সুন্দর|The weather is nice today|Das Wetter ist heute schön|Il fait beau aujourd'hui|Hoje está bom tempo|Hoy hace buen tiempo|오늘 날씨가 좋아요|आज मौसम अच्छा है|آج موسم اچھا ہے|الطقس جميل اليوم|今天天气很好|今日は天気がいいです",
    "আমি দুই বছর ধরে এখানে থাকি|I have lived here for two years|Ich wohne seit zwei Jahren hier|J'habite ici depuis deux ans|Moro aqui há dois anos|Vivo aquí desde hace dos años|저는 여기서 2년째 살고 있어요|मैं दो साल से यहाँ रह रहा हूँ|میں دو سال سے یہاں رہ رہا ہوں|أعيش هنا منذ سنتين|我在这里住了两年|私はここに二年間住んでいます",
    "আপনি কি আমাকে সাহায্য করতে পারেন?|Could you help me, please?|Könnten Sie mir bitte helfen?|Pourriez-vous m'aider, s'il vous plaît ?|Pode ajudar-me, por favor?|¿Podría ayudarme, por favor?|저를 도와주실 수 있나요?|क्या आप मेरी मदद कर सकते हैं?|کیا آپ میری مدد کر سکتے ہیں؟|هل يمكنك مساعدتي من فضلك؟|你能帮我吗？|手伝っていただけますか？",
    "আমি একটি ঘর বুক করতে চাই|I would like to book a room|Ich möchte ein Zimmer reservieren|Je voudrais réserver une chambre|Gostaria de reservar um quarto|Quisiera reservar una habitación|방을 예약하고 싶어요|मैं एक कमरा बुक करना चाहता हूँ|میں ایک کمرہ بک کرنا چاہتا ہوں|أود حجز غرفة|我想订一个房间|部屋を予約したいです",
    "আপনি কী কাজ করেন?|What do you do for a living?|Was machen Sie beruflich?|Que faites-vous dans la vie ?|O que faz na vida?|¿A qué se dedica?|무슨 일을 하세요?|आप क्या काम करते हैं?|آپ کیا کام کرتے ہیں؟|ماذا تعمل؟|你做什么工作？|お仕事は何ですか？",
    "আপনার সঙ্গে দেখা করার অপেক্ষায় আছি|I am looking forward to meeting you|Ich freue mich darauf, Sie zu treffen|J'ai hâte de vous rencontrer|Estou ansioso por conhecê-lo|Tengo ganas de conocerle|만나 뵙기를 기대하고 있어요|मैं आपसे मिलने की प्रतीक्षा कर रहा हूँ|میں آپ سے ملنے کا منتظر ہوں|أتطلع إلى لقائك|我期待与你见面|お会いできるのを楽しみにしています",
    "এটি আবহাওয়ার উপর নির্ভর করে|It depends on the weather|Es hängt vom Wetter ab|Cela dépend de la météo|Depende do tempo|Depende del tiempo|날씨에 따라 달라요|यह मौसम पर निर्भर करता है|یہ موسم پر منحصر ہے|يعتمد ذلك على الطقس|这取决于天气|それは天気次第です",
    "আমি আপনার সঙ্গে একমত|I agree with you|Ich stimme Ihnen zu|Je suis d'accord avec vous|Concordo consigo|Estoy de acuerdo con usted|동의합니다|मैं आपसे सहमत हूँ|میں آپ سے متفق ہوں|أنا أتفق معك|我同意你|あなたに賛成です",
    "আমি আমার পাসওয়ার্ড ভুলে গেছি|I forgot my password|Ich habe mein Passwort vergessen|J'ai oublié mon mot de passe|Esqueci-me da minha palavra-passe|Olvidé mi contraseña|비밀번호를 잊어버렸어요|मैं अपना पासवर्ड भूल गया|میں اپنا پاس ورڈ بھول گیا|نسيت كلمة المرور|我忘记了密码|パスワードを忘れました",
    "আপনার সাহায্যের জন্য ধন্যবাদ|Thank you for your help|Danke für Ihre Hilfe|Merci pour votre aide|Obrigado pela sua ajuda|Gracias por su ayuda|도와주셔서 감사합니다|आपकी मदद के लिए धन्यवाद|آپ کی مدد کا شکریہ|شكراً على مساعدتك|谢谢你的帮助|助けてくれてありがとう",
    "আমি আপনাকে আগামী সপ্তাহে দেখব|I will see you next week|Ich sehe Sie nächste Woche|Je vous verrai la semaine prochaine|Vejo-o na próxima semana|Le veré la próxima semana|다음 주에 뵐게요|मैं आपसे अगले हफ़्ते मिलूँगा|میں آپ سے اگلے ہفتے ملوں گا|سأراك الأسبوع القادم|下周见|来週お会いしましょう",
  ], <String>[
    "আমি একটি ঘর [বুক] করতে চাই|I would like to [book] a room|Ich möchte ein Zimmer [reservieren]|Je voudrais [réserver] une chambre|Gostaria de [reservar] um quarto|Quisiera [reservar] una habitación|방을 [예약하고] 싶어요|मैं एक कमरा [बुक] करना चाहता हूँ|میں ایک کمرہ [بک] کرنا چاہتا ہوں|أود [حجز] غرفة|我想[订]一个房间|部屋を[予約]したいです",
    "আজ [আবহাওয়া] সুন্দর|The [weather] is nice today|Das [Wetter] ist heute schön|Il fait [beau] aujourd'hui|Hoje está bom [tempo]|Hoy hace buen [tiempo]|오늘 [날씨]가 좋아요|आज [मौसम] अच्छा है|آج [موسم] اچھا ہے|[الطقس] جميل اليوم|今天[天气]很好|今日は[天気]がいいです",
    "আপনার [সাহায্যের] জন্য ধন্যবাদ|Thank you for your [help]|Danke für Ihre [Hilfe]|Merci pour votre [aide]|Obrigado pela sua [ajuda]|Gracias por su [ayuda]|[도와주셔서] 감사합니다|आपकी [मदद] के लिए धन्यवाद|آپ کی [مدد] کا شکریہ|شكراً على [مساعدتك]|谢谢你的[帮助]|[助けて]くれてありがとう",
  ]),
];
