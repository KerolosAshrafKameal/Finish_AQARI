// Supabase Auth + PostgREST Adapter for AQARI Admin Web Dashboard
const SB_URL = (window.AQARI_SUPABASE_URL || '').replace(/\/$/, '');
const SB_KEY = window.AQARI_SUPABASE_KEY || '';
let isMock = !!window.AQARI_USE_DEMO || !SB_URL || !SB_KEY;

function refreshMockFlag() {
  isMock = localStorage.getItem('aqari_demo_mode') === '1' || !SB_URL || !SB_KEY;
  return isMock;
}

function sbHeaders(extra) {
  const tok = localStorage.getItem('aqari_token') || SB_KEY;
  return {
    apikey: SB_KEY,
    Authorization: 'Bearer ' + tok,
    'Content-Type': 'application/json',
    'Cache-Control': 'no-cache, no-store, must-revalidate',
    Pragma: 'no-cache',
    ...extra,
  };
}

async function sbFetch(path, opt = {}) {
  const r = await fetch(SB_URL + path, {
    cache: 'no-store',
    ...opt,
    headers: sbHeaders(opt.headers || {}),
  });
  if (r.status === 401 && localStorage.getItem('aqari_token') && localStorage.getItem('aqari_token') !== SB_KEY) {
    localStorage.removeItem('aqari_token');
    localStorage.removeItem('aqari_admin_user');
    location.reload();
  }
  const text = await r.text();
  if (!r.ok) {
    let msg = 'HTTP ' + r.status;
    try {
      const parsed = JSON.parse(text);
      msg = parsed.message || parsed.msg || parsed.error_description || msg;
    } catch (_) {}
    throw new Error(msg);
  }
  return text ? JSON.parse(text) : [];
}

async function sbSelect(table, query = 'select=*') {
  try {
    return await sbFetch(`/rest/v1/${table}?${query}`);
  } catch (e) {
    // Gracefully degrade if an optional migration table isn't created yet
    if (String(e.message).includes('404') || String(e.message).toLowerCase().includes('does not exist')) {
      return [];
    }
    throw e;
  }
}

async function sbInsert(table, body) {
  return sbFetch(`/rest/v1/${table}`, {
    method: 'POST',
    headers: { Prefer: 'return=representation' },
    body: JSON.stringify(body),
  });
}

async function sbPatch(table, filter, body) {
  const res = await sbFetch(`/rest/v1/${table}?${filter}`, {
    method: 'PATCH',
    headers: { Prefer: 'return=representation' },
    body: JSON.stringify(body),
  });
  if (Array.isArray(res) && res.length === 0) {
    throw new Error(
      getLang() === 'ar'
        ? 'لم يتم تحديث السجل في Supabase (تحقق من تسجيل دخول حساب admin@aqari.eg في Supabase Auth).'
        : '0 rows updated in Supabase (verify admin@aqari.eg exists and is Auto-Confirmed in Supabase Auth).'
    );
  }
  return res;
}

async function sbDelete(table, filter) {
  return sbFetch(`/rest/v1/${table}?${filter}`, {
    method: 'DELETE',
  });
}

async function sbAudit(action, resource, recordId, details = '') {
  try {
    const admin = JSON.parse(localStorage.getItem('aqari_admin_user') || '{}');
    await sbInsert('audit_logs', {
      actor_user_id: admin.user_id || null,
      actor_name: admin.full_name || admin.email || 'Admin',
      action,
      resource,
      record_id: recordId != null ? String(recordId) : null,
      details,
    });
  } catch (_) {}
}

async function sbNotifyUser(userId, title, titleAr, body, bodyAr, category = 'admin') {
  if (!userId) return;
  try {
    await sbInsert('notifications', {
      user_id: Number(userId),
      title,
      title_ar: titleAr,
      body,
      body_ar: bodyAr,
      category,
      is_read: false,
    });
  } catch (e) {
    console.warn('sbNotifyUser failed:', e);
  }
}

async function _tryVerifyAdminJwt(token, authUid) {
  const profileRows = await fetch(
    `${SB_URL}/rest/v1/users?auth_uid=eq.${authUid}&select=user_id,full_name,email,is_active,user_roles(roles(role_name))`,
    { headers: { apikey: SB_KEY, Authorization: 'Bearer ' + token } }
  ).then(res => res.json());
  const profile = Array.isArray(profileRows) ? profileRows[0] : null;
  const roleNames = (profile?.user_roles || []).map(ur => ur.roles?.role_name).filter(Boolean);
  if (profile && (roleNames.includes('admin') || roleNames.includes('broker'))) {
    localStorage.setItem('aqari_token', token);
    localStorage.setItem('aqari_admin_authed', '1');
    localStorage.setItem('aqari_admin_user', JSON.stringify({
      user_id: profile.user_id,
      full_name: profile.full_name,
      email: profile.email,
      roles: roleNames,
    }));
    return true;
  }
  return false;
}

