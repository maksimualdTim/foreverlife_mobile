// Cabinet copy shared with the Inertia translation dictionaries.
const cabinetStrings = <String, List<String>>{
  "cabinet.bonuses.cashback": ["Cashback", "Cashback", "Cashback"],
  "cabinet.bonuses.invite": ["Hamkor Bonus", "Hamkor Bonus", "Hamkor Bonus"],
  "cabinet.bonuses.step": ["Step Bonus", "Step Bonus", "Step Bonus"],
  "cabinet.bonuses.pool": ["Pool Bonus", "Pool Bonus", "Pool Bonus"],
  "cabinet.payouts.title": [
    "Ожидаемые выплаты",
    "Kutilayotgan to‘lovlar",
    "Күтілетін төлемдер"
  ],
  "cabinet.payouts.period": ["Период", "Davr", "Кезең"],
  "cabinet.payouts.expectedIncome": [
    "Ожидаемый доход",
    "Kutilayotgan daromad",
    "Күтілетін табыс"
  ],
  "cabinet.payouts.accruedIncome": [
    "Начисленный доход",
    "Hisoblangan daromad",
    "Есептелген табыс"
  ],
  "cabinet.payouts.allBonuses": [
    "Все бонусы",
    "Barcha bonuslar",
    "Барлық бонустар"
  ],
  "cabinet.payouts.giftBonuses": [
    "Подарочные бонусы",
    "Sovg‘a bonuslari",
    "Сыйлық бонустары"
  ],
  "cabinet.payouts.approximately": [
    "≈ {{amount}}",
    "≈ {{amount}}",
    "≈ {{amount}}"
  ],
  "cabinet.payouts.bonusList": [
    "Бонусы по видам",
    "Bonuslar turlari bo‘yicha",
    "Бонустар түрлері бойынша"
  ],
  "cabinet.payouts.branchTurnover": [
    "Оборот <accent>веток</accent>",
    "<accent>Tarmoqlar</accent> aylanmasi",
    "<accent>Тармақтар</accent> айналымы"
  ],
  "cabinet.payouts.left": ["Слева", "Chapda", "Сол жақта"],
  "cabinet.payouts.right": ["Справа", "O‘ngda", "Оң жақта"],
  "cabinet.payouts.settledNote": [
    "Период закрыт: показаны фактически начисленные бонусы.",
    "Davr yopilgan: haqiqatda hisoblangan bonuslar ko‘rsatilgan.",
    "Кезең жабылды: нақты есептелген бонустар көрсетілген."
  ],
  "cabinet.payouts.pendingNote": [
    "Период завершён: показан прогноз до окончательного расчёта бонусов.",
    "Davr tugagan: bonuslar yakuniy hisoblanguncha prognoz ko‘rsatilgan.",
    "Кезең аяқталды: бонустар түпкілікті есептелгенге дейін болжам көрсетілген."
  ],
  "cabinet.payouts.activity": [
    "Активность в периоде",
    "Davrdagi faollik",
    "Кезеңдегі белсенділік"
  ],
  "cabinet.payouts.periodVolumes": [
    "Объёмы периода",
    "Davr hajmlari",
    "Кезең көлемдері"
  ],
  "cabinet.payouts.yourStatus": [
    "Ваш статус",
    "Sizning maqomingiz",
    "Сіздің мәртебеңіз"
  ],
  "cabinet.payouts.balances": ["Балансы", "Balanslar", "Баланстар"],
  "cabinet.staff.title": [
    "Быстрые ссылки",
    "Tezkor havolalar",
    "Жылдам сілтемелер"
  ],
  "cabinet.balance.current": [
    "Ваш текущий баланс",
    "Joriy balansingiz",
    "Ағымдағы балансыңыз"
  ],
  "cabinet.balance.gift": [
    "Подарочные: {{amount}}",
    "Sovg‘a: {{amount}}",
    "Сыйлық: {{amount}}"
  ],
  "cabinet.balance.actions": [
    "Действия с балансом",
    "Balans bilan amallar",
    "Баланспен әрекеттер"
  ],
  "cabinet.balance.withdraw": ["Вывести", "Yechib olish", "Шығару"],
  "cabinet.balance.sent": ["Отправлено", "Yuborilgan", "Жіберілді"],
  "cabinet.balance.received": ["Получено", "Qabul qilingan", "Алынды"],
  "cabinet.balance.monthTotals": [
    "Итог за месяц",
    "Oy yakuni",
    "Ай қорытындысы"
  ],
  "cabinet.balance.transactions": [
    "Транзакции",
    "Tranzaksiyalar",
    "Транзакциялар"
  ],
  "cabinet.balance.noData": ["Нет данных", "Ma’lumot yo‘q", "Деректер жоқ"],
  "cabinet.orders.empty": [
    "Заказов пока нет",
    "Hozircha buyurtmalar yo‘q",
    "Әзірге тапсырыстар жоқ"
  ],
  "cabinet.orders.emptyDescription": [
    "Здесь появятся заказы, оформленные в магазине.",
    "Do‘konda rasmiylashtirilgan buyurtmalar shu yerda paydo bo‘ladi.",
    "Дүкенде рәсімделген тапсырыстар осында пайда болады."
  ],
  "cabinet.orders.toShop": [
    "Перейти в магазин",
    "Do‘konga o‘tish",
    "Дүкенге өту"
  ],
  "cabinet.orders.filters": [
    "Фильтры заказов",
    "Buyurtmalar filtrlari",
    "Тапсырыс сүзгілері"
  ],
  "cabinet.orders.all": ["Все", "Barchasi", "Барлығы"],
  "cabinet.orders.summary": ["Сводка", "Umumiy ma’lumot", "Жиынтық"],
  "cabinet.orders.items": [
    "Состав заказа",
    "Buyurtma tarkibi",
    "Тапсырыс құрамы"
  ],
  "cabinet.orders.perUnit": [
    "{{points}} за 1 шт.",
    "1 dona uchun {{points}}",
    "1 дана үшін {{points}}"
  ],
  "cabinet.tree.viewMode": ["Вид дерева", "Daraxt ko‘rinishi", "Ағаш көрінісі"],
  "cabinet.tree.treeView": ["Дерево", "Daraxt", "Ағаш"],
  "cabinet.tree.listView": ["Список", "Ro‘yxat", "Тізім"],
  "cabinet.settings.account": ["Аккаунт", "Hisob", "Аккаунт"],
  "cabinet.settings.languageDescription": [
    "Язык интерфейса личного кабинета",
    "Shaxsiy kabinet interfeysi tili",
    "Жеке кабинет интерфейсінің тілі"
  ],
  "cabinet.settings.logoutDescription": [
    "Завершить сеанс на этом устройстве",
    "Ushbu qurilmadagi seansni yakunlash",
    "Осы құрылғыдағы сеансты аяқтау"
  ],
  "commerce.cart": ["Корзина", "Savat", "Себет"],
  "commerce.favorites": ["Избранное", "Sevimlilar", "Таңдаулылар"],
  "commerce.checkout": [
    "Оформление заказа",
    "Buyurtmani rasmiylashtirish",
    "Тапсырысты рәсімдеу"
  ],
  "commerce.confirmation": [
    "Спасибо за заказ",
    "Buyurtmangiz uchun rahmat",
    "Тапсырысыңызға рақмет"
  ],
  "commerce.intent": [
    "Продолжить покупку",
    "Xaridni davom ettirish",
    "Сатып алуды жалғастыру"
  ],
  "commerce.upgrades": [
    "Обновление пакета",
    "Paketni yangilash",
    "Пакетті жаңарту"
  ],
  "commerce.packages": [
    "Программные пакеты",
    "Dastur paketlari",
    "Бағдарлама пакеттері"
  ],
  "commerce.program": ["Программа", "Dastur", "Бағдарлама"],
  "commerce.periods": ["мес.", "oy", "ай"],
  "commerce.variants": ["Варианты", "Variantlar", "Нұсқалар"],
  "commerce.variant": ["Вариант пакета", "Paket varianti", "Пакет нұсқасы"],
  "commerce.included": ["В составе", "Tarkibida", "Құрамында"],
  "commerce.units": ["у.е.", "sh.b.", "ш.б."],
  "commerce.quantity": ["Количество", "Miqdor", "Саны"],
  "commerce.unitPrice": ["Цена за единицу", "Birlik narxi", "Бірлік бағасы"],
  "commerce.lineTotal": ["Сумма", "Summa", "Сомасы"],
  "commerce.linePv": ["Баллы за строку", "Qator ballari", "Жол баллдары"],
  "commerce.nominalPv": ["Баллы товаров", "Mahsulot ballari", "Тауар баллдары"],
  "commerce.qualifyingPv": [
    "Квалификационные баллы",
    "Malakaviy ballar",
    "Біліктілік баллдары"
  ],
  "commerce.pv": ["Б", "B", "Б"],
  "commerce.remove": ["Удалить", "O‘chirish", "Жою"],
  "commerce.update": ["Обновить", "Yangilash", "Жаңарту"],
  "commerce.summary": ["Ваш заказ", "Buyurtmangiz", "Тапсырысыңыз"],
  "commerce.total": ["Итого", "Jami", "Барлығы"],
  "commerce.items": ["Товаров", "Mahsulotlar", "Тауарлар"],
  "commerce.catalog": ["В каталог", "Katalogga", "Каталогқа"],
  "commerce.continueShopping": [
    "Продолжить покупки",
    "Xaridni davom ettirish",
    "Сатып алуды жалғастыру"
  ],
  "commerce.emptyCart": [
    "Ваша корзина пока пуста",
    "Savatingiz hozircha bo‘sh",
    "Себетіңіз әзірше бос"
  ],
  "commerce.emptyFavorites": [
    "Сохраните то, что вам нравится",
    "Yoqtirgan mahsulotlarni saqlang",
    "Ұнаған тауарларды сақтаңыз"
  ],
  "commerce.emptyHint": [
    "Найдите любимые продукты и подходящий пакет в каталоге.",
    "Katalogdan sevimli mahsulotlar va mos paketni toping.",
    "Каталогтан сүйікті тауарларыңыз бен қолайлы пакетті табыңыз."
  ],
  "commerce.unavailable": [
    "Товар недоступен",
    "Mahsulot mavjud emas",
    "Тауар қолжетімсіз"
  ],
  "commerce.imageMissing": [
    "Изображение скоро появится",
    "Rasm tez orada qo‘shiladi",
    "Сурет жақында қосылады"
  ],
  "commerce.payment": ["Оплата", "To‘lov", "Төлем"],
  "commerce.regular_balance": [
    "Основной баланс",
    "Asosiy balans",
    "Негізгі баланс"
  ],
  "commerce.gift_balance": [
    "Подарочный баланс",
    "Sovg‘a balansi",
    "Сыйлық балансы"
  ],
  "commerce.giftRule": [
    "При оплате подарочным балансом баллы и активность не начисляются.",
    "Sovg‘a balansidan to‘langanda ballar va faollik berilmaydi.",
    "Сыйлық балансынан төлегенде балл мен белсенділік берілмейді."
  ],
  "commerce.cartPvRule": [
    "Квалификационные баллы зависит от баланса, выбранного при оформлении.",
    "Malakaviy ballar rasmiylashtirishda tanlangan balansga bog‘liq.",
    "Біліктілік баллдары рәсімдеу кезінде таңдалған балансқа байланысты."
  ],
  "commerce.delivery": ["Доставка", "Yetkazib berish", "Жеткізу"],
  "commerce.office_pickup": [
    "Самовывоз из офиса",
    "Ofisdan olib ketish",
    "Кеңседен алып кету"
  ],
  "commerce.deliveryMethod": [
    "Как получить заказ",
    "Buyurtmani olish usuli",
    "Тапсырысты алу тәсілі"
  ],
  "commerce.region": ["Регион", "Hudud", "Өңір"],
  "commerce.district": ["Район", "Tuman", "Аудан"],
  "commerce.address": ["Адрес", "Manzil", "Мекенжай"],
  "commerce.postalCode": ["Почтовый индекс", "Pochta indeksi", "Пошта индексі"],
  "commerce.choose": ["Выберите", "Tanlang", "Таңдаңыз"],
  "commerce.confirmPurchase": [
    "Подтвердить покупку",
    "Xaridni tasdiqlash",
    "Сатып алуды растау"
  ],
  "commerce.rate": ["Курс за 1 у.е.", "1 sh.b. kursi", "1 ш.б. бағамы"],
  "commerce.originalAmount": [
    "В национальной валюте",
    "Milliy valyutada",
    "Ұлттық валютада"
  ],
  "commerce.orderCreated": [
    "Заказ успешно оформлен.",
    "Buyurtma muvaffaqiyatli rasmiylashtirildi.",
    "Тапсырыс сәтті рәсімделді."
  ],
  "commerce.order": ["Заказ", "Buyurtma", "Тапсырыс"],
  "commerce.orders": [
    "История заказов",
    "Buyurtmalar tarixi",
    "Тапсырыстар тарихы"
  ],
  "commerce.orderHint": [
    "Заказ оплачен и передан в обработку. Подробности доступны в личном кабинете.",
    "Buyurtma to‘landi va qayta ishlashga yuborildi. Tafsilotlar shaxsiy kabinetda.",
    "Тапсырыс төленді және өңдеуге жіберілді. Толық ақпарат жеке кабинетте."
  ],
  "commerce.processing": ["В обработке", "Qayta ishlanmoqda", "Өңделуде"],
  "commerce.delivered": ["Доставлен", "Yetkazildi", "Жеткізілді"],
  "commerce.product_purchase": ["Товары", "Mahsulotlar", "Тауарлар"],
  "commerce.package_purchase": [
    "Покупка пакета",
    "Paket xaridi",
    "Пакет сатып алу"
  ],
  "commerce.upgradeOnRunningPro": [
    "У вас действует PRO, поэтому вы платите только разницу.",
    "Sizda PRO amal qilmoqda, shuning uchun faqat farqni to‘laysiz.",
    "Сізде PRO әрекет етеді, сондықтан тек айырмасын төлейсіз."
  ],
  "commerce.upgradeUnavailable": [
    "У вас действует PRO, поэтому ELITE доступен только как апгрейд. Для этого набора апгрейда сейчас нет: выберите другой набор или обратитесь к менеджеру.",
    "Sizda PRO amal qilmoqda, shuning uchun ELITE faqat paketni yangilash sifatida mavjud. Bu to‘plam uchun hozircha yangilash yo‘q: boshqa to‘plamni tanlang yoki menejerga murojaat qiling.",
    "Сізде PRO әрекет етеді, сондықтан ELITE тек пакетті жаңарту ретінде қолжетімді. Бұл жинақ үшін қазір жаңарту жоқ: басқа жинақты таңдаңыз немесе менеджерге хабарласыңыз."
  ],
  "commerce.package_upgrade": [
    "Апгрейд пакета",
    "Paketni yangilash",
    "Пакетті жаңарту"
  ],
  "commerce.mixed_purchase": [
    "Товары и пакеты",
    "Mahsulotlar va paketlar",
    "Тауарлар мен пакеттер"
  ],
  "commerce.benefits": [
    "Условия программы",
    "Dastur shartlari",
    "Бағдарлама шарттары"
  ],
  "commerce.packageBenefits": [
    "При оплате с основного баланса пакет даёт указанные баллы один раз и активность на выбранный срок.",
    "Asosiy balansdan to‘langanda paket ko‘rsatilgan ballarni bir marta va belgilangan muddatga faollik beradi.",
    "Негізгі баланстан төлегенде пакет көрсетілген баллды бір рет және белгіленген мерзімге белсенділік береді."
  ],
  "commerce.duration": [
    "Срок активности",
    "Faollik muddati",
    "Белсенділік мерзімі"
  ],
  "commerce.upgradeDiscover": [
    "Уже есть пакет B? Посмотрите доступные обновления.",
    "B paketingiz bormi? Mavjud yangilashlarni ko‘ring.",
    "B пакетіңіз бар ма? Қолжетімді жаңартуларды қараңыз."
  ],
  "commerce.upgrade": [
    "Обновить пакет",
    "Paketni yangilash",
    "Пакетті жаңарту"
  ],
  "commerce.noUpgrades": [
    "Сейчас нет подходящих обновлений для ваших пакетов.",
    "Paketlaringiz uchun hozir mos yangilashlar yo‘q.",
    "Пакеттеріңізге қазір қолайлы жаңартулар жоқ."
  ],
  "commerce.sourcePackage": [
    "Ваш текущий пакет",
    "Joriy paketingiz",
    "Ағымдағы пакетіңіз"
  ],
  "commerce.additionalProducts": [
    "Дополнительные товары",
    "Qo‘shimcha mahsulotlar",
    "Қосымша тауарлар"
  ],
  "commerce.additionalPv": [
    "Дополнительные баллы",
    "Qo‘shimcha ballar",
    "Қосымша балл"
  ],
  "commerce.expiration": [
    "Активен до",
    "Faollik tugashi",
    "Белсенділік аяқталуы"
  ],
  "commerce.originalStart": [
    "Первоначальное начало",
    "Dastlabki boshlanish",
    "Бастапқы басталу"
  ],
  "commerce.upgradeRule": [
    "Стоимость — разница текущих цен пакетов. Срок считается от первоначального начала.",
    "Narx paketlarning joriy narxlari farqiga teng. Muddat dastlabki boshlanishdan hisoblanadi.",
    "Баға пакеттердің ағымдағы бағаларының айырмасына тең. Мерзім бастапқы басталудан есептеледі."
  ],
  "commerce.added": [
    "Товар добавлен в корзину.",
    "Mahsulot savatga qo‘shildi.",
    "Тауар себетке қосылды."
  ],
  "commerce.quantityInvalid": [
    "Укажите количество от 1 до 10000. Пакеты добавляются по одному.",
    "1 dan 10000 gacha miqdorni kiriting. Paketlar bittadan qo‘shiladi.",
    "1 мен 10000 аралығындағы санды көрсетіңіз. Пакеттер бір-бірден қосылады."
  ],
  "commerce.packageUnavailable": [
    "Пакет или выбранный вариант недоступен.",
    "Paket yoki tanlangan variant mavjud emas.",
    "Пакет немесе таңдалған нұсқа қолжетімсіз."
  ],
  "commerce.upgradeInvalid": [
    "Этот пакет нельзя обновить по выбранному правилу.",
    "Bu paketni tanlangan qoida bo‘yicha yangilab bo‘lmaydi.",
    "Бұл пакетті таңдалған ереже бойынша жаңартуға болмайды."
  ],
  "commerce.requestInvalid": [
    "Запрос уже использован или недействителен.",
    "So‘rov ishlatilgan yoki yaroqsiz.",
    "Сұрау қолданылған немесе жарамсыз."
  ],
  "commerce.rateUnavailable": [
    "Курс пополнения недоступен.",
    "To‘ldirish kursi mavjud emas.",
    "Толықтыру бағамы қолжетімсіз."
  ],
  "commerce.productUnavailable": [
    "Один из товаров недоступен в вашей стране.",
    "Mahsulotlardan biri mamlakatingizda mavjud emas.",
    "Тауарлардың бірі сіздің еліңізде қолжетімсіз."
  ],
  "commerce.itemsEmpty": [
    "В корзине нет товаров для покупки.",
    "Savatda xarid qilinadigan mahsulot yo‘q.",
    "Себетте сатып алатын тауар жоқ."
  ],
  "commerce.stockInsufficient": [
    "Недостаточно товара на складе.",
    "Omborda mahsulot yetarli emas.",
    "Қоймада тауар жеткіліксіз."
  ],
  "commerce.periodClosed": [
    "Оформление временно недоступно. Попробуйте позже.",
    "Rasmiylashtirish vaqtincha mavjud emas. Keyinroq urinib ko‘ring.",
    "Рәсімдеу уақытша қолжетімсіз. Кейінірек көріңіз."
  ],
  "commerce.deliveryInvalid": [
    "Выберите корректный регион, район и адрес доставки.",
    "To‘g‘ri hudud, tuman va yetkazish manzilini tanlang.",
    "Дұрыс өңірді, ауданды және жеткізу мекенжайын таңдаңыз."
  ],
  "commerce.upgradeRegularOnly": [
    "Обновление пакета оплачивается только с основного баланса.",
    "Paketni yangilash faqat asosiy balansdan to‘lanadi.",
    "Пакетті жаңарту тек негізгі баланстан төленеді."
  ],
  "commerce.statusInvalid": [
    "Недопустимое изменение статуса.",
    "Holatni bunday o‘zgartirish mumkin emas.",
    "Күйді бұлай өзгертуге болмайды."
  ],
  "commerce.openPeriod": [
    "Открытый период нельзя закрыть.",
    "Ochiq davrni yakunlab bo‘lmaydi.",
    "Ашық кезеңді жабуға болмайды."
  ],
  "commerce.settlementIncomplete": [
    "Начисление не завершено. Кабинет должен оставаться закрытым.",
    "Hisoblash tugamadi. Kabinet yopiq qolishi kerak.",
    "Есептеу аяқталмады. Кабинет жабық қалуы тиіс."
  ],
  "commerce.actionUnavailable": [
    "Не удалось восстановить покупку. Выберите товар ещё раз.",
    "Xaridni tiklab bo‘lmadi. Mahsulotni qayta tanlang.",
    "Сатып алуды қалпына келтіру мүмкін болмады. Тауарды қайта таңдаңыз."
  ],
  "commerce.cartUnavailable": [
    "Проверьте доступность и количество товаров в корзине.",
    "Savatdagi mahsulotlarning mavjudligi va miqdorini tekshiring.",
    "Себеттегі тауарлардың қолжетімділігі мен санын тексеріңіз."
  ],
  "commerce.currentPeriod": ["Текущий период", "Joriy davr", "Ағымдағы кезең"],
  "commerce.active": ["Активен", "Faol", "Белсенді"],
  "commerce.inactive": ["Неактивен", "Faol emas", "Белсенді емес"],
  "commerce.personalPv": ["Личные баллы", "Shaxsiy ballar", "Жеке балл"],
  "commerce.withUpgrade": [
    "С апгрейдами",
    "Yangilashlar bilan",
    "Жаңартулармен"
  ],
  "commerce.withoutUpgrade": [
    "Без апгрейдов",
    "Yangilashlarsiz",
    "Жаңартуларсыз"
  ],
  "commerce.left": ["Левая ветка", "Chap tarmoq", "Сол тармақ"],
  "commerce.right": ["Правая ветка", "O‘ng tarmoq", "Оң тармақ"],
  "commerce.matched": ["Согласованный объём", "Mos hajm", "Сәйкес көлем"],
  "commerce.expected": [
    "Ожидаемые бонусы",
    "Kutilayotgan bonuslar",
    "Күтілетін бонустар"
  ],
  "commerce.expectedRule": [
    "Ожидаемые бонусы. Бинар и Hamkor бонус начисляются 1, 8, 16 и 24 числа, подарочный бонус (кэшбэк) и Pool бонус — 8 числа. Бонусы получает только партнёр, активный в день начисления: у неактивного накопленный объём бинара сгорает.",
    "Kutilayotgan bonuslar. Binar va Hamkor bonus har oyning 1, 8, 16 va 24-kunlari, sovg‘a bonusi (keshbek) va Pool bonus esa 8-kuni hisoblanadi. Bonuslarni faqat hisoblash kunida faol bo‘lgan hamkor oladi: faol bo‘lmagan hamkorning binar uchun yig‘ilgan hajmi kuyadi.",
    "Күтілетін бонустар. Бинар және Hamkor бонус айдың 1, 8, 16 және 24-күндері, сыйлық бонусы (кэшбэк) және Pool бонус 8-күні есептеледі. Бонустарды есептеу күні белсенді серіктес қана алады: белсенді емес серіктестің бинарға жиналған көлемі күйіп кетеді."
  ],
  "commerce.cashback": ["Кэшбэк", "Keshbek", "Кэшбэк"],
  "commerce.invite": ["Hamkor бонус", "Hamkor bonus", "Hamkor бонус"],
  "commerce.binary": ["Бинар", "Binar", "Бинар"],
  "commerce.wallets": ["Балансы", "Balanslar", "Баланстар"],
  "commerce.rank": ["Ранг", "Daraja", "Дәреже"],
  "commerce.rankVolumes": [
    "Накопленные объёмы для ранга",
    "Daraja uchun jamlangan hajmlar",
    "Дәреже үшін жиналған көлемдер"
  ],
  "commerce.periodVolumes": [
    "Объёмы текущего периода",
    "Joriy davr hajmlari",
    "Ағымдағы кезең көлемдері"
  ],
  "commerce.remainingPv": [
    "Баллы до активности",
    "Faollikkacha ballar",
    "Белсенділікке дейінгі балл"
  ],
  "commerce.projectionPending": [
    "Данные обновляются…",
    "Ma’lumotlar yangilanmoqda…",
    "Деректер жаңартылуда…"
  ],
  "commerce.managePackages": [
    "Управление пакетами",
    "Paketlarni boshqarish",
    "Пакеттерді басқару"
  ],
  "commerce.name": ["Название", "Nomi", "Атауы"],
  "commerce.description": ["Описание", "Tavsif", "Сипаттама"],
  "commerce.image": ["Изображение", "Rasm", "Сурет"],
  "commerce.price": ["Цена", "Narxi", "Баға"],
  "commerce.save": ["Сохранить", "Saqlash", "Сақтау"],
  "commerce.create": ["Создать", "Yaratish", "Құру"],
  "commerce.edit": ["Изменить", "Tahrirlash", "Өзгерту"],
  "commerce.search": ["Поиск", "Qidirish", "Іздеу"],
  "commerce.searchProducts": [
    "Название товара или SKU",
    "Mahsulot nomi yoki SKU",
    "Тауар атауы немесе SKU"
  ],
  "commerce.addVariant": ["Добавить вариант", "Variant qo‘shish", "Нұсқа қосу"],
  "commerce.addProduct": ["Добавить товар", "Mahsulot qo‘shish", "Тауар қосу"],
  "commerce.upgradeRules": [
    "Правила обновления",
    "Yangilash qoidalari",
    "Жаңарту ережелері"
  ],
  "commerce.source": ["Исходный пакет", "Boshlang‘ich paket", "Бастапқы пакет"],
  "commerce.target": ["Целевой пакет", "Maqsadli paket", "Мақсатты пакет"],
  "commerce.market": ["Страна", "Mamlakat", "Ел"],
  "commerce.geography": [
    "Регионы и районы",
    "Hududlar va tumanlar",
    "Өңірлер мен аудандар"
  ],
  "commerce.geographyInUse": [
    "Регион или район используется.",
    "Hudud yoki tuman ishlatilmoqda.",
    "Өңір немесе аудан қолданылуда."
  ],
  "commerce.routeInvalid": [
    "Разрешено только обновление B → C.",
    "Faqat B → C yangilash mumkin.",
    "Тек B → C жаңартуына рұқсат."
  ],
  "commerce.bonusReports": [
    "Отчёты по бонусам",
    "Bonus hisobotlari",
    "Бонус есептері"
  ],
  "commerce.credited": ["Начислено", "Hisoblandi", "Есептелді"],
  "commerce.started": ["Начало", "Boshlanish", "Басталуы"],
  "commerce.completed": ["Завершение", "Yakunlanish", "Аяқталуы"],
  "commerce.pendingEvents": [
    "Ожидают обработки",
    "Qayta ishlash kutilmoqda",
    "Өңдеуді күтуде"
  ],
  "commerce.attempts": ["Попытки", "Urinishlar", "Әрекеттер"],
  "commerce.cashbackSettings": [
    "Ставки кэшбэка",
    "Keshbek stavkalari",
    "Кэшбэк мөлшерлемелері"
  ],
  "commerce.futureSettings": [
    "Изменения применяются к новым периодам.",
    "O‘zgarishlar yangi davrlarga qo‘llanadi.",
    "Өзгерістер жаңа кезеңдерге қолданылады."
  ],
  "commerce.minimum": ["Минимум баллов", "Eng kam ballar", "Ең аз балл"],
  "commerce.percent": ["Процент", "Foiz", "Пайыз"],
  "commerce.tiersInvalid": [
    "Пороги должны начинаться с нуля и строго возрастать.",
    "Chegaralar noldan boshlanib qat’iy oshishi kerak.",
    "Шектер нөлден басталып қатаң өсуі тиіс."
  ],
  "commerce.markDelivered": [
    "Отметить доставленным",
    "Yetkazildi deb belgilash",
    "Жеткізілді деп белгілеу"
  ],
  "commerce.manualUnlock": [
    "Кабинет остаётся закрытым до ручной проверки администратором.",
    "Kabinet administrator tekshirguncha yopiq qoladi.",
    "Кабинет әкімші қолмен тексергенше жабық қалады."
  ],
  "commerce.reviewBalance": [
    "Баланс требует проверки",
    "Balansni tekshirish kerak",
    "Балансты тексеру қажет"
  ],
  "commerce.availablePartners": [
    "Доступные партнёры",
    "Mavjud hamkorlar",
    "Қолжетімді серіктестер"
  ],
  "commerce.placementConflict": [
    "Партнёр уже размещён или позиция занята.",
    "Hamkor joylashtirilgan yoki joy band.",
    "Серіктес орналастырылған немесе орын бос емес."
  ],
  "commerce.legacyImport": [
    "Начальный баланс из старой системы",
    "Eski tizimdan boshlang‘ich balans",
    "Ескі жүйеден бастапқы баланс"
  ],
  "commerce.period_open": ["Открыт", "Ochiq", "Ашық"],
  "commerce.period_calculating": ["Начисление", "Hisoblash", "Есептеу"],
  "commerce.period_settled": ["Закрыт", "Yopilgan", "Жабылған"],
  "commerce.event_recalculate": [
    "Обновление объёмов и бонусов",
    "Hajm va bonuslarni yangilash",
    "Көлемдер мен бонустарды жаңарту"
  ],
  "commerce.event_order_created": [
    "Уведомление о заказе",
    "Buyurtma bildirishnomasi",
    "Тапсырыс хабарламасы"
  ],
  "commerce.event_settlement_started": [
    "Уведомление о начале начислений",
    "Hisoblash boshlanishi bildirishnomasi",
    "Есептеу басталуы туралы хабарлама"
  ],
  "commerce.event_settlement_completed": [
    "Уведомление о завершении начислений",
    "Hisoblash tugashi bildirishnomasi",
    "Есептеу аяқталуы туралы хабарлама"
  ],
  "commerce.programsAdmin.title": ["Программы", "Dasturlar", "Бағдарламалар"],
  "commerce.programsAdmin.description": [
    "PRO и ELITE: параметры, готовые наборы и правила перехода. Программы не создаются и не удаляются — только настраиваются.",
    "PRO va ELITE: parametrlar, tayyor to‘plamlar va o‘tish qoidalari. Dasturlar yaratilmaydi va o‘chirilmaydi — faqat sozlanadi.",
    "PRO және ELITE: параметрлер, дайын жиынтықтар және өту ережелері. Бағдарламалар құрылмайды және жойылмайды — тек бапталады."
  ],
  "commerce.programsAdmin.edit": ["Настроить", "Sozlash", "Баптау"],
  "commerce.programsAdmin.back": ["Программы", "Dasturlar", "Бағдарламалар"],
  "commerce.programsAdmin.basics": [
    "Параметры программы",
    "Dastur parametrlari",
    "Бағдарлама параметрлері"
  ],
  "commerce.programsAdmin.sets": ["Наборы", "To‘plamlar", "Жиынтықтар"],
  "commerce.programsAdmin.setsCount": [
    "Наборов: {{count}}",
    "To‘plamlar: {{count}}",
    "Жиынтықтар: {{count}}"
  ],
  "commerce.programsAdmin.inactiveHint": [
    "Неактивная программа не показывается в магазине.",
    "Faol bo‘lmagan dastur do‘konda ko‘rsatilmaydi.",
    "Белсенді емес бағдарлама дүкенде көрсетілмейді."
  ],
  "commerce.programsAdmin.points": ["Баллы", "Ballar", "Балдар"],
  "commerce.programsAdmin.pricesHint": [
    "Цены в у.е.; в магазине показываются в валюте страны по внутреннему курсу.",
    "Narxlar shartli birlikda; do‘konda ichki kurs bo‘yicha davlat valyutasida ko‘rsatiladi.",
    "Бағалар шартты бірлікте; дүкенде ішкі бағам бойынша ел валютасында көрсетіледі."
  ],
  "commerce.programsAdmin.saved": [
    "Программа сохранена.",
    "Dastur saqlandi.",
    "Бағдарлама сақталды."
  ],
  "office.topbar.balance": ["Баланс", "Balans", "Баланс"],
  "office.topbar.settings": ["Настройки", "Sozlamalar", "Баптаулар"],
  "office.topbar.exit": ["Выйти", "Chiqish", "Шығу"],
  "office.mobileNavigation.navigation": [
    "Основная навигация",
    "Asosiy navigatsiya",
    "Негізгі навигация"
  ],
  "office.mobileNavigation.home": ["Главная", "Bosh sahifa", "Басты бет"],
  "office.mobileNavigation.store": ["Магазин", "Do‘kon", "Дүкен"],
  "office.mobileNavigation.team": ["Команда", "Jamoa", "Команда"],
  "office.mobileNavigation.finance": ["Финансы", "Moliya", "Қаржы"],
  "office.mobileNavigation.users": [
    "Пользователи",
    "Foydalanuvchilar",
    "Пайдаланушылар"
  ],
  "office.mobileNavigation.statistics": [
    "Статистика",
    "Statistika",
    "Статистика"
  ],
  "office.mobileNavigation.more": ["Ещё", "Yana", "Тағы"],
  "office.mobileNavigation.close": ["Закрыть", "Yopish", "Жабу"],
  "office.mobileNavigation.sections": ["Разделы", "Bo‘limlar", "Бөлімдер"],
  "office.mobileNavigation.logout": ["Выйти", "Chiqish", "Шығу"],
  "office.mobileNavigation.loggingOut": [
    "Выход...",
    "Chiqilmoqda...",
    "Шығу..."
  ],
  "office.navigation.home": ["Главная", "Bosh sahifa", "Басты бет"],
  "office.navigation.users": [
    "Пользователи",
    "Foydalanuvchilar",
    "Пайдаланушылар"
  ],
  "office.navigation.statistics": ["Статистика", "Statistika", "Статистика"],
  "office.navigation.finance": ["Финансы", "Moliya", "Қаржы"],
  "office.navigation.menu": ["Меню", "Menyu", "Мәзір"],
  "office.navigation.expectedPayouts": [
    "Ожидаемые выплаты",
    "Kutilayotgan to‘lovlar",
    "Күтілетін төлемдер"
  ],
  "office.navigation.balance": ["Баланс", "Balans", "Баланс"],
  "office.navigation.tree": ["Дерево", "Daraxt", "Құрылым"],
  "office.navigation.structure": ["Структура", "Tuzilma", "Құрылым"],
  "office.navigation.partners": ["Партнёры", "Hamkorlar", "Серіктестер"],
  "office.navigation.store": ["Магазин", "Do‘kon", "Дүкен"],
  "office.navigation.status": ["Статус", "Status", "Мәртебе"],
  "office.navigation.verification": [
    "Верификация",
    "Tasdiqlash",
    "Верификация"
  ],
  "office.navigation.withdrawals": [
    "Заявки на вывод средств",
    "Pul yechib olish arizalari",
    "Қаражат шығару өтінімдері"
  ],
  "office.navigation.foreverPlus": [
    "Forever Plus",
    "Forever Plus",
    "Forever Plus"
  ],
  "office.navigation.myBonuses": [
    "Мои бонусы",
    "Mening bonuslarim",
    "Менің бонустарым"
  ],
  "office.navigation.orderHistory": [
    "История заказов",
    "Buyurtmalar tarixi",
    "Тапсырыстар тарихы"
  ],
  "office.navigation.settings": ["Настройки", "Sozlamalar", "Баптаулар"],
  "office.navigation.paymentRates": [
    "Курсы для пополнения",
    "To‘ldirish kurslari",
    "Толықтыру бағамдары"
  ],
  "office.navigation.maintenance": [
    "Обслуживание кабинета",
    "Kabinetga xizmat ko‘rsatish",
    "Кабинетке қызмет көрсету"
  ],
  "office.navigation.new": ["NEW", "YANGI", "ЖАҢА"],
  "office.navigation.unavailable": ["Скоро", "Tez orada", "Жақында"],
  "office.navigation.shop": ["Магазин", "Do‘kon", "Дүкен"],
  "office.navigation.products": ["Товары", "Mahsulotlar", "Тауарлар"],
  "office.navigation.shopOrders": ["Заказы", "Buyurtmalar", "Тапсырыстар"],
  "office.navigation.packages": [
    "Программные пакеты",
    "Dastur paketlari",
    "Бағдарлама пакеттері"
  ],
  "office.navigation.geography": [
    "Регионы и районы",
    "Hududlar va tumanlar",
    "Өңірлер мен аудандар"
  ],
  "office.navigation.bonusReports": [
    "Отчёты по бонусам",
    "Bonus hisobotlari",
    "Бонус есептері"
  ],
  "office.notifications.title": [
    "Уведомления",
    "Bildirishnomalar",
    "Хабарландырулар"
  ],
  "office.notifications.open": [
    "Открыть уведомления",
    "Bildirishnomalarni ochish",
    "Хабарландыруларды ашу"
  ],
  "office.notifications.unreadCount": [
    "Непрочитанных: {{count}}",
    "O‘qilmagan: {{count}}",
    "Оқылмаған: {{count}}"
  ],
  "office.notifications.markAllRead": [
    "Прочитать все",
    "Barchasini o‘qilgan qilish",
    "Барлығын оқылған деп белгілеу"
  ],
  "office.notifications.emptyTitle": [
    "Нет уведомлений",
    "Bildirishnomalar yo‘q",
    "Хабарландырулар жоқ"
  ],
  "office.notifications.emptyDescription": [
    "Здесь будут появляться важные уведомления вашего аккаунта.",
    "Hisobingizga oid muhim bildirishnomalar shu yerda paydo bo‘ladi.",
    "Аккаунтыңызға қатысты маңызды хабарландырулар осы жерде көрсетіледі."
  ],
  "office.notifications.end": [
    "Все уведомления загружены",
    "Barcha bildirishnomalar yuklandi",
    "Барлық хабарландырулар жүктелді"
  ],
  "office.notifications.receivedTitle": [
    "Поступление средств",
    "Mablag‘ kelib tushdi",
    "Қаражат түсті"
  ],
  "office.notifications.receivedMessage": [
    "{{sender}} отправил вам {{amount}}",
    "{{sender}} sizga {{amount}} yubordi",
    "{{sender}} сізге {{amount}} жіберді"
  ],
  "office.notifications.loadError": [
    "Не удалось загрузить уведомления.",
    "Bildirishnomalarni yuklab bo‘lmadi.",
    "Хабарламаларды жүктеу мүмкін болмады."
  ],
  "office.notifications.retry": ["Повторить", "Qayta urinish", "Қайталау"],
  "office.tree.title": ["Дерево", "Daraxt", "Ағаш"],
  "office.tree.description": [
    "Управление бинарной структурой партнёров",
    "Hamkorlarning binar tuzilmasini boshqarish",
    "Серіктестердің бинарлық құрылымын басқару"
  ],
  "office.tree.search": [
    "Поиск по имени, ID или номеру телефона",
    "Ism, ID yoki telefon raqami bo'yicha qidirish",
    "Аты, ID немесе телефон нөмірі бойынша іздеу"
  ],
  "office.tree.myTree": ["Моё дерево", "Mening daraxtim", "Менің ағашым"],
  "office.tree.leftBranch": ["Левая ветка", "Chap tarmoq", "Сол жақ тармақ"],
  "office.tree.rightBranch": ["Правая ветка", "O'ng tarmoq", "Оң жақ тармақ"],
  "office.tree.status": ["Статус", "Status", "Статус"],
  "office.tree.sponsor": ["Спонсор ID", "Sponsor ID", "Спонсор ID"],
  "office.tree.regDate": [
    "Дата регистрации",
    "Ro'yxatdan o'tgan sana",
    "Тіркелген күні"
  ],
  "office.tree.close": ["Закрыть", "Yopish", "Жабу"],
  "office.tree.loadTreeError": [
    "Не удалось загрузить дерево",
    "Daraxtni yuklab bo'lmadi",
    "Ағашты жүктеу мүмкін болмады"
  ],
  "office.tree.notFound": [
    "Дерево не найдено",
    "Daraxt topilmadi",
    "Ағаш табылмады"
  ],
  "office.tree.noData": [
    "Данные для отображения дерева отсутствуют.",
    "Daraxtni ko'rsatish uchun ma'lumotlar mavjud emas.",
    "Ағашты көрсету үшін мәліметтер жоқ."
  ],
  "office.tree.demo": [
    "Демонстрация размещения: изменения не сохраняются на сервере.",
    "Joylashtirish namoyishi: o‘zgarishlar serverda saqlanmaydi.",
    "Орналастыру көрсетілімі: өзгерістер серверде сақталмайды."
  ],
  "office.tree.searchEmpty": [
    "По запросу «{{query}}» результатов нет",
    "«{{query}}» so‘rovi bo‘yicha natija yo‘q",
    "«{{query}}» сұрауы бойынша нәтиже жоқ"
  ],
  "office.tree.information": [
    "Информация о {{name}}",
    "{{name}} haqida ma’lumot",
    "{{name}} туралы ақпарат"
  ],
  "office.tree.parentId": [
    "ID родителя: {{id}}",
    "Yuqori hamkor IDsi: {{id}}",
    "Жоғары серіктестің ID: {{id}}"
  ],
  "office.tree.zoomOut": ["Уменьшить", "Kichraytirish", "Кішірейту"],
  "office.tree.zoomIn": ["Увеличить", "Kattalashtirish", "Үлкейту"],
  "office.tree.resetView": [
    "Центрировать дерево",
    "Daraxtni markazga qaytarish",
    "Ағашты ортаға қайтару"
  ],
  "office.tree.gesture": [
    "Перетаскивайте дерево и меняйте масштаб",
    "Daraxtni suring va masshtabni o‘zgartiring",
    "Ағашты жылжытып, масштабын өзгертіңіз"
  ],
  "office.tree.collapse": [
    "Свернуть ветку",
    "Tarmoqni yig‘ish",
    "Тармақты жинау"
  ],
  "office.tree.expand": [
    "Развернуть ветку",
    "Tarmoqni kengaytirish",
    "Тармақты ашу"
  ],
  "office.status.title": ["Статус", "Status", "Мәртебе"],
  "office.status.description": [
    "Отслеживайте выполнение требований для достижения следующих статусов.",
    "Keyingi statuslarga erishish uchun talablarning bajarilishini kuzating.",
    "Келесі мәртебелерге жету талаптарының орындалуын бақылаңыз."
  ],
  "office.status.leftBranch": ["Левая ветка", "Chap tarmoq", "Сол жақ тармақ"],
  "office.status.rightBranch": ["Правая ветка", "O‘ng tarmoq", "Оң жақ тармақ"],
  "office.status.pointsShort": ["Б", "B", "Б"],
  "office.status.progressTitle": ["Достижения", "Yutuqlar", "Жетістіктер"],
  "office.status.progressDescription": [
    "Прогресс по объёму и личным партнёрам для каждого статуса.",
    "Har bir status uchun hajm va shaxsiy hamkorlar bo‘yicha progress.",
    "Әр мәртебе үшін көлем және жеке серіктестер бойынша прогресс."
  ],
  "office.status.volumeRequirement": ["Объём", "Hajm", "Көлем"],
  "office.status.partnersRequirement": [
    "Личные партнёры",
    "Shaxsiy hamkorlar",
    "Жеке серіктестер"
  ],
  "office.status.countedPartners": [
    "Личные партнёры, учитывающиеся для статуса",
    "Status uchun hisobga olinadigan shaxsiy hamkorlar",
    "Мәртебе үшін есептелетін жеке серіктестер"
  ],
  "office.status.haveRequired": [
    "Есть: {{current}} / Требуется: {{required}}",
    "Mavjud: {{current}} / Kerak: {{required}}",
    "Бар: {{current}} / Қажет: {{required}}"
  ],
  "office.status.achieved": ["Достигнут", "Erishilgan", "Қол жеткізілді"],
  "office.status.nextStatus": [
    "Следующая цель",
    "Keyingi maqsad",
    "Келесі мақсат"
  ],
  "office.status.notAchieved": [
    "Не достигнут",
    "Erishilmagan",
    "Қол жеткізілмеді"
  ],
  "office.status.expandPartners": [
    "Показать партнёров",
    "Hamkorlarni ko‘rsatish",
    "Серіктестерді көрсету"
  ],
  "office.status.collapsePartners": [
    "Скрыть партнёров",
    "Hamkorlarni yashirish",
    "Серіктестерді жасыру"
  ],
  "office.status.currentGoal": [
    "Текущая цель",
    "Joriy maqsad",
    "Ағымдағы мақсат"
  ],
  "office.status.locked": ["Закрыто", "Yopiq", "Жабық"],
  "office.status.ranks.partner": ["Партнер", "Hamkor", "Серіктес"],
  "office.status.ranks.leader": ["Лидер", "Lider", "Көшбасшы"],
  "office.status.ranks.bronze": ["Бронза", "Bronza", "Қола"],
  "office.status.ranks.silver": ["Серебро", "Kumush", "Күміс"],
  "office.status.ranks.gold": ["Золото", "Oltin", "Алтын"],
  "office.status.ranks.platinum": ["Платина", "Platina", "Платина"],
  "office.status.ranks.ruby": ["Рубин", "Yoqut", "Рубин"],
  "office.status.ranks.emerald": ["Изумруд", "Zumrad", "Изумруд"],
  "office.status.ranks.brilliant": ["Бриллиант", "Brilliant", "Бриллиант"],
  "office.status.ranks.prime": ["Прайм", "Prime", "Прайм"],
  "office.status.ranks.none": ["Без статуса", "Maqom yo‘q", "Мәртебе жоқ"],
  "office.status.currentRank": [
    "Ваш текущий статус",
    "Joriy maqomingiz",
    "Сіздің қазіргі мәртебеңіз"
  ],
  "office.status.purchaseRequirement": [
    "Покупка в магазине",
    "Do‘kondan xarid",
    "Дүкеннен сатып алу"
  ],
  "office.status.purchaseHint": [
    "Вы ещё не совершили покупку. Чтобы стать партнёром, купите любой товар в нашем магазине.",
    "Siz hali xarid qilmadingiz. Hamkor bo‘lish uchun do‘konimizdan istalgan mahsulotni xarid qiling.",
    "Сіз әлі сатып алу жасамадыңыз. Серіктес болу үшін біздің дүкеннен кез келген тауарды сатып алыңыз."
  ],
  "office.settings.title": ["Настройки", "Sozlamalar", "Баптаулар"],
  "office.settings.description": [
    "Управляйте настройками и безопасностью вашего аккаунта.",
    "Hisobingiz sozlamalari va xavfsizligini boshqaring.",
    "Тіркелгіңіздің баптаулары мен қауіпсіздігін басқарыңыз."
  ],
  "office.settings.password.title": [
    "Изменение пароля",
    "Parolni o'zgartirish",
    "Құпия сөзді өзгерту"
  ],
  "office.settings.password.description": [
    "Укажите текущий пароль и задайте новый пароль для входа в аккаунт.",
    "Joriy parolni kiriting va hisobga kirish uchun yangi parol o'rnating.",
    "Ағымдағы құпия сөзді көрсетіп, тіркелгіге кіру үшін жаңа құпия сөз орнатыңыз."
  ],
  "office.settings.password.current": [
    "Текущий пароль",
    "Joriy parol",
    "Ағымдағы құпия сөз"
  ],
  "office.settings.password.currentPlaceholder": [
    "Введите текущий пароль",
    "Joriy parolni kiriting",
    "Ағымдағы құпия сөзді енгізіңіз"
  ],
  "office.settings.password.new": [
    "Новый пароль",
    "Yangi parol",
    "Жаңа құпия сөз"
  ],
  "office.settings.password.newPlaceholder": [
    "Введите новый пароль",
    "Yangi parolni kiriting",
    "Жаңа құпия сөзді енгізіңіз"
  ],
  "office.settings.password.repeat": [
    "Повторите пароль",
    "Parolni takrorlang",
    "Құпия сөзді қайталаңыз"
  ],
  "office.settings.password.repeatPlaceholder": [
    "Повторите новый пароль",
    "Yangi parolni takrorlang",
    "Жаңа құпия сөзді қайталаңыз"
  ],
  "office.settings.password.showPassword": [
    "Показать пароль",
    "Parolni ko'rsatish",
    "Құпия сөзді көрсету"
  ],
  "office.settings.password.hidePassword": [
    "Скрыть пароль",
    "Parolni yashirish",
    "Құпия сөзді жасыру"
  ],
  "office.settings.password.change": [
    "Изменить пароль",
    "Parolni o'zgartirish",
    "Құпия сөзді өзгерту"
  ],
  "office.settings.password.saving": [
    "Сохранение...",
    "Saqlanmoqda...",
    "Сақталуда..."
  ],
  "office.settings.password.success": [
    "Пароль успешно изменён",
    "Parol muvaffaqiyatli o'zgartirildi",
    "Құпия сөз сәтті өзгертілді"
  ],
  "office.settings.password.validation.currentRequired": [
    "Введите текущий пароль",
    "Joriy parolni kiriting",
    "Ағымдағы құпия сөзді енгізіңіз"
  ],
  "office.settings.password.validation.minLength": [
    "Новый пароль должен содержать минимум 8 символов",
    "Yangi parol kamida 8 ta belgidan iborat bo'lishi kerak",
    "Жаңа құпия сөз кемінде 8 таңбадан тұруы керек"
  ],
  "office.settings.password.validation.maxLength": [
    "Пароль не должен превышать 128 символов",
    "Parol 128 ta belgidan oshmasligi kerak",
    "Құпия сөз 128 таңбадан аспауы керек"
  ],
  "office.settings.password.validation.confirmRequired": [
    "Подтвердите новый пароль",
    "Yangi parolni tasdiqlang",
    "Жаңа құпия сөзді растаңыз"
  ],
  "office.settings.password.validation.notMatch": [
    "Пароли не совпадают",
    "Parollar mos kelmadi",
    "Құпия сөздер сәйкес келмейді"
  ],
  "office.settings.password.validation.samePassword": [
    "Новый пароль должен отличаться от текущего",
    "Yangi parol joriy paroldan farq qilishi kerak",
    "Жаңа құпия сөз ағымдағы құпия сөзден өзгеше болуы керек"
  ],
  "office.settings.password.errors.invalidCurrent": [
    "Текущий пароль указан неверно",
    "Joriy parol noto'g'ri kiritilgan",
    "Ағымдағы құпия сөз қате көрсетілген"
  ],
  "office.settings.password.errors.tooWeak": [
    "Новый пароль не соответствует требованиям безопасности",
    "Yangi parol xavfsizlik talablariga javob bermaydi",
    "Жаңа құпия сөз қауіпсіздік талаптарына сәйкес келмейді"
  ],
  "office.settings.password.errors.samePassword": [
    "Новый пароль должен отличаться от текущего",
    "Yangi parol joriy paroldan farq qilishi kerak",
    "Жаңа құпия сөз ағымдағы құпия сөзден өзгеше болуы керек"
  ],
  "office.settings.password.errors.sessionExpired": [
    "Сессия истекла. Обновите страницу и попробуйте снова.",
    "Sessiya muddati tugadi. Sahifani yangilang va qaytadan urinib ko'ring.",
    "Сессия мерзімі өтті. Бетті жаңартып, қайтадан байқап көріңіз."
  ],
  "office.settings.password.errors.unknown": [
    "Не удалось изменить пароль",
    "Parolni o'zgartirib bo'lmadi",
    "Құпия сөзді өзгерту мүмкін болмады"
  ],
  "office.partners.title": [
    "Личные партнёры",
    "Shaxsiy hamkorlar",
    "Жеке серіктестер"
  ],
  "office.partners.description": [
    "Ваши лично приглашённые партнёры.",
    "Siz shaxsan taklif qilgan hamkorlar.",
    "Сіз жеке шақырған серіктестер."
  ],
  "office.partners.total": [
    "Всего: {{count}}",
    "Jami: {{count}}",
    "Барлығы: {{count}}"
  ],
  "office.partners.searchPlaceholder": [
    "Имя, фамилия или ID",
    "Ism, familiya yoki ID",
    "Аты, тегі немесе ID"
  ],
  "office.partners.clearSearch": [
    "Очистить поиск",
    "Qidiruvni tozalash",
    "Іздеуді тазарту"
  ],
  "office.partners.searchResult": [
    "По запросу «{{query}}» найдено: {{count}}",
    "«{{query}}» bo‘yicha topildi: {{count}}",
    "«{{query}}» бойынша табылды: {{count}}"
  ],
  "office.partners.emptyTitle": [
    "Партнёров пока нет",
    "Hozircha hamkorlar yo‘q",
    "Әзірге серіктестер жоқ"
  ],
  "office.partners.emptyDescription": [
    "Ваши лично приглашённые партнёры появятся здесь.",
    "Siz shaxsan taklif qilgan hamkorlar shu yerda paydo bo‘ladi.",
    "Сіз жеке шақырған серіктестер осы жерде көрсетіледі."
  ],
  "office.partners.searchEmptyTitle": [
    "Ничего не найдено",
    "Hech narsa topilmadi",
    "Ештеңе табылмады"
  ],
  "office.partners.searchEmptyDescription": [
    "Попробуйте изменить поисковый запрос.",
    "Qidiruv so‘rovini o‘zgartirib ko‘ring.",
    "Іздеу сұрауын өзгертіп көріңіз."
  ],
  "office.partners.loadError": [
    "Не удалось загрузить список партнёров.",
    "Hamkorlar ro‘yxatini yuklab bo‘lmadi.",
    "Серіктестер тізімін жүктеу мүмкін болмады."
  ],
  "office.partners.retry": ["Повторить", "Qayta urinish", "Қайталау"],
  "office.partners.columns.id": ["ID", "ID", "ID"],
  "office.partners.columns.partner": ["Партнёр", "Hamkor", "Серіктес"],
  "office.partners.columns.registeredAt": [
    "Дата регистрации",
    "Ro‘yxatdan o‘tgan sana",
    "Тіркелген күні"
  ],
  "office.home.title": [
    "Ваш кабинет",
    "Shaxsiy kabinetingiz",
    "Жеке кабинетіңіз"
  ],
  "office.home.welcome": [
    "Добро пожаловать, {{name}}",
    "Xush kelibsiz, {{name}}",
    "Қош келдіңіз, {{name}}"
  ],
  "office.home.description": [
    "Команда, финансы и достижения — всё под рукой.",
    "Jamoa, moliya va yutuqlar — barchasi bir joyda.",
    "Команда, қаржы және жетістіктер — бәрі қолжетімді."
  ],
  "office.wallet.confirm": [
    "Вы уверены, что хотите отправить {{amount}} этому партнёру?",
    "Bu hamkorga {{amount}} yuborishni tasdiqlaysizmi?",
    "Осы серіктеске {{amount}} жіберуді растайсыз ба?"
  ],
  "shell.skipToContent": [
    "Перейти к содержимому",
    "Asosiy mazmunga o‘tish",
    "Негізгі мазмұнға өту"
  ],
  "shell.home": [
    "Главная страница Forever Life",
    "Forever Life bosh sahifasi",
    "Forever Life басты беті"
  ],
  "shell.openMenu": ["Открыть меню", "Menyuni ochish", "Мәзірді ашу"],
  "shell.closeMenu": ["Закрыть меню", "Menyuni yopish", "Мәзірді жабу"],
  "shell.menu": ["Меню", "Menyu", "Мәзір"],
  "shell.mainNavigation": [
    "Основная навигация",
    "Asosiy navigatsiya",
    "Негізгі навигация"
  ],
  "shell.cart": ["Корзина", "Savat", "Себет"],
  "shell.cartWithCount": [
    "Корзина, товаров: {{count}}",
    "Savat, mahsulotlar: {{count}}",
    "Себет, тауарлар: {{count}}"
  ],
  "shell.profile": ["Личный кабинет", "Shaxsiy kabinet", "Жеке кабинет"],
  "shell.signIn": ["Войти", "Kirish", "Кіру"],
  "shell.signOut": ["Выйти", "Chiqish", "Шығу"],
  "shell.signingOut": ["Выходим…", "Chiqilmoqda…", "Шығып жатырмыз…"],
  "shell.soon": ["Скоро", "Tez orada", "Жақында"],
  "shell.language": ["Язык", "Til", "Тіл"],
  "shell.chooseLanguage": ["Выбор языка", "Tilni tanlash", "Тілді таңдау"],
  "shell.region": ["Регион", "Hudud", "Аймақ"],
  "shell.chooseRegion": ["Выбор региона", "Hududni tanlash", "Аймақты таңдау"],
  "shell.back": ["Назад", "Orqaga", "Артқа"],
  "shell.tabs.payouts": ["Выплаты", "To‘lovlar", "Төлемдер"],
  "shell.tabs.balance": ["Баланс", "Balans", "Баланс"],
  "shell.tabs.shop": ["Магазин", "Do‘kon", "Дүкен"],
  "shell.tabs.tree": ["Дерево", "Daraxt", "Ағаш"],
  "shell.tabs.settings": ["Настройки", "Sozlamalar", "Баптаулар"],
  "shell.sections.site": ["Сайт", "Sayt", "Сайт"],
  "shell.sections.office": [
    "Личный кабинет",
    "Shaxsiy kabinet",
    "Жеке кабинет"
  ],
  "shell.sections.extra": ["Дополнительно", "Qo‘shimcha", "Қосымша"],
  "shell.site.home": ["Главная", "Bosh sahifa", "Басты бет"],
  "shell.site.catalog": [
    "Каталог продукции",
    "Mahsulotlar katalogi",
    "Өнімдер каталогы"
  ],
  "shell.site.about": ["О компании", "Kompaniya haqida", "Компания туралы"],
  "shell.site.business": [
    "Бизнес с ForeverLife",
    "ForeverLife bilan biznes",
    "ForeverLife-пен бизнес"
  ],
  "shell.site.team": ["Наша команда", "Bizning jamoa", "Біздің команда"],
  "shell.site.contacts": ["Контакты", "Kontaktlar", "Байланыс"],
  "shell.office.status": ["Мой статус", "Mening statusim", "Менің мәртебем"],
  "shell.office.verification": ["Верификация", "Verifikatsiya", "Верификация"],
  "shell.office.orders": [
    "История заказов",
    "Buyurtmalar tarixi",
    "Тапсырыстар тарихы"
  ],
  "shell.office.withdrawals": [
    "Заявки на вывод",
    "Pul yechish arizalari",
    "Қаражат шығару өтінімдері"
  ],
  "shell.office.partners": [
    "Личные партнёры",
    "Shaxsiy hamkorlar",
    "Жеке серіктестер"
  ],
  "shell.regions.UZ": ["Узбекистан", "O‘zbekiston", "Өзбекстан"],
  "shell.regions.KZ": ["Казахстан", "Qozog‘iston", "Қазақстан"],
  "shell.currencies.UZS": ["сум", "so‘m", "сум"],
  "shell.currencies.KZT": ["тг", "tenge", "тг"],
  "shell.units.conventional": ["у.е.", "sh.b.", "ш.б."],
  "shell.units.points": ["Б", "B", "Б"],
  "shell.footer.rights": [
    "Все права защищены",
    "Barcha huquqlar himoyalangan",
    "Барлық құқықтар қорғалған"
  ],
  "shell.footer.company": [
    "Forever Life FZ-LLC",
    "Forever Life FZ-LLC",
    "Forever Life FZ-LLC"
  ],
  "shell.footer.products": ["Продукция", "Mahsulotlar", "Өнімдер"],
  "shell.footer.parfume": ["Парфюмерия", "Parfyumeriya", "Парфюмерия"],
  "shell.footer.selfCare": ["Уход", "Parvarish", "Күтім"],
  "shell.footer.blog": ["Новости", "Yangiliklar", "Жаңалықтар"],
  "shell.footer.register": ["Регистрация", "Ro‘yxatdan o‘tish", "Тіркелу"],
  "shell.footer.cabinet": ["Личный кабинет", "Shaxsiy kabinet", "Жеке кабинет"],
  "shop.products": ["Товары", "Mahsulotlar", "Тауарлар"],
  "shop.product": ["Товар", "Mahsulot", "Тауар"],
  "shop.description": [
    "Управляйте каталогом, переводами и остатками по регионам.",
    "Katalog, tarjimalar va hududlardagi zaxiralarni boshqaring.",
    "Каталогты, аудармаларды және аймақтардағы қорды басқарыңыз."
  ],
  "shop.create": ["Добавить товар", "Mahsulot qo‘shish", "Тауар қосу"],
  "shop.edit": [
    "Редактировать товар",
    "Mahsulotni tahrirlash",
    "Тауарды өңдеу"
  ],
  "shop.view": ["Открыть", "Ochish", "Ашу"],
  "shop.actions": ["Действия", "Amallar", "Әрекеттер"],
  "shop.stock": ["Остаток", "Zaxira", "Қор"],
  "shop.empty": [
    "Товаров пока нет.",
    "Hozircha mahsulotlar yo‘q.",
    "Әзірге тауарлар жоқ."
  ],
  "shop.pagination": [
    "Страницы товаров",
    "Mahsulot sahifalari",
    "Тауар беттері"
  ],
  "shop.previous": ["Назад", "Orqaga", "Артқа"],
  "shop.next": ["Далее", "Keyingi", "Келесі"],
  "shop.language": ["Язык товара", "Mahsulot tili", "Тауар тілі"],
  "shop.content": ["Основное", "Asosiy ma’lumot", "Негізгі ақпарат"],
  "shop.details": [
    "Детали продукта",
    "Mahsulot tafsilotlari",
    "Өнім туралы мәлімет"
  ],
  "shop.name": ["Название", "Nomi", "Атауы"],
  "shop.category": ["Категория", "Toifa", "Санат"],
  "shop.product_type": [
    "Тип продукта / объём",
    "Mahsulot turi / hajmi",
    "Өнім түрі / көлемі"
  ],
  "shop.short_description": [
    "Краткое описание",
    "Qisqacha tavsif",
    "Қысқаша сипаттама"
  ],
  "shop.sectionTitle": ["Название вкладки", "Varaqa nomi", "Қойынды атауы"],
  "shop.sectionContent": [
    "Содержимое вкладки",
    "Varaqa mazmuni",
    "Қойынды мазмұны"
  ],
  "shop.removeSection": [
    "Удалить вкладку",
    "Varaqani o‘chirish",
    "Қойындыны жою"
  ],
  "shop.addSection": ["Добавить вкладку", "Varaqa qo‘shish", "Қойынды қосу"],
  "shop.gallery": ["Галерея", "Galereya", "Галерея"],
  "shop.galleryHelp": [
    "От 1 до 20 изображений: JPG, PNG или WebP, до 5 МБ каждое. Первое изображение — обложка.",
    "1–20 ta rasm: JPG, PNG yoki WebP, har biri 5 MB gacha. Birinchi rasm — muqova.",
    "1–20 сурет: JPG, PNG немесе WebP, әрқайсысы 5 МБ дейін. Бірінші сурет — мұқаба."
  ],
  "shop.image": ["Изображение", "Rasm", "Сурет"],
  "shop.moveImage": [
    "Переместить изображение влево",
    "Rasmni chapga surish",
    "Суретті солға жылжыту"
  ],
  "shop.remove": ["Убрать", "Olib tashlash", "Алып тастау"],
  "shop.upload": ["Добавить изображения", "Rasmlar qo‘shish", "Суреттер қосу"],
  "shop.slug": [
    "Адрес товара (slug)",
    "Mahsulot manzili (slug)",
    "Тауар мекенжайы (slug)"
  ],
  "shop.collection": ["Раздел каталога", "Katalog bo‘limi", "Каталог бөлімі"],
  "shop.cosmetics": ["Уход за собой", "Shaxsiy parvarish", "Өзіңе күтім жасау"],
  "shop.perfumery": ["Парфюмерия", "Parfyumeriya", "Парфюмерия"],
  "shop.price": ["Цена", "Narxi", "Бағасы"],
  "shop.pv": ["Б", "B", "Б"],
  "shop.save": ["Сохранить", "Saqlash", "Сақтау"],
  "shop.saving": ["Сохраняем…", "Saqlanmoqda…", "Сақталуда…"],
  "shop.saved": ["Товар сохранён.", "Mahsulot saqlandi.", "Тауар сақталды."],
  "shop.fixErrors": [
    "Проверьте поля во всех языках и регионах.",
    "Barcha tillar va hududlardagi maydonlarni tekshiring.",
    "Барлық тілдер мен аймақтардағы өрістерді тексеріңіз."
  ],
  "shop.delete": ["Удалить товар", "Mahsulotni o‘chirish", "Тауарды жою"],
  "shop.deleteConfirm": [
    "Удалить товар и загруженные изображения?",
    "Mahsulot va yuklangan rasmlar o‘chirilsinmi?",
    "Тауар мен жүктелген суреттерді жою керек пе?"
  ],
  "shop.cancel": ["Отмена", "Bekor qilish", "Бас тарту"],
  "shop.formatting": [
    "Форматирование текста",
    "Matnni formatlash",
    "Мәтінді пішімдеу"
  ],
  "shop.bold": ["Жирный", "Qalin", "Қалың"],
  "shop.italic": ["Курсив", "Kursiv", "Көлбеу"],
  "shop.bulletList": [
    "Маркированный список",
    "Belgili ro‘yxat",
    "Маркерленген тізім"
  ],
  "shop.numberedList": [
    "Нумерованный список",
    "Raqamli ro‘yxat",
    "Нөмірленген тізім"
  ],
  "shop.clearFormat": [
    "Убрать форматирование",
    "Formatni tozalash",
    "Пішімді тазалау"
  ],
  "shop.addLink": ["Добавить ссылку", "Havola qo‘shish", "Сілтеме қосу"],
  "shop.linkUrl": ["Адрес ссылки", "Havola manzili", "Сілтеме мекенжайы"],
  "shop.invalidLink": [
    "Введите адрес, начинающийся с https:// или http://.",
    "https:// yoki http:// bilan boshlanadigan manzil kiriting.",
    "https:// немесе http:// арқылы басталатын мекенжай енгізіңіз."
  ],
  "shop.categories.title": ["Категории", "Toifalar", "Санаттар"],
  "shop.categories.description": [
    "Разделы магазина: название на трёх языках, адрес, картинка и порядок показа.",
    "Do‘kon bo‘limlari: uch tildagi nomi, manzili, rasmi va ko‘rsatish tartibi.",
    "Дүкен бөлімдері: үш тілдегі атауы, мекенжайы, суреті және көрсету реті."
  ],
  "shop.categories.create": [
    "Добавить категорию",
    "Toifa qo‘shish",
    "Санат қосу"
  ],
  "shop.categories.edit": [
    "Редактировать категорию",
    "Toifani tahrirlash",
    "Санатты өңдеу"
  ],
  "shop.categories.empty": [
    "Категорий пока нет.",
    "Hozircha toifalar yo‘q.",
    "Әзірге санаттар жоқ."
  ],
  "shop.categories.name": ["Название", "Nomi", "Атауы"],
  "shop.categories.slug": ["Адрес (slug)", "Manzil (slug)", "Мекенжай (slug)"],
  "shop.categories.slugHelp": [
    "Латиница, цифры и дефис — часть адреса /ru/catalog/…",
    "Lotin harflari, raqamlar va chiziqcha — /uz/catalog/… manzilining qismi",
    "Латын әріптері, сандар және сызықша — /kk/catalog/… мекенжайының бөлігі"
  ],
  "shop.categories.sortOrder": ["Порядок", "Tartib", "Реті"],
  "shop.categories.sortOrderHelp": [
    "Чем меньше число, тем выше категория в магазине.",
    "Raqam qancha kichik bo‘lsa, toifa do‘konda shuncha yuqorida turadi.",
    "Сан неғұрлым кіші болса, санат дүкенде соғұрлым жоғары тұрады."
  ],
  "shop.categories.active": [
    "Показывать в магазине",
    "Do‘konda ko‘rsatish",
    "Дүкенде көрсету"
  ],
  "shop.categories.shown": ["Показана", "Ko‘rsatilmoqda", "Көрсетілген"],
  "shop.categories.hidden": ["Скрыта", "Yashirilgan", "Жасырылған"],
  "shop.categories.products": [
    "Товаров: {{count}}",
    "Mahsulotlar: {{count}}",
    "Тауарлар: {{count}}"
  ],
  "shop.categories.image": ["Картинка плитки", "Plitka rasmi", "Плитка суреті"],
  "shop.categories.imageHelp": [
    "JPG, PNG, WebP или AVIF до 5 МБ. Без картинки используется фото первого товара.",
    "JPG, PNG, WebP yoki AVIF, 5 MB gacha. Rasm bo‘lmasa, birinchi mahsulot surati ishlatiladi.",
    "JPG, PNG, WebP немесе AVIF, 5 МБ-қа дейін. Сурет болмаса, бірінші тауардың суреті қолданылады."
  ],
  "shop.categories.removeImage": [
    "Убрать картинку",
    "Rasmni olib tashlash",
    "Суретті алып тастау"
  ],
  "shop.categories.delete": [
    "Удалить категорию",
    "Toifani o‘chirish",
    "Санатты жою"
  ],
  "shop.categories.deleteConfirm": [
    "Удалить категорию без возможности восстановления?",
    "Toifa qayta tiklanmaydigan tarzda o‘chirilsinmi?",
    "Санат қалпына келтіру мүмкіндігінсіз жойылсын ба?"
  ],
  "shop.categories.deleteBlocked": [
    "Категорию с товарами удалить нельзя: сначала перенесите товары.",
    "Mahsulotlari bor toifani o‘chirib bo‘lmaydi: avval mahsulotlarni ko‘chiring.",
    "Тауарлары бар санатты жою мүмкін емес: алдымен тауарларды ауыстырыңыз."
  ],
  "shop.categories.saved": [
    "Категория сохранена.",
    "Toifa saqlandi.",
    "Санат сақталды."
  ],
  "shop.categories.view": [
    "Открыть в магазине",
    "Do‘konda ochish",
    "Дүкенде ашу"
  ],
  "shop.categories.back": ["Категории", "Toifalar", "Санаттар"],
  "shop.categories.fixErrors": [
    "Проверьте поля формы.",
    "Forma maydonlarini tekshiring.",
    "Пішін өрістерін тексеріңіз."
  ],
  "shop.categoryHelp": [
    "Список категорий настраивается в разделе «Категории».",
    "Toifalar ro‘yxati «Toifalar» bo‘limida sozlanadi.",
    "Санаттар тізімі «Санаттар» бөлімінде бапталады."
  ],
  "auth.login.title": ["Вход", "Kirish", "Кіру"],
  "auth.login.subtitle": [
    "Введите телефон и пароль для входа",
    "Kirish uchun telefon raqamingiz va parolingizni kiriting",
    "Кіру үшін телефон нөмірі мен құпия сөзді енгізіңіз"
  ],
  "auth.login.phone": ["Телефон", "Telefon", "Телефон"],
  "auth.login.phonePlaceholder": [
    "Введите номер телефона",
    "Telefon raqamingizni kiriting",
    "Телефон нөмірін енгізіңіз"
  ],
  "auth.login.password": ["Пароль", "Parol", "Құпиясөз"],
  "auth.login.passwordPlaceholder": [
    "Введите пароль",
    "Parolingizni kiriting",
    "Құпиясөзді енгізіңіз"
  ],
  "auth.login.remember": [
    "Запомнить меня",
    "Meni eslab qolish",
    "Мені есте сақтау"
  ],
  "auth.login.forgotPassword": [
    "Забыли пароль?",
    "Parolni unutdingizmi?",
    "Құпиясөзді ұмыттыңыз ба?"
  ],
  "auth.login.submit": ["Войти", "Kirish", "Кіру"],
  "auth.login.submitting": ["Вход...", "Kirilmoqda...", "Кіру..."],
  "auth.login.noAccount": [
    "Нет аккаунта?",
    "Hisobingiz yo‘qmi?",
    "Аккаунтыңыз жоқ па?"
  ],
  "auth.login.signup": ["Зарегистрироваться", "Ro‘yxatdan o‘tish", "Тіркелу"],
  "auth.login.showPassword": [
    "Показать пароль",
    "Parolni ko‘rsatish",
    "Құпиясөзді көрсету"
  ],
  "auth.login.hidePassword": [
    "Скрыть пароль",
    "Parolni yashirish",
    "Құпиясөзді жасыру"
  ],
  "auth.login.slogan": [
    "Стань частью команды и меняй свою жизнь!",
    "Jamoaning bir qismiga aylaning va hayotingizni o‘zgartiring!",
    "Команданың бір бөлігі болып, өміріңізді өзгертіңіз!"
  ],
  "auth.login.errors.invalidCredentials": [
    "Неверный номер телефона или пароль.",
    "Telefon raqami yoki parol noto‘g‘ri.",
    "Телефон нөмірі немесе құпиясөз қате."
  ],
  "auth.login.errors.accountNotActive": [
    "Аккаунт ещё не активирован.",
    "Hisob hali faollashtirilmagan.",
    "Аккаунт әлі белсендірілмеген."
  ],
  "auth.login.errors.accountBlocked": [
    "Аккаунт заблокирован.",
    "Hisob bloklangan.",
    "Аккаунт бұғатталған."
  ],
  "auth.login.errors.network": [
    "Не удалось подключиться к серверу. Попробуйте ещё раз.",
    "Serverga ulanib bo‘lmadi. Qayta urinib ko‘ring.",
    "Серверге қосылу мүмкін болмады. Қайталап көріңіз."
  ],
  "auth.login.errors.unknown": [
    "Не удалось выполнить вход. Попробуйте ещё раз.",
    "Tizimga kirib bo‘lmadi. Qayta urinib ko‘ring.",
    "Жүйеге кіру мүмкін болмады. Қайталап көріңіз."
  ],
  "auth.register.title": ["Регистрация", "Ro‘yxatdan o‘tish", "Тіркелу"],
  "auth.register.subtitle": [
    "Создайте аккаунт Forever Life",
    "Forever Life hisobini yarating",
    "Forever Life аккаунтын жасаңыз"
  ],
  "auth.register.sponsor": ["Спонсор", "Homiy", "Демеуші"],
  "auth.register.sponsorPlaceholder": [
    "Имя, телефон или ID партнёра",
    "Hamkor ismi, telefoni yoki IDsi",
    "Серіктестің аты, телефоны немесе ID"
  ],
  "auth.register.sponsorNotFound": [
    "Партнёры не найдены",
    "Hamkorlar topilmadi",
    "Серіктестер табылмады"
  ],
  "auth.register.sponsorClear": [
    "Изменить спонсора",
    "Homiyni o‘zgartirish",
    "Демеушіні өзгерту"
  ],
  "auth.register.firstName": ["Имя", "Ism", "Аты"],
  "auth.register.firstNamePlaceholder": [
    "Введите имя",
    "Ismingizni kiriting",
    "Атыңызды енгізіңіз"
  ],
  "auth.register.lastName": ["Фамилия", "Familiya", "Тегі"],
  "auth.register.lastNamePlaceholder": [
    "Введите фамилию",
    "Familiyangizni kiriting",
    "Тегіңізді енгізіңіз"
  ],
  "auth.register.phone": ["Телефон", "Telefon", "Телефон"],
  "auth.register.phonePlaceholder": [
    "Введите номер телефона",
    "Telefon raqamini kiriting",
    "Телефон нөмірін енгізіңіз"
  ],
  "auth.register.password": ["Пароль", "Parol", "Құпиясөз"],
  "auth.register.passwordPlaceholder": [
    "Введите пароль",
    "Parolni kiriting",
    "Құпиясөзді енгізіңіз"
  ],
  "auth.register.confirmPassword": [
    "Подтвердите пароль",
    "Parolni tasdiqlang",
    "Құпиясөзді растаңыз"
  ],
  "auth.register.confirmPasswordPlaceholder": [
    "Повторно введите пароль",
    "Parolni qayta kiriting",
    "Құпиясөзді қайта енгізіңіз"
  ],
  "auth.register.showPassword": [
    "Показать пароль",
    "Parolni ko‘rsatish",
    "Құпиясөзді көрсету"
  ],
  "auth.register.hidePassword": [
    "Скрыть пароль",
    "Parolni yashirish",
    "Құпиясөзді жасыру"
  ],
  "auth.register.continue": ["Продолжить", "Davom etish", "Жалғастыру"],
  "auth.register.alreadyHaveAccount": [
    "Уже есть аккаунт?",
    "Hisobingiz bormi?",
    "Аккаунтыңыз бар ма?"
  ],
  "auth.register.sponsorSearching": [
    "Поиск партнёров...",
    "Hamkorlar qidirilmoqda...",
    "Серіктестер ізделуде..."
  ],
  "auth.register.sponsorSearchError": [
    "Не удалось выполнить поиск. Попробуйте ещё раз.",
    "Qidiruvni amalga oshirib bo‘lmadi. Qayta urinib ko‘ring.",
    "Іздеуді орындау мүмкін болмады. Қайталап көріңіз."
  ],
  "auth.register.login": ["Войти", "Kirish", "Кіру"],
  "auth.register.agreement.title": [
    "Условия регистрации",
    "Ro‘yxatdan o‘tish shartlari",
    "Тіркелу шарттары"
  ],
  "auth.register.agreement.subtitle": [
    "Ознакомьтесь с документом перед продолжением регистрации.",
    "Davom etishdan oldin hujjat bilan tanishing.",
    "Тіркелуді жалғастырмас бұрын құжатпен танысыңыз."
  ],
  "auth.register.agreement.documentTitle": [
    "Публичная оферта",
    "Ommaviy oferta",
    "Жария оферта"
  ],
  "auth.register.agreement.documentPlaceholder": [
    "Здесь будет отображаться актуальная версия документа. Полный текст будет подключён отдельно.",
    "Hujjatning amaldagi versiyasi",
    "Құжаттың қолданыстағы нұсқасы"
  ],
  "auth.register.agreement.accept": [
    "Я ознакомился(-ась) с документом и принимаю его условия",
    "Hujjat bilan tanishdim va uning shartlarini qabul qilaman",
    "Құжатпен таныстым және оның талаптарын қабылдаймын"
  ],
  "auth.register.agreement.acceptRequired": [
    "Необходимо принять условия документа",
    "Hujjat shartlarini qabul qiling",
    "Құжаттың талаптарын қабылдау қажет"
  ],
  "auth.register.agreement.back": ["Назад", "Orqaga", "Артқа"],
  "auth.register.agreement.continue": [
    "Продолжить",
    "Davom etish",
    "Жалғастыру"
  ],
  "auth.register.agreement.openDocument": [
    "Открыть документ",
    "Hujjatni ochish",
    "Құжатты ашу"
  ],
  "auth.register.offer.acceptPrefix": [
    "Я ознакомился(-ась) и принимаю",
    "Men tanishdim va qabul qilaman:",
    "Мен таныстым және қабылдаймын:"
  ],
  "auth.register.offer.link": [
    "условия публичной оферты",
    "ommaviy oferta shartlarini",
    "жария оферта талаптарын"
  ],
  "auth.register.offer.newTab": [
    "(откроется в новой вкладке)",
    "(yangi oynada ochiladi)",
    "(жаңа қойындыда ашылады)"
  ],
  "auth.register.createAccount": [
    "Создать аккаунт",
    "Hisob yaratish",
    "Аккаунт жасау"
  ],
  "auth.register.sponsorHint": [
    "Введите не менее 2 символов, чтобы найти спонсора.",
    "Homiyni topish uchun kamida 2 ta belgi kiriting.",
    "Демеушіні табу үшін кемінде 2 таңба енгізіңіз."
  ],
  "auth.register.sponsorResults": [
    "Найденные партнёры",
    "Topilgan hamkorlar",
    "Табылған серіктестер"
  ],
  "auth.register.sponsorSelected": [
    "Выбранный спонсор",
    "Tanlangan homiy",
    "Таңдалған демеуші"
  ],
  "auth.otp.title": [
    "Подтвердите номер телефона",
    "Telefon raqamingizni tasdiqlang",
    "Телефон нөмірін растаңыз"
  ],
  "auth.otp.subtitle": [
    "Номер: {{phone}}. Код подтверждения придёт в Telegram и действует 15 минут.",
    "Raqam: {{phone}}. Tasdiqlash kodi Telegram orqali keladi va 15 daqiqa amal qiladi.",
    "Нөмір: {{phone}}. Растау коды Telegram арқылы келеді және 15 минут жарамды."
  ],
  "auth.otp.openStep": [
    "Откройте нашего бота в Telegram.",
    "Telegramda botimizni oching.",
    "Telegram-да біздің ботты ашыңыз."
  ],
  "auth.otp.contactStep": [
    "Нажмите кнопку в боте, чтобы поделиться своим контактом.",
    "Botdagi tugmani bosib, o‘z kontaktingizni ulashing.",
    "Боттағы түймені басып, өз контактіңізді бөлісіңіз."
  ],
  "auth.otp.codeStep": [
    "Введите полученный код на этой странице.",
    "Olingan kodni shu sahifaga kiriting.",
    "Алынған кодты осы бетке енгізіңіз."
  ],
  "auth.otp.openTelegram": [
    "Открыть Telegram",
    "Telegramni ochish",
    "Telegram ашу"
  ],
  "auth.otp.waiting": [
    "Ожидаем подтверждения контакта…",
    "Kontakt tasdiqlanishini kutmoqdamiz…",
    "Контакт растауын күтіп тұрмыз…"
  ],
  "auth.otp.label": ["Код из Telegram", "Telegramdagi kod", "Telegram коды"],
  "auth.otp.remaining": [
    "Код действителен ещё {{time}}",
    "Kod yana {{time}} amal qiladi",
    "Кодтың жарамдылық уақыты: {{time}}"
  ],
  "auth.otp.expired": [
    "Срок действия кода истёк. Запросите новый код.",
    "Kodning amal qilish muddati tugadi. Yangi kod so‘rang.",
    "Кодтың мерзімі аяқталды. Жаңа код сұраңыз."
  ],
  "auth.otp.locked": [
    "Слишком много неверных попыток. Дождитесь окончания срока действия и запросите новый код.",
    "Noto‘g‘ri urinishlar juda ko‘p. Kod muddati tugagach, yangi kod so‘rang.",
    "Қате әрекеттер тым көп. Код мерзімі аяқталғаннан кейін жаңа код сұраңыз."
  ],
  "auth.otp.verify": ["Подтвердить код", "Kodni tasdiqlash", "Кодты растау"],
  "auth.otp.resend": [
    "Отправить код повторно",
    "Kodni qayta yuborish",
    "Кодты қайта жіберу"
  ],
  "auth.otp.linkExpired": [
    "Сессия подтверждения истекла. Вернитесь к форме и начните заново.",
    "Tasdiqlash sessiyasi muddati tugadi. Formaga qaytib, qaytadan boshlang.",
    "Растау сессиясының мерзімі аяқталды. Формаға оралып, қайта бастаңыз."
  ],
  "auth.otp.editRegistration": [
    "Вернуться и исправить данные",
    "Ma’lumotlarni tuzatish uchun qaytish",
    "Деректерді түзетуге оралу"
  ],
  "auth.recovery.title": [
    "Восстановление пароля",
    "Parolni tiklash",
    "Құпиясөзді қалпына келтіру"
  ],
  "auth.recovery.subtitle": [
    "Укажите номер телефона. Если Telegram уже привязан, мы отправим код сразу. Иначе подтвердите номер через нашего бота.",
    "Telefon raqamingizni kiriting. Telegram ulangan bo‘lsa, kodni darhol yuboramiz. Aks holda raqamingizni botimiz orqali tasdiqlang.",
    "Телефон нөміріңізді көрсетіңіз. Telegram байланыстырылған болса, кодты бірден жібереміз. Әйтпесе нөмірді біздің бот арқылы растаңыз."
  ],
  "auth.recovery.market": [
    "Ветка аккаунта",
    "Hisob tarmog‘i",
    "Аккаунт тармағы"
  ],
  "auth.recovery.send": ["Продолжить", "Davom etish", "Жалғастыру"],
  "auth.recovery.newPassword": [
    "Создайте новый пароль",
    "Yangi parol yarating",
    "Жаңа құпиясөз жасаңыз"
  ],
  "auth.recovery.passwordHint": [
    "Номер подтверждён. Установите новый пароль в течение 15 минут.",
    "Raqam tasdiqlandi. Yangi parolni 15 daqiqa ichida o‘rnating.",
    "Нөмір расталды. Жаңа құпиясөзді 15 минут ішінде орнатыңыз."
  ],
  "auth.recovery.save": [
    "Сохранить новый пароль",
    "Yangi parolni saqlash",
    "Жаңа құпиясөзді сақтау"
  ],
  "auth.recovery.changePhone": [
    "Изменить номер или ветку",
    "Raqam yoki tarmoqni o‘zgartirish",
    "Нөмірді немесе тармақты өзгерту"
  ],
  "auth.recovery.startAgain": [
    "Начать заново",
    "Qaytadan boshlash",
    "Қайта бастау"
  ],
  "auth.recovery.backToLogin": [
    "Вернуться к входу",
    "Kirish sahifasiga qaytish",
    "Кіру бетіне оралу"
  ],
  "auth.recovery.success": [
    "Пароль изменён. Войдите с новым паролем.",
    "Parol o‘zgartirildi. Yangi parol bilan kiring.",
    "Құпиясөз өзгертілді. Жаңа құпиясөзбен кіріңіз."
  ],
  "auth.recovery.branchTitle": [
    "Выберите ветку аккаунта",
    "Hisob tarmog‘ini tanlang",
    "Аккаунт тармағын таңдаңыз"
  ],
  "auth.recovery.branchSubtitle": [
    "Номер {{phone}} зарегистрирован в обеих ветках. Выберите аккаунт, для которого хотите восстановить пароль.",
    "{{phone}} raqami ikkala tarmoqda ham ro‘yxatdan o‘tgan. Parolini tiklamoqchi bo‘lgan hisobni tanlang.",
    "{{phone}} нөмірі екі тармақта да тіркелген. Құпиясөзін қалпына келтіргіңіз келетін аккаунтты таңдаңыз."
  ],
  "auth.layout.home": [
    "Forever Life — на главную",
    "Forever Life — bosh sahifaga",
    "Forever Life — басты бетке"
  ],
  "auth.markets.UZ": ["Узбекистан", "O‘zbekiston", "Өзбекстан"],
  "auth.markets.KZ": ["Казахстан", "Qozog‘iston", "Қазақстан"],
  "auth.branch.title": ["Выбор ветки", "Tarmoqni tanlash", "Тармақты таңдау"],
  "auth.branch.heading": [
    "Выберите ветку",
    "Tarmoqni tanlang",
    "Тармақты таңдаңыз"
  ],
  "auth.branch.description": [
    "Для вашего аккаунта доступно несколько партнёрских веток.",
    "Hisobingiz uchun bir nechta hamkorlik tarmog‘i mavjud.",
    "Аккаунтыңызға бірнеше серіктестік тармақ қолжетімді."
  ],
  "auth.branch.accountId": ["ID {{id}}", "ID {{id}}", "ID {{id}}"],
  "ui.loginSubtitle": [
    "Войдите в свой аккаунт",
    "Hisobingizga kiring",
    "Аккаунтыңызға кіріңіз"
  ],
  "ui.showPassword": [
    "Показать пароль",
    "Parolni ko‘rsatish",
    "Құпиясөзді көрсету"
  ],
  "ui.hidePassword": [
    "Скрыть пароль",
    "Parolni yashirish",
    "Құпиясөзді жасыру"
  ],
  "ui.connectionError": [
    "Не удалось подключиться к серверу.",
    "Serverga ulanib bo‘lmadi.",
    "Серверге қосылу мүмкін болмады."
  ],
  "ui.uzbekistan": ["Узбекистан", "O‘zbekiston", "Өзбекстан"],
  "ui.kazakhstan": ["Казахстан", "Qozog‘iston", "Қазақстан"],
  "ui.cabinet": ["Кабинет", "Shaxsiy kabinet", "Жеке кабинет"],
  "ui.balance": ["Баланс", "Balans", "Баланс"],
  "ui.balanceDescription": [
    "Баланс и история операций",
    "Balans va amaliyotlar tarixi",
    "Баланс және операциялар тарихы"
  ],
  "ui.registration": ["Регистрация", "Ro‘yxatdan o‘tish", "Тіркелу"],
  "ui.personalPartners": [
    "Личные партнёры",
    "Shaxsiy hamkorlar",
    "Жеке серіктестер"
  ],
  "ui.status": ["Статус", "Maqom", "Мәртебе"],
  "ui.structure": ["Структура", "Tuzilma", "Құрылым"],
  "ui.operations": ["Операции", "Amaliyotlar", "Операциялар"],
  "ui.thisMonth": ["За месяц", "Shu oy uchun", "Осы айда"],
  "ui.expense": ["Траты", "Xarajatlar", "Шығыстар"],
  "ui.income": ["Доходы", "Daromadlar", "Кірістер"],
  "ui.history": ["История", "Tarix", "Тарих"],
  "ui.retryLoading": ["Повторить загрузку", "Qayta yuklash", "Қайта жүктеу"],
  "ui.endOfHistory": [
    "Больше операций нет",
    "Boshqa amaliyot yo‘q",
    "Басқа операция жоқ"
  ],
  "ui.bonus": ["Бонус", "Bonus", "Бонус"],
  "ui.system": ["Система", "Tizim", "Жүйе"],
  "ui.credit": ["Поступление", "Kirim", "Кіріс"],
  "ui.transfer": ["Перевод", "O‘tkazma", "Аударым"],
  "ui.transferFromPartner": [
    "Перевод от партнёра",
    "Hamkordan o‘tkazma",
    "Серіктестен аударым"
  ],
  "ui.transferToPartner": [
    "Перевод партнёру",
    "Hamkorga o‘tkazma",
    "Серіктеске аударым"
  ],
  "ui.bonusCredit": [
    "Бонусное начисление",
    "Bonus hisoblanishi",
    "Бонус есептеу"
  ],
  "ui.cashbackCredit": [
    "Начисление Cashback",
    "Cashback hisoblanishi",
    "Cashback есептеу"
  ],
  "ui.systemCredit": ["Системное начисление", "Tizim kirimi", "Жүйелік кіріс"],
  "ui.systemDebit": [
    "Системное списание",
    "Tizim chiqimi",
    "Жүйелік есептен шығару"
  ],
  "ui.noOperations": [
    "Операций пока нет",
    "Hozircha amaliyot yo‘q",
    "Әзірге операция жоқ"
  ],
  "ui.noOperationsDescription": [
    "Здесь появятся переводы, бонусы и другие движения по балансу.",
    "Bu yerda o‘tkazmalar, bonuslar va balansdagi boshqa o‘zgarishlar ko‘rinadi.",
    "Мұнда аударымдар, бонустар және баланстың басқа қозғалыстары пайда болады."
  ],
  "ui.partner": ["Партнёр", "Hamkor", "Серіктес"],
  "ui.treeLoadError": [
    "Не удалось получить данные дерева.",
    "Daraxt ma’lumotlarini olib bo‘lmadi.",
    "Ағаш деректерін алу мүмкін болмады."
  ],
  "ui.amountInvalid": [
    "Введите корректную сумму",
    "To‘g‘ri summani kiriting",
    "Дұрыс соманы енгізіңіз"
  ],
  "ui.amountPositive": [
    "Сумма должна быть больше 0",
    "Summa 0 dan katta bo‘lishi kerak",
    "Сома 0-ден үлкен болуы тиіс"
  ],
  "ui.insufficientFunds": [
    "Недостаточно средств",
    "Mablag‘ yetarli emas",
    "Қаражат жеткіліксіз"
  ],
  "ui.yourBalance": ["Ваш баланс", "Sizning balansingiz", "Сіздің балансыңыз"],
  "ui.units": ["у.е.", "sh.b.", "ш.б."],
  "ui.topUp": ["Пополнить", "To‘ldirish", "Толықтыру"],
  "ui.usd": ["у.е.", "sh.b.", "ш.б."],
  "ui.topUpTitle": [
    "Пополнение баланса",
    "Balansni to‘ldirish",
    "Балансты толықтыру"
  ],
  "ui.topUpDescription": [
    "Сумма пополнения будет зачислена на баланс в у.е.",
    "To‘ldirish summasi balansga shartli birliklarda tushadi.",
    "Толықтыру сомасы балансқа шартты бірлікпен түседі."
  ],
  "ui.topUpAmount": [
    "Сумма в у.е.",
    "Shartli birlikdagi summa",
    "Шартты бірліктегі сома"
  ],
  "ui.topUpPaymentAmount": ["К оплате", "To‘lov summasi", "Төлем сомасы"],
  "ui.topUpFeeIncluded": [
    "Включая комиссию Payme {{fee}}%",
    "Payme komissiyasi {{fee}}% hisobga olingan",
    "Payme комиссиясы {{fee}}% қосылған"
  ],
  "ui.topUpContinue": ["Перейти к оплате", "To‘lovga o‘tish", "Төлемге өту"],
  "ui.topUpLoadingQuote": [
    "Рассчитываем сумму оплаты…",
    "To‘lov summasi hisoblanmoqda…",
    "Төлем сомасы есептелуде…"
  ],
  "ui.topUpEnterAmount": [
    "Введите сумму, чтобы увидеть итог к оплате.",
    "To‘lov summasini ko‘rish uchun miqdorni kiriting.",
    "Төлем сомасын көру үшін соманы енгізіңіз."
  ],
  "ui.topUpCountryUnsupported": [
    "Пополнение доступно только для номеров Узбекистана и Казахстана.",
    "Faqat O‘zbekiston va Qozog‘iston telefon raqamlarini to‘ldirish mumkin.",
    "Тек Өзбекстан мен Қазақстан телефон нөмірлерін толықтыруға болады."
  ],
  "ui.topUpPhoneInvalid": [
    "В профиле указан некорректный номер телефона.",
    "Profilingizdagi telefon raqami noto‘g‘ri.",
    "Профильдегі телефон нөмірі қате."
  ],
  "ui.topUpUnavailable": [
    "Не удалось подготовить оплату. Попробуйте позже.",
    "To‘lovni tayyorlab bo‘lmadi. Keyinroq urinib ko‘ring.",
    "Төлемді дайындау мүмкін болмады. Кейінірек қайталап көріңіз."
  ],
  "ui.topUpHistory": [
    "Пополнение баланса",
    "Balansni to‘ldirish",
    "Балансты толықтыру"
  ],
  "ui.topUpReversed": [
    "Возврат пополнения",
    "To‘ldirish qaytarildi",
    "Толықтыру қайтарылды"
  ],
  "ui.topUpHistoryDescription": [
    "Зачисление через Payme",
    "Payme orqali tushum",
    "Payme арқылы түскен қаражат"
  ],
  "ui.send": ["Отправить", "Yuborish", "Жіберу"],
  "ui.partnerSearch": [
    "Поиск партнёра",
    "Hamkorni qidirish",
    "Серіктесті іздеу"
  ],
  "ui.search": ["Поиск", "Qidirish", "Іздеу"],
  "ui.clearSearch": ["Очистить поиск", "Qidiruvni tozalash", "Іздеуді тазалау"],
  "ui.searchingPartners": [
    "Поиск партнёров...",
    "Hamkorlar qidirilmoqda...",
    "Серіктестер ізделуде..."
  ],
  "ui.noPartners": [
    "Партнёры не найдены",
    "Hamkorlar topilmadi",
    "Серіктестер табылмады"
  ],
  "ui.addLeft": ["Добавить слева", "Chapga qo‘shish", "Сол жаққа қосу"],
  "ui.addRight": ["Добавить справа", "O‘ngga qo‘shish", "Оң жаққа қосу"],
  "ui.emptyBranch": ["Ветка не занята", "Tarmoq bo‘sh", "Тармақ бос"],
  "ui.emptyBranchLower": ["ветка не занята", "tarmoq bo‘sh", "тармақ бос"],
  "ui.notPlaced": [
    "Вы ещё не распределены в дерево",
    "Siz hali daraxtga joylashtirilmagansiz",
    "Сіз әлі ағашқа орналастырылмағансыз"
  ],
  "ui.notPlacedDescription": [
    "Для доступа к бинарному дереву вас необходимо разместить в одной из веток структуры.",
    "Binar daraxtga kirish uchun tuzilma tarmoqlaridan biriga joylashtirilishingiz kerak.",
    "Бинарлық ағашқа қол жеткізу үшін құрылымның бір тармағына орналастырылуыңыз керек."
  ],
  "ui.nextSteps": [
    "Что нужно сделать?",
    "Nima qilish kerak?",
    "Не істеу керек?"
  ],
  "ui.contactSponsor": [
    "Обратитесь к своему спонсору или администратору, чтобы вас распределили в бинарное дерево.",
    "Binar daraxtga joylashtirish uchun homiyingiz yoki administratorga murojaat qiling.",
    "Бинарлық ағашқа орналастыру үшін демеушіңізге немесе әкімшіге хабарласыңыз."
  ],
  "ui.loadingTree": ["Загрузка дерева", "Daraxt yuklanmoqda", "Ағаш жүктелуде"],
  "ui.loadingTreeDescription": [
    "Загрузка бинарного дерева...",
    "Binar daraxt yuklanmoqda...",
    "Бинарлық ағаш жүктелуде..."
  ],
  "ui.leftBranch": ["левая ветка", "chap tarmoq", "сол тармақ"],
  "ui.rightBranch": ["правая ветка", "o‘ng tarmoq", "оң тармақ"],
  "ui.addPartner": ["Добавить партнёра", "Hamkor qo‘shish", "Серіктес қосу"],
  "ui.choosePartner": [
    "Выберите партнёра для размещения",
    "Joylashtirish uchun hamkorni tanlang",
    "Орналастыру үшін серіктесті таңдаңыз"
  ],
  "ui.availablePartners": [
    "Доступные партнёры",
    "Mavjud hamkorlar",
    "Қолжетімді серіктестер"
  ],
  "ui.availablePartnersDescription": [
    "Показаны партнёры, которые ещё не размещены в бинарном дереве.",
    "Binar daraxtga hali joylashtirilmagan hamkorlar ko‘rsatilgan.",
    "Бинарлық ағашқа әлі орналастырылмаған серіктестер көрсетілген."
  ],
  "ui.cancel": ["Отмена", "Bekor qilish", "Бас тарту"],
  "ui.saving": ["Сохранение...", "Saqlanmoqda...", "Сақталуда..."],
  "ui.add": ["Добавить", "Qo‘shish", "Қосу"],
  "ui.placementLocation": [
    "Место размещения",
    "Joylashtirish joyi",
    "Орналастыру орны"
  ],
  "ui.noAvailablePartners": [
    "Нет доступных партнёров",
    "Mavjud hamkor yo‘q",
    "Қолжетімді серіктес жоқ"
  ],
  "ui.noAvailablePartnersDescription": [
    "Все доступные партнёры уже размещены в бинарном дереве.",
    "Barcha mavjud hamkorlar binar daraxtga joylashtirilgan.",
    "Барлық қолжетімді серіктестер бинарлық ағашқа орналастырылған."
  ],
  "ui.sendFunds": ["Отправить средства", "Mablag‘ yuborish", "Қаражат жіберу"],
  "ui.transferDescription": [
    "Выберите партнёра и укажите сумму перевода",
    "Hamkorni tanlang va o‘tkazma summasini kiriting",
    "Серіктесті таңдап, аударым сомасын көрсетіңіз"
  ],
  "ui.transferAmount": ["Сумма перевода", "O‘tkazma summasi", "Аударым сомасы"],
  "ui.available": ["Доступно", "Mavjud", "Қолжетімді"],
  "ui.continue": ["Продолжить", "Davom etish", "Жалғастыру"],
  "ui.recipient": ["Получатель", "Qabul qiluvchi", "Алушы"],
  "ui.recipientPlaceholder": [
    "Телефон, ID или ФИО",
    "Telefon, ID yoki F.I.Sh.",
    "Телефон, ID немесе аты-жөні"
  ],
  "ui.recipientSearchDescription": [
    "Поиск выполняется по номеру телефона, ID партнёра или ФИО.",
    "Telefon raqami, hamkor IDsi yoki F.I.Sh. bo‘yicha qidiriladi.",
    "Телефон нөмірі, серіктестің ID не аты-жөні бойынша ізделеді."
  ],
  "ui.otherBranch": [
    "Партнёр из другой ветки",
    "Boshqa tarmoqdagi hamkor",
    "Басқа тармақтағы серіктес"
  ],
  "ui.change": ["Изменить", "O‘zgartirish", "Өзгерту"],
  "ui.crossMarketAllowed": [
    "Этот партнёр находится в другой ветке. Перевод между UZ и KZ разрешён.",
    "Bu hamkor boshqa tarmoqda. UZ va KZ o‘rtasida o‘tkazma mumkin.",
    "Бұл серіктес басқа тармақта. UZ және KZ арасында аударым жасауға болады."
  ],
  "ui.confirmTransfer": [
    "Подтвердите перевод",
    "O‘tkazmani tasdiqlang",
    "Аударымды растаңыз"
  ],
  "ui.confirmDescription": [
    "Проверьте получателя и сумму перед отправкой",
    "Yuborishdan oldin qabul qiluvchi va summani tekshiring",
    "Жібермес бұрын алушы мен соманы тексеріңіз"
  ],
  "ui.otherBranchRecipient": [
    "Получатель находится в другой ветке:",
    "Qabul qiluvchi boshqa tarmoqda:",
    "Алушы басқа тармақта:"
  ],
  "ui.back": ["Назад", "Orqaga", "Артқа"],
  "ui.sending": ["Отправка...", "Yuborilmoqda...", "Жіберілуде..."],
  "ui.confirmAndSend": [
    "Подтвердить и отправить",
    "Tasdiqlash va yuborish",
    "Растау және жіберу"
  ],
  "ui.package": ["Пакет", "Paket", "Пакет"],
  "ui.points": ["Б", "B", "Б"],
};
