const { initializeApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');

initializeApp({
  projectId: 'zomato-new-c6aae',
});

const db = getFirestore();

async function seedLiveData() {
  console.log('🚀 Seeding live Firestore database for project: zomato-new-c6aae...');

  // 1. Seed restaurants collection
  const restaurants = [
    {
      id: 'rest-1',
      name: 'The Gourmet Bistro',
      address: '1224 Culinary Avenue, Food District',
      coverPhotoUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&w=800&q=80',
      cuisine: ['Italian', 'Fine Dining', 'Pasta'],
      isOpen: true,
      priceForTwo: '$50',
      createdAt: new Date().toISOString(),
    },
    {
      id: 'rest-2',
      name: 'Spice Junction Biryani & Curry',
      address: '100ft Road, Indiranagar, Bengaluru',
      coverPhotoUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&w=800&q=80',
      cuisine: ['Indian', 'Biryani', 'Mughlai'],
      isOpen: true,
      priceForTwo: '$30',
      createdAt: new Date().toISOString(),
    },
    {
      id: 'rest-3',
      name: 'Dragon Express Wok & Dimsum',
      address: 'MG Road, Food Street, Bengaluru',
      coverPhotoUrl: 'https://images.unsplash.com/photo-1552611052-33e04de081de?auto=format&fit=crop&w=800&q=80',
      cuisine: ['Asian', 'Chinese', 'Dimsum'],
      isOpen: true,
      priceForTwo: '$35',
      createdAt: new Date().toISOString(),
    },
  ];

  for (const rest of restaurants) {
    await db.collection('restaurants').doc(rest.id).set(rest);
    console.log(`✓ Seeded restaurant: ${rest.name} (${rest.id})`);
  }

  // 2. Seed menuItems collection
  const menuItems = [
    {
      id: 'item-1',
      restaurantId: 'rest-1',
      name: 'Truffle Pasta',
      category: 'Main Course',
      price: 28.5,
      isVeg: true,
      isAvailable: true,
    },
    {
      id: 'item-2',
      restaurantId: 'rest-1',
      name: 'Margherita Pizza',
      category: 'Main Course',
      price: 18.0,
      isVeg: true,
      isAvailable: true,
    },
    {
      id: 'item-3',
      restaurantId: 'rest-2',
      name: 'Special Chicken Dum Biryani',
      category: 'Biryani',
      price: 15.0,
      isVeg: false,
      isAvailable: true,
    },
    {
      id: 'item-4',
      restaurantId: 'rest-2',
      name: 'Paneer Tikka Biryani',
      category: 'Biryani',
      price: 14.0,
      isVeg: true,
      isAvailable: true,
    },
    {
      id: 'item-5',
      restaurantId: 'rest-3',
      name: 'Steamed Chicken Dim Sum',
      category: 'Starters',
      price: 12.5,
      isVeg: false,
      isAvailable: true,
    },
  ];

  for (const item of menuItems) {
    await db.collection('menuItems').doc(item.id).set(item);
    console.log(`✓ Seeded menuItem: ${item.name} (${item.id})`);
  }

  // 3. Seed promotions collection
  const promotions = [
    {
      id: 'promo-1',
      code: 'VIBRANT50',
      description: '$5 off on orders above $25',
      discountType: 'flat',
      value: 5,
      isActive: true,
    },
    {
      id: 'promo-2',
      code: 'WELCOME50',
      description: '50% Off up to ₹50 on first order',
      discountType: 'percentage',
      value: 50,
      isActive: true,
    },
  ];

  for (const promo of promotions) {
    await db.collection('promotions').doc(promo.id).set(promo);
    console.log(`✓ Seeded promotion: ${promo.code} (${promo.id})`);
  }

  // 4. Seed riders collection
  const riders = [
    {
      id: 'rider-1',
      name: 'Alex Thompson',
      phone: '+1 (555) 019-2831',
      rating: 4.9,
      status: 'on_delivery',
      currentOrder: 'VC-9822',
      totalDeliveries: 342,
      walletBalance: 142.8,
    },
    {
      id: 'rider-2',
      name: 'Rahul Sharma (Rider)',
      phone: '+91 9876543212',
      rating: 4.8,
      status: 'online',
      currentOrder: null,
      totalDeliveries: 156,
      walletBalance: 85.0,
    },
  ];

  for (const rider of riders) {
    await db.collection('riders').doc(rider.id).set(rider);
    console.log(`✓ Seeded rider: ${rider.name} (${rider.id})`);
  }

  // 5. Seed orders collection
  const orders = [
    {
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
      createdAt: Timestamp.fromDate(new Date('2026-08-15T22:51:49+05:30')),
      updatedAt: Timestamp.fromDate(new Date('2026-08-15T22:51:53+05:30')),
    },
    {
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
      createdAt: Timestamp.fromDate(new Date()),
      updatedAt: Timestamp.fromDate(new Date()),
    },
    {
      id: 'ORD-C-423',
      customerName: 'Rohan Mehta',
      deliveryAddress: 'MG Road, Bengaluru',
      restaurantName: 'Dragon Express Wok & Dimsum',
      restaurantId: 'rest-3',
      status: 'placed',
      grandTotal: 28.5,
      etaMins: 30,
      createdAt: Timestamp.fromDate(new Date()),
      updatedAt: Timestamp.fromDate(new Date()),
    },
  ];

  for (const order of orders) {
    await db.collection('orders').doc(order.id).set(order);
    console.log(`✓ Seeded order: ${order.id}`);
  }

  // 6. Seed users collection
  const users = [
    {
      id: 'user-1',
      name: 'Aman Gupta',
      email: 'aman.gupta@example.com',
      phone: '+919876543210',
      role: 'customer',
    },
    {
      id: 'user-2',
      name: 'The Gourmet Bistro Manager',
      email: 'manager@gourmetbistro.com',
      phone: '+919876543211',
      role: 'restaurant_owner',
    },
  ];

  for (const user of users) {
    await db.collection('users').doc(user.id).set(user);
    console.log(`✓ Seeded user: ${user.name} (${user.id})`);
  }

  console.log('\n🎉 ALL LIVE FIRESTORE COLLECTIONS & DATA SEEDED SUCCESSFULLY FOR zomato-new-c6aae!');
  process.exit(0);
}

seedLiveData().catch((err) => {
  console.error('❌ Error seeding live Firestore:', err);
  process.exit(1);
});
