// Demo fallback data used ONLY when Demo Mode is explicitly selected.
const S = (en, ar) => ({ en, ar });
 const seed = {
 properties: [
  { id: 1, title: S('The Palm Sanctuary Signature Villa', 'فيلا ذا بالم سانكتشواري الفاخرة'), titleAr: 'فيلا ذا بالم سانكتشواري الفاخرة', unitType: 'Villa', purpose: 'For Sale', location: S('New Cairo, Golden Square', 'القاهرة الجديدة، المربع الذهبي'), price: 34500000, area: 620, rooms: 5, bathrooms: 6, finishing: 'Ultra Super Lux', handover: 'Ready to Move', owner: 'Emaar Misr', photo: 'assets/images/prop_villa_pool.jpg', images: ['assets/images/prop_villa_pool.jpg', 'assets/images/prop_villa_garden.jpg'], downPayment: 5750000, monthly: 299479, months: 96, status: 'pending' },
  { id: 2, title: S('Skyline Duplex Penthouse with Golf Views', 'بنتهاوس سكاي لاين دوبلكس بإطلالة جولف'), titleAr: 'بنتهاوس سكاي لاين دوبلكس بإطلالة جولف', unitType: 'Penthouse', purpose: 'For Sale', location: S('Sheikh Zayed, Allegria', 'الشيخ زايد، أليجريا'), price: 22800000, area: 410, rooms: 4, bathrooms: 4, finishing: 'Ultra Super Lux', handover: 'Ready to Move', owner: 'SODIC Direct', photo: 'assets/images/prop_penthouse.jpg', images: ['assets/images/prop_penthouse.jpg'], status: 'published' },
  { id: 3, title: S('Marassi Marina Waterfront Suite', 'جناح مراسي مارينا البحري'), titleAr: 'جناح مراسي مارينا البحري', unitType: 'Apartment', purpose: 'For Sale', location: S('North Coast, Marassi', 'الساحل الشمالي، مراسي'), price: 13500000, area: 142, rooms: 2, bathrooms: 2, finishing: 'Super Lux', handover: 'Ready to Move', owner: 'Karim El-Sayed', photo: 'assets/images/prop_marina_chalet.jpg', images: ['assets/images/prop_marina_chalet.jpg'], status: 'sold' }],
 locations: [
  { id: 1, governorate: 'Cairo', city: 'New Cairo', district: 'Golden Square / Mivida' },
  { id: 2, governorate: 'Giza', city: 'Sheikh Zayed', district: 'Allegria' },
  { id: 3, governorate: 'Cairo', city: 'New Administrative Capital', district: 'R7 Diplomatic Quarter' },
  { id: 4, governorate: 'Matrouh', city: 'North Coast', district: 'Sidi Abdel Rahman / Marassi' }],
 plans: [
  { id: '1-1', property: 'The Palm Sanctuary Signature Villa', downPayment: 5750000, monthly: 299479, months: 96 },
  { id: '4-1', property: 'Marassi Marina Waterfront Suite', downPayment: 2700000, monthly: 150000, months: 72 }],
 predictions: [
  { id: 1, property: 'The Palm Sanctuary Signature Villa', listedPrice: 34500000, predictedPrice: 36200000, diff: 1700000, date: '2026-12-10' },
  { id: 2, property: 'Skyline Duplex Penthouse with Golf Views', listedPrice: 22800000, predictedPrice: 23950000, diff: 1150000, date: '2026-12-10' }],
 users: [
  { id: 4, name: 'Karim El-Sayed', email: 'karim@aqari.eg', phone: '+20 100 000 0004', role: 'buyer_owner', status: 'active' },
  { id: 5, name: 'Tarek El-Masry', email: 'tarek@aqari.eg', phone: '+20 101 000 0005', role: 'investor', status: 'active' },
  { id: 6, name: 'AQARI Platform Admin', email: 'admin@aqari.eg', phone: '+20 100 000 0000', role: 'admin', status: 'active' }],
 bookings: [
  { id: 1, buyer: 'Tarek El-Masry', property: 'The Palm Sanctuary Signature Villa', date: '2026-12-18', slot: '10:00 AM - 12:00 PM', status: 'pending', note: 'Private compound inspection requested.' },
  { id: 2, buyer: 'Nourhan Adel', property: 'Skyline Duplex Penthouse with Golf Views', date: '2026-12-18', slot: '01:00 PM - 03:00 PM', status: 'approved', note: 'Need parking & roof terrace access.' }],
 investments: [
  { id: 1, investor: 'Tarek El-Masry', property: 'Marassi Marina Waterfront Suite', amount: 5000000, profit: 640000, status: 'active' }],
 deals: [
  { id: 1, property: 'Marassi Marina Waterfront Suite', buyer: 'Karim El-Sayed', seller: 'Emaar Misr', price: 13500000, commission: 607500, status: 'completed' }],
 disputes: [{ id: 1, property: 'The Palm Sanctuary Signature Villa', reason: 'Missing tax clearance', status: 'open' }],
 staff: [{ id: 1, name: 'Tarek El-Masry', email: 'tarek@aqari.eg', code: 'AQ-EMP-001', role: 'broker', status: 'active' }],
 projects:[{id:1,name:'Mivida Residences',location:'New Cairo',developer:'Emaar Misr',units:120,status:'active'}],
 opportunities:[{id:1,title:'Mivida Sanctuary Equity Share',property:'The Palm Sanctuary Signature Villa',targetAmount:34500000,expectedReturn:14.5,status:'open'}],
 requests:[{id:1,property:'Skyline Duplex Penthouse',buyer:'Karim El-Sayed',seller:'SODIC Direct',price:22800000,buyerTotal:23256000,status:'payment_submitted'},{id:2,property:'Verona Heights Residence',buyer:'Mona Zaki',seller:'Misr Italia',price:16200000,buyerTotal:16524000,status:'contracts_pending'}],
 payments:[{id:1,request:'#1',amount:23256000,reference:'REF-AQ-1-EGP',verifiedBy:'Pending',status:'submitted_verification'}],
 payouts:[{id:1,request:'#2',seller:'Misr Italia',net:15795000,reference:'',status:'processing'}],
 commissions:[{id:1,type:'Standard Resale & Owner Direct',buyerRate:2.0,sellerRate:2.5,status:'active'}],
 notifications:[{id:1,title:'Viewing Request Approved',titleAr:'تمت الموافقة على المعاينة',audience:'buyer_owner',channel:'push',date:'2026-12-10'}],
 chats:[{id:1,user:'Karim El-Sayed',message:'Apartment in New Cairo under 20M EGP',filters:'New Cairo / <20M EGP',date:'2026-12-10'}],
 aimodels:[{id:1,name:'AQARI Price Prediction (RandomForest)',version:'v1.0',metric:'best_model.pkl • R² 0.89',trainedAt:'2026-12-01',status:'active'},{id:2,name:'AQARI OpenRouter Rag Concierge',version:'v2.0',metric:'nemotron-3-ultra-550b',trainedAt:'2026-12-10',status:'active'}],
 audit: [{ id: 1, actor: 'Admin', action: 'SYNC_SCHEMA_ADMIN_AND_VIEWING_SLOTS', date: '2026-12-11 09:00' }]
};
const db = { ...seed, ...JSON.parse(localStorage.getItem('aqari_mock') || '{}') };
const save = () => localStorage.setItem('aqari_mock', JSON.stringify(db));
const log = a => { db.audit.unshift({ id: Date.now(), actor: 'Admin', action: a, date: new Date().toISOString().slice(0, 16).replace('T', ' ') }); };
function mock(method, path, body) {
  const [, , res, id] = path.split('?')[0].split('/');
  if (res === 'stats') return { users: db.users.length, buyers: db.users.filter(u => u.role === 'buyer_owner').length, investors: db.users.filter(u => u.role === 'investor').length, props: db.properties.filter(p => p.status === 'published').length, sold: db.properties.filter(p => p.status === 'sold').length,
    invested: db.investments.reduce((a, b) => a + b.amount, 0), profit: db.deals.reduce((a, b) => a + b.commission, 0) + db.investments.reduce((a, b) => a + b.profit, 0),
    pendBookings: db.bookings.filter(b => b.status === 'pending').length, pendProps: db.properties.filter(p => p.status === 'pending').length, pendPay: db.requests.filter(r => ['initiated','payment_submitted','awaiting_payment','payment_pending'].includes(r.status)).length, pendContracts: db.requests.filter(r => r.status === 'contracts_pending').length, pendInvestments: db.investments.filter(iv => iv.status === 'pending').length };
  if (res === 'buyer_users' || res === 'investor_users') {
    const roleFilter = res === 'investor_users' ? 'investor' : 'buyer_owner';
    if (method === 'GET') return db.users.filter(u => u.role === roleFilter);
    if (method === 'POST') { const r = { id: Date.now(), role: roleFilter, ...body }; db.users.push(r); save(); return r; }
    if (method === 'PATCH') { Object.assign(db.users.find(x => x.id == id), body); save(); return {}; }
    if (method === 'DELETE') { db.users = db.users.filter(x => x.id != id); save(); return {}; }
  }
  const list = db[res]; if (!list) throw new Error('404');
  if (method === 'GET') return id ? list.find(x => x.id == id) : list;
  if (method === 'POST') { const r = { id: Date.now(), ...body }; list.push(r); log(`CREATE ${res}`); save(); return r; }
  if (method === 'PATCH') { Object.assign(list.find(x => x.id == id), body); log(`UPDATE ${res} #${id}`); save(); return {}; }
  if (method === 'DELETE') { db[res] = list.filter(x => x.id != id); log(`DELETE ${res} #${id}`); save(); return {}; }
}
