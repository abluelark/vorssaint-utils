// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

/// Strings for the Ember mug feature. Same contract as the other
/// FeatureStrings structs: memberwise init with labeled arguments in
/// declaration order, one static per language, all in this file.
struct EmberMugStrings {
    let pageTitle: String
    let hubDescription: String
    let panelDescription: String
    let find: String
    let findHint: String
    let searching: String
    let connect: String
    let connecting: String
    let waiting: String
    let disconnect: String
    let forget: String
    let oneDevice: String
    let keepWarm: String
    let target: String
    let lightColor: String
    let unit: String
    let battery: String
    let charging: String
    let standby: String
    let empty: String
    let filling: String
    let notHeating: String
    let cooling: String
    let heating: String
    let atTarget: String
    let bluetoothOff: String
    let notAllowed: String
    let notFound: String
    let connectionFailed: String
    let changeRefused: String

    func label(for state: EmberMugSupport.LiquidState) -> String {
        switch state {
        case .standby: return standby
        case .empty: return empty
        case .filling: return filling
        case .cold, .warm: return notHeating
        case .cooling: return cooling
        case .heating: return heating
        case .atTarget: return atTarget
        }
    }
}

extension FeatureStrings {
    static func emberMug(_ language: AppLanguage) -> EmberMugStrings {
        switch language {
        case .enUS: return .enUS
        case .nl: return .nl
        case .ptBR: return .ptBR
        case .tr: return .tr
        case .ru: return .ru
        case .es: return .es
        case .ca: return .ca
        case .sk: return .sk
        case .cs: return .cs
        case .de: return .de
        case .fr: return .fr
        case .it: return .it
        case .ja: return .ja
        case .ko: return .ko
        case .zhHans: return .zhHans
        case .zhTW: return .zhTW
        case .zhHK: return .zhHK
        case .uk: return .uk
        }
    }
}

extension EmberMugStrings {
    static let enUS = EmberMugStrings(
        pageTitle: "Ember mug",
        hubDescription: "Connects to an Ember mug over Bluetooth to show the drink’s temperature and choose how warm it stays.",
        panelDescription: "The drink’s temperature, its target and the mug’s battery.",
        find: "Find mug",
        findHint: "Hold the button under the mug until its light blinks blue, then choose Find mug.",
        searching: "Looking for mugs nearby…",
        connect: "Connect",
        connecting: "Connecting…",
        waiting: "Waiting for the mug. It connects once it is awake and in range.",
        disconnect: "Disconnect",
        forget: "Forget this mug",
        oneDevice: "The mug talks to one device at a time, so the Ember app may not reach it while it is connected here.",
        keepWarm: "Keep warm",
        target: "Target temperature",
        lightColor: "Light color",
        unit: "Temperature unit",
        battery: "Battery",
        charging: "Charging",
        standby: "Standby",
        empty: "Empty",
        filling: "Filling",
        notHeating: "Not heating",
        cooling: "Cooling",
        heating: "Heating",
        atTarget: "At temperature",
        bluetoothOff: "Bluetooth is off.",
        notAllowed: "Vorssaint needs permission to use Bluetooth.",
        notFound: "No mug found. Bring it near the Mac and make sure its light is blinking blue.",
        connectionFailed: "Could not connect. Hold the button under the mug until its light blinks blue, then try again.",
        changeRefused: "The mug did not accept the change. If it is new, set it up once in the Ember app."
    )

    static let nl = EmberMugStrings(
        pageTitle: "Ember-mok",
        hubDescription: "Maakt via Bluetooth verbinding met een Ember-mok om de temperatuur van je drankje te tonen en te kiezen hoe warm het blijft.",
        panelDescription: "De temperatuur van het drankje, de doeltemperatuur en de batterij van de mok.",
        find: "Zoek mok",
        findHint: "Houd de knop onder de mok ingedrukt tot het lampje blauw knippert en kies dan Zoek mok.",
        searching: "Mokken in de buurt zoeken…",
        connect: "Verbind",
        connecting: "Verbinden…",
        waiting: "Wachten op de mok. De verbinding komt tot stand zodra de mok wakker en binnen bereik is.",
        disconnect: "Verbreek verbinding",
        forget: "Vergeet deze mok",
        oneDevice: "De mok praat met één apparaat tegelijk, dus de Ember-app kan de mok mogelijk niet bereiken terwijl die hier verbonden is.",
        keepWarm: "Warm houden",
        target: "Doeltemperatuur",
        lightColor: "Kleur van het lampje",
        unit: "Temperatuureenheid",
        battery: "Batterij",
        charging: "Laadt op",
        standby: "Stand-by",
        empty: "Leeg",
        filling: "Wordt gevuld",
        notHeating: "Verwarmt niet",
        cooling: "Koelt af",
        heating: "Verwarmt",
        atTarget: "Op temperatuur",
        bluetoothOff: "Bluetooth staat uit.",
        notAllowed: "Vorssaint heeft toestemming nodig om Bluetooth te gebruiken.",
        notFound: "Geen mok gevonden. Zet de mok dicht bij de Mac en controleer of het lampje blauw knippert.",
        connectionFailed: "Verbinden is niet gelukt. Houd de knop onder de mok ingedrukt tot het lampje blauw knippert en probeer het opnieuw.",
        changeRefused: "De mok heeft de wijziging niet geaccepteerd. Stel een nieuwe mok eerst één keer in met de Ember-app."
    )

