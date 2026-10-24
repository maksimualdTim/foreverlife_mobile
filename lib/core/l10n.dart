import 'package:flutter/widgets.dart';
import 'app_state.dart';
import 'cabinet_translations.dart';
import 'miti_translations.dart';

enum AppLanguage { ru, uz, kz }

/// Dashboard strings in the three supported languages.
/// Uzbek is Latin and Kazakh is Cyrillic. Add new keys to all 3 variants.
const _strings = <String, List<String>>{
  'partnerSearchHint': [
    'Введите имя, ID или телефон и выберите партнёра',
    'Ism, ID yoki telefon kiriting va hamkorni tanlang',
    'Атын, ID немесе телефонды енгізіп, серіктесті таңдаңыз'
  ],
  'selectPartner': [
    'Выберите партнёра из подсказок',
    'Takliflardan hamkorni tanlang',
    'Ұсыныстардан серіктесті таңдаңыз'
  ],
  'searchRetry': [
    'Не удалось выполнить поиск. Повторить',
    'Qidiruv amalga oshmadi. Qayta urinish',
    'Іздеу орындалмады. Қайталау'
  ],
  'partnerDetails': [
    'Информация о партнёре',
    'Hamkor haqida ma’lumot',
    'Серіктес туралы ақпарат'
  ],
  "login": ["Войти", "Kirish", "Кіру"],
  "register": ["Регистрация", "Ro‘yxatdan o‘tish", "Тіркелу"],
  "forgotPassword": [
    "Восстановить пароль",
    "Parolni tiklash",
    "Құпиясөзді қалпына келтіру"
  ],
  "phone": ["Телефон", "Telefon", "Телефон"],
  "password": ["Пароль", "Parol", "Құпиясөз"],
  "confirmPassword": [
    "Подтвердите пароль",
    "Parolni tasdiqlang",
    "Құпиясөзді растаңыз"
  ],
  "firstName": ["Имя", "Ism", "Аты"],
  "lastName": ["Фамилия", "Familiya", "Тегі"],
  "sponsor": ["Спонсор", "Homiy", "Демеуші"],
  "acceptOffer": [
    "Принимаю условия оферты",
    "Oferta shartlariga roziman",
    "Оферта шарттарын қабылдаймын"
  ],
  "readOffer": ["Прочитать оферту", "Ofertani o‘qish", "Офертаны оқу"],
  "openTelegram": ["Открыть Telegram", "Telegramni ochish", "Telegram ашу"],
  "checkVerification": [
    "Проверить подтверждение",
    "Tasdiqlashni tekshirish",
    "Растауды тексеру"
  ],
  "verificationCode": ["Код подтверждения", "Tasdiqlash kodi", "Растау коды"],
  "verify": ["Подтвердить", "Tasdiqlash", "Растау"],
  "resendCode": [
    "Отправить код повторно",
    "Kodni qayta yuborish",
    "Кодты қайта жіберу"
  ],
  "edit": ["Изменить", "O‘zgartirish", "Өзгерту"],
  "continue": ["Продолжить", "Davom etish", "Жалғастыру"],
  "save": ["Сохранить", "Saqlash", "Сақтау"],
  "saved": ["Сохранено", "Saqlandi", "Сақталды"],
  "retry": ["Повторить", "Qayta urinish", "Қайталау"],
  "logout": ["Выйти", "Chiqish", "Шығу"],
  "changePassword": [
    "Изменить пароль",
    "Parolni o‘zgartirish",
    "Құпиясөзді өзгерту"
  ],
  "currentPassword": ["Текущий пароль", "Joriy parol", "Ағымдағы құпиясөз"],
  "newPassword": ["Новый пароль", "Yangi parol", "Жаңа құпиясөз"],
  "notifications": ["Уведомления", "Bildirishnomalar", "Хабарландырулар"],
  "markAllRead": ["Прочитать все", "Barchasini o‘qish", "Барлығын оқу"],
  "deliveryMethod": ["Способ получения", "Yetkazish usuli", "Жеткізу тәсілі"],
  "officePickup": [
    "Самовывоз из офиса",
    "Ofisdan olib ketish",
    "Кеңседен алып кету"
  ],
  "delivery": ["Доставка", "Yetkazib berish", "Жеткізу"],
  "region": ["Регион", "Hudud", "Аймақ"],
  "district": ["Район", "Tuman", "Аудан"],
  "address": ["Адрес", "Manzil", "Мекенжай"],
  "postalCode": ["Индекс", "Pochta indeksi", "Пошта индексі"],
  "recipient": ["Получатель", "Qabul qiluvchi", "Алушы"],
  "amount": ["Сумма", "Miqdor", "Сома"],
  "search": ["Поиск", "Qidirish", "Іздеу"],
  'unit': ['у.е.', 'sh.b.', 'ш.б.'],
  'currencyName': ['сум', 'so‘m', 'сум'],
  'pieces': ['шт.', 'dona', 'дана'],
  'addedToCart': [
    'Добавлено в корзину',
    'Savatga qo‘shildi',
    'Себетке қосылды'
  ],
  'programTitle': ['Программа', 'Dastur', 'Бағдарлама'],
  'payouts': ['Выплаты', 'To‘lovlar', 'Төлемдер'],
  'balance': ['Баланс', 'Balans', 'Баланс'],
  'shop': ['Магазин', 'Do‘kon', 'Дүкен'],
  'tree': ['Дерево', 'Daraxt', 'Ағаш'],
  'paymentTotal': ['К оплате', 'To‘lov jami', 'Төлем сомасы'],
  'paymentFee': ['Комиссия', 'Komissiya', 'Комиссия'],
  'paymentQuote': ['Рассчитать', 'Hisoblash', 'Есептеу'],
  'myTree': ['Моё дерево', 'Mening daraxtim', 'Менің ағашым'],
  'treeNotPlaced': [
    'Ваше место в дереве ещё не назначено. Обратитесь к спонсору.',
    'Daraxtdagi joyingiz hali belgilanmagan. Homiyga murojaat qiling.',
    'Ағаштағы орныңыз әлі белгіленбеген. Демеушіге хабарласыңыз.'
  ],
  'settings': ['Настройки', 'Sozlamalar', 'Баптаулар'],
  'menu': ['Меню', 'Menyu', 'Мәзір'],
  'expectedPayouts': [
    'Ожидаемые выплаты',
    'Kutilayotgan to‘lovlar',
    'Күтілетін төлемдер'
  ],
  'expectedIncome': [
    'Ожидаемый доход',
    'Kutilayotgan daromad',
    'Күтілетін кіріс'
  ],
  'allBonuses': ['Все бонусы', 'Barcha bonuslar', 'Барлық бонустар'],
  'giftBonuses': ['Подарочные бонусы', 'Sovg‘a bonuslari', 'Сыйлық бонустары'],
  'cashback': ['Кешбек', 'Keshbek', 'Кешбэк'],
  'invite': ['INVITE', 'INVITE', 'INVITE'],
  'stepBonus': ['Step Bonus', 'Step Bonus', 'Step Bonus'],
  'branchTurnover': ['Оборот веток', 'Tarmoqlar aylanmasi', 'Тармақ айналымы'],
  'left': ['Слева', 'Chapda', 'Сол жақта'],
  'right': ['Справа', 'O‘ngda', 'Оң жақта'],
  'balanceCurrent': [
    'Ваш текущий баланс',
    'Joriy balansingiz',
    'Ағымдағы балансыңыз'
  ],
  'gift': ['Подарочные', 'Sovg‘alar', 'Сыйлық'],
  'availableWithdrawal': [
    'Доступно для вывода',
    'Yechib olish mumkin',
    'Шешіп алуға қолжетімді'
  ],
  'reached': ['Вы достигли', 'Siz erishdingiz', 'Сіз жеттіңіз'],
  'leaderGoal': [
    'цели «Лидер».',
    '«Lider» maqsadining.',
    '«Лидер» мақсатының.'
  ],
  'remaining': ['Осталось', 'Qoldi', 'Қалды'],
  'untilGoal': ['до достижения.', 'erishish uchun.', 'жету үшін.'],
  'topup': ['Пополнить', 'To‘ldirish', 'Толықтыру'],
  'send': ['Отправить', 'Yuborish', 'Жіберу'],
  'withdraw': ['Вывести', 'Yechib olish', 'Шығару'],
  'sent': ['Отправлено', 'Yuborilgan', 'Жіберілген'],
  'received': ['Получено', 'Qabul qilingan', 'Алынған'],
  'transactions': ['Транзакции', 'Tranzaksiyalar', 'Транзакциялар'],
  'noData': ['Нет данных', 'Ma’lumot yo‘q', 'Деректер жоқ'],
  'loadMore': ['Загрузить ещё', 'Yana yuklash', 'Тағы жүктеу'],
  'system': ['Система', 'Tizim', 'Жүйе'],
  'partner': ['Партнер', 'Hamkor', 'Серіктес'],
  'bonus': ['Бонус', 'Bonus', 'Бонус'],
  'typeGift': ['Подарок', 'Sovg‘a', 'Сыйлық'],
  'txCashback': [
    'Кешбек за покупку',
    'Xarid uchun keshbek',
    'Сатып алу кешбэгі'
  ],
  'txReceived': [
    'Перевод от партнера',
    'Hamkordan o‘tkazma',
    'Серіктестен аударым'
  ],
  'txSent': ['Перевод партнеру', 'Hamkorga o‘tkazma', 'Серіктеске аударым'],
  'txDeposit': [
    'Пополнение баланса',
    'Balansni to‘ldirish',
    'Балансты толықтыру'
  ],
  'txPurchase': ['Оплата заказа', 'Buyurtma to‘lovi', 'Тапсырыс төлемі'],
  'txGift': ['Подарочный бонус', 'Sovg‘a bonusi', 'Сыйлық бонусы'],
  'txStep': [
    'Step Bonus начисление',
    'Step Bonus hisoblash',
    'Step Bonus есептеу'
  ],
  'txInvite': ['Бонус за приглашение', 'Taklif bonusi', 'Шақыру бонусы'],
  'status': ['Статус', 'Maqom', 'Мәртебе'],
  'verification': ['Верификация', 'Tasdiqlash', 'Растау'],
  'withdrawals': [
    'Заявки на вывод средств',
    'Mablag‘ yechish so‘rovlari',
    'Қаражат шығару өтінімдері'
  ],
  'personalPartners': [
    'Личные партнеры',
    'Shaxsiy hamkorlar',
    'Жеке серіктестер'
  ],
  'orderHistory': [
    'История заказов',
    'Buyurtmalar tarixi',
    'Тапсырыстар тарихы'
  ],
  'activityPrograms': [
    'Программы активности',
    'Faollik dasturlari',
    'Белсенділік бағдарламалары'
  ],
  'monthsActivity': ['месяцев активности', 'oy faollik', 'ай белсенділік'],
  'selectPro': ['Выбрать PRO', 'PRO tanlash', 'PRO таңдау'],
  'selectElite': ['Выбрать ELITE', 'ELITE tanlash', 'ELITE таңдау'],
  'programsSeparate': [
    'Программы приобретаются отдельно',
    'Dasturlar alohida sotib olinadi',
    'Бағдарламалар бөлек сатып алынады'
  ],
  'productCategories': [
    'Категории продукции',
    'Mahsulot toifalari',
    'Өнім санаттары'
  ],
  'productSearch': ['Поиск продукции', 'Mahsulot qidirish', 'Өнім іздеу'],
  'perfumery': ['Парфюмерия', 'Parfyumeriya', 'Парфюмерия'],
  'face': ['Уход за лицом', 'Yuz parvarishi', 'Бет күтімі'],
  'hair': ['Уход за волосами', 'Soch parvarishi', 'Шаш күтімі'],
  'health': ['Здоровье', 'Salomatlik', 'Денсаулық'],
  'backToShop': ['Назад в магазин', 'Do‘konga qaytish', 'Дүкенге қайту'],
  'backToCategory': [
    'Назад в парфюмерию',
    'Parfyumeriyaga qaytish',
    'Парфюмерияға қайту'
  ],
  'backToPrograms': [
    'Назад к наборам',
    'To‘plamlarga qaytish',
    'Жинақтарға қайту'
  ],
  'backToProgram': ['Назад к набору', 'To‘plamga qaytish', 'Жинаққа қайту'],
  'chooseSet': [
    'Выберите готовый набор',
    'Tayyor to‘plamni tanlang',
    'Дайын жинақты таңдаңыз'
  ],
  'eachSet': ['Каждый набор', 'Har bir to‘plam', 'Әр жинақ'],
  'select': ['Выбрать', 'Tanlash', 'Таңдау'],
  'onlyPerfume': ['Только парфюмерия', 'Faqat parfyumeriya', 'Тек парфюмерия'],
  'perfumeFace': [
    'Парфюмерия и уход за лицом',
    'Parfyumeriya va yuz parvarishi',
    'Парфюмерия және бет күтімі'
  ],
  'onlyFace': [
    'Только уход за лицом',
    'Faqat yuz parvarishi',
    'Тек бет күтімі'
  ],
  'perfumeHair': [
    'Парфюмерия и уход за волосами',
    'Parfyumeriya va soch parvarishi',
    'Парфюмерия және шаш күтімі'
  ],
  'healthCare': [
    'Здоровье и уход за лицом',
    'Salomatlik va yuz parvarishi',
    'Денсаулық және бет күтімі'
  ],
  'setContents': ['Состав набора', 'To‘plam tarkibi', 'Жинақ құрамы'],
  'fixedSet': [
    'Состав набора фиксирован',
    'To‘plam tarkibi o‘zgarmaydi',
    'Жинақ құрамы бекітілген'
  ],
  'setPrice': ['Стоимость набора', 'To‘plam narxi', 'Жинақ бағасы'],
  'pay': ['Оплатить', 'To‘lash', 'Төлеу'],
  'payment': ['Оплата', 'To‘lov', 'Төлем'],
  'paymentMethod': ['Способ оплаты', 'To‘lov usuli', 'Төлем әдісі'],
  'fromBalance': ['С баланса', 'Balansdan', 'Баланстан'],
  'internalBalance': ['Внутренний баланс', 'Ichki balans', 'Ішкі баланс'],
  'byCard': ['Картой', 'Karta orqali', 'Картамен'],
  'bankCard': ['Банковская карта', 'Bank kartasi', 'Банк картасы'],
  'balancePayment': [
    'Оплата с внутреннего баланса',
    'Ichki balansdan to‘lov',
    'Ішкі баланстан төлем'
  ],
  'cardPayment': [
    'Оплата банковской картой',
    'Bank kartasidan to‘lov',
    'Банк картасымен төлем'
  ],
  'payWithBalance': [
    'Оплатить с баланса',
    'Balansdan to‘lash',
    'Баланстан төлеу'
  ],
  'payWithCard': ['Оплатить картой', 'Karta orqali to‘lash', 'Картамен төлеу'],
  'addToCart': ['В корзину', 'Savatga', 'Себетке'],
  'cart': ['Корзина', 'Savat', 'Себет'],
  'emptyCart': [
    'В корзине пока нет товаров',
    'Savatda mahsulot yo‘q',
    'Себетте тауар жоқ'
  ],
  'checkout': [
    'Оформить заказ',
    'Buyurtmani rasmiylashtirish',
    'Тапсырысты рәсімдеу'
  ],
  'total': ['Итого', 'Jami', 'Барлығы'],
  'toPay': ['К оплате', 'To‘lovga', 'Төлеуге'],
  'quantity': ['Количество', 'Miqdor', 'Саны'],
  'each': ['За 1 шт.', '1 dona uchun', '1 дана үшін'],
  'aboutScent': ['Об аромате', 'Aromat haqida', 'Хош иіс туралы'],
  'eclatText': [
    'Лёгкий цветочный аромат с цитрусовым началом и мягким древесным шлейфом.',
    'Sitrusli boshlanish va yumshoq yog‘och iziga ega yengil gulli ifor.',
    'Цитрусты бастамасы мен жұмсақ ағаш ізі бар жеңіл гүлді хош иіс.'
  ],
  'topNotes': ['Верхние ноты', 'Yuqori notalar', 'Жоғарғы ноталар'],
  'topNotesText': [
    'Бергамот, мандарин',
    'Bergamot, mandarin',
    'Бергамот, мандарин'
  ],
  'heartNotes': ['Ноты сердца', 'Yurak notalari', 'Жүрек ноталары'],
  'heartNotesText': [
    'Жасмин, белые цветы',
    'Yasmin, oq gullar',
    'Жасмин, ақ гүлдер'
  ],
  'baseNotes': ['Базовые ноты', 'Asosiy notalar', 'Негізгі ноталар'],
  'baseNotesText': ['Мускус, сандал', 'Mushk, sandal', 'Мускус, сандал'],
  'all': ['Все', 'Barchasi', 'Барлығы'],
  'women': ['Женские', 'Ayollar', 'Әйелдер'],
  'men': ['Мужские', 'Erkaklar', 'Ерлер'],
  'unisex': ['Унисекс', 'Uniseks', 'Унисекс'],
  'findScent': ['Найти аромат', 'Ifor qidirish', 'Хош иіс іздеу'],
  'country': ['Узбекистан · UZS', 'O‘zbekiston · UZS', 'Өзбекстан · UZS'],
  'demoAction': [
    'Демо-режим: действие не отправлено на сервер',
    'Demo rejim: amal serverga yuborilmadi',
    'Демо режимі: әрекет серверге жіберілмеді'
  ],
  'insufficient': [
    'Недостаточно средств на балансе',
    'Balansda mablag‘ yetarli emas',
    'Баланста қаражат жеткіліксіз'
  ],
  'mockNote': [
    'Демонстрационные данные',
    'Namoyish ma’lumotlari',
    'Демонстрациялық деректер'
  ],
  'comingSoon': [
    'Раздел будет подключен к API',
    'Bo‘lim API bilan ulanadi',
    'Бөлім API-ға қосылады'
  ],
  'language': ['Язык', 'Til', 'Тіл'],
  'account': ['Аккаунт', 'Hisob', 'Аккаунт'],
  'support': ['Поддержка', 'Yordam', 'Қолдау'],
  'partners': ['Партнеры', 'Hamkorlar', 'Серіктестер'],
  'personalVolume': ['Личный объем', 'Shaxsiy hajm', 'Жеке көлем'],
  'yourStructure': [
    'Ваша структура',
    'Sizning tuzilmangiz',
    'Сіздің құрылымыңыз'
  ],
  'root': ['Вы', 'Siz', 'Сіз'],
  'leftBranch': ['Левая ветка', 'Chap tarmoq', 'Сол тармақ'],
  'rightBranch': ['Правая ветка', 'O‘ng tarmoq', 'Оң тармақ'],
  'month': ['мес.', 'oy', 'ай'],
  'vitamins': [
    'Витаминный комплекс',
    'Vitaminlar majmuasi',
    'Дәрумендер кешені'
  ],
  'collagen': ['Коллаген', 'Kollagen', 'Коллаген'],
  'serum': ['Сыворотка для лица', 'Yuz serumi', 'Бет сарысуы'],
  'cream': ['Крем для лица', 'Yuz kremi', 'Бет кремі'],
  'volume50': [
    'Парфюмерная вода · 50 мл',
    'Parfyum suvi · 50 ml',
    'Парфюмерлік су · 50 мл'
  ],
  'examplePrice': [
    'Пример товаров и цен',
    'Mahsulot va narxlar namunasi',
    'Тауарлар мен бағалар үлгісі'
  ],
  'exampleContents': ['Пример наполнения', 'Tarkib namunasi', 'Құрам үлгісі'],
  'demoSuccess': [
    'Заказ смоделирован. Реальных списаний нет.',
    'Buyurtma namoyish qilindi. Mablag‘ yechilmadi.',
    'Тапсырыс үлгіленді. Нақты қаражат алынбады.'
  ],
};

