import 'model.dart';

/// Ten short lessons. Each is three steps of simple explanation in Arabic with
/// examples, in the order a beginner needs them.
const List<Lesson> lessons = [
  Lesson(
    id: 'l1',
    titleEn: 'Greetings and introducing yourself',
    titleAr: 'التحيات والتعريف بالنفس',
    summaryAr: 'أول ما تحتاجه: كيف تحيي، وكيف تقول اسمك ومن أين أنت.',
    steps: [
      LessonStep(
        titleAr: 'التحية حسب الوقت',
        titleEn: 'Greeting by time of day',
        bodyAr: 'في الصباح نقول buenos días، بعد الظهر buenas tardes، وفي الليل buenas noches. كلمة hola تصلح في كل وقت.',
        examples: [
          Example('Buenos días, señor.', 'صباح الخير يا سيد.', 'Good morning, sir.'),
          Example('Buenas tardes, ¿cómo está?', 'مساء الخير، كيف حالك؟', 'Good afternoon, how are you?'),
          Example('Hola, ¿qué tal?', 'مرحبًا، كيف الحال؟', 'Hello, how are things?'),
        ],
      ),
      LessonStep(
        titleAr: 'الاسم والعمر',
        titleEn: 'Name and age',
        bodyAr: 'لتقول اسمك: Me llamo + الاسم. وللسؤال: \u2066¿Cómo te llamas?\u2069 وللعمر نستخدم فعل tener: Tengo veinte años.',
        examples: [
          Example('Me llamo Laila.', 'اسمي ليلى.', 'My name is Laila.'),
          Example('¿Cómo te llamas?', 'ما اسمك؟', 'What is your name?'),
          Example('Tengo veinticinco años.', 'عمري خمسة وعشرون سنة.', 'I am twenty-five years old.'),
        ],
      ),
      LessonStep(
        titleAr: 'من أين أنت',
        titleEn: 'Where you are from',
        bodyAr: 'نستخدم فعل ser مع البلد: Soy de Argelia. وللسؤال: \u2066¿De dónde eres?\u2069',
        examples: [
          Example('Soy de Marruecos.', 'أنا من المغرب.', 'I am from Morocco.'),
          Example('¿De dónde eres?', 'من أين أنت؟', 'Where are you from?'),
          Example('Ella es de España.', 'هي من إسبانيا.', 'She is from Spain.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l2',
    titleEn: 'Pronouns and the verb ser',
    titleAr: 'الضمائر وفعل ser',
    summaryAr: 'الضمائر الشخصية وفعل «يكون» للصفات الدائمة.',
    steps: [
      LessonStep(
        titleAr: 'الضمائر',
        titleEn: 'The pronouns',
        bodyAr: 'yo أنا، tú أنت، él هو، ella هي، nosotros نحن، vosotros أنتم، ellos هم. الضمير يُحذف غالبًا لأن الفعل يدل عليه.',
        examples: [
          Example('yo', 'أنا', 'I'),
          Example('nosotros', 'نحن', 'we'),
          Example('ellas', 'هن', 'they (feminine)'),
        ],
      ),
      LessonStep(
        titleAr: 'تصريف ser',
        titleEn: 'ser conjugation',
        bodyAr: 'ser يعني «يكون» في الصفة الثابتة: soy, eres, es, somos, sois, son.',
        examples: [
          Example('Soy estudiante.', 'أنا طالب.', 'I am a student.'),
          Example('Eres muy amable.', 'أنت لطيف جدًا.', 'You are very kind.'),
          Example('Somos de Egipto.', 'نحن من مصر.', 'We are from Egypt.'),
        ],
      ),
      LessonStep(
        titleAr: 'ser أم estar',
        titleEn: 'ser or estar',
        bodyAr: 'ser للصفة الدائمة مثل الجنسية والمهنة، و estar للحال المؤقت مثل المكان وال مزاج: Estoy cansado.',
        examples: [
          Example('Es médico.', 'هو طبيب.', 'He is a doctor.'),
          Example('Estoy en casa.', 'أنا في البيت.', 'I am at home.'),
          Example('Estamos contentos.', 'نحن مسرورون.', 'We are happy.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l3',
    titleEn: 'Gender and articles',
    titleAr: 'الجنس وأدوات التعريف',
    summaryAr: 'كل اسم إسباني مذكر أو مؤنث، وأداة التعريف تتبعه.',
    steps: [
      LessonStep(
        titleAr: 'المذكر والمؤنث',
        titleEn: 'Masculine and feminine',
        bodyAr: 'الأسماء المنتهية بـ o غالبًا مذكرة، والمنتهية بـ a غالبًا مؤنثة. الشاذ يُحفظ مع الكلمة.',
        examples: [
          Example('el libro', 'الكتاب', 'the book'),
          Example('la mesa', 'الطاولة', 'the table'),
          Example('el día', 'اليوم', 'the day (masculine)'),
        ],
      ),
      LessonStep(
        titleAr: 'أدوات التعريف',
        titleEn: 'The definite article',
        bodyAr: 'el للمذكر المفرد، la للمؤنث المفرد، los و las للجمع.',
        examples: [
          Example('el pan', 'الخبز', 'the bread'),
          Example('la leche', 'الحليب', 'the milk'),
          Example('las casas', 'البيوت', 'the houses'),
        ],
      ),
      LessonStep(
        titleAr: 'أدوات النكرة',
        titleEn: 'A and an',
        bodyAr: 'un للمذكر و una للمؤنث. ولا نضع أداة عند ذكر المهنة: Soy profesor.',
        examples: [
          Example('un café', 'قهوة', 'a coffee'),
          Example('una manzana', 'تفاحة', 'an apple'),
          Example('Soy ingeniero.', 'أنا مهندس.', 'I am an engineer.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l4',
    titleEn: 'The plural',
    titleAr: 'الجمع',
    summaryAr: 'طريقة تحويل الاسم من مفرد إلى جمع.',
    steps: [
      LessonStep(
        titleAr: 'قاعدة s',
        titleEn: 'Add s',
        bodyAr: 'إذا انتهى الاسم بحركة نضيف s: casa تصبح casas.',
        examples: [
          Example('libro / libros', 'كتاب / كتب', 'book / books'),
          Example('mesa / mesas', 'طاولة / طاولات', 'table / tables'),
          Example('día / días', 'يوم / أيام', 'day / days'),
        ],
      ),
      LessonStep(
        titleAr: 'قاعدة es',
        titleEn: 'Add es',
        bodyAr: 'إذا انتهى الاسم بحرف ساكن نضيف es: hotel تصبح hoteles.',
        examples: [
          Example('hotel / hoteles', 'فندق / فنادق', 'hotel / hotels'),
          Example('color / colores', 'لون / ألوان', 'colour / colours'),
          Example('ciudad / ciudades', 'مدينة / مدن', 'city / cities'),
        ],
      ),
      LessonStep(
        titleAr: 'الجمع والأداة',
        titleEn: 'Plural with the article',
        bodyAr: 'الأداة تتبع الجمع: los للمذكر و las للمؤنث.',
        examples: [
          Example('los amigos', 'الأصدقاء', 'the friends'),
          Example('las flores', 'الزهور', 'the flowers'),
          Example('unos días', 'بضعة أيام', 'some days'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l5',
    titleEn: 'Present tense of -ar verbs',
    titleAr: 'المضارع في الأفعال المنتهية بـ ar',
    summaryAr: 'أكثر مجموعة أفعال في الإسبانية، ومنها hablar و trabajar.',
    steps: [
      LessonStep(
        titleAr: 'نهايات المضارع',
        titleEn: 'The endings',
        bodyAr: 'نحذف ar ونضيف: o, as, a, amos, áis, an. مثال: hablar أتكلم.',
        examples: [
          Example('hablo', 'أتكلم', 'I speak'),
          Example('hablas', 'تتكلم', 'you speak'),
          Example('hablamos', 'نتكلم', 'we speak'),
        ],
      ),
      LessonStep(
        titleAr: 'أمثلة من الحياة',
        titleEn: 'Everyday examples',
        bodyAr: 'نستخدم المضارع للعادة ولما يحدث الآن.',
        examples: [
          Example('Trabajo en un banco.', 'أعمل في مصرف.', 'I work in a bank.'),
          Example('Estudiamos español.', 'ندرس الإسبانية.', 'We study Spanish.'),
          Example('¿Dónde compras el pan?', 'من أين تشتري الخبز؟', 'Where do you buy bread?'),
        ],
      ),
      LessonStep(
        titleAr: 'الفعل querer',
        titleEn: 'The verb querer',
        bodyAr: 'querer يعني «يريد» ويأتي قبله الضمير في العربية: quiero أريد، quieres تريد.',
        examples: [
          Example('Quiero un café.', 'أريد قهوة.', 'I want a coffee.'),
          Example('¿Quieres agua?', 'هل تريد ماء؟', 'Do you want water?'),
          Example('Queremos aprender.', 'نريد أن نتعلم.', 'We want to learn.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l6',
    titleEn: 'Present tense of -er and -ir verbs',
    titleAr: 'المضارع في الأفعال المنتهية بـ er و ir',
    summaryAr: 'المجموعتان الثانية والثالثة، ومنهما comer و vivir.',
    steps: [
      LessonStep(
        titleAr: 'أفعال er',
        titleEn: '-er verbs',
        bodyAr: 'نحذف er ونضيف: o, es, e, emos, éis, en. مثال: comer آكل.',
        examples: [
          Example('como', 'آكل', 'I eat'),
          Example('comes', 'تأكل', 'you eat'),
          Example('comemos', 'نأكل', 'we eat'),
        ],
      ),
      LessonStep(
        titleAr: 'أفعال ir',
        titleEn: '-ir verbs',
        bodyAr: 'نحذف ir ونضيف: o, es, e, imos, ís, en. مثال: vivir أعيش.',
        examples: [
          Example('vivo', 'أعيش', 'I live'),
          Example('vives', 'تعيش', 'you live'),
          Example('vivimos', 'نعيش', 'we live'),
        ],
      ),
      LessonStep(
        titleAr: 'الفعل tener',
        titleEn: 'The verb tener',
        bodyAr: 'tener يعني «يملك» ويستخدم أيضًا للعمر والجوع: tengo hambre أي أنا جائع.',
        examples: [
          Example('Tengo dos hermanos.', 'لدي أخوان.', 'I have two brothers.'),
          Example('¿Tienes tiempo?', 'هل لديك وقت؟', 'Do you have time?'),
          Example('Tenemos hambre.', 'نحن جائعون.', 'We are hungry.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l7',
    titleEn: 'Asking questions',
    titleAr: 'السؤال',
    summaryAr: 'أدوات السؤال وعلامة الاستفهام المقلوبة.',
    steps: [
      LessonStep(
        titleAr: 'أدوات السؤال',
        titleEn: 'Question words',
        bodyAr: 'qué ماذا، quién من، dónde أين، cuándo متى، cómo كيف، cuánto كم. وتُكتب بعلامة مقلوبة في البداية ¿.',
        examples: [
          Example('¿Qué es esto?', 'ما هذا؟', 'What is this?'),
          Example('¿Dónde vives?', 'أين تعيش؟', 'Where do you live?'),
          Example('¿Cuánto cuesta?', 'كم السعر؟', 'How much does it cost?'),
        ],
      ),
      LessonStep(
        titleAr: 'سؤال بنعم أو لا',
        titleEn: 'Yes or no questions',
        bodyAr: 'يكفي تغيير النبرة ووضع ¿ ? حول الجملة، أو تقديم الفعل.',
        examples: [
          Example('¿Hablas español?', 'هل تتحدث الإسبانية؟', 'Do you speak Spanish?'),
          Example('¿Tienes hermanos?', 'هل لديك أخوة؟', 'Do you have siblings?'),
          Example('¿Es tu casa?', 'هل هذا بيتك؟', 'Is this your house?'),
        ],
      ),
      LessonStep(
        titleAr: 'الجواب',
        titleEn: 'Answering',
        bodyAr: 'sí نعم، no لا. وللتوضيح نعيد الفعل: Sí, hablo español.',
        examples: [
          Example('Sí, hablo un poco.', 'نعم، أتحدث قليلًا.', 'Yes, I speak a little.'),
          Example('No, no tengo.', 'لا، ليس لدي.', 'No, I do not have.'),
          Example('Sí, es mío.', 'نعم، إنه لي.', 'Yes, it is mine.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l8',
    titleEn: 'Saying no',
    titleAr: 'النفي',
    summaryAr: 'كلمة no قبل الفعل تكفي، ولها أشكال أخرى.',
    steps: [
      LessonStep(
        titleAr: 'النفي البسيط',
        titleEn: 'Simple negation',
        bodyAr: 'نضع no قبل الفعل مباشرة: No hablo inglés.',
        examples: [
          Example('No entiendo.', 'لا أفهم.', 'I do not understand.'),
          Example('No trabajo hoy.', 'لا أعمل اليوم.', 'I do not work today.'),
          Example('No es caro.', 'ليس غاليًا.', 'It is not expensive.'),
        ],
      ),
      LessonStep(
        titleAr: 'nada و nadie',
        titleEn: 'Nothing and nobody',
        bodyAr: 'nada لا شيء، nadie لا أحد. وتأتي بعد النفي أو بدله.',
        examples: [
          Example('No tengo nada.', 'ليس لدي شيء.', 'I have nothing.'),
          Example('No hay nadie.', 'لا يوجد أحد.', 'There is nobody.'),
          Example('No quiero nada más.', 'لا أريد شيئًا آخر.', 'I do not want anything else.'),
        ],
      ),
      LessonStep(
        titleAr: 'nunca و tampoco',
        titleEn: 'Never and neither',
        bodyAr: 'nunca أبدًا، tampoco ولا أنا كذلك.',
        examples: [
          Example('Nunca bebo café.', 'لا أشرب القهوة أبدًا.', 'I never drink coffee.'),
          Example('Yo tampoco.', 'وأنا كذلك لا.', 'Neither do I.'),
          Example('No viene nunca.', 'لا يأتي أبدًا.', 'He never comes.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l9',
    titleEn: 'tener, hay and numbers',
    titleAr: 'الملكية والوجود والأرقام',
    summaryAr: 'الفرق بين «لدي» و«يوجد»، والأرقام في السوق.',
    steps: [
      LessonStep(
        titleAr: 'hay',
        titleEn: 'There is, there are',
        bodyAr: 'hay تعني «يوجد» ولا تتغير مع الجمع: Hay un banco. Hay dos bancos.',
        examples: [
          Example('Hay un mercado aquí.', 'يوجد سوق هنا.', 'There is a market here.'),
          Example('¿Hay wifi?', 'هل يوجد واي فاي؟', 'Is there wifi?'),
          Example('No hay problema.', 'لا توجد مشكلة.', 'There is no problem.'),
        ],
      ),
      LessonStep(
        titleAr: 'الأرقام',
        titleEn: 'Numbers',
        bodyAr: 'من 1 إلى 10: uno, dos, tres, cuatro, cinco, seis, siete, ocho, nueve, diez. وبعدها once, doce, veinte, treinta.',
        examples: [
          Example('dos cafés', 'قهوتان', 'two coffees'),
          Example('quince euros', 'خمسة عشر يورو', 'fifteen euros'),
          Example('cien personas', 'مئة شخص', 'one hundred people'),
        ],
      ),
      LessonStep(
        titleAr: 'السعر',
        titleEn: 'Prices',
        bodyAr: 'للسؤال عن السعر: \u2066¿Cuánto cuesta?\u2069 وللجمع: \u2066¿Cuánto cuestan?\u2069',
        examples: [
          Example('¿Cuánto cuesta el pan?', 'كم سعر الخبز؟', 'How much is the bread?'),
          Example('Cuesta tres euros.', 'سعره ثلاثة يورو.', 'It costs three euros.'),
          Example('Son diez euros.', 'المجموع عشرة يورو.', 'That is ten euros.'),
        ],
      ),
    ],
  ),
  Lesson(
    id: 'l10',
    titleEn: 'Adjectives and agreement',
    titleAr: 'الصفات والمطابقة',
    summaryAr: 'الصفة تتبع الاسم في الجنس والعدد، وتأتي بعده.',
    steps: [
      LessonStep(
        titleAr: 'الصفة بعد الاسم',
        titleEn: 'After the noun',
        bodyAr: 'في الإسبانية تأتي الصفة بعد الاسم غالبًا: casa grande بيت كبير.',
        examples: [
          Example('un coche nuevo', 'سيارة جديدة', 'a new car'),
          Example('una mesa pequeña', 'طاولة صغيرة', 'a small table'),
          Example('un libro interesante', 'كتاب ممتع', 'an interesting book'),
        ],
      ),
      LessonStep(
        titleAr: 'المطابقة',
        titleEn: 'Agreement',
        bodyAr: 'الصفة المنتهية بـ o تصبح a مع المؤنث، وتُضاف s أو es للجمع.',
        examples: [
          Example('un chico alto', 'ولد طويل', 'a tall boy'),
          Example('una chica alta', 'بنت طويلة', 'a tall girl'),
          Example('dos casas blancas', 'بيتان أبيضان', 'two white houses'),
        ],
      ),
      LessonStep(
        titleAr: 'muy و mucho',
        titleEn: 'Very and a lot',
        bodyAr: 'muy مع الصفة: muy bueno، و mucho مع الفعل: trabajo mucho.',
        examples: [
          Example('Es muy fácil.', 'إنه سهل جدًا.', 'It is very easy.'),
          Example('Trabajo mucho.', 'أعمل كثيرًا.', 'I work a lot.'),
          Example('Hay mucha gente.', 'يوجد ناس كثيرون.', 'There are many people.'),
        ],
      ),
    ],
  ),
];
