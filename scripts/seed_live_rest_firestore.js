const fs = require('fs');
const path = require('path');
const https = require('https');

// Load token from firebase-tools.json
const configPath = 'C:\\Users\\ASUS\\.config\\configstore\\firebase-tools.json';
const configData = JSON.parse(fs.readFileSync(configPath, 'utf8'));
const accessToken = configData.tokens.access_token;
const projectId = 'zomato-new-c6aae';

console.log(`🔑 Authenticated as: ${configData.user.email}`);
console.log(`🚀 Seeding live Cloud Firestore project: ${projectId}\n`);

function postDocument(collection, docId, fields) {
  return new Promise((resolve, reject) => {
    const firestoreFields = {};
    for (const [key, val] of Object.entries(fields)) {
      if (typeof val === 'string') {
        firestoreFields[key] = { stringValue: val };
      } else if (typeof val === 'number') {
        if (Number.isInteger(val)) {
          firestoreFields[key] = { integerValue: val.toString() };
        } else {
          firestoreFields[key] = { doubleValue: val };
        }
      } else if (typeof val === 'boolean') {
        firestoreFields[key] = { booleanValue: val };
      } else if (Array.isArray(val)) {
        firestoreFields[key] = {
          arrayValue: {
            values: val.map((item) => ({ stringValue: item })),
          },
        };
      } else if (val === null) {
        firestoreFields[key] = { nullValue: null };
      }
    }

    const postData = JSON.stringify({ fields: firestoreFields });
    const urlPath = `/v1/projects/${projectId}/databases/(default)/documents/${collection}?documentId=${docId}`;

    const options = {
      hostname: 'firestore.googleapis.com',
      port: 443,
      path: urlPath,
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(postData),
      },
    };

    const req = https.request(options, (res) => {
      let responseBody = '';
      res.on('data', (chunk) => (responseBody += chunk));
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          console.log(`✓ Seeded ${collection}/${docId}`);
          resolve(JSON.parse(responseBody));
        } else {
          console.error(`X Failed ${collection}/${docId}:`, responseBody);
          resolve(null);
        }
      });
    });

    req.on('error', (e) => {
      console.error(`X Error ${collection}/${docId}:`, e.message);
      reject(e);
    });

    req.write(postData);
    req.end();
  });
}