    static let ptBR = EmberMugStrings(
        pageTitle: "Caneca Ember",
        hubDescription: "Conecta a uma caneca Ember por Bluetooth para mostrar a temperatura da bebida e escolher o quanto ela fica quente.",
        panelDescription: "A temperatura da bebida, a temperatura desejada e a bateria da caneca.",
        find: "Buscar caneca",
        findHint: "Segure o botão embaixo da caneca até a luz piscar em azul e escolha Buscar caneca.",
        searching: "Procurando canecas por perto…",
        connect: "Conectar",
        connecting: "Conectando…",
        waiting: "Aguardando a caneca. Ela se conecta quando estiver ativa e ao alcance.",
        disconnect: "Desconectar",
        forget: "Esquecer esta caneca",
        oneDevice: "A caneca fala com um dispositivo por vez, então o app Ember pode não alcançá-la enquanto ela estiver conectada aqui.",
        keepWarm: "Manter quente",
        target: "Temperatura desejada",
        lightColor: "Cor da luz",
        unit: "Unidade de temperatura",
        battery: "Bateria",
        charging: "Carregando",
        standby: "Em espera",
        empty: "Vazia",
        filling: "Enchendo",
        notHeating: "Sem aquecer",
        cooling: "Esfriando",
        heating: "Aquecendo",
        atTarget: "Na temperatura",
        bluetoothOff: "O Bluetooth está desligado.",
        notAllowed: "O Vorssaint precisa de permissão para usar o Bluetooth.",
        notFound: "Nenhuma caneca encontrada. Aproxime-a do Mac e confira se a luz está piscando em azul.",
        connectionFailed: "Não foi possível conectar. Segure o botão embaixo da caneca até a luz piscar em azul e tente de novo.",
        changeRefused: "A caneca não aceitou a alteração. Se ela for nova, configure-a uma vez no app Ember."
    )

    static let tr = EmberMugStrings(
        pageTitle: "Ember kupa",
        hubDescription: "İçeceğin sıcaklığını göstermek ve ne kadar sıcak kalacağını seçmek için Ember kupaya Bluetooth ile bağlanır.",
        panelDescription: "İçeceğin sıcaklığı, hedef sıcaklık ve kupanın pili.",
        find: "Kupa bul",
        findHint: "Işığı mavi yanıp sönene kadar kupanın altındaki düğmeyi basılı tut, ardından Kupa bul’u seç.",
        searching: "Yakındaki kupalar aranıyor…",
        connect: "Bağlan",
        connecting: "Bağlanıyor…",
        waiting: "Kupa bekleniyor. Uyanık ve menzilde olduğunda bağlanır.",
        disconnect: "Bağlantıyı kes",
        forget: "Bu kupayı unut",
        oneDevice: "Kupa aynı anda tek bir aygıtla konuşur; burada bağlıyken Ember uygulaması ona ulaşamayabilir.",
        keepWarm: "Sıcak tut",
        target: "Hedef sıcaklık",
        lightColor: "Işık rengi",
        unit: "Sıcaklık birimi",
        battery: "Pil",
        charging: "Şarj oluyor",
        standby: "Beklemede",
        empty: "Boş",
        filling: "Dolduruluyor",
        notHeating: "Isıtmıyor",
        cooling: "Soğuyor",
        heating: "Isınıyor",
        atTarget: "İstenen sıcaklıkta",
        bluetoothOff: "Bluetooth kapalı.",
        notAllowed: "Vorssaint’in Bluetooth’u kullanmak için izne ihtiyacı var.",
        notFound: "Kupa bulunamadı. Mac’e yaklaştır ve ışığının mavi yanıp söndüğünden emin ol.",
        connectionFailed: "Bağlanılamadı. Işığı mavi yanıp sönene kadar kupanın altındaki düğmeyi basılı tut ve yeniden dene.",
        changeRefused: "Kupa değişikliği kabul etmedi. Yeniyse önce Ember uygulamasında bir kez ayarla."
    )

