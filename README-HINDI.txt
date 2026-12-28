CHAYAKRIT WEBSITE — BEGINNER GUIDE
==================================

इस ZIP में क्या है?
- index.html, style.css, app.js : आपकी वेबसाइट का design और customer features
- api/ : Razorpay payment शुरू और verify करने वाली सुरक्षित server files (इसे GitHub में जरूर upload करें)
- config.js : Supabase और Razorpay की public website settings
- supabase-schema.sql : orders table बनाने की SQL file

महत्वपूर्ण:
यह वेबसाइट demo products और demo prices के साथ है। अपने असली 20–25 products, फोटो और कीमतें app.js में PRODUCTS सूची में बदलें। अभी sample product photos इंटरनेट से आती हैं। अपनी फोटो बाद में लगाएँ।

PART A — GITHUB पर वेबसाइट डालना
1. इस ZIP को अपने कंप्यूटर में Extract All करें।
2. GitHub खोलें और New repository पर क्लिक करें।
3. Repository name रखें: chayakrit-store
4. Public या Private चुनें (आप चाहें तो Private रखें)। Create repository दबाएँ।
5. नए repository में Add file > Upload files चुनें।
6. Extract किए हुए chayakrit-store folder के अंदर की सभी चीजें (index.html, app.js, style.css, config.js, api folder, आदि) drag करके GitHub में छोड़ें। ZIP फाइल खुद upload न करें।
7. नीचे Commit changes दबाएँ।

PART B — SUPABASE DATABASE और EMAIL LOGIN
1. https://supabase.com पर जाएँ, account बनाएँ और New project बनाएँ।
2. Project बनने के बाद Project Settings > API खोलें। Project URL और anon/public key कॉपी करें।
3. GitHub repository में config.js खोलें, pencil/Edit दबाएँ और SUPABASE_URL तथा SUPABASE_ANON_KEY की जगह अपनी values डालें। Save/Commit करें।
4. Supabase में SQL Editor > New query खोलें। supabase-schema.sql की पूरी सामग्री paste करके Run करें। इससे orders और newsletter_subscribers दोनों tables बनेंगे।
5. Supabase में Authentication > URL Configuration खोलें। Site URL में आपकी Vercel website URL डालें।
6. Authentication > Providers > Email में Email provider enabled रखें। Email OTP / confirmation settings की जाँच करें। यदि OTP की जगह magic link email आए तो Email template में {{ .Token }} इस्तेमाल करके OTP template सेट करें।

PART C — VERCEL पर LIVE करना
1. https://vercel.com/dashboard खोलें। Add New > Project चुनें।
2. Import Git Repository में chayakrit-store चुनें और Import दबाएँ।
3. Framework Preset को Other रहने दें। Root Directory में ./ रहने दें।
4. Deploy दबाएँ। Deploy पूरा होने पर Vercel आपको website URL देगा।
5. config.js में सही Supabase URL और anon key commit करने के बाद Vercel अपने-आप redeploy करेगा।

PART D — RAZORPAY ONLINE PAYMENT
1. https://razorpay.com पर merchant account बनाकर KYC और website approval पूरा करें।
2. Razorpay Dashboard > Account & Settings > API Keys में Test Key ID और Test Key Secret बनाएँ। पहले Test Mode में जाँच करें।
3. Vercel Project > Settings > Environment Variables में जोड़ें:
   RAZORPAY_KEY_ID = आपका Razorpay Key ID
   RAZORPAY_KEY_SECRET = आपका Razorpay Key Secret
   SUPABASE_URL = आपका Supabase Project URL
   SUPABASE_SERVICE_ROLE_KEY = Supabase Project Settings > API में service_role key
   Production, Preview और Development में जहाँ जरूरत हो select करें।
4. config.js में RAZORPAY_KEY_ID के placeholder की जगह सिर्फ Key ID डालें। Secret कभी config.js या GitHub में न डालें। Supabase service_role key भी केवल Vercel Environment Variables में रखें, GitHub/config.js में कभी नहीं।
5. Environment variables जोड़ने के बाद Vercel Deployments में जाकर Redeploy करें।
6. Payment पूरी طرح test करने के बाद Razorpay Live keys लगाएँ। Live payment से पहले Razorpay की approval requirements पूरी करें।

COD और ONLINE दोनों checkout में उपलब्ध हैं। Checkout करने के लिए customer को पहले email account बनाकर sign in करना होगा।

PRODUCTS / PHOTO बदलना
app.js खोलें। शुरुआत में const PRODUCTS = [...] सूची है। हर product में id, name, category, price, tag और image बदलें। Image में अपनी product photo का public HTTPS URL डालें। Category केवल Earrings, Necklaces, Bracelets या Rings रखें (या filters में नया category जोड़ें)।

अभी क्या तैयार है और क्या बाकी है?
- तैयार: responsive storefront, 24 sample products, category filters, wishlist, cart, customer email OTP registration, password login, checkout form, COD, Razorpay checkout integration, order history.
- बाकी setup: अपने product photos/prices, Supabase project और SQL, Vercel deployment, Razorpay account/keys.
- यह starter version है; इसमें अभी admin dashboard, courier/shipping integration, GST invoice, stock management या automatic shipping charges नहीं हैं।

SECURITY NOTE
Razorpay secret key केवल Vercel Environment Variables में रखें। Supabase anon key browser में होना सामान्य है; database access RLS policies से सुरक्षित है। service_role key केवल Vercel Environment Variables में रखें।

PART E — ADMIN DASHBOARD (NEW)
1. Supabase में Authentication > Users खोलें। Add user / Invite user से nihalupadhyay0004@gmail.com को invite करें। उस ईमेल के inbox से invitation accept करके password set करें। यही आपका Admin account होगा।
2. Supabase SQL Editor में ऊपर दिया गया पूरा नया supabase-schema.sql Run करें। यह products table, product-images storage bucket और admin-only policies बनाएगा।
3. Vercel पर deploy होने के बाद https://YOUR-SITE-URL/admin.html खोलें। अपने admin email और password से sign in करें।
4. Add a product में नाम, price, category, Handmade/Artificial, stock, description और photo भरकर Save product करें। फोटो अधिकतम 6 MB की JPG/PNG/WebP होनी चाहिए।
5. Products सूची से Edit या Delete करें। Orders tab से order status बदलें।
6. Admin dashboard में केवल nihalupadhyay0004@gmail.com को अनुमति है। Customer account को admin access नहीं मिलेगा।

IMPORTANT NOTES
- Customer storefront Supabase products table से active products पढ़ता है। अगर database में कोई product नहीं है तो starter sample catalogue दिखेगा।
- Admin invite के बाद Supabase में email confirmation / SMTP configuration सही होनी चाहिए। OTP delivery के लिए Supabase Auth email settings और SMTP configure करें; default provider की sending limits हो सकती हैं।
- Admin dashboard products, image upload और orders status management देता है। Newsletter subscriber viewing, shipping courier integration, GST invoices और stock deduction on successful payment अभी शामिल नहीं हैं।
- Razorpay payment live करने से पहले test mode में end-to-end testing करें। Secret keys केवल Vercel Environment Variables में रखें।