String tr(BuildContext context, String key) {
  final language = AppScope.watch(context).language;
  final translations = _strings[key] ?? cabinetStrings[key] ?? mitiStrings[key];
  return translations == null
      ? key
      : (translations.length > language.index &&
              translations[language.index].isNotEmpty
          ? translations[language.index]
          : translations.first);
}

String formatMoney(Object value, {int? decimals}) {
  if (value is String) {
    final parts = value.split('.');
    final grouped = parts.first
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
    final fraction = parts.length > 1 ? parts[1] : '';
    return fraction.isEmpty || RegExp(r'^0+$').hasMatch(fraction)
        ? grouped
        : '$grouped,$fraction';
  }
  value = value as num;
  final precision = decimals ?? (value == value.roundToDouble() ? 0 : 2);
  final fixed = value.toStringAsFixed(precision);
  final parts = fixed.split('.');
  final original = parts.first;
  final isNegative = original.startsWith('-');
  final digits = isNegative ? original.substring(1) : original;
  final output =
      digits.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');
  final prefix = isNegative ? '-' : '';
  final suffix = parts.length > 1 ? '.${parts[1]}' : '';
  return '$prefix$output$suffix';
}

String dayLabel(DateTime day, AppLanguage language) {
  const months = [
    [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря'
    ],
    [
      'yanvar',
      'fevral',
      'mart',
      'aprel',
      'may',
      'iyun',
      'iyul',
      'avgust',
      'sentabr',
      'oktabr',
      'noyabr',
      'dekabr'
    ],
    [
      'қаңтар',
      'ақпан',
      'наурыз',
      'сәуір',
      'мамыр',
      'маусым',
      'шілде',
      'тамыз',
      'қыркүйек',
      'қазан',
      'қараша',
      'желтоқсан'
    ],
  ];
  if (language == AppLanguage.uz) {
    return '${day.day}-${months[1][day.month - 1]}, ${day.year}';
  }
  return '${day.day} ${months[language.index][day.month - 1]} ${day.year}';
}