    static let ru = EmberMugStrings(
        pageTitle: "Кружка Ember",
        hubDescription: "Подключается к кружке Ember по Bluetooth, показывает температуру напитка и позволяет выбрать, насколько тёплым он останется.",
        panelDescription: "Температура напитка, целевая температура и заряд кружки.",
        find: "Найти кружку",
        findHint: "Удерживайте кнопку под кружкой, пока индикатор не замигает синим, затем выберите «Найти кружку».",
        searching: "Поиск кружек поблизости…",
        connect: "Подключить",
        connecting: "Подключение…",
        waiting: "Ожидание кружки. Она подключится, когда проснётся и окажется рядом.",
        disconnect: "Отключить",
        forget: "Забыть эту кружку",
        oneDevice: "Кружка работает только с одним устройством, поэтому приложение Ember может не видеть её, пока она подключена здесь.",
        keepWarm: "Поддерживать тепло",
        target: "Целевая температура",
        lightColor: "Цвет индикатора",
        unit: "Единица температуры",
        battery: "Заряд",
        charging: "Заряжается",
        standby: "Ожидание",
        empty: "Пусто",
        filling: "Наполняется",
        notHeating: "Без подогрева",
        cooling: "Остывает",
        heating: "Нагревается",
        atTarget: "Нужная температура",
        bluetoothOff: "Bluetooth выключен.",
        notAllowed: "Vorssaint нужно разрешение на использование Bluetooth.",
        notFound: "Кружка не найдена. Поднесите её к Mac и убедитесь, что индикатор мигает синим.",
        connectionFailed: "Не удалось подключиться. Удерживайте кнопку под кружкой, пока индикатор не замигает синим, и повторите попытку.",
        changeRefused: "Кружка не приняла изменение. Если она новая, сначала настройте её в приложении Ember."
    )

    static let es = EmberMugStrings(
        pageTitle: "Taza Ember",
        hubDescription: "Se conecta a una taza Ember por Bluetooth para mostrar la temperatura de la bebida y elegir cuánto calor conserva.",
        panelDescription: "La temperatura de la bebida, la temperatura deseada y la batería de la taza.",
        find: "Buscar taza",
        findHint: "Mantén pulsado el botón de la base de la taza hasta que la luz parpadee en azul y elige Buscar taza.",
        searching: "Buscando tazas cercanas…",
        connect: "Conectar",
        connecting: "Conectando…",
        waiting: "Esperando a la taza. Se conectará cuando esté activa y al alcance.",
        disconnect: "Desconectar",
        forget: "Olvidar esta taza",
        oneDevice: "La taza se comunica con un solo dispositivo a la vez, así que la app Ember podría no encontrarla mientras esté conectada aquí.",
        keepWarm: "Mantener caliente",
        target: "Temperatura deseada",
        lightColor: "Color de la luz",
        unit: "Unidad de temperatura",
        battery: "Batería",
        charging: "Cargando",
        standby: "En espera",
        empty: "Vacía",
        filling: "Llenándose",
        notHeating: "Sin calentar",
        cooling: "Enfriando",
        heating: "Calentando",
        atTarget: "A la temperatura elegida",
        bluetoothOff: "El Bluetooth está desactivado.",
        notAllowed: "Vorssaint necesita permiso para usar Bluetooth.",
        notFound: "No se encontró ninguna taza. Acércala al Mac y comprueba que la luz parpadee en azul.",
        connectionFailed: "No se pudo conectar. Mantén pulsado el botón de la base de la taza hasta que la luz parpadee en azul e inténtalo de nuevo.",
        changeRefused: "La taza no aceptó el cambio. Si es nueva, configúrala una vez en la app Ember."
    )

