export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Method not allowed' });
  const { amount } = req.body || {};
  if (!Number.isInteger(amount) || amount < 100) return res.status(400).json({ error: 'Invalid order amount' });
  const key = process.env.RAZORPAY_KEY_ID;
  const secret = process.env.RAZORPAY_KEY_SECRET;
  if (!key || !secret) return res.status(500).json({ error: 'Razorpay is not configured on the server yet.' });
  try {
    const auth = Buffer.from(`${key}:${secret}`).toString('base64');
    const response = await fetch('https://api.razorpay.com/v1/orders', {
      method: 'POST', headers: { Authorization: `Basic ${auth}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ amount, currency: 'INR', receipt: `ck_${Date.now()}` })
    });
    const data = await response.json();
    if (!response.ok) return res.status(response.status).json({ error: data.error?.description || 'Razorpay order creation failed' });
    return res.status(200).json(data);
  } catch (e) { return res.status(500).json({ error: 'Unable to connect to payment service.' }); }
}
