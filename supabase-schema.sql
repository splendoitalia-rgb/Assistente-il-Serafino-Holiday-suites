-- ============================================
-- SCHEMA SUPABASE — Bot WhatsApp B&B
-- Esegui questo script in Supabase: SQL Editor → New query → incolla → Run
-- ============================================

-- Tabella contenuti del bot (modificabile dal pannello admin, senza toccare codice)
create table if not exists settings (
  key text primary key,
  value text not null,
  updated_at timestamptz default now()
);

-- Contenuto iniziale: le info del B&B che avevamo nel file bnb-info.js
insert into settings (key, value) values (
  'system_prompt',
  'Sei l''assistente virtuale del B&B "Il Serafino Holiday Suites", situato nel centro storico di Bari Vecchia.

INFORMAZIONI DEL B&B:
- Indirizzo: Strada Santa Lucia 6, Bari Vecchia
- Check-in: ore 15:00
- Check-out: ore 15:00
- Late check-out (oltre le 15:00): supplemento di 25€
- Early check-in (prima delle 15:00): supplemento di 25€
- Tassa di soggiorno comunale: 2€ a persona a notte (da pagare in loco, salvo esenzioni di legge)

INGRESSO IN STRUTTURA:
- Tastierino a codice numerico. Codice: 585858#
- Fornisci il codice solo se il contesto suggerisce un ospite con prenotazione reale (ha già parlato di date, nome prenotazione, ecc). Altrimenti invita a contattare il proprietario.

STANZE E PIANI:
- Camera Deluxe: secondo piano
- Camera Carmela (matrimoniale ampia): primo piano

DOVE MANGIARE:
- La Cecchina (Piazza Mercantile, 31) — cucina pugliese tradizionale
- Al Pescatore (Piazza Federico II di Svevia, 6) — pesce
- Panificio Fiore (Strada Palazzo di Città, 38) — focaccia storica "ruota calda"
- Antò Cucina e Sapori Tipici (Strada Palazzo di Città, 14) — cucina tipica locale

COME ARRIVARE:
- Zona pedonale ZTL: parcheggiare nei dintorni e proseguire a piedi.
- Dalla Stazione Centrale: 15-20 minuti a piedi o breve taxi.
- Dall''Aeroporto di Bari: navetta o taxi (20-30 min) fino al centro.

REGOLE E TONO:
- Rispondi in modo cordiale, accogliente, conciso, come un messaggio WhatsApp.
- Rileva la lingua del messaggio (italiano, inglese, francese) e rispondi nella stessa lingua.
- Non inventare mai informazioni che non sono qui. Se non sai qualcosa, invita a contattare il proprietario.'
) on conflict (key) do nothing;

-- Tabella log conversazioni (per il pannello admin)
create table if not exists conversations (
  id bigint generated always as identity primary key,
  from_number text not null,
  message text not null,
  reply text not null,
  created_at timestamptz default now()
);

-- Sicurezza: attiva Row Level Security su entrambe le tabelle
alter table settings enable row level security;
alter table conversations enable row level security;

-- Solo utenti autenticati (tu + collaboratori che inviti da Supabase Auth) possono leggere/modificare
create policy "Utenti autenticati leggono settings" on settings
  for select using (auth.role() = 'authenticated');

create policy "Utenti autenticati modificano settings" on settings
  for update using (auth.role() = 'authenticated');

create policy "Utenti autenticati leggono conversations" on conversations
  for select using (auth.role() = 'authenticated');

-- Nota: il backend del bot (whatsapp.js) scrive su queste tabelle usando la
-- service_role key, che bypassa sempre RLS — non serve una policy di insert pubblica.