    static let ca = EmberMugStrings(
        pageTitle: "Tassa Ember",
        hubDescription: "Es connecta a una tassa Ember per Bluetooth per mostrar la temperatura de la beguda i triar com de calenta es manté.",
        panelDescription: "La temperatura de la beguda, la temperatura desitjada i la bateria de la tassa.",
        find: "Cerca la tassa",
        findHint: "Mantén premut el botó de sota la tassa fins que el llum parpellegi en blau i tria Cerca la tassa.",
        searching: "S’estan cercant tasses properes…",
        connect: "Connecta",
        connecting: "S’està connectant…",
        waiting: "S’està esperant la tassa. Es connectarà quan estigui activa i a prop.",
        disconnect: "Desconnecta",
        forget: "Oblida aquesta tassa",
        oneDevice: "La tassa es comunica amb un sol dispositiu alhora, de manera que l’app Ember potser no la trobarà mentre estigui connectada aquí.",
        keepWarm: "Mantén calent",
        target: "Temperatura desitjada",
        lightColor: "Color del llum",
        unit: "Unitat de temperatura",
        battery: "Bateria",
        charging: "S’està carregant",
        standby: "En espera",
        empty: "Buida",
        filling: "S’està omplint",
        notHeating: "Sense escalfar",
        cooling: "S’està refredant",
        heating: "S’està escalfant",
        atTarget: "A la temperatura triada",
        bluetoothOff: "El Bluetooth està desactivat.",
        notAllowed: "El Vorssaint necessita permís per fer servir el Bluetooth.",
        notFound: "No s’ha trobat cap tassa. Acosta-la al Mac i comprova que el llum parpellegi en blau.",
        connectionFailed: "No s’ha pogut connectar. Mantén premut el botó de sota la tassa fins que el llum parpellegi en blau i torna-ho a provar.",
        changeRefused: "La tassa no ha acceptat el canvi. Si és nova, configura-la un cop a l’app Ember."
    )

    static let sk = EmberMugStrings(
        pageTitle: "Hrnček Ember",
        hubDescription: "Pripojí sa k hrnčeku Ember cez Bluetooth, zobrazí teplotu nápoja a umožní vybrať, aký teplý zostane.",
        panelDescription: "Teplota nápoja, cieľová teplota a batéria hrnčeka.",
        find: "Nájsť hrnček",
        findHint: "Podržte tlačidlo na spodku hrnčeka, kým kontrolka nezačne blikať namodro, a potom vyberte Nájsť hrnček.",
        searching: "Hľadajú sa hrnčeky v okolí…",
        connect: "Pripojiť",
        connecting: "Pripája sa…",
        waiting: "Čaká sa na hrnček. Pripojí sa, keď bude zapnutý a v dosahu.",
        disconnect: "Odpojiť",
        forget: "Zabudnúť tento hrnček",
        oneDevice: "Hrnček komunikuje naraz iba s jedným zariadením, takže aplikácia Ember ho nemusí nájsť, kým je pripojený tu.",
        keepWarm: "Udržiavať teplé",
        target: "Cieľová teplota",
        lightColor: "Farba kontrolky",
        unit: "Jednotka teploty",
        battery: "Batéria",
        charging: "Nabíja sa",
        standby: "Pohotovostný režim",
        empty: "Prázdny",
        filling: "Plní sa",
        notHeating: "Neohrieva",
        cooling: "Chladne",
        heating: "Ohrieva",
        atTarget: "Na zvolenej teplote",
        bluetoothOff: "Bluetooth je vypnutý.",
        notAllowed: "Vorssaint potrebuje povolenie používať Bluetooth.",
        notFound: "Nenašiel sa žiadny hrnček. Dajte ho bližšie k Macu a skontrolujte, či kontrolka bliká namodro.",
        connectionFailed: "Nepodarilo sa pripojiť. Podržte tlačidlo na spodku hrnčeka, kým kontrolka nezačne blikať namodro, a skúste to znova.",
        changeRefused: "Hrnček zmenu neprijal. Ak je nový, najprv ho raz nastavte v aplikácii Ember."
    )

