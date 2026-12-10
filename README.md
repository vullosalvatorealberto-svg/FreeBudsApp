# BudsIsland — HUAWEI FreeBuds 5i per iPhone 15 (Dynamic Island)

**BudsIsland** è un'app iOS 17+ scritta in Swift e SwiftUI progettata per **iPhone 15** con **Dynamic Island**. Rileva automaticamente il collegamento audio delle tue **HUAWEI FreeBuds 5i** tramite `AVAudioSession`, mostra un popup in stile AirPods e ti permette di fissare lo stato degli auricolari nella **Dynamic Island** e sulla schermata di blocco grazie ad `ActivityKit`.

Non hai un Mac? Nessun problema: il progetto usa **XcodeGen** (`project.yml`) e una **GitHub Action** che compila automaticamente il file `BudsIsland.ipa` sui server macOS di GitHub, pronto per essere installato sul tuo iPhone tramite **Sideloadly** da Windows.

---

## Funzionalità principali

- **Rilevamento automatico Bluetooth**: monitora `AVAudioSession.routeChangeNotification` per rilevare dispositivi audio Bluetooth il cui nome contiene `FreeBuds` o `HUAWEI`.
- **Popup stile AirPods**: scheda inferiore con effetto frosted glass, animazioni spring fluide e grafica dedicata alle FreeBuds 5i.
- **Test Popup / Demo Mode**: pulsante integrato per provare il popup e la Dynamic Island in qualsiasi momento, anche quando gli auricolari non sono collegati.
- **Dynamic Island & Live Activity**: mostra icona, stato di connessione, profilo audio (`Bluetooth A2DP` / `HFP`) e volume di sistema in tutte le viste (compatta, minimale, espansa e schermata di blocco).
- **100% API pubbliche Apple**: legge profilo audio, volume di sistema e batteria dell'iPhone in modo sicuro senza API private. *(Nota: su iOS, Apple non espone tramite API pubbliche la percentuale di batteria di auricolari di terze parti come le FreeBuds; per questo l'app mostra stato audio, profilo Bluetooth, volume e batteria dell'iPhone, oltre alla simulazione completa in Demo Mode).*

---

## Anteprima veloce su Windows (prima del sideload)

Puoi controllare l'aspetto e le animazioni di **BudsIsland** direttamente sul tuo PC Windows in due modi:

1. **Anteprima istantanea nel browser (`preview.html`)**:
   - Fai **doppio clic** sul file `preview.html` nella cartella principale (`FreeBudsApp`).
   - Si aprirà subito nel tuo browser (senza installare nulla) con una cornice iPhone 15 interattiva: puoi testare il **Popup stile AirPods**, simulare la connessione delle **FreeBuds 5i**, cambiare il volume e cliccare sulla **Dynamic Island** in alto per passare tra vista *Compatta* ed *Espansa*.
2. **Screenshot reali dal Simulatore iOS su GitHub Actions (`BudsIsland-Screenshots`)**:
   - Ogni volta che viene eseguito il workflow `Build Unsigned IPA` nella scheda **Actions** di GitHub, nella sezione **Artifacts** troverai anche **`BudsIsland-Screenshots`**.
   - Scaricando ed estraendo questo pacchetto otterrai due screenshot PNG reali generati sul simulatore iPhone 15:
     - `screenshot-1-main.png`: schermata principale dell'app.
     - `screenshot-2-popup.png`: app avviata con `--demo-popup` e popup stile AirPods aperto.

---

## Guida passo-passo (da Windows, senza Mac)

