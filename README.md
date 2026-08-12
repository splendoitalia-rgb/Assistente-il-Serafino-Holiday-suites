# Assistente WhatsApp — Il Serafino Holiday Suites

Bot WhatsApp che risponde agli ospiti (indicazioni, tassa di soggiorno, check-in/out, codice ingresso, ristoranti) usando Claude, con log conversazioni e pannello admin per modificare i contenuti senza toccare codice.

## 0. Cosa ti serve prima di iniziare

- Un account [Anthropic Console](https://console.anthropic.com) (per la chiave API di Claude)
- Un account [GitHub](https://github.com)
- Un account [Vercel](https://vercel.com) (login con GitHub)
- Un account [Twilio](https://twilio.com)
- Un account [Supabase](https://supabase.com)

## 1. Crea il progetto Supabase

1. Vai su supabase.com → **New project** → dagli un nome (es. "bnb-whatsapp")
2. Aspetta 1-2 minuti che si crei
3. Vai su **SQL Editor → New query**, incolla tutto il contenuto del file `supabase-schema.sql` di questo progetto, e premi **Run**. Questo crea le tabelle `settings` (contenuti del bot) e `conversations` (log messaggi)
4. Vai su **Settings → API**. Ti servono 3 valori, tienili a portata:
   - **Project URL** (es. `https://xxxxx.supabase.co`)
   - **anon public key**
   - **service_role key** (attenzione: questa è segreta, non va mai nel pannello admin pubblico, solo nel backend)

## 2. Crea gli utenti admin (tu + eventuale receptionist)

1. Su Supabase, vai su **Authentication → Users → Add user**
2. Crea il tuo utente (email + password)
3. Ripeti per ogni collaboratore che deve accedere al pannello (es. il receptionist)

## 3. Configura il pannello admin

1. Apri il file `public/admin/index.html` di questo progetto
2. Cerca le righe:
   ```
   const SUPABASE_URL = 'INSERISCI_SUPABASE_URL';
   const SUPABASE_ANON_KEY = 'INSERISCI_SUPABASE_ANON_KEY';
   ```
3. Sostituisci con i valori **Project URL** e **anon public key** presi al punto 1.4
4. Salva il file

## 4. Chiave API Anthropic

1. Vai su console.anthropic.com → **Settings → API Keys → Create Key**
2. Copiala, ti serve al prossimo passo

## 5. Deploy su Vercel

1. Crea un nuovo repository su GitHub (es. "bnb-whatsapp-bot") e carica tutti i file di questo progetto, mantenendo la struttura cartelle:
   - `api/whatsapp.js`
   - `public/admin/index.html`
   - `package.json`
   - `supabase-schema.sql`
2. Su Vercel: **Add New → Project** → seleziona il repo → Deploy
3. Vai su **Settings → Environment Variables** e aggiungi queste 3:
   - `ANTHROPIC_API_KEY` → la chiave del punto 4
   - `SUPABASE_URL` → il Project URL di Supabase
   - `SUPABASE_SERVICE_ROLE_KEY` → la service_role key di Supabase (quella segreta)
4. Vai su **Deployments**, tre puntini sull'ultimo deploy → **Redeploy** (serve per applicare le variabili)

Il tuo progetto sarà su un URL tipo `https://bnb-whatsapp-bot-xxxx.vercel.app`

- Webhook WhatsApp: `https://bnb-whatsapp-bot-xxxx.vercel.app/api/whatsapp`
- Pannello admin: `https://bnb-whatsapp-bot-xxxx.vercel.app/admin`

## 6. Collega Twilio (WhatsApp Sandbox, per iniziare)

1. Su twilio.com: **Messaging → Try it out → Send a WhatsApp message**
2. Segui le istruzioni per attivare il sandbox dal tuo WhatsApp (messaggio tipo "join parola-chiave")
3. In **Sandbox settings**, campo **"WHEN A MESSAGE COMES IN"** → incolla `https://bnb-whatsapp-bot-xxxx.vercel.app/api/whatsapp` → metodo **HTTP POST** → Save

## 7. Testa tutto

- Scrivi al numero Twilio del sandbox da WhatsApp: "come arrivo?" o "quanto costa la tassa di soggiorno?"
- Apri il pannello admin (`/admin`), fai login con le credenziali create al punto 2
- Nella tab **Conversazioni** dovresti vedere il messaggio appena scambiato
- Nella tab **Contenuti bot** puoi modificare il testo che il bot usa per rispondere — salva e riprova su WhatsApp, vedrai il cambiamento subito

## 8. Passare a un numero WhatsApp vero

Il Sandbox è solo per test (ogni utente deve fare "join" manualmente). Per la produzione:
- Richiedi un **numero WhatsApp Business verificato** su Twilio (serve verifica del business, alcuni giorni), oppure
- Valuta **Meta Cloud API diretta** (gratuita fino a una soglia mensile) — lo impostiamo quando sei a questo punto

Il webhook da collegare resta lo stesso URL.

## Sicurezza — cose importanti da sapere

- Il **codice del tastierino** è scritto nel prompt del bot: chiunque scriva al bot con un messaggio plausibile potrebbe ottenerlo. Se questo ti preoccupa, togli il codice dal testo e continua a darlo tu manualmente ai veri ospiti.
- La **service_role key** di Supabase (quella del backend) non va mai messa nel pannello admin o in codice pubblico: dà accesso completo al database bypassando ogni controllo.
- Il pannello admin è protetto da login (Supabase Auth): solo chi ha un account creato da te può entrare.

## Prossimi passi (fase 2, quando sei pronto)

- **Invio documenti su WhatsApp**: aggiungere l'invio di PDF/immagini (regolamento, mappa) nelle risposte del bot
- **Alloggiati Web**: lettura automatica documento d'identità dalla foto WhatsApp → riepilogo di conferma a te → invio alla Questura tramite Web Service (richiede le credenziali WSKey specifiche, diverse dal login normale del portale)
- **iCal Airbnb/Booking**: collegare i calendari per far rispondere il bot su disponibilità reale delle camere

## Costi da considerare

- **Twilio**: pochi centesimi a messaggio dopo il sandbox
- **Anthropic API**: pochi centesimi al mese per questo volume d'uso
- **Vercel**: gratis nel piano hobby
- **Supabase**: gratis nel piano free per questo volume di dati