    static let cs = EmberMugStrings(
        pageTitle: "Hrnek Ember",
        hubDescription: "Připojí se k hrnku Ember přes Bluetooth, zobrazí teplotu nápoje a umožní zvolit, jak teplý zůstane.",
        panelDescription: "Teplota nápoje, cílová teplota a baterie hrnku.",
        find: "Najít hrnek",
        findHint: "Podržte tlačítko na spodku hrnku, dokud kontrolka nezačne modře blikat, a pak zvolte Najít hrnek.",
        searching: "Hledají se hrnky v okolí…",
        connect: "Připojit",
        connecting: "Připojování…",
        waiting: "Čeká se na hrnek. Připojí se, jakmile bude zapnutý a v dosahu.",
        disconnect: "Odpojit",
        forget: "Zapomenout tento hrnek",
        oneDevice: "Hrnek komunikuje vždy jen s jedním zařízením, takže ho aplikace Ember nemusí najít, dokud je připojený zde.",
        keepWarm: "Udržovat teplé",
        target: "Cílová teplota",
        lightColor: "Barva kontrolky",
        unit: "Jednotka teploty",
        battery: "Baterie",
        charging: "Nabíjí se",
        standby: "Pohotovostní režim",
        empty: "Prázdný",
        filling: "Plní se",
        notHeating: "Neohřívá",
        cooling: "Chladne",
        heating: "Ohřívá",
        atTarget: "Na zvolené teplotě",
        bluetoothOff: "Bluetooth je vypnutý.",
        notAllowed: "Vorssaint potřebuje povolení používat Bluetooth.",
        notFound: "Nebyl nalezen žádný hrnek. Dejte ho blíž k Macu a zkontrolujte, že kontrolka modře bliká.",
        connectionFailed: "Připojení se nezdařilo. Podržte tlačítko na spodku hrnku, dokud kontrolka nezačne modře blikat, a zkuste to znovu.",
        changeRefused: "Hrnek změnu nepřijal. Pokud je nový, nejprve ho jednou nastavte v aplikaci Ember."
    )

    static let de = EmberMugStrings(
        pageTitle: "Ember-Tasse",
        hubDescription: "Verbindet sich per Bluetooth mit einer Ember-Tasse, zeigt die Temperatur des Getränks und legt fest, wie warm es bleibt.",
        panelDescription: "Die Temperatur des Getränks, die Zieltemperatur und der Akku der Tasse.",
        find: "Tasse suchen",
        findHint: "Halte die Taste unter der Tasse gedrückt, bis das Licht blau blinkt, und wähle dann „Tasse suchen“.",
        searching: "Tassen in der Nähe werden gesucht…",
        connect: "Verbinden",
        connecting: "Verbindung wird hergestellt…",
        waiting: "Warten auf die Tasse. Sie verbindet sich, sobald sie wach und in Reichweite ist.",
        disconnect: "Trennen",
        forget: "Diese Tasse vergessen",
        oneDevice: "Die Tasse spricht immer nur mit einem Gerät. Solange sie hier verbunden ist, erreicht die Ember-App sie eventuell nicht.",
        keepWarm: "Warm halten",
        target: "Zieltemperatur",
        lightColor: "Lichtfarbe",
        unit: "Temperatureinheit",
        battery: "Akku",
        charging: "Wird geladen",
        standby: "Standby",
        empty: "Leer",
        filling: "Wird gefüllt",
        notHeating: "Heizt nicht",
        cooling: "Kühlt ab",
        heating: "Heizt",
        atTarget: "Temperatur erreicht",
        bluetoothOff: "Bluetooth ist ausgeschaltet.",
        notAllowed: "Vorssaint benötigt die Erlaubnis, Bluetooth zu verwenden.",
        notFound: "Keine Tasse gefunden. Stell sie näher an den Mac und prüfe, ob das Licht blau blinkt.",
        connectionFailed: "Verbindung nicht möglich. Halte die Taste unter der Tasse gedrückt, bis das Licht blau blinkt, und versuche es erneut.",
        changeRefused: "Die Tasse hat die Änderung nicht angenommen. Richte eine neue Tasse zuerst einmal in der Ember-App ein."
    )

    static let fr = EmberMugStrings(
        pageTitle: "Tasse Ember",
        hubDescription: "Se connecte à une tasse Ember en Bluetooth pour afficher la température de la boisson et choisir à quel point elle reste chaude.",
        panelDescription: "La température de la boisson, la température souhaitée et la batterie de la tasse.",
        find: "Rechercher la tasse",
        findHint: "Maintenez le bouton sous la tasse jusqu’à ce que son voyant clignote en bleu, puis choisissez Rechercher la tasse.",
        searching: "Recherche de tasses à proximité…",
        connect: "Connecter",
        connecting: "Connexion…",
        waiting: "En attente de la tasse. Elle se connectera dès qu’elle sera active et à portée.",
        disconnect: "Déconnecter",
        forget: "Oublier cette tasse",
        oneDevice: "La tasse ne communique qu’avec un appareil à la fois : l’app Ember peut ne pas la trouver tant qu’elle est connectée ici.",
        keepWarm: "Garder au chaud",
        target: "Température souhaitée",
        lightColor: "Couleur du voyant",
        unit: "Unité de température",
        battery: "Batterie",
        charging: "En charge",
        standby: "En veille",
        empty: "Vide",
        filling: "Remplissage",
        notHeating: "Sans chauffe",
        cooling: "Refroidissement",
        heating: "Chauffe",
        atTarget: "À température",
        bluetoothOff: "Le Bluetooth est désactivé.",
        notAllowed: "Vorssaint a besoin de l’autorisation d’utiliser le Bluetooth.",
        notFound: "Aucune tasse trouvée. Rapprochez-la du Mac et vérifiez que son voyant clignote en bleu.",
        connectionFailed: "Connexion impossible. Maintenez le bouton sous la tasse jusqu’à ce que son voyant clignote en bleu, puis réessayez.",
        changeRefused: "La tasse n’a pas accepté la modification. Si elle est neuve, configurez-la une première fois dans l’app Ember."
    )

