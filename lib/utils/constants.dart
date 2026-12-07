const cloudName = 'wkc8vurn';

String productImageUrl(String slug) =>
    'https://res.cloudinary.com/$cloudName/image/upload/f_auto,q_auto,w_600/$slug';

String rupees(int n) =>
    '₹${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';

const dealerMinQty = 5;

const apiBase = 'https://califnco-admin-kappa.vercel.app';
const razorpayKeyId = 'rzp_test_U92woVnf5GKwZt';

const emailjsServiceId = 'service_6v1282j';
const emailjsTemplateId = 'template_4zs0gf5';
const emailjsPublicKey = 'aSEqh99SHKZDhuKyG';