-- Forever/TrackNames.lua
-- From AppelSwingsForever 1.15.1 TrackNames.lua (with permission): dungeon and raid Demon and Giant names.
local Nock = LibStub("AceAddon-3.0"):GetAddon("Nock")
local addon_data = Nock.AppelEnv

-- Made by tools\pack_tracknames.py. Don't edit by hand: rebuild it.
-- The names of dungeon and raid Demons and Giants, for Auto tracking where the
-- target is hidden: no item tells these two, and a model may not be known yet.
local NAMES = {
    enUS = {
        Demon = [[
Alzzin the Wildshaper;Alzzin's Minion;Arugal's Voidwalker;Atal'ai Slave;Atiesh;Azgaloth;Balnazzar;Bazzalan;
Blood Steward of Kirtonos;Bloodhound;Bloodhound Mastiff;Burning Felguard;Burning Felhound;Burning Imp;
Corrupted Infernal;Corruptor;Darlissa;Des'Altek;Diathorus the Seeker;Doomguard;Doomguard Commander;
Doomguard Minion;Dread Guard;Dreadlord;Dreadsteed Spirit;Enraged Felguard;Enslaved Felhunter;Fallen Steward;
Fallen Warden;Fallenroot Hellcaller;Fallenroot Shadowstalker;Fel Imp;Felfire Imp;Felguard;Felguard Elite;
Felhunter;Giant Infernal;Greta;Guardian Felhunter;Hans;Hukku's Imp;Hukku's Succubus;Hukku's Voidwalker;
Hulking Infernal;Immol'thar;Imp;Impaan the Imprisoner;Infernal;J'eevee;Legashi Plaguebringer;Legashi Prisoner;
Legashi Ritualist;Legashi Slayer;Legashi Spiritcaller;Legashi Subjugator;Legashi Summoner;Legashi Warlock;
Legion Hound;Lord Hel'nurath;Lord Kazzak;Lord Vyletongue;Mad Servant;Mad Voidwalker;Mana Devourer;Manahound;
Mannoroc Felguard;Mannoroc Hellcaller;Mannoroc Lasher;Mannoroc Satyr;Mannoroc Shadowstalker;Mistress Nagmara;
Mopes;Nether Portal;Netherwalker;Poison Sprite;Pusillin;Putridus Satyr;Putridus Shadowstalker;
Putridus Trickster;Ravus;Searing Infernal;Swarming Imp;The Destructor's Wraith;Umbrinoth;Unk'omon;
Varrox Bleakhoof;Verek;Voidwalker Minion;Wandering Eye of Kilrogg;Wildspawn Betrayer;Wildspawn Felsworn;
Wildspawn Hellcaller;Wildspawn Imp;Wildspawn Rogue;Wildspawn Satyr;Wildspawn Shadowstalker;
Wildspawn Trickster;Xorothian Dreadsteed;Xorothian Imp;Zevrim Thornhoof;Zilbagob;]],
        Giant = [[
Amethrax;Ancient Protector;Archaedas;Bael'Gar;Basaltus;Cliff Breaker;Crystal Giant;Fel Ancient;Frost Giant;
Golemagg the Incinerator;Ironaya;Landslide;Lore Keeper of Norgannon;Magmus;Molten Destroyer;Molten Giant;
Mountain Giant;Nanaya;Primordial Behemoth;Snow Giant;Stone Giant;]],
    },
    deDE = {
        Demon = [[
Aggressiver Bluthund;Alzzin der Wildformer;Alzzins Diener;Arugals Leerwandler;Beschwörer der Legashi;
Blutdiener von Kirtonos;Bluthund;Brennende Teufelswache;Brennender Teufelshund;Brennender Wichtel;
Diathorus der Sucher;Diener der Verdammniswache;Eliteteufelswache;Giftgrimmling;Herrin Nagmara;
Hukkus Leerwandler;Hukkus Sukkubus;Hukkus Wichtel;Höllenbestie;Höllenrufer der Leidbringer;
Höllenrufer der Wildhufe;Impaan der Kerkermeister;Jakkol;Kommandant der Verdammniswache;Leerwandlerdiener;
Legionshund;Lord Schlangenzunge;Manahund;Manaschlinger;Mannorocpeitscherin;Miesepeter;Netherwandler;
Ritualist der Legashi;Satyr der Putridus;Satyr der Wildhufe;Schattenpirscher der Leidbringer;
Schattenpirscher der Putridus;Schattenpirscher der Wildhufe;Schlächter der Legashi;Schreckenslord;
Schreckensrossgeist;Schreckenswache;Schurke der Wildhufe;Schwindler der Putridus;Schwindler der Wildhufe;
Schwärmender Wichtel;Sengende Höllenbestie;Seuchenbringer der Legashi;Sklave der Atal'ai;
Teufelsanbeter der Wildhufe;Teufelsfeuerwichtel;Teufelswache;Unbekannt;Unterwerfer der Legashi;
Verdammniswache;Verderber;Verdorbene Höllenbestie;Verräter der Wildhufe;Verrückter Diener;
Wahnsinniger Leerwandler;Wanderndes Auge von Kilrogg;Wichtel der Wildhufe;Wächterteufelsjäger;
Wütende Teufelswache;Xorothianischer-Wichtel;Xorothianisches Schreckensross;Zevrim Dornhuf;]],
        Giant = [[
Urtumbeschützer;Bewahrer der Lehren von Norgannon;Erdrutsch;Geschmolzener Riese;Geschmolzener Zerstörer;
Golemagg der Verbrenner;Klippenbrecher;Teufelsurtum;Urzeitliches Ungetüm;]],
    },
    esES = {
        Demon = [[
Abisario de Arugal;Abisario de Hukku;Abisario loco;Acechasombras Mala Hierba;Acechasombras Malarraíz;
Acechasombras Putridus;Administradora de sangre de Kirtonos;Alzzin el Formaferal;Asesino Legashi;
Azotador Mannoroc;Caminante abisal;Can manáfago ardiente;Clamainferno Mala Hierba;Clamainferno Malarraíz;
Coima Nagmara;Comandante guardia apocalíptico;Corcel de la Muerte Xorothiano;Cánido;Devorador de maná;
Diablillo Mala Hierba;Diablillo Xorothiano;Diablillo ardiente;Diablillo de Hukku;Diablillo en enjambre;
Diapaan el Diabólico;Diathorus el Buscador;Duende venenoso;Esbirro abisario;Esbirro de Alzzin;
Esbirro del guardia apocalíptico;Esclavo Atal'ai;Espíritu Corcelorror;Guarda aterrador;Guardia apocalíptico;
Guardia maldito;Guardia maldito enfurecido;Guardia vil ardiente;Guardián manáfago;Infernal abrasador;
Infernal corrupto;Invocador Legashi;Jurapenas Mala Hierba;Lord Lenguavil;Manacán;Manáfago;Mastín cánido;
Ojo de Kilrogg deambulante;Perro de la Legión;Pusillín;Pícaro Mala Hierba;Señor del Terror;Sirviente loco;
Sátiro Mala Hierba;Sátiro Putridus;Súcubo de Hukku;Timador Mala Hierba;Traidor Mala Hierba;Tramposo Putridus;
Tristón;Varrox Pezuña Lúgubre;Zevrim Pezuñahendida;Élite guardia maldita;가르니크;]],
        Giant = [[
Protector anciano;Anciano vil;Behemoth primario;Derrumblo;Destructor de magma;Gigante fundido;
Golemagg el Incinerador;Hierraya;Rompedor del risco;Tradicionalista de Norgannon;]],
    },
    esMX = {
        Demon = [[
Abisario de Arugal;Abisario de Hukku;Abisario loco;Acechasombras Mala Hierba;Acechasombras Malarraíz;
Acechasombras Putridus;Administradora de sangre de Kirtonos;Alzzin el Formaferal;Azotadora Mannoroc;
Caminante abisal;Can de la Legión;Can de maná;Can manáfago ardiente;Clamainferno Mala Hierba;
Clamainferno Malarraíz;Coima Nagmara;Comandante guardia apocalíptico;Corcel de la Muerte Xorothiano;Cánido;
Destripador Legashi;Devorador de maná;Diablaan, el Carcelero diabólico;Diablillo Mala Hierba;
Diablillo Xorothiano;Diablillo ardiente;Diablillo de Hukku;Diablillo enjambrador;Diathorus el Buscador;
Duende venenoso;Esbirro abisario;Esbirro de Alzzin;Esbirro del guardia apocalíptico;Esclavo Atal'ai;
Espíritu Corcelorror;Guarda aterrador;Guardia apocalíptico;Guardia maldito enfurecido;Guardia vil;
Guardia vil ardiente;Guardián manáfago;Infernal abrasador;Infernal corrupto;Invocador Legashi;
Jurapenas Mala Hierba;Lord Lenguavil;Manáfago;Mastín cánido;Mustio;Ojo de Kilrogg deambulante;Pusillín;
Pícaro Mala Hierba;Señor del Terror;Sirviente loco;Sátiro Mala Hierba;Sátiro Putridus;Súcubo de Hukku;
Timador Mala Hierba;Traidor Mala Hierba;Tramposo Putridus;Varrox Pezuñaumbría;Zevrim Pezuñahendida;
Élite guardia vil;匹普尼普;]],
        Giant = [[
Ancestro protector;Anciano vil;Behemoth primario;Derrumblo;Destructor de magma;Gigante fundido;
Golemagg el Incinerador;Hierraya;Rompedor del risco;Tradicionalista de Norgannon;]],
    },
    frFR = {
        Demon = [[
Alzzin le Modeleur;Broie-du-noir;Chasseur corrompu de garde;Commandant de la Garde funeste;Corrupteur;
Destrier de l'effroi xorothien;Diablaan l'Enfermeur;Diablotin Follengeance;Diablotin ardent;Diablotin d'Hukku;
Diablotin de gangrefeu;Diablotin grouillant;Diablotin xorothien;Diathorus le Chercheur;Dévoreur de mana;
Entourloupeur Follengeance;Entourloupeur Putridus;Esclave atal'ai;Esprit de Destrier de l'effroi;
Flagellante de Mannoroc;Fée empoisonnante;Gangrechien ardent;Gangregarde;Gangregarde ardent;
Gangregarde d'élite;Gangregarde enragé;Garde de l'effroi;Garde funeste;Gouvernante Nagmara;Haanam;
Infernal corrompu;Infernal incendiaire;Invocateur infernal Follengeance;Invocateur infernal Sans-racines;
Invocateur legashi;Lige de la corruption Follengeance;Limier;Limier mastiff;Marcheur du Vide d'Hukku;
Marcheur du Vide d’Arugal;Marcheur du Vide fou;Marcheur du néant;Molosse de la Légion;Molosse de mana;
Porte-peste legashi;Ritualiste legashi;Régisseuse sanglante de Kirtonos;Satyre Follengeance;Satyre Putridus;
Sbire marcheur du Vide;Seigneur Hel'nurath;Seigneur Kazzak;Seigneur Vylelangue;Seigneur de l'effroi;
Serviteur d'Alzzin;Serviteur de la Garde funeste;Serviteur fou;Subjugateur legashi;Succube d'Hukku;
Traqueur des ombres Follengeance;Traqueur des ombres Putridus;Traqueur des ombres Sans-racines;
Traître Follengeance;Tueur legashi;Varrox Mornesabot;Voleur Follengeance;Œil errant de Kilrogg;]],
        Giant = [[
Ancien Protecteur;Ancien gangrené;Brise-falaises;Béhémoth primordial;Destructeur de lave;
Gardien du savoir de Norgannon;Glissement de terrain;Golemagg l'Incinérateur;Géant de lave;]],
    },
    koKR = {
        Demon = [[
간수 임판;공포마 영혼;공포의 수호병;공포의군주;공허방랑자 하수인;광기어린 보이드워커;광기어린 종복;군단 지옥사냥개;군주 바일텅;군주 카자크;군주 헬누라스;덩치큰 핏빛사냥개;떠도는 킬로그의 눈;
레가쉬 소환사;레가쉬 역병인도자;레가쉬 예속자;레가쉬 의식술사;레가쉬 학살자;마나 포식자;마나사냥개;만노로크 채찍마녀;맹독의 마귀;모페스;몰려드는 임프;바록스 블릭후프;바잘란;발나자르;베레크;
분노한 지옥군단병;불타는 임프;불타는 지옥군단병;불타는 지옥불정령;불타는 지옥사냥개;소로시안 공포마;소로시안 임프;수색자 디아토루스;수호의 지옥사냥개;썩은뿌리의 그림자추적자;썩은뿌리의 지옥소환사;
아루갈의 보이드워커;아탈라이부족 노예;아티쉬;알진의 하인;야생혈족 그림자추적자;야생혈족 도적;야생혈족 배반자;야생혈족 사티로스;야생혈족 악마추종자;야생혈족 요술사;야생혈족 임프;야생혈족 지옥소환사;
이몰타르;임프;정예 지옥수호병;제브림 쏜후프;지배인 나그마라;지비;지옥불꽃 임프;지옥불정령;지옥사냥개;지옥수호병;칼날바람 알진;키르토노스의 혈지기;타락의 그림자추적자;타락의 마귀;타락의 사티로스;
타락의 요술사;타락한 지옥불정령;파멸수호병;파멸의 수호병;파멸의수호대 사령관;푸실린;핏빛사냥개;하급 파멸의수호병;황천의 정령;후쿠의 보이드워커;후쿠의 서큐버스;후쿠의 임프;]],
        Giant = [[
고대 수호자;나나야;노르간논 지식의파수꾼;마그무스;밸가르;산사태;아이로나야;아카에다스;용암거인;우레절벽거인;지옥의 고대정령;초열의 골레마그;태초의 거수;파괴의 용암거인;]],
    },
    ptBR = {
        Demon = [[
Andarilho do Éter;Assombrante Criasselvagem;Assombrante Satíricon;Assombrante de Pútridus;Azzin, o Selvamorfo;
Açoitadeira Mannoroc;Canissangue;Canisvil Ardente;Caçador Vil;Caçador Vil Guardião;Comandante Demonarca;
Corcel Medonho Zorotiano;Cão de Mana;Demonarca;Devorador de Mana;Devoto Vil Criasselvagem;
Diabraan, o Diabrisionador;Diabrete;Diabrete Ardente;Diabrete Criasselvagem;Diabrete Enxameante;
Diabrete Zorotiano;Diabrete de Hukkah;Diathorus, o Inquisidor;Duende Peçonhento;Emissário do Caos Insano;
Emissário do Caos de Arugal;Emissário do Caos de Hukkah;Escravo Atal'ai;Espírito de Corcel Medonho;
Evocador Legashi;Farejador Legionário;Governanta Sangrenta de Kirtonos;Guarda Medonho;Guarda Vil;
Guarda Vil Ardente;Guarda Vil Enfurecido;Guarda Vil de Elite;Infernal Abrasador;Infernal Corrompido;
Infernarauto Criasselvagem;Infernarauto Satíricon;Jivil;Lacaio Demonarca;Lacaio Emissário do Caos;
Lacaio de Alzzin;Ladino Criasselvagem;Lady Nagmara;Lorde Hel'nurath;Lorde Kazzak;Lorde Torpelíngua;
Mastim Canissangue;Matador de Legashi;Olho de Kilrogg Errante;Senhor do Medo;Serviçal Insano;
Subjugador Legashi;Sátiro Criasselvagem;Sátiro de Pútridus;Súcubo de Hukkah;Traidor Criasselvagem;
Trapaceiro Criasselvagem;Trapaceiro de Pútridus;Varrox Execrasco;Zevrim Cascardo;]],
        Giant = [[
Anciente Protetor;Anciente Vil;Arkhaedas;Bael'gar;Beemote Primordial;Destruidor Derretido;Ferronaya;
Gigante Derretido;Golemagg, o Incinerador;Guardião do Folclore de Norgannon;Rachador do Penhasco;Soterrador;]],
    },
    ruRU = {
        Demon = [[
Abanip;Алззин Перевертень;Атиеш;Баззалан;Балназзар;Бес огня Скверны;Бес-осквернитель;Бесаан Бесноватый;
Бессмер'тер;Бичевательница Маннорока;Блуждающее око Килрогга;Варрокс Мутное Копыто;Верек;Владыка Каззак;
Гончая Легиона;Гончая маны;Гончий мастиф;Гончий пес;Госпожа Нагмара;Д'жииви;Демон Бездны Аругала;
Демон Бездны Хукку;Демон Пустоты;Диатор Ищейка;Дикий бес из племени Исчадий Природы;Дух коня погибели;
Жуткий стражник;Зеврим Терновое Копыто;Имп Хукку;Инфернал;Кровавая прислужница Киртоноса;Ксоританский бес;
Ксоротианский конь погибели;Куксь;Лорд Злоязыкий;Лорд Хел'нурат;Опаляющий инфернал;Оскверненный инфернал;
Плут из племени Исчадий Природы;Плут из племени Тлетворных;Повелитель ужаса;Подчинитель из племени Легаши;
Пожиратель маны;Предатель из племени Исчадий Природы;Призыватель из племени Легаши;
Призыватель огня из племени Змеящегося Корня;Призыватель огня из племени Исчадий Природы;Прислужник Алззина;
Прислужник-демон Бездны;Пузиллин;Пылающая гончая Скверны;Пылающий бес;Пылающий страж Скверны;
Раб племени Атал'ай;Разбойник из племени Исчадий Природы;Разносчик чумы из племени Легаши;
Разъяренный страж Скверны;Ритуалист из племени Легаши;Сатир из племени Исчадий Природы;
Сатир из племени Тлетворных;Скверноподданный из племени Исчадий Природы;Стайный бес;Страж Скверны;Страж ужаса;
Страж-охотник Скверны;Стражник ужаса;Стражник ужаса: Командир;Стражник ужаса: Прислужник;Суккуб Хукку;
Сумасшедший демон Бездны;Сумасшедший слуга;Тенелов из племени Змеящегося Корня;
Тенелов из племени Исчадий Природы;Тенелов из племени Тлетворных;Убийца из племени Легаши;
Элитный страж Скверны;Ядовитый грелль;]],
        Giant = [[
Сторожевое древо;Аркедас;Бейл'Гор;Големагг Испепелитель;Доисторическое чудище;Древень Скверны;Иронайа;Магмус;
Нанайя;Оплавленный великан;Разрушитель из недр;Сель;Скальный разрушитель;Хранитель знаний Норганнона;]],
    },
    zhCN = {
        Demon = [[
伊莫塔尔;克索诺斯小鬼;克索诺斯恐惧战马;卡扎克;地狱卫士精英;地狱火爪牙;埃提耶什;基尔图诺斯的卫士;堕落地狱火;奥兹恩;奥兹恩的爪牙;娜玛拉小姐;小鬼;巨型血犬;巴扎兰;巴纳扎尔;恐惧守卫;恐惧战马的灵魂;恐惧魔王;
恶魔守卫;恶魔指挥官;护卫地狱犬;搜寻者迪亚索鲁斯;普希林;暴怒的地狱卫士;未知目标;末日守卫;末日守卫指挥官;毒劣魔;法力吞噬者;法力犬;游荡的基尔罗格之眼;灼热的地狱火;燃烧地狱卫士;燃烧地狱犬;燃烧小鬼;狱牢头鬼;
玛诺洛克鞭笞者;瑟雷姆·刺蹄;瓦罗克斯·暗蹄;疯狂仆从;疯狂虚空行者;维利塔恩;维雷克;耶维尔;胡库的小鬼;胡库的虚空行者;胡库的魅魔;腐化劣魔;腐根唤魔者;腐根巡影者;腐烂巡影者;腐烂欺骗者;腐烂萨特;荒野唤魔者;
荒野小鬼;荒野暗影行者;荒野欺诈者;荒野游荡者;荒野背叛者;荒野萨特;荒野魔仆;莫普斯;虚无行者;虚空行者;蜂拥的小鬼;血犬;赫尔努拉斯;阿塔莱奴隶;阿鲁高的虚空行者;雷加斯杀戮者;]],
        Giant = [[
守护古树;兰斯利德;原始巨兽;娜娜亚;峭壁击碎者;焚化者古雷曼格;熔核巨人;熔核摧毁者;玛格姆斯;艾隆纳亚;诺甘农的看门人;贝尔加;邪能古树;阿扎达斯;]],
    },
    zhTW = {
        Demon = [[
『小鬼禁錮者』鬼潘;『狂野變形者』奧茲恩;『追尋者』迪亞索魯斯;伊莫塔爾;克索諾斯小鬼;克索諾斯恐懼戰馬;卡札克領主;地獄火爪牙;基爾圖諾斯的衛士;墮落地獄火;奧茲恩的爪牙;娜瑪拉小姐;小鬼;巨型血犬;巴札蘭;巴納札爾;
恐懼守衛;恐懼戰馬的靈魂;恐懼領主;惡魔守衛;惡魔守衛精英;惡魔指揮官;惡魔獵犬;普希林;暴怒的惡魔守衛;末日守衛;末日守衛指揮官;末日守衛爪牙;毒劣魔;法力吞噬者;法力犬;灼熱的地獄火;燃燒小鬼;燃燒惡魔守衛;
燃燒惡魔犬;瑟雷姆·刺蹄;瑪諾洛克鞭笞者;瓦洛仕‧荒蹄;瘋狂僕從;瘋狂虛無行者;維利塔恩領主;維雷克;群聚小鬼;耶維爾;胡庫的小鬼;胡庫的虛無行者;胡庫的魅魔;腐化劣魔;腐根喚魔者;腐根巡影者;腐爛巡影者;腐爛欺詐者;
腐爛薩特;荒野喚魔者;荒野小鬼;荒野巡影者;荒野欺詐者;荒野背叛者;荒野薩特;荒野遊蕩者;荒野魔僕;莫普斯;虛空行者;血犬;護衛惡魔獵犬;赫爾努拉斯領主;遊蕩的基爾羅格之眼;阿塔萊奴隸;阿泰絲;阿魯高的虛無行者;
雷加斯殺戮者;]],
        Giant = [[
守護古樹;『焚化者』古雷曼格;原始巨獸;娜娜雅;峭壁擊碎者;熔核巨人;熔核摧毀者;瑪格姆斯;艾隆納亞;蘭斯利德;諾甘農的看門人;貝爾加;阿札達斯;魔化古樹;]],
    },
}
local function List(loc)
    if not NAMES[loc] then return nil end
    local list = {}
    for kind, names in pairs(NAMES[loc]) do
        for name in names:gmatch("[^;\r\n]+") do list[name] = kind end
    end
    return list
end
local ok, loc = pcall(GetLocale)
addon_data.track_list = List("enUS")
-- (Another language's names; the English ones stand in for those with no translation.)
addon_data.track_list_loc = ok and loc ~= "enUS" and List(loc) or nil