    static let it = EmberMugStrings(
        pageTitle: "Tazza Ember",
        hubDescription: "Si collega a una tazza Ember via Bluetooth per mostrare la temperatura della bevanda e scegliere quanto resta calda.",
        panelDescription: "La temperatura della bevanda, quella desiderata e la batteria della tazza.",
        find: "Cerca tazza",
        findHint: "Tieni premuto il pulsante sotto la tazza finché la luce non lampeggia in blu, poi scegli Cerca tazza.",
        searching: "Ricerca di tazze nelle vicinanze…",
        connect: "Connetti",
        connecting: "Connessione…",
        waiting: "In attesa della tazza. Si collegherà quando sarà attiva e a portata.",
        disconnect: "Disconnetti",
        forget: "Dimentica questa tazza",
        oneDevice: "La tazza comunica con un solo dispositivo alla volta, quindi l’app Ember potrebbe non trovarla mentre è collegata qui.",
        keepWarm: "Tieni in caldo",
        target: "Temperatura desiderata",
        lightColor: "Colore della luce",
        unit: "Unità di temperatura",
        battery: "Batteria",
        charging: "In carica",
        standby: "In standby",
        empty: "Vuota",
        filling: "In riempimento",
        notHeating: "Non riscalda",
        cooling: "Si raffredda",
        heating: "Riscalda",
        atTarget: "In temperatura",
        bluetoothOff: "Il Bluetooth è disattivato.",
        notAllowed: "Vorssaint ha bisogno del permesso di usare il Bluetooth.",
        notFound: "Nessuna tazza trovata. Avvicinala al Mac e controlla che la luce lampeggi in blu.",
        connectionFailed: "Connessione non riuscita. Tieni premuto il pulsante sotto la tazza finché la luce non lampeggia in blu, poi riprova.",
        changeRefused: "La tazza non ha accettato la modifica. Se è nuova, configurala una volta nell’app Ember."
    )

    static let ja = EmberMugStrings(
        pageTitle: "Emberマグ",
        hubDescription: "EmberマグにBluetoothで接続し、飲み物の温度を表示して、保つ温度を選べます。",
        panelDescription: "飲み物の温度、設定温度、マグのバッテリー。",
        find: "マグを探す",
        findHint: "マグの底のボタンをライトが青く点滅するまで押し続けてから、「マグを探す」を選んでください。",
        searching: "近くのマグを探しています…",
        connect: "接続",
        connecting: "接続中…",
        waiting: "マグを待っています。マグが起動して近くにあると接続します。",
        disconnect: "接続を解除",
        forget: "このマグを忘れる",
        oneDevice: "マグは一度に1台の機器としか通信しないため、ここに接続している間はEmberアプリから見つからないことがあります。",
        keepWarm: "保温",
        target: "設定温度",
        lightColor: "ライトの色",
        unit: "温度の単位",
        battery: "バッテリー",
        charging: "充電中",
        standby: "スタンバイ",
        empty: "空",
        filling: "注いでいます",
        notHeating: "加熱していません",
        cooling: "冷却中",
        heating: "加熱中",
        atTarget: "設定温度です",
        bluetoothOff: "Bluetoothがオフです。",
        notAllowed: "VorssaintにBluetoothの使用を許可する必要があります。",
        notFound: "マグが見つかりません。Macに近づけて、ライトが青く点滅しているか確認してください。",
        connectionFailed: "接続できませんでした。マグの底のボタンをライトが青く点滅するまで押し続けてから、もう一度お試しください。",
        changeRefused: "マグが変更を受け付けませんでした。新しいマグは、先にEmberアプリで一度設定してください。"
    )