/// Cabinet dates use the same fixed Tashkent timezone as Laravel's periods.
String officeDate(DateTime value, {bool withTime = false}) {
  final date = value.toUtc().add(const Duration(hours: 5));
  String pad(int number) => number.toString().padLeft(2, '0');
  return '${pad(date.day)}.${pad(date.month)}.${date.year}${withTime ? ', ${pad(date.hour)}:${pad(date.minute)}' : ''}';
}

/// Exact presentation-only grouping of ledger amounts, without floating point.
String sumMoney(Iterable<String> values) {
  var cents = BigInt.zero;
  for (final value in values) {
    final negative = value.startsWith('-');
    final parts = value.replaceFirst(RegExp(r'^[+-]'), '').split('.');
    final magnitude = BigInt.parse(parts.first) * BigInt.from(100) +
        BigInt.parse((parts.length > 1 ? parts[1] : '')
            .padRight(2, '0')
            .substring(0, 2));
    cents += negative ? -magnitude : magnitude;
  }
  final magnitude = cents.abs();
  return '${cents.isNegative ? '-' : ''}${magnitude ~/ BigInt.from(100)}.${(magnitude % BigInt.from(100)).toString().padLeft(2, '0')}';
}

String monthLabel(DateTime date, AppLanguage language) {
  const months = [
    [
      'Январь',
      'Февраль',
      'Март',
      'Апрель',
      'Май',
      'Июнь',
      'Июль',
      'Август',
      'Сентябрь',
      'Октябрь',
      'Ноябрь',
      'Декабрь'
    ],
    [
      'Yanvar',
      'Fevral',
      'Mart',
      'Aprel',
      'May',
      'Iyun',
      'Iyul',
      'Avgust',
      'Sentabr',
      'Oktabr',
      'Noyabr',
      'Dekabr'
    ],
    [
      'Қаңтар',
      'Ақпан',
      'Наурыз',
      'Сәуір',
      'Мамыр',
      'Маусым',
      'Шілде',
      'Тамыз',
      'Қыркүйек',
      'Қазан',
      'Қараша',
      'Желтоқсан'
    ],
  ];
  return '${months[language.index][date.month - 1]} ${date.year}';
}
