const { createClient } = require('@supabase/supabase-js');

module.exports.config = {
  api: {
    bodyParser: true,
  },
};

module.exports = async function handler(req, res) {
  if (req.method !== 'POST') {
    res.status(405).send('Method not allowed');
    return;
  }

  const supabase = createClient(
    process.env.SUPABASE_URL,
    process.env.SUPABASE_SERVICE_ROLE_KEY
  );

  try {
    const incomingMessage = req.body.Body || '';
    const fromNumber = req.body.From || '';

    if (!incomingMessage.trim()) {
      res.status(200).send(twiml(''));
      return;
    }

    // Prende il prompt attuale del bot da Supabase (modificabile dal pannello admin)
    const { data: settingRow, error: settingsError } = await supabase
      .from('settings')
      .select('value')
      .eq('key', 'system_prompt')
      .single();

    if (settingsError || !settingRow) {
      console.error('Errore lettura settings:', settingsError);
      res.status(200).send(
        twiml('Scusa, al momento ho un problema tecnico. Contatta direttamente il proprietario.')
      );
      return;
    }

    const systemPrompt = settingRow.value;

    // Chiamata a Claude
    const claudeResponse = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': process.env.ANTHROPIC_API_KEY,
        'anthropic-version': '2023-06-01',
      },
      body: JSON.stringify({
        model: 'claude-sonnet-4-6',
        max_tokens: 500,
        system: systemPrompt,
        messages: [{ role: 'user', content: incomingMessage }],
      }),
    });

    const data = await claudeResponse.json();

    if (!claudeResponse.ok) {
      console.error('Errore Claude API:', data);
      res.status(200).send(
        twiml('Scusa, al momento ho un problema tecnico. Riprova tra poco o contatta direttamente il proprietario.')
      );
      return;
    }

    const replyText = data.content
      .filter((block) => block.type === 'text')
      .map((block) => block.text)
      .join('\n')
      .trim();

    // Logga la conversazione per il pannello admin (non blocca la risposta se fallisce)
    supabase
      .from('conversations')
      .insert({ from_number: fromNumber, message: incomingMessage, reply: replyText })
      .then(({ error }) => {
        if (error) console.error('Errore log conversazione:', error);
      });

    res.status(200).send(twiml(replyText));
  } catch (err) {
    console.error('Errore nel webhook WhatsApp:', err);
    res.status(200).send(twiml('Scusa, si è verificato un errore. Riprova tra poco.'));
  }
};

function twiml(message) {
  const escaped = message
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
  return `<?xml version="1.0" encoding="UTF-8"?><Response><Message>${escaped}</Message></Response>`;
}