async function seedAll() {
  // 1. menuItems collection (Matching user screenshot)
  await postDocument('menuItems', 'item-1', {
    id: 'item-1',
    restaurantId: 'rest-1',
    name: 'Truffle Pasta',
    category: 'Main Course',
    price: 28.5,
    isVeg: true,
    isAvailable: true,
  });

  await postDocument('menuItems', 'item-2', {
    id: 'item-2',
    restaurantId: 'rest-1',
    name: 'Margherita Pizza',
    category: 'Main Course',
    price: 18.0,
    isVeg: true,
    isAvailable: true,
  });

  await postDocument('menuItems', 'item-3', {
    id: 'item-3',
    restaurantId: 'rest-2',
    name: 'Special Chicken Dum Biryani',
    category: 'Biryani',
    price: 15.0,
    isVeg: false,
    isAvailable: true,
  });

  await postDocument('menuItems', 'item-4', {
    id: 'item-4',
    restaurantId: 'rest-2',
    name: 'Paneer Tikka Biryani',
    category: 'Biryani',
    price: 14.0,
    isVeg: true,
    isAvailable: true,
  });

  await postDocument('menuItems', 'item-5', {
    id: 'item-5',
    restaurantId: 'rest-3',
    name: 'Steamed Chicken Dim Sum',
    category: 'Starters',
    price: 12.5,
    isVeg: false,
    isAvailable: true,
  });

  // 2. orders collection (Matching user screenshot ORD-A-534)
  await postDocument('orders', 'ORD-A-534', {
    id: 'ORD-A-534',
    customerName: 'Aman Gupta',
    deliveryAddress: 'Indiranagar, Bengaluru',
    restaurantName: 'The Gourmet Bistro',
    restaurantId: 'rest-1',
    riderId: 'rider-1',
    riderName: 'Rahul Sharma (Rider)',
    status: 'delivered',
    grandTotal: 24.5,
    etaMins: 0,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  });

  await postDocument('orders', 'ORD-B-928', {
    id: 'ORD-B-928',
    customerName: 'Priya Sharma',
    deliveryAddress: 'Koramangala 5th Block, Bengaluru',
    restaurantName: 'Spice Junction Biryani & Curry',
    restaurantId: 'rest-2',
    riderId: 'rider-2',
    riderName: 'Alex Thompson',
    status: 'on_the_way',
    grandTotal: 32.0,
    etaMins: 15,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  });

  await postDocument('orders', 'ORD-C-423', {
    id: 'ORD-C-423',
    customerName: 'Rohan Mehta',
    deliveryAddress: 'MG Road, Bengaluru',
    restaurantName: 'Dragon Express Wok & Dimsum',
    restaurantId: 'rest-3',
    status: 'placed',
    grandTotal: 28.5,
    etaMins: 30,
    createdAt: new Date().toISOString(),
    updatedAt: new Date().toISOString(),
  });

  // 3. promotions collection (Matching user screenshot promo-1)
  await postDocument('promotions', 'promo-1', {
    id: 'promo-1',
    code: 'VIBRANT50',
    description: '$5 off on orders above $25',
    discountType: 'flat',
    value: 5,
    isActive: true,
  });

  await postDocument('promotions', 'promo-2', {
    id: 'promo-2',
    code: 'WELCOME50',
    description: '50% Off up to ₹50 on first order',
    discountType: 'percentage',
    value: 50,
    isActive: true,
  });

  // 4. restaurants collection (Matching user screenshot rest-1)
  await postDocument('restaurants', 'rest-1', {
    id: 'rest-1',
    name: 'The Gourmet Bistro',
    address: '1224 Culinary Avenue, Food District',
    coverPhotoUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=800&q=80',
    cuisine: ['Italian', 'Fine Dining', 'Pasta'],
    isOpen: true,
    priceForTwo: '$50',
    createdAt: new Date().toISOString(),
  });

  await postDocument('restaurants', 'rest-2', {
    id: 'rest-2',
    name: 'Spice Junction Biryani & Curry',
    address: '100ft Road, Indiranagar, Bengaluru',
    coverPhotoUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=800&q=80',
    cuisine: ['Indian', 'Biryani', 'Mughlai'],
    isOpen: true,
    priceForTwo: '$30',
    createdAt: new Date().toISOString(),
  });

  await postDocument('restaurants', 'rest-3', {
    id: 'rest-3',
    name: 'Dragon Express Wok & Dimsum',
    address: 'MG Road, Food Street, Bengaluru',
    coverPhotoUrl: 'https://images.unsplash.com/photo-1552611052-33e04de081de?auto=format&fit=crop&w=800&q=80',
    cuisine: ['Asian', 'Chinese', 'Dimsum'],
    isOpen: true,
    priceForTwo: '$35',
    createdAt: new Date().toISOString(),
  });

  // 5. riders collection (Matching user screenshot rider-1)
  await postDocument('riders', 'rider-1', {
    id: 'rider-1',
    name: 'Alex Thompson',
    phone: '+1 (555) 019-2831',
    rating: 4.9,
    status: 'on_delivery',
    currentOrder: 'VC-9822',
    totalDeliveries: 342,
    walletBalance: 142.8,
  });

  await postDocument('riders', 'rider-2', {
    id: 'rider-2',
    name: 'Rahul Sharma (Rider)',
    phone: '+91 9876543212',
    rating: 4.8,
    status: 'online',
    currentOrder: null,
    totalDeliveries: 156,
    walletBalance: 85.0,
  });

  // 6. users collection
  await postDocument('users', 'user-1', {
    id: 'user-1',
    name: 'Aman Gupta',
    email: 'aman.gupta@example.com',
    phone: '+919876543210',
    role: 'customer',
  });

  console.log('\n🎉 ALL LIVE FIRESTORE COLLECTIONS SEEDED IN GOOGLE CLOUD PROJECT: zomato-new-c6aae!');
}

seedAll().catch(console.error);