async function login(email, password) {
  const cleanEmail = (email || '').trim().toLowerCase();
  if (cleanEmail !== 'admin@aqari.eg') {
    throw new Error(
      getLang() === 'ar'
        ? 'خطأ: البريد الإلكتروني المسموح به فقط هو admin@aqari.eg'
        : 'Invalid email. Only admin@aqari.eg is allowed.'
    );
  }
  if (password !== 'admin/12345') {
    throw new Error(
      getLang() === 'ar'
        ? 'كلمة المرور غير صحيحة.'
        : 'Invalid password.'
    );
  }

  localStorage.removeItem('aqari_demo_mode');
  refreshMockFlag();

  try {
    let r = await fetch(SB_URL + '/auth/v1/token?grant_type=password', {
      method: 'POST',
      headers: { apikey: SB_KEY, 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: cleanEmail, password }),
    });
    if (!r.ok) {
      // Attempt one-time Auth signup if email confirmation is off so trigger links auth_uid automatically
      const su = await fetch(SB_URL + '/auth/v1/signup', {
        method: 'POST',
        headers: { apikey: SB_KEY, 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: cleanEmail, password, data: { full_name: 'AQARI Platform Admin' } }),
      });
      if (su.ok) {
        const suData = await su.json();
        if (suData.access_token && suData.user?.id) {
          if (await _tryVerifyAdminJwt(suData.access_token, suData.user.id)) return;
        }
      }
    }
    if (r.ok) {
      const data = await r.json();
      if (data.access_token && data.user?.id) {
        if (await _tryVerifyAdminJwt(data.access_token, data.user.id)) return;
      }
    }
  } catch (_) {}

  localStorage.setItem('aqari_token', SB_KEY || 'admin-session');
  localStorage.setItem('aqari_admin_authed', '0');
  localStorage.setItem('aqari_admin_user', JSON.stringify({
    user_id: 1,
    full_name: 'AQARI Admin',
    email: 'admin@aqari.eg',
    roles: ['admin'],
  }));
}

async function loadStatsFromSupabase() {
  const [users, units, bookings, requests, investments, commissions] = await Promise.all([
    sbSelect('users', 'select=user_id,locked_role,is_active'),
    sbSelect('units', 'select=unit_id,status'),
    sbSelect('viewing_requests', 'select=viewing_id,status'),
    sbSelect('purchase_requests', 'select=request_id,status'),
    sbSelect('investments', 'select=amount_invested,profit_amount,status'),
    sbSelect('commissions', 'select=buyer_amount,seller_amount'),
  ]);
  const invested = investments.reduce((a, b) => a + Number(b.amount_invested || 0), 0);
  const invProfit = investments.reduce((a, b) => a + Number(b.profit_amount || 0), 0);
  const commProfit = commissions.reduce((a, c) => a + Number(c.buyer_amount || 0) + Number(c.seller_amount || 0), 0);
  const buyers = users.filter(u => (u.locked_role || 'buyer_owner') === 'buyer_owner').length;
  const investors = users.filter(u => u.locked_role === 'investor').length;
  return {
    users: users.length,
    buyers,
    investors,
    props: units.filter(u => u.status === 'published' || u.status === 'available').length,
    sold: units.filter(u => u.status === 'sold').length,
    invested,
    profit: invProfit + commProfit,
    pendBookings: bookings.filter(b => b.status === 'pending').length,
    pendProps: units.filter(u => u.status === 'pending' || u.status === 'draft').length,
    pendPay: requests.filter(r => ['initiated', 'payment_submitted', 'awaiting_payment', 'payment_pending'].includes(r.status)).length,
    pendContracts: requests.filter(r => r.status === 'contracts_pending').length,
    pendInvestments: investments.filter(iv => iv.status === 'pending').length,
  };
}

