import crypto from 'node:crypto';
export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Method not allowed' });
  const { razorpay_order_id, razorpay_payment_id, razorpay_signature, order } = req.body || {};
  if (!razorpay_order_id || !razorpay_payment_id || !razorpay_signature || !order) return res.status(400).json({ verified: false, error: 'Missing payment or order details' });
  const secret = process.env.RAZORPAY_KEY_SECRET;
  const supabaseUrl = process.env.SUPABASE_URL;
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  const accessToken = (req.headers.authorization || '').replace(/^Bearer\\s+/i, '');
  if (!secret || !supabaseUrl || !serviceKey || !accessToken) return res.status(500).json({ verified: false, error: 'Server payment/database settings are incomplete.' });
  const expected = crypto.createHmac('sha256', secret).update(`${razorpay_order_id}|${razorpay_payment_id}`).digest('hex');
  const a = Buffer.from(expected); const b = Buffer.from(razorpay_signature);
  const verified = a.length === b.length && crypto.timingSafeEqual(a, b);
  if (!verified) return res.status(400).json({ verified: false, error: 'Payment signature is invalid.' });
  try {
    const userResponse = await fetch(`${supabaseUrl}/auth/v1/user`, { headers: { apikey: serviceKey, Authorization: `Bearer ${accessToken}` } });
    if (!userResponse.ok) return res.status(401).json({ verified: false, error: 'Please sign in again.' });
    const user = await userResponse.json();
    if (order.user_id !== user.id || !Number.isInteger(order.total) || order.total < 1) return res.status(403).json({ verified: false, error: 'Order account or amount could not be validated.' });
    const safeOrder = { user_id: user.id, customer_name: order.customer_name, phone: order.phone, email: order.email, address: order.address, city: order.city, pincode: order.pincode, items: order.items, total: order.total, payment_method: 'online', status: 'Paid', razorpay_payment_id };
    const insertResponse = await fetch(`${supabaseUrl}/rest/v1/orders`, { method: 'POST', headers: { apikey: serviceKey, Authorization: `Bearer ${serviceKey}`, 'Content-Type': 'application/json', Prefer: 'return=minimal' }, body: JSON.stringify(safeOrder) });
    if (!insertResponse.ok) return res.status(500).json({ verified: false, error: 'Payment verified, but order saving failed. Contact support with payment ID: ' + razorpay_payment_id });
    return res.status(200).json({ verified: true });
  } catch (e) { return res.status(500).json({ verified: false, error: 'Unable to save verified order.' }); }
}
