const express = require('express');
const cors = require('cors');
const admin = require('firebase-admin');

admin.initializeApp({ projectId: 'giwu-9cb21' });

const app = express();
app.use(cors());
app.use(express.json({ limit: '2mb' }));

app.get('/', (req, res) => {
  res.json({ ok: true, app: 'GIWU server' });
});

async function requireUser(req, res, next) {
  try {
    const h = req.headers.authorization || '';
    const token = h.startsWith('Bearer ') ? h.slice(7) : '';
    if (!token) return res.status(401).json({ error: 'Login required' });
    req.user = await admin.auth().verifyIdToken(token);
    next();
  } catch (e) {
    return res.status(401).json({ error: 'Invalid login' });
  }
}

app.post('/chat', requireUser, async (req, res) => {
  try {
    const message = String(req.body.message || '').trim();
    if (!message) return res.status(400).json({ error: 'Message is empty' });

    const key = process.env.GEMINI_API_KEY;
    if (!key) return res.status(500).json({ error: 'Server key missing' });

    const model = process.env.GEMINI_MODEL || 'gemini-2.5-flash';
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${key}`;

    const r = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        systemInstruction: {
          parts: [{ text: 'You are GIWU AI, a helpful, friendly assistant. Answer clearly and concisely unless user asks for detail.' }]
        },
        contents: [{ role: 'user', parts: [{ text: message }] }]
      })
    });

    const data = await r.json();
    if (!r.ok) {
      console.error(data);
      return res.status(502).json({ error: 'AI provider error' });
    }

    const reply = data.candidates?.[0]?.content?.parts?.map(p => p.text || '').join('') || 'No reply';
    res.json({ reply });
  } catch (e) {
    console.error(e);
    res.status(500).json({ error: 'Server error' });
  }
});

const port = process.env.PORT || 3000;
app.listen(port, () => console.log('GIWU server on ' + port));