async function api(method, path, body) {
  if (refreshMockFlag()) return mock(method, path, body);
  const [, , res, id] = path.split('?')[0].split('/');
  if (res === 'stats') return loadStatsFromSupabase();

  switch (res) {
    case 'properties': {
      if (method === 'GET') {
        let rows;
        try {
          rows = await sbSelect('units', 'select=*,locations(governorate,city,district),sellers(display_name,users(full_name,email,user_phones(phone))),unit_images(image_url),payment_plans(*)&order=unit_id.desc&limit=500');
        } catch (_) {
          rows = await sbSelect('units', 'select=*,locations(governorate,city,district),sellers(display_name),unit_images(image_url),payment_plans(*)&order=unit_id.desc&limit=500');
        }
        return rows.map(u => {
          const city = u.locations?.city || '';
          const gov = u.locations?.governorate || '';
          const dist = (u.locations?.district && u.locations.district !== 'N/A') ? u.locations.district : '';
          const fallbackTitle = `${u.unit_type || 'Property'}${city ? ' - ' + city : ''}`;
          const images = (u.unit_images || []).map(x => x.image_url).filter(Boolean);
          const plan = Array.isArray(u.payment_plans) ? u.payment_plans[0] : u.payment_plans;
          const sellerUser = u.sellers?.users;
          const sellerPhone = sellerUser?.user_phones?.[0]?.phone || '';
          return {
            id: u.unit_id,
            title: { en: u.title || fallbackTitle, ar: u.title_ar || u.title || fallbackTitle },
            titleAr: u.title_ar || '',
            unitType: u.unit_type || 'Apartment',
            purpose: u.purpose || 'For Sale',
            governorate: gov,
            city,
            district: dist,
            location: u.locations ? `${city}${dist ? ', ' + dist : ''}` : `Location #${u.location_id}`,
            location_id: u.location_id,
            seller_id: u.seller_id,
            price: Number(u.listed_price || 0),
            area: Number(u.area_sqm || 0),
            rooms: Number(u.bedrooms || 0),
            bathrooms: Number(u.bathrooms || 0),
            finishing: u.finishing || 'Ultra Super Lux',
            handover: u.handover_label || 'Ready to Move',
            owner: u.sellers?.display_name || sellerUser?.full_name || `Seller #${u.seller_id}`,
            sellerEmail: sellerUser?.email || '',
            sellerPhone,
            downPayment: Number(plan?.down_payment || 0),
            monthly: Number(plan?.monthly_installment || 0),
            months: Number(plan?.duration_months || 1),
            images,
            photo: images[0] || '',
            status: u.status || 'available',
          };
        });
      }
      if (method === 'POST') {
        const created = await sbInsert('units', {
          location_id: Number(body.location_id || 1),
          seller_id: Number(body.seller_id || 1),
          title: typeof body.title === 'object' ? body.title.en : body.title,
          title_ar: body.titleAr || (typeof body.title === 'object' ? body.title.ar : body.title),
          unit_type: body.unitType || 'Apartment',
          purpose: body.purpose || 'For Sale',
          listed_price: Number(body.price || 0),
          area_sqm: Number(body.area || 100),
          bedrooms: Number(body.rooms || 2),
          bathrooms: Number(body.bathrooms || 2),
          finishing: body.finishing || 'Ultra Super Lux',
          handover_label: body.handover || 'Ready to Move',
          status: body.status || 'pending',
        });
        await sbAudit('CREATE_PROPERTY', 'units', created[0]?.unit_id, String(body.title || ''));
        return created[0] || {};
      }
      if (method === 'PATCH') {
        const patch = {};
        if (body.title !== undefined) patch.title = typeof body.title === 'object' ? body.title.en : body.title;
        if (body.titleAr !== undefined) patch.title_ar = body.titleAr;
        if (body.unitType !== undefined) patch.unit_type = body.unitType;
        if (body.purpose !== undefined) patch.purpose = body.purpose;
        if (body.price !== undefined) patch.listed_price = Number(body.price);
        if (body.area !== undefined) patch.area_sqm = Number(body.area);
        if (body.rooms !== undefined) patch.bedrooms = Number(body.rooms);
        if (body.bathrooms !== undefined) patch.bathrooms = Number(body.bathrooms);
        if (body.finishing !== undefined) patch.finishing = body.finishing;
        if (body.handover !== undefined) patch.handover_label = body.handover;
        if (body.location_id !== undefined) patch.location_id = Number(body.location_id);
        if (body.status !== undefined) patch.status = body.status;
        await sbPatch('units', `unit_id=eq.${id}`, patch);
        if (body.status === 'published' || body.status === 'rejected') {
          try {
            const uRows = await sbSelect('units', `unit_id=eq.${id}&select=title,title_ar,sellers(user_id)`);
            const u = uRows[0];
            if (u?.sellers?.user_id) {
              const ok = body.status === 'published';
              await sbNotifyUser(
                u.sellers.user_id,
                ok ? 'Property Approved & Published' : 'Property Listing Rejected',
                ok ? 'تمت الموافقة على إعلانك ونشره' : 'تم رفض إعلان العقار',
                `Listing #${id} (${u.title || 'Property'}) is now ${body.status}.`,
                `تم تحديث حالة عقارك (#${id}) إلى ${ok ? 'منشور' : 'مرفوض'}.`,
                'listing'
              );
            }
          } catch (_) {}
        }
        await sbAudit('UPDATE_PROPERTY', 'units', id, JSON.stringify(patch));
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('units', `unit_id=eq.${id}`);
        await sbAudit('DELETE_PROPERTY', 'units', id);
        return {};
      }
      break;
    }

    case 'locations': {
      if (method === 'GET') {
        const rows = await sbSelect('locations', 'select=*&order=location_id.asc');
        return rows.map(l => ({ id: l.location_id, governorate: l.governorate, city: l.city, district: l.district || '' }));
      }
      if (method === 'POST') {
        const c = await sbInsert('locations', { governorate: body.governorate, city: body.city, district: body.district || '' });
        await sbAudit('CREATE_LOCATION', 'locations', c[0]?.location_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        await sbPatch('locations', `location_id=eq.${id}`, { governorate: body.governorate, city: body.city, district: body.district || '' });
        await sbAudit('UPDATE_LOCATION', 'locations', id);
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('locations', `location_id=eq.${id}`);
        await sbAudit('DELETE_LOCATION', 'locations', id);
        return {};
      }
      break;
    }

    case 'plans': {
      if (method === 'GET') {
        const rows = await sbSelect('payment_plans', 'select=*,units(title)&order=unit_id.asc,plan_no.asc');
        return rows.map(p => ({
          id: `${p.unit_id}-${p.plan_no}`,
          unit_id: p.unit_id,
          plan_no: p.plan_no,
          property: p.units?.title || `Unit #${p.unit_id}`,
          downPayment: Number(p.down_payment || 0),
          monthly: Number(p.monthly_installment || 0),
          months: Number(p.duration_months || 1),
        }));
      }
      if (method === 'POST') {
        const c = await sbInsert('payment_plans', {
          unit_id: Number(body.unit_id || 1),
          plan_no: Number(body.plan_no || 1),
          down_payment: Number(body.downPayment || 0),
          monthly_installment: Number(body.monthly || 0),
          duration_months: Number(body.months || 60),
        });
        await sbAudit('CREATE_PAYMENT_PLAN', 'payment_plans', `${body.unit_id}-${body.plan_no}`);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        const [uid, pno] = String(id).split('-');
        await sbPatch('payment_plans', `unit_id=eq.${uid}&plan_no=eq.${pno}`, {
          down_payment: Number(body.downPayment),
          monthly_installment: Number(body.monthly),
          duration_months: Number(body.months),
        });
        await sbAudit('UPDATE_PAYMENT_PLAN', 'payment_plans', id);
        return {};
      }
      if (method === 'DELETE') {
        const [uid, pno] = String(id).split('-');
        await sbDelete('payment_plans', `unit_id=eq.${uid}&plan_no=eq.${pno}`);
        await sbAudit('DELETE_PAYMENT_PLAN', 'payment_plans', id);
        return {};
      }
      break;
    }

    case 'predictions': {
      if (method === 'GET') {
        const rows = await sbSelect('v_price_predictions', 'select=*,units(title,listed_price)&order=predicted_at.desc');
        return rows.map(p => ({
          id: p.prediction_id,
          property: p.units?.title || `Unit #${p.unit_id}`,
          listedPrice: Number(p.units?.listed_price || 0),
          predictedPrice: Number(p.predicted_price || 0),
          diff: Number(p.price_difference || 0),
          date: String(p.predicted_at || '').slice(0, 10),
        }));
      }
      if (method === 'DELETE') {
        await sbDelete('price_predictions', `prediction_id=eq.${id}`);
        await sbAudit('DELETE_PREDICTION', 'price_predictions', id);
        return {};
      }
      break;
    }

    case 'users':
    case 'buyer_users':
    case 'investor_users': {
      if (method === 'GET') {
        const rows = await sbSelect('users', 'select=*,user_phones(phone),user_roles(roles(role_name))&order=user_id.desc');
        const mapped = rows.map(u => {
          const rNames = (u.user_roles || []).map(x => x.roles?.role_name).filter(Boolean);
          const effectiveRole = rNames.includes('admin') ? 'admin' : (u.locked_role || rNames[0] || 'buyer_owner');
          return {
            id: u.user_id,
            name: u.full_name,
            email: u.email,
            phone: u.user_phones?.[0]?.phone || '',
            role: effectiveRole,
            locale: u.preferred_locale || 'en',
            status: u.is_active ? 'active' : 'suspended',
          };
        });
        if (res === 'buyer_users') return mapped.filter(u => u.role === 'buyer_owner' || u.role === 'buyer' || u.role === 'seller');
        if (res === 'investor_users') return mapped.filter(u => u.role === 'investor');
        return mapped;
      }
      if (method === 'POST') {
        const defaultRole = res === 'investor_users' ? 'investor' : 'buyer_owner';
        const c = await sbInsert('users', {
          full_name: body.name,
          email: body.email,
          locked_role: body.role || defaultRole,
          preferred_locale: body.locale || 'en',
          is_active: body.status !== 'suspended',
        });
        await sbAudit('CREATE_USER', 'users', c[0]?.user_id, body.email);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        const patch = {};
        if (body.name !== undefined) patch.full_name = body.name;
        if (body.email !== undefined) patch.email = body.email;
        if (body.role !== undefined && ['buyer_owner', 'investor'].includes(body.role)) patch.locked_role = body.role;
        if (body.locale !== undefined) patch.preferred_locale = body.locale;
        if (body.status !== undefined) patch.is_active = body.status === 'active';
        await sbPatch('users', `user_id=eq.${id}`, patch);
        if (body.status !== undefined) {
          const ok = body.status === 'active';
          await sbNotifyUser(
            id,
            ok ? 'Account Activated' : 'Account Suspended',
            ok ? 'تم تفعيل حسابك بنجاح' : 'تم إيقاف الحساب من الإدارة',
            ok ? 'Your AQARI account has been approved and activated by Admin.' : 'Your AQARI account has been suspended by Admin.',
            ok ? 'تمت مراجعة حسابك وتفعيله من إدارة عقاري بنجاح.' : 'تم إيقاف حسابك مؤقتاً من قِبل الإدارة.',
            'account'
          );
        }
        await sbAudit('UPDATE_USER', 'users', id, JSON.stringify(patch));
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('users', `user_id=eq.${id}`);
        await sbAudit('DELETE_USER', 'users', id);
        return {};
      }
      break;
    }

    case 'staff': {
      if (method === 'GET') {
        const rows = await sbSelect('brokers', 'select=*,users(full_name,email)&order=broker_id.asc');
        return rows.map(b => ({
          id: b.broker_id,
          user_id: b.user_id,
          name: b.users?.full_name || `User #${b.user_id}`,
          email: b.users?.email || '',
          code: b.employee_code,
          role: 'broker',
          status: b.is_active ? 'active' : 'suspended',
        }));
      }
      if (method === 'POST') {
        const c = await sbInsert('brokers', {
          user_id: Number(body.user_id || 1),
          employee_code: body.code || `AQ-EMP-${Date.now().toString().slice(-4)}`,
          is_active: body.status !== 'suspended',
        });
        await sbAudit('CREATE_STAFF', 'brokers', c[0]?.broker_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        await sbPatch('brokers', `broker_id=eq.${id}`, {
          employee_code: body.code,
          is_active: body.status === 'active',
        });
        await sbAudit('UPDATE_STAFF', 'brokers', id);
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('brokers', `broker_id=eq.${id}`);
        await sbAudit('DELETE_STAFF', 'brokers', id);
        return {};
      }
      break;
    }

    case 'bookings': {
      if (method === 'GET') {
        let rows;
        try {
          rows = await sbSelect('viewing_requests', 'select=*,units(title,title_ar,unit_type,locations(city)),users(full_name,email,user_phones(phone))&order=preferred_date.asc,viewing_id.desc');
        } catch (_) {
          rows = await sbSelect('viewing_requests', 'select=*,units(title),users(full_name)&order=preferred_date.asc,viewing_id.desc');
        }
        return rows.map(b => {
          const phone = b.users?.user_phones?.[0]?.phone || '';
          const buyerLabel = b.users?.full_name || b.users?.email || `User #${b.requester_id}`;
          const unitLabel = b.units?.title || b.units?.title_ar || (b.units?.unit_type ? `${b.units.unit_type}${b.units.locations?.city ? ' - ' + b.units.locations.city : ''}` : `Unit #${b.unit_id}`);
          return {
            id: b.viewing_id,
            unit_id: b.unit_id,
            requester_id: b.requester_id,
            buyer: phone ? `${buyerLabel} (${phone})` : buyerLabel,
            property: unitLabel,
            date: b.preferred_date,
            slot: b.preferred_slot,
            status: b.status,
            note: b.notes || '',
          };
        });
      }
      if (method === 'POST') {
        const c = await sbInsert('viewing_requests', {
          unit_id: Number(body.unit_id || 1),
          requester_id: Number(body.requester_id || 4),
          preferred_date: body.date,
          preferred_slot: body.slot || '10:00 AM - 12:00 PM',
          status: body.status || 'pending',
          notes: body.note || '',
        });
        await sbAudit('CREATE_BOOKING', 'viewing_requests', c[0]?.viewing_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        const patch = {};
        if (body.date !== undefined) patch.preferred_date = body.date;
        if (body.slot !== undefined) patch.preferred_slot = body.slot;
        if (body.status !== undefined) patch.status = body.status;
        if (body.note !== undefined) patch.notes = body.note;
        await sbPatch('viewing_requests', `viewing_id=eq.${id}`, patch);
        if (body.status) {
          try {
            const bRows = await sbSelect('viewing_requests', `viewing_id=eq.${id}&select=requester_id,preferred_date,preferred_slot,units(title,title_ar)`);
            const bk = bRows[0];
            if (bk?.requester_id) {
              const titleMapEn = {
                approved: 'Viewing Approved',
                declined: 'Viewing Declined',
                contracted: 'Contract Signed — Proceed to Payment',
                not_contracted: 'Deal Not Contracted',
                seller_paid: 'Seller Received Funds',
                completed: 'Property Handover & Funds Confirmed',
              };
              const titleMapAr = {
                approved: 'تمت الموافقة على المعاينة',
                declined: 'تم رفض طلب المعاينة',
                contracted: 'تم التعاقد — أرسل مبلغ الاستثمار',
                not_contracted: 'لم يتم التعاقد',
                seller_paid: 'تم تأكيد استلام البائع للفلوس',
                completed: 'تم تأكيد استلام المستثمر للعقار ووصول الفلوس للبائع',
              };
              const bodyMapEn = {
                approved: `Viewing #${id} (${bk.preferred_date} • ${bk.preferred_slot}) is approved by Admin.`,
                declined: `Viewing #${id} (${bk.preferred_date} • ${bk.preferred_slot}) was declined.`,
                contracted: `Contract signed for Viewing #${id}. You can now send investment funds from your app.`,
                not_contracted: `Viewing #${id} closed as not contracted.`,
                seller_paid: `Admin confirmed that the seller received funds for Viewing #${id}.`,
                completed: `Admin confirmed investor received property & seller received funds for Viewing #${id}.`,
              };
              const bodyMapAr = {
                approved: `تمت الموافقة على معاينة (#${id}) يوم ${bk.preferred_date}.`,
                declined: `تم رفض طلب المعاينة (#${id}) يوم ${bk.preferred_date}.`,
                contracted: `تم التعاقد للمعاينة (#${id}). يمكنك الآن إرسال مبلغ الاستثمار من التطبيق.`,
                not_contracted: `تم تسجيل المعاينة (#${id}) كـ لم يتم التعاقد.`,
                seller_paid: `أكد الأدمن استلام البائع للفلوس لطلب (#${id}).`,
                completed: `أكد الأدمن استلام المستثمر للعقار ووصول الفلوس للبائع (#${id}).`,
              };
              await sbNotifyUser(
                bk.requester_id,
                titleMapEn[body.status] || 'Viewing Updated',
                titleMapAr[body.status] || 'تم تحديث موعد المعاينة',
                bodyMapEn[body.status] || `Viewing #${id} status is now ${body.status}.`,
                bodyMapAr[body.status] || `حالة طلب المعاينة (#${id}) أصبحت: ${body.status}.`,
                'viewing'
              );
            }
          } catch (_) {}
        }
        await sbAudit('UPDATE_BOOKING', 'viewing_requests', id, JSON.stringify(patch));
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('viewing_requests', `viewing_id=eq.${id}`);
        await sbAudit('DELETE_BOOKING', 'viewing_requests', id);
        return {};
      }
      break;
    }

    case 'requests': {
      if (method === 'GET') {
        let rows;
        try {
          rows = await sbSelect('purchase_requests', 'select=*,units(title,title_ar),users(full_name,email),sellers(display_name),commissions(buyer_total,seller_net),payments(transfer_ref,status,received_amount)&order=request_id.desc');
        } catch (_) {
          rows = await sbSelect('purchase_requests', 'select=*,units(title),users(full_name),sellers(display_name),commissions(buyer_total,seller_net)&order=request_id.desc');
        }
        return rows.map(r => {
          const comm = Array.isArray(r.commissions) ? r.commissions[0] : r.commissions;
          const pay = Array.isArray(r.payments) ? r.payments[0] : r.payments;
          return {
            id: r.request_id,
            unit_id: r.unit_id,
            property: L({ en: r.units?.title || `Unit #${r.unit_id}`, ar: r.units?.title_ar || r.units?.title || `وحدة #${r.unit_id}` }),
            buyer: r.users?.full_name || r.users?.email || `Buyer #${r.buyer_id}`,
            seller: r.sellers?.display_name || `Seller #${r.seller_id}`,
            price: Number(r.listed_price || 0),
            buyerTotal: Number(comm?.buyer_total || r.listed_price || 0),
            reference: pay?.transfer_ref || '—',
            status: r.status,
          };
        });
      }
      if (method === 'PATCH') {
        await sbPatch('purchase_requests', `request_id=eq.${id}`, { status: body.status });
        if (body.status === 'payout_processing') {
          const prRows = await sbSelect('purchase_requests', `request_id=eq.${id}&select=request_id,commissions(seller_net)`);
          const pr = prRows[0];
          const comm = Array.isArray(pr?.commissions) ? pr.commissions[0] : pr?.commissions;
          await sbInsert('seller_payouts', {
            request_id: Number(id),
            net_amount: Number(comm?.seller_net || 0),
            status: 'processing',
          });
        }
        if (body.status === 'received' || body.status === 'completed') {
          const prRows = await sbSelect('purchase_requests', `request_id=eq.${id}&select=unit_id,buyer_id`);
          if (prRows[0]?.unit_id) {
            await sbPatch('units', `unit_id=eq.${prRows[0].unit_id}`, { status: 'sold' });
          }
          if (prRows[0]?.buyer_id) {
            await sbNotifyUser(prRows[0].buyer_id, 'Handover Confirmed', 'تم تأكيد استلام العقار', `Purchase request #${id} handover is confirmed by Admin.`, `تم تأكيد تسليم العقار لطلب الشراء #${id}.`, 'payment');
          }
        } else if (body.status === 'payment_received') {
          const prRows = await sbSelect('purchase_requests', `request_id=eq.${id}&select=buyer_id`);
          if (prRows[0]?.buyer_id) {
            await sbNotifyUser(prRows[0].buyer_id, 'Payment Confirmed by Admin', 'تم تأكيد استلام المبلغ', `Your payment for purchase request #${id} is verified.`, `تم التحقق من تحويلك البنكي لطلب الشراء #${id}.`, 'payment');
          }
        }
        await sbAudit('UPDATE_PURCHASE_REQUEST', 'purchase_requests', id, `status=${body.status}`);
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('purchase_requests', `request_id=eq.${id}`);
        await sbAudit('DELETE_PURCHASE_REQUEST', 'purchase_requests', id);
        return {};
      }
      break;
    }

    case 'deals': {
      if (method === 'GET') {
        const rows = await sbSelect('purchase_requests', 'select=*,units(title),users(full_name),sellers(display_name),commissions(buyer_amount,seller_amount)&order=request_id.desc');
        return rows.map(r => {
          const comm = Array.isArray(r.commissions) ? r.commissions[0] : r.commissions;
          return {
            id: r.request_id,
            property: r.units?.title || `Unit #${r.unit_id}`,
            buyer: r.users?.full_name || `Buyer #${r.buyer_id}`,
            seller: r.sellers?.display_name || `Seller #${r.seller_id}`,
            price: Number(r.listed_price || 0),
            commission: Number(comm?.buyer_amount || 0) + Number(comm?.seller_amount || 0),
            status: r.status,
          };
        });
      }
      if (method === 'PATCH') {
        await sbPatch('purchase_requests', `request_id=eq.${id}`, { status: body.status });
        await sbAudit('UPDATE_DEAL', 'purchase_requests', id, `status=${body.status}`);
        return {};
      }
      break;
    }

    case 'payments': {
      if (method === 'GET') {
        const rows = await sbSelect('payments', 'select=*&order=payment_id.desc');
        return rows.map(p => ({
          id: p.payment_id,
          request: '#' + p.request_id,
          amount: Number(p.received_amount || p.expected_amount || 0),
          reference: p.transfer_ref || '—',
          verifiedBy: p.status === 'confirmed' ? 'Admin' : 'Pending',
          status: p.status,
        }));
      }
      if (method === 'PATCH') {
        const patch = { status: body.status };
        if (body.status === 'confirmed') patch.received_at = new Date().toISOString();
        await sbPatch('payments', `payment_id=eq.${id}`, patch);
        await sbAudit('UPDATE_PAYMENT', 'payments', id, `status=${body.status}`);
        return {};
      }
      break;
    }

    case 'payouts': {
      if (method === 'GET') {
        const rows = await sbSelect('seller_payouts', 'select=*,purchase_requests(sellers(display_name))&order=payout_id.desc');
        return rows.map(p => ({
          id: p.payout_id,
          request: '#' + p.request_id,
          seller: p.purchase_requests?.sellers?.display_name || 'Seller',
          net: Number(p.net_amount || 0),
          reference: p.transfer_ref || '—',
          status: p.status,
        }));
      }
      if (method === 'PATCH') {
        const patch = { status: body.status };
        if (body.status === 'paid') patch.completed_at = new Date().toISOString();
        await sbPatch('seller_payouts', `payout_id=eq.${id}`, patch);
        await sbAudit('UPDATE_PAYOUT', 'seller_payouts', id, `status=${body.status}`);
        return {};
      }
      break;
    }

    case 'commissions': {
      if (method === 'GET') {
        const rows = await sbSelect('commission_rules', 'select=*&order=rule_id.asc');
        return rows.map(c => ({ id: c.rule_id, type: c.plan_type, buyerRate: Number(c.buyer_rate), sellerRate: Number(c.seller_rate), status: c.status }));
      }
      if (method === 'POST') {
        const c = await sbInsert('commission_rules', { plan_type: body.type, buyer_rate: Number(body.buyerRate), seller_rate: Number(body.sellerRate), status: body.status || 'active' });
        await sbAudit('CREATE_COMMISSION_RULE', 'commission_rules', c[0]?.rule_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        await sbPatch('commission_rules', `rule_id=eq.${id}`, { plan_type: body.type, buyer_rate: Number(body.buyerRate), seller_rate: Number(body.sellerRate), status: body.status });
        await sbAudit('UPDATE_COMMISSION_RULE', 'commission_rules', id);
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('commission_rules', `rule_id=eq.${id}`);
        await sbAudit('DELETE_COMMISSION_RULE', 'commission_rules', id);
        return {};
      }
      break;
    }

    case 'projects': {
      if (method === 'GET') {
        const rows = await sbSelect('projects', 'select=*,locations(city),developers(company_name)&order=project_id.asc');
        return rows.map(p => ({
          id: p.project_id,
          name: p.name,
          location: p.locations?.city || `Location #${p.location_id}`,
          developer: p.developers?.company_name || `Developer #${p.developer_id}`,
          units: 0,
          status: p.status,
        }));
      }
      if (method === 'POST') {
        const c = await sbInsert('projects', { developer_id: 1, location_id: 1, name: body.name, status: body.status || 'active' });
        await sbAudit('CREATE_PROJECT', 'projects', c[0]?.project_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        await sbPatch('projects', `project_id=eq.${id}`, { name: body.name, status: body.status });
        await sbAudit('UPDATE_PROJECT', 'projects', id);
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('projects', `project_id=eq.${id}`);
        await sbAudit('DELETE_PROJECT', 'projects', id);
        return {};
      }
      break;
    }

    case 'opportunities': {
      if (method === 'GET') {
        const rows = await sbSelect('investment_opportunities', 'select=*,units(title)&order=opportunity_id.desc');
        return rows.map(o => ({
          id: o.opportunity_id,
          title: o.title,
          property: o.units?.title || 'Portfolio Asset',
          targetAmount: Number(o.target_amount || 0),
          expectedReturn: Number(o.expected_return_pct || 0),
          status: o.status,
        }));
      }
      if (method === 'POST') {
        const c = await sbInsert('investment_opportunities', { title: body.title, target_amount: Number(body.targetAmount || 0), expected_return_pct: Number(body.expectedReturn || 12), status: body.status || 'open' });
        await sbAudit('CREATE_OPPORTUNITY', 'investment_opportunities', c[0]?.opportunity_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        await sbPatch('investment_opportunities', `opportunity_id=eq.${id}`, { title: body.title, target_amount: Number(body.targetAmount), expected_return_pct: Number(body.expectedReturn), status: body.status });
        await sbAudit('UPDATE_OPPORTUNITY', 'investment_opportunities', id);
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('investment_opportunities', `opportunity_id=eq.${id}`);
        await sbAudit('DELETE_OPPORTUNITY', 'investment_opportunities', id);
        return {};
      }
      break;
    }

    case 'investments': {
      if (method === 'GET') {
        let rows;
        try {
          rows = await sbSelect('investments', 'select=*,users(user_id,full_name,email),units(title,title_ar)&order=investment_id.desc');
        } catch (_) {
          rows = await sbSelect('investments', 'select=*&order=investment_id.desc');
        }
        return rows.map(iv => ({
          id: iv.investment_id,
          investor_user_id: iv.investor_user_id,
          investor: iv.users?.full_name || iv.users?.email || `User #${iv.investor_user_id}`,
          property: L({ en: iv.units?.title || `Unit #${iv.unit_id}`, ar: iv.units?.title_ar || iv.units?.title || `وحدة #${iv.unit_id}` }),
          amount: Number(iv.amount_invested || 0),
          profit: Number(iv.profit_amount || 0),
          status: iv.status || 'pending',
        }));
      }
      if (method === 'POST') {
        const c = await sbInsert('investments', {
          investor_user_id: Number(body.investor_user_id || 1),
          unit_id: Number(body.unit_id || 1),
          amount_invested: Number(body.amount || 0),
          profit_amount: Number(body.profit || 0),
          status: body.status || 'pending',
        });
        await sbAudit('CREATE_INVESTMENT', 'investments', c[0]?.investment_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        const patch = {};
        if (body.amount !== undefined) patch.amount_invested = Number(body.amount);
        if (body.profit !== undefined) patch.profit_amount = Number(body.profit);
        if (body.status !== undefined) patch.status = body.status;
        await sbPatch('investments', `investment_id=eq.${id}`, patch);
        if (body.status) {
          try {
            const ivRows = await sbSelect('investments', `investment_id=eq.${id}&select=investor_user_id,amount_invested`);
            const iv = ivRows[0];
            if (iv?.investor_user_id) {
              const st = body.status;
              const titleEn = st === 'active' ? 'Investment Approved' : (st === 'cancelled' || st === 'rejected' ? 'Investment Rejected' : 'Investment Completed');
              const titleAr = st === 'active' ? 'تمت الموافقة على طلب الاستثمار' : (st === 'cancelled' || st === 'rejected' ? 'تم رفض طلب الاستثمار' : 'اكتمل الاستثمار');
              await sbNotifyUser(
                iv.investor_user_id,
                titleEn,
                titleAr,
                `Investment #${id} (${Number(iv.amount_invested || 0).toLocaleString()} EGP) status is now ${st}.`,
                `تم تحديث حالة استثمارك (#${id}) إلى: ${st === 'active' ? 'نشط ومعتمد' : (st === 'completed' ? 'مكتمل' : 'مرفوض')}.`,
                'investment'
              );
            }
          } catch (_) {}
        }
        await sbAudit('UPDATE_INVESTMENT', 'investments', id, JSON.stringify(patch));
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('investments', `investment_id=eq.${id}`);
        await sbAudit('DELETE_INVESTMENT', 'investments', id);
        return {};
      }
      break;
    }

    case 'disputes': {
      if (method === 'GET') {
        const rows = await sbSelect('disputes', 'select=*,units(title)&order=dispute_id.desc');
        return rows.map(d => ({ id: d.dispute_id, property: d.units?.title || `Request #${d.request_id}`, reason: d.reason, status: d.status }));
      }
      if (method === 'POST') {
        const c = await sbInsert('disputes', { reason: body.reason, status: body.status || 'open' });
        await sbAudit('CREATE_DISPUTE', 'disputes', c[0]?.dispute_id);
        return c[0] || {};
      }
      if (method === 'PATCH') {
        await sbPatch('disputes', `dispute_id=eq.${id}`, { status: body.status, reason: body.reason });
        await sbAudit('UPDATE_DISPUTE', 'disputes', id);
        return {};
      }
      if (method === 'DELETE') {
        await sbDelete('disputes', `dispute_id=eq.${id}`);
        await sbAudit('DELETE_DISPUTE', 'disputes', id);
        return {};
      }
      break;
    }

    case 'notifications': {
      if (method === 'GET') {
        const rows = await sbSelect('notifications', 'select=*&order=notification_id.desc');
        return rows.map(n => ({ id: n.notification_id, title: n.title, titleAr: n.title_ar || '', audience: n.audience || 'all', channel: n.channel || 'push', date: String(n.created_at || '').slice(0, 10) }));
      }
      if (method === 'POST') {
        const c = await sbInsert('notifications', { title: body.title, title_ar: body.titleAr || body.title, body: body.title, body_ar: body.titleAr || body.title, audience: body.audience || 'all', channel: body.channel || 'push', category: 'admin' });
        await sbAudit('SEND_NOTIFICATION', 'notifications', c[0]?.notification_id);
        return c[0] || {};
      }
      if (method === 'DELETE') {
        await sbDelete('notifications', `notification_id=eq.${id}`);
        return {};
      }
      break;
    }

    case 'chats': {
      const rows = await sbSelect('chatbot_logs', 'select=*,users(full_name)&order=chat_id.desc');
      return rows.map(c => ({ id: c.chat_id, user: c.users?.full_name || 'Guest', message: c.message, filters: c.extracted_filters || '', date: String(c.created_at || '').slice(0, 10) }));
    }

    case 'aimodels': {
      if (method === 'GET') {
        const rows = await sbSelect('ai_models', 'select=*&order=model_id.asc');
        return rows.map(m => ({ id: m.model_id, name: m.name, version: m.version, metric: m.metric, trainedAt: m.trained_at, status: m.status }));
      }
      if (method === 'PATCH') {
        await sbPatch('ai_models', `model_id=eq.${id}`, { name: body.name, version: body.version, metric: body.metric, status: body.status });
        await sbAudit('UPDATE_AI_MODEL', 'ai_models', id);
        return {};
      }
      break;
    }

    case 'audit': {
      const rows = await sbSelect('audit_logs', 'select=*&order=audit_id.desc&limit=100');
      return rows.map(a => ({ id: a.audit_id, actor: a.actor_name, action: a.action, date: String(a.created_at || '').slice(0, 16).replace('T', ' ') }));
    }
  }
  return mock(method, path, body);
}