    static let ko = EmberMugStrings(
        pageTitle: "Ember 머그",
        hubDescription: "Bluetooth로 Ember 머그에 연결해 음료 온도를 보여 주고 얼마나 따뜻하게 유지할지 선택합니다.",
        panelDescription: "음료 온도, 목표 온도, 머그 배터리.",
        find: "머그 찾기",
        findHint: "머그 바닥의 버튼을 표시등이 파란색으로 깜빡일 때까지 누른 다음 머그 찾기를 선택하세요.",
        searching: "주변의 머그를 찾는 중…",
        connect: "연결",
        connecting: "연결 중…",
        waiting: "머그를 기다리는 중입니다. 머그가 켜져 있고 가까이 있으면 연결됩니다.",
        disconnect: "연결 해제",
        forget: "이 머그 지우기",
        oneDevice: "머그는 한 번에 한 기기와만 통신하므로 여기에 연결된 동안 Ember 앱에서 찾지 못할 수 있습니다.",
        keepWarm: "따뜻하게 유지",
        target: "목표 온도",
        lightColor: "표시등 색상",
        unit: "온도 단위",
        battery: "배터리",
        charging: "충전 중",
        standby: "대기",
        empty: "비어 있음",
        filling: "채우는 중",
        notHeating: "가열 안 함",
        cooling: "식는 중",
        heating: "가열 중",
        atTarget: "목표 온도 도달",
        bluetoothOff: "Bluetooth가 꺼져 있습니다.",
        notAllowed: "Vorssaint가 Bluetooth를 사용하려면 권한이 필요합니다.",
        notFound: "머그를 찾지 못했습니다. Mac 가까이 두고 표시등이 파란색으로 깜빡이는지 확인하세요.",
        connectionFailed: "연결하지 못했습니다. 머그 바닥의 버튼을 표시등이 파란색으로 깜빡일 때까지 누른 다음 다시 시도하세요.",
        changeRefused: "머그가 변경을 받아들이지 않았습니다. 새 머그라면 먼저 Ember 앱에서 한 번 설정하세요."
    )

    static let zhHans = EmberMugStrings(
        pageTitle: "Ember 杯",
        hubDescription: "通过蓝牙连接 Ember 杯，显示饮品温度，并选择保温温度。",
        panelDescription: "饮品温度、目标温度和杯子的电量。",
        find: "查找杯子",
        findHint: "按住杯底按钮，直到指示灯闪烁蓝光，然后选择“查找杯子”。",
        searching: "正在查找附近的杯子…",
        connect: "连接",
        connecting: "正在连接…",
        waiting: "正在等待杯子。杯子唤醒并处于范围内时会自动连接。",
        disconnect: "断开连接",
        forget: "忘记此杯子",
        oneDevice: "杯子一次只与一台设备通信，因此在此连接期间，Ember App 可能无法找到它。",
        keepWarm: "保温",
        target: "目标温度",
        lightColor: "灯光颜色",
        unit: "温度单位",
        battery: "电池",
        charging: "正在充电",
        standby: "待机",
        empty: "空杯",
        filling: "正在倒入",
        notHeating: "未加热",
        cooling: "正在降温",
        heating: "正在加热",
        atTarget: "已达到温度",
        bluetoothOff: "蓝牙已关闭。",
        notAllowed: "Vorssaint 需要使用蓝牙的权限。",
        notFound: "未找到杯子。请将它靠近 Mac，并确认指示灯正在闪烁蓝光。",
        connectionFailed: "无法连接。请按住杯底按钮，直到指示灯闪烁蓝光，然后重试。",
        changeRefused: "杯子未接受更改。如果是新杯子，请先在 Ember App 中设置一次。"
    )