### 1. Cosa ti serve prima di iniziare
1. Un **account GitHub** gratuito ([github.com](https://github.com)).
2. **Sideloadly** installato sul tuo PC Windows ([sideloadly.io](https://sideloadly.io)).
3. **iTunes** e **iCloud** installati su Windows **scaricati direttamente dal sito Apple** (versione classica `.exe`, **non** dal Microsoft Store, come richiesto da Sideloadly).
4. Un cavo USB per collegare il tuo iPhone 15 al PC.

---

### 2. Caricare questa cartella su GitHub

1. Accedi a [github.com](https://github.com) e clicca sul pulsante **`+`** in alto a destra -> **New repository**.
2. Dai un nome al repository (es. `BudsIsland`), scegli **Public** o **Private** e clicca su **Create repository**.
3. Carica tutti i file della cartella `FreeBudsApp` nel repository sul ramo `main`.

> **Attenzione se carichi dal browser:** in Windows le cartelle che iniziano con un punto come `.github` possono risultare nascoste. Assicurati che venga caricata anche la cartella `.github/workflows/build-ipa.yml`, altrimenti GitHub Actions non vedrà il flusso di compilazione!
>
> **Metodo consigliato da Windows (PowerShell nella cartella `FreeBudsApp`):**
> ```powershell
> git init -b main
> git add .
> git commit -m "Initial BudsIsland project"
> git remote add origin https://github.com/TUO_USERNAME/BudsIsland.git
> git push -u origin main
> ```
> *(Sostituisci `TUO_USERNAME` con il tuo nome utente GitHub; se non hai Git installato, puoi usare **GitHub Desktop**, che carica automaticamente anche la cartella `.github`).*

---

### 3. Compilare `BudsIsland.ipa` con GitHub Actions

1. Apri il tuo repository su GitHub e clicca sulla scheda **Actions** in alto.
2. Nel menu a sinistra seleziona **Build Unsigned IPA**.
   - Se hai appena fatto `push` su `main`, la compilazione parte già da sola.
   - Per avviarla manualmente, clicca sul pulsante **Run workflow** -> **Run workflow**.
3. Attendi circa 2–4 minuti finché accanto al run compare l'icona **verde** (completato).
4. Clicca sul nome del run completato e scorri fino in fondo alla sezione **Artifacts**.
5. Scarica **`BudsIsland-ipa`**.
6. Estrai il file `.zip` appena scaricato sul tuo PC: all'interno troverai **`BudsIsland.ipa`**.

---

### 4. Installare `BudsIsland.ipa` su iPhone 15 con Sideloadly

1. Collega l'iPhone 15 al PC tramite cavo USB. Se sullo schermo dell'iPhone appare **"Autorizzare questo computer?"**, tocca **Autorizza** e inserisci il codice dell'iPhone.
2. Apri **Sideloadly** su Windows.
3. Verifica che nel campo **iDevice** compaia il tuo iPhone 15.
4. Trascina il file **`BudsIsland.ipa`** sull'icona **IPA** di Sideloadly.
5. Inserisci il tuo **Apple ID** nel campo apposito.
   - *Consiglio con Apple ID gratuito:* apri **Advanced options** in Sideloadly e assicurati che sia attiva l'opzione di firma automatica / gestione del Bundle ID (Sideloadly adatterà automaticamente `com.user.budsisland` e l'estensione `BudsIslandWidget` al tuo Apple ID gratuito).
6. Clicca su **Start**. Se richiesto, inserisci la password del tuo Apple ID e il codice di autenticazione a due fattori.
7. Attendi il messaggio **`Done`** in Sideloadly.

---

### 5. Primo avvio e permessi su iPhone 15

1. Prima di aprire l'app, sull'iPhone vai in:
   **Impostazioni -> Generali -> VPN e gestione dispositivi**
2. Tocca il tuo **Apple ID** nella sezione *App sviluppatore* e premi **Autorizza** (e conferma).
3. Su **iOS 17**, se ti viene richiesto di abilitare la **Modalità sviluppatore**:
   - Vai in **Impostazioni -> Privacy e sicurezza -> Modalità sviluppatore**, attivala e riavvia l'iPhone seguendo le istruzioni a schermo.
4. Ora apri **BudsIsland** sull'iPhone 15:
   - Assicurati che le Live Activity siano abilitate in **Impostazioni -> BudsIsland -> Attività in tempo reale**.
   - Tocca **Test Popup / Demo Mode** per vedere subito l'animazione in stile AirPods e il pulsante **Show in Dynamic Island**.
   - Quando collegherai le tue **HUAWEI FreeBuds 5i** dal Bluetooth dell'iPhone mentre l'app è aperta o attiva in background audio, il popup si attiverà automaticamente.

> **Nota sui 7 giorni (Apple ID gratuito):** le app installate con un Apple ID gratuito scadono dopo 7 giorni. Ti basterà aprire Sideloadly (anche via Wi-Fi se abilitato) e ripetere il caricamento dello stesso `.ipa` senza perdere i dati, oppure attivare l'aggiornamento automatico di Sideloadly Daemon sul PC.

---

### 6. Popup automatico all'apertura del case (Comandi Rapidi su iPhone)

Su iOS le app di terze parti non possono aprirsi da sole dallo stato chiuso quando si collega un dispositivo Bluetooth. Con un'automazione di **Comandi Rapidi** da 30 secondi puoi fare in modo che **aprire la custodia delle HUAWEI FreeBuds 5i** apra automaticamente **BudsIsland**, mostri il popup stile AirPods con feedback aptico e attivi la Dynamic Island:

1. Apri l'app **Comandi Rapidi** (*Shortcuts*) preinstallata su iPhone 15.
2. Tocca la scheda **Automazione** in basso, poi premi **`+`** in alto a destra (o **Nuova automazione**).
3. Scorri e seleziona **Bluetooth**.
4. Alla voce **Dispositivo**, tocca **Scegli** e seleziona **HUAWEI FreeBuds 5i** (devono essere state abbinate almeno una volta all'iPhone).
5. Assicurati che sia selezionato **È connesso** e scegli **Esegui immediatamente** (così non ti chiederà conferma ogni volta). Premi **Avanti**.
6. Tocca **Nuova automazione vuota** -> **Aggiungi azione** -> cerca e seleziona **Apri app**.
7. Tocca **App** e scegli **BudsIsland**, poi premi **Fine**.

Fatto! D'ora in poi, appena apri il case delle FreeBuds 5i, iOS aprirà BudsIsland e l'app rileverà istantaneamente gli auricolari mostrando il popup e la Dynamic Island (puoi disattivare questo comportamento in qualsiasi momento dall'interruttore **Popup automatico all'apertura del case** nella schermata principale).

---

## Struttura del progetto

```text
FreeBudsApp/
├── preview.html                             # Anteprima interattiva iPhone 15 nel browser (Windows)
├── project.yml                              # Configurazione XcodeGen (App + Widget Extension)
├── Shared/
│   └── BudsAttributes.swift                 # ActivityAttributes condiviso per Dynamic Island
├── BudsIsland/
│   ├── BudsIslandApp.swift                  # Entry point SwiftUI
│   ├── Services/
│   │   └── AudioRouteManager.swift          # Monitoraggio AVAudioSession + ActivityKit + Demo Mode
│   ├── Views/
│   │   ├── ContentView.swift                # Dashboard principale & diagnostica
│   │   ├── AirPodsPopupView.swift           # Scheda popup animata stile AirPods
│   │   ├── BudsGraphicView.swift            # Grafica vettoriale FreeBuds 5i
│   │   └── SystemAudioControls.swift        # Wrapper MPVolumeView & AVRoutePickerView
│   └── Assets.xcassets/                     # AppIcon & AccentColor
├── BudsIslandWidget/
│   ├── BudsIslandWidgetBundle.swift         # WidgetBundle entry point
│   └── BudsLiveActivity.swift               # UI Dynamic Island (compact, minimal, expanded)
└── .github/
    └── workflows/
        └── build-ipa.yml                    # Workflow macOS per generare BudsIsland.ipa
```