    static let zhTW = EmberMugStrings(
        pageTitle: "Ember 杯",
        hubDescription: "透過藍牙連接 Ember 杯，顯示飲品溫度，並選擇保溫溫度。",
        panelDescription: "飲品溫度、目標溫度和杯子的電量。",
        find: "尋找杯子",
        findHint: "按住杯底按鈕，直到指示燈閃爍藍光，然後選擇「尋找杯子」。",
        searching: "正在尋找附近的杯子…",
        connect: "連線",
        connecting: "正在連線…",
        waiting: "正在等待杯子。杯子喚醒並在範圍內時會自動連線。",
        disconnect: "中斷連線",
        forget: "忘記此杯子",
        oneDevice: "杯子一次只與一部裝置通訊，因此在此連線期間，Ember App 可能找不到它。",
        keepWarm: "保溫",
        target: "目標溫度",
        lightColor: "燈光顏色",
        unit: "溫度單位",
        battery: "電池",
        charging: "正在充電",
        standby: "待機",
        empty: "空杯",
        filling: "正在倒入",
        notHeating: "未加熱",
        cooling: "正在降溫",
        heating: "正在加熱",
        atTarget: "已達到溫度",
        bluetoothOff: "藍牙已關閉。",
        notAllowed: "Vorssaint 需要使用藍牙的權限。",
        notFound: "找不到杯子。請將它靠近 Mac，並確認指示燈正在閃爍藍光。",
        connectionFailed: "無法連線。請按住杯底按鈕，直到指示燈閃爍藍光，然後再試一次。",
        changeRefused: "杯子未接受更改。如果是新杯子，請先在 Ember App 中設定一次。"
    )

    static let zhHK = EmberMugStrings(
        pageTitle: "Ember 杯",
        hubDescription: "透過藍牙連接 Ember 杯，顯示飲品溫度，並選擇保溫溫度。",
        panelDescription: "飲品溫度、目標溫度和杯子的電量。",
        find: "搜尋杯子",
        findHint: "按住杯底按鈕，直到指示燈閃爍藍光，然後選擇「搜尋杯子」。",
        searching: "正在搜尋附近的杯子…",
        connect: "連接",
        connecting: "正在連接…",
        waiting: "正在等待杯子。杯子喚醒並在範圍內時會自動連接。",
        disconnect: "中斷連接",
        forget: "忘記此杯子",
        oneDevice: "杯子一次只與一部裝置通訊，因此在此連接期間，Ember App 可能找不到它。",
        keepWarm: "保溫",
        target: "目標溫度",
        lightColor: "燈光顏色",
        unit: "溫度單位",
        battery: "電池",
        charging: "正在充電",
        standby: "待機",
        empty: "空杯",
        filling: "正在倒入",
        notHeating: "未加熱",
        cooling: "正在降溫",
        heating: "正在加熱",
        atTarget: "已達到溫度",
        bluetoothOff: "藍牙已關閉。",
        notAllowed: "Vorssaint 需要使用藍牙的權限。",
        notFound: "找不到杯子。請將它靠近 Mac，並確認指示燈正在閃爍藍光。",
        connectionFailed: "無法連接。請按住杯底按鈕，直到指示燈閃爍藍光，然後再試一次。",
        changeRefused: "杯子未接受更改。如果是新杯子，請先在 Ember App 中設定一次。"
    )

    static let uk = EmberMugStrings(
        pageTitle: "Кухоль Ember",
        hubDescription: "Підключається до кухля Ember через Bluetooth, показує температуру напою та дає вибрати, наскільки теплим він залишатиметься.",
        panelDescription: "Температура напою, цільова температура та заряд кухля.",
        find: "Знайти кухоль",
        findHint: "Утримуйте кнопку під кухлем, доки індикатор не заблимає синім, а потім виберіть «Знайти кухоль».",
        searching: "Пошук кухлів поблизу…",
        connect: "Підключити",
        connecting: "Підключення…",
        waiting: "Очікування кухля. Він підключиться, щойно прокинеться й буде поруч.",
        disconnect: "Відключити",
        forget: "Забути цей кухоль",
        oneDevice: "Кухоль працює лише з одним пристроєм, тому застосунок Ember може не бачити його, доки він підключений тут.",
        keepWarm: "Підтримувати тепло",
        target: "Цільова температура",
        lightColor: "Колір індикатора",
        unit: "Одиниця температури",
        battery: "Заряд",
        charging: "Заряджається",
        standby: "Очікування",
        empty: "Порожній",
        filling: "Наповнюється",
        notHeating: "Без підігріву",
        cooling: "Охолоджується",
        heating: "Нагрівається",
        atTarget: "Потрібна температура",
        bluetoothOff: "Bluetooth вимкнено.",
        notAllowed: "Vorssaint потрібен дозвіл на використання Bluetooth.",
        notFound: "Кухоль не знайдено. Піднесіть його до Mac і переконайтеся, що індикатор блимає синім.",
        connectionFailed: "Не вдалося підключитися. Утримуйте кнопку під кухлем, доки індикатор не заблимає синім, і повторіть спробу.",
        changeRefused: "Кухоль не прийняв зміну. Якщо він новий, спершу налаштуйте його в застосунку Ember."
    )
}
