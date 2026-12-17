const $ = s => document.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const FALLBACK_IMG = 'assets/images/prop_apartment.jpg';
const resolveImg = src => {
  const s = String(src || '').trim();
  if (!s) return FALLBACK_IMG;
  if (s.startsWith('http://') || s.startsWith('https://') || s.startsWith('data:image/') || s.startsWith('assets/')) return s;
  return FALLBACK_IMG;
};

// Every managed resource synchronized with Supabase + Mobile App (`aqari_app`)
const R = {
  properties: {
    icon: '🏢',
    cols: ['photo', 'title', 'unitType', 'location', 'price', 'area', 'rooms', 'owner', 'status'],
    money: ['price'],
    status: ['pending', 'draft', 'available', 'published', 'sold', 'rejected'],
    fields: [['title', 'text'], ['titleAr', 'text'], ['unitType', 'text'], ['purpose', 'text'], ['price', 'number'], ['area', 'number'], ['rooms', 'number'], ['status', 'status']],
    quick: [['approve', { status: 'published' }, ['pending', 'draft', 'rejected']], ['reject', { status: 'rejected' }, ['pending', 'draft', 'published']]]
  },
  buyer_users: {
    icon: '🛍️',
    cols: ['name', 'email', 'phone', 'role', 'status'],
    status: ['active', 'suspended'],
    fields: [['name', 'text'], ['email', 'text'], ['phone', 'text'], ['role', 'role'], ['status', 'status']],
    quick: [['activate', { status: 'active' }, ['suspended']], ['suspend', { status: 'suspended' }, ['active']]]
  },
  investor_users: {
    icon: '💼',
    cols: ['name', 'email', 'phone', 'role', 'status'],
    status: ['active', 'suspended'],
    fields: [['name', 'text'], ['email', 'text'], ['phone', 'text'], ['role', 'role'], ['status', 'status']],
    quick: [['activate', { status: 'active' }, ['suspended']], ['suspend', { status: 'suspended' }, ['active']]]
  },
  bookings: {
    icon: '📅',
    cols: ['buyer', 'property', 'date', 'slot', 'status', 'note'],
    status: ['pending', 'approved', 'contracted', 'not_contracted', 'payment_submitted', 'seller_paid', 'rescheduled', 'declined', 'completed', 'cancelled'],
    fields: [['date', 'text'], ['slot', 'text'], ['status', 'status'], ['note', 'text']],
    quick: [
      ['approve', { status: 'approved' }, ['pending', 'rescheduled']],
      ['reject', { status: 'declined' }, ['pending', 'approved', 'rescheduled']],
      ['contractSigned', { status: 'contracted' }, ['approved']],
      ['notContracted', { status: 'not_contracted' }, ['approved']],
      ['confirmSellerPaid', { status: 'seller_paid' }, ['contracted', 'payment_submitted']],
      ['confirmInvestorHandover', { status: 'completed' }, ['seller_paid']]
    ]
  },
  requests: {
    icon: '📝',
    cols: ['property', 'buyer', 'seller', 'price', 'buyerTotal', 'reference', 'status'],
    money: ['price', 'buyerTotal'],
    status: ['initiated', 'payment_submitted', 'awaiting_payment', 'payment_pending', 'payment_received', 'contracts_pending', 'payout_processing', 'seller_paid', 'handover_pending', 'received', 'completed', 'disputed', 'cancelled'],
    fields: [['status', 'status']],
    quick: [
      ['verifyPay', { status: 'payment_received' }, ['initiated', 'payment_submitted', 'awaiting_payment', 'payment_pending']],
      ['arrangeContracts', { status: 'contracts_pending' }, ['payment_received']],
      ['confirmContracts', { status: 'payout_processing' }, ['contracts_pending']],
      ['markPaid', { status: 'seller_paid' }, ['payout_processing']],
      ['handoverBtn', { status: 'received' }, ['seller_paid', 'handover_pending']],
      ['dispute', { status: 'disputed' }, ['initiated', 'payment_submitted', 'awaiting_payment', 'payment_pending', 'payment_received', 'contracts_pending', 'payout_processing']],
      ['cancel', { status: 'cancelled' }, ['initiated', 'awaiting_payment', 'payment_pending']]
    ]
  },
  investments: {
    icon: '📈',
    cols: ['investor', 'property', 'amount', 'profit', 'status'],
    money: ['amount', 'profit'],
    status: ['pending', 'active', 'completed', 'cancelled'],
    fields: [['amount', 'number'], ['profit', 'number'], ['status', 'status']],
    quick: [
      ['approve', { status: 'active' }, ['pending', 'cancelled']],
      ['reject', { status: 'cancelled' }, ['pending', 'active']],
      ['complete', { status: 'completed' }, ['active']]
    ]
  },
  opportunities: {
    icon: '🏛️',
    cols: ['title', 'property', 'targetAmount', 'expectedReturn', 'status'],
    money: ['targetAmount'],
    status: ['open', 'funded', 'closed'],
    fields: [['title', 'text'], ['targetAmount', 'number'], ['expectedReturn', 'number'], ['status', 'status']],
    quick: [['approve', { status: 'open' }, ['closed']], ['reject', { status: 'closed' }, ['open']]]
  },
  notifications: { icon: '🔔', cols: ['title', 'audience', 'channel', 'date'], fields: [['title', 'text'], ['titleAr', 'text'], ['audience', 'role'], ['channel', 'text']] }
};

const GH = ['reject', 'notContracted', 'cancel', 'dispute', 'suspend'];
const ROLES = ['buyer_owner', 'investor', 'broker', 'admin'], roleL = r => t(r === 'broker' ? 'brokerR' : r + 'R');
const cell = (res, c, v) => {
  if (c === 'photo') return `<img class="thumb" src="${esc(resolveImg(v))}" onerror="this.src='${FALLBACK_IMG}'" alt="">`;
  if (c === 'status') return `<span class="chip ${esc(v)}">${esc(t(v))}</span>`;
  if (c === 'role') return esc(roleL(v));
  if (R[res].money?.includes(c)) return `<b class="n">${num(v)}</b>`;
  return esc(L(v));
};

let route = location.hash.slice(1) || 'dash', cache = [], q = '', sf = '';
let badgeCounts = { properties: 0, bookings: 0, requests: 0, investments: 0 };

const toast = (m, bad) => {
  const e = $('#toast');
  e.textContent = m;
  e.className = 'show' + (bad ? ' bad' : '');
  setTimeout(() => e.className = '', 2600);
};
const guard = f => async (...a) => {
  try { await f(...a); } catch (err) { toast(err?.message || t('failed'), 1); }
};

function shell(body) {
  const G = [
    [null, ['dash']],
    ['g_bs', ['properties', 'bookings', 'requests', 'buyer_users']],
    ['g_inv', ['investor_users', 'investments', 'opportunities']],
    ['g_plat', ['notifications']]
  ];
  const nav = G.map(([g, ks]) => (g ? `<p class="grp">${t(g)}</p>` : '') + ks.map(k => {
    const b = badgeCounts[k] > 0 ? `<span class="nav-badge">${badgeCounts[k]}</span>` : '';
    return `<a href="#${k}" class="${route === k ? 'on' : ''}"><i>${k === 'dash' ? '◧' : R[k].icon}</i><span>${t(k)}</span>${b}</a>`;
  }).join('')).join('');

  const authWarn = localStorage.getItem('aqari_admin_authed') === '0'
    ? `<div style="background:#fef3c7;color:#92400e;border:1px solid #f59e0b;border-radius:10px;padding:10px 14px;margin-bottom:14px;font-size:12.5px">${esc(t('authSyncWarn'))}</div>`
    : '';

  $('#app').innerHTML = `<aside>
    <div class="brand"><img src="assets/logo.png" alt="AQARI"><div><b>AQARI</b><small>${t('welcome')}</small></div></div>
    <nav>${nav}</nav>
    <div class="side-foot"><span class="chip published">${t('liveBadge')}</span><button id="out" class="ghost sm">${t('logout')}</button></div>
  </aside>
  <main><div class="wrap">
    <header><h1>${t(route)}</h1><div class="rowact"><button id="refreshBtn" type="button" class="ghost sm">↻ ${t('refresh')}</button><button id="lang" type="button" class="ghost sm">${t('lang')}</button></div></header>
    ${authWarn}${body}
  </div></main>`;

  $('#lang').onclick = () => { setLang(getLang() === 'ar' ? 'en' : 'ar'); render(); };
  $('#refreshBtn').onclick = async () => {
    const btn = $('#refreshBtn');
    if (btn) { btn.disabled = true; btn.textContent = `↻ ${t('refreshing')}`; }
    const ok = await render();
    toast(ok ? t('refreshed') : t('failed'), !ok);
  };
  $('#out').onclick = () => {
    localStorage.removeItem('aqari_token');
    localStorage.removeItem('aqari_admin_authed');
    localStorage.removeItem('aqari_demo_mode');
    localStorage.removeItem('aqari_admin_user');
    refreshMockFlag();
    render();
  };
}

function openPropertyModal(item) {
  if (!item) return;
  const imgs = Array.isArray(item.images) && item.images.length ? item.images : (item.photo ? [item.photo] : []);
  const m = document.createElement('div');
  m.className = 'modal';
  const galleryHtml = imgs.length
    ? `<div class="preview-gallery">${imgs.map(u => `<img src="${esc(resolveImg(u))}" onerror="this.src='${FALLBACK_IMG}'" alt="Property Photo">`).join('')}</div>`
    : `<p class="empty">${esc(t('noPhotos'))}</p>`;
  m.innerHTML = `<div class="card">
    <h2><span>${esc(L(item.title))}</span><span class="chip ${esc(item.status)}">${esc(t(item.status))}</span></h2>
    <p class="note">${esc(t('photos'))} (${imgs.length})</p>
    ${galleryHtml}
    <div class="spec-grid">
      <div class="spec-box"><span>${t('unitType')} / ${t('purpose')}</span><b>${esc(item.unitType)} • ${esc(item.purpose)}</b></div>
      <div class="spec-box"><span>${t('location')}</span><b>${esc(item.location)}</b></div>
      <div class="spec-box"><span>${t('price')}</span><b>${num(item.price)}</b></div>
      <div class="spec-box"><span>${t('area')} / ${t('rooms')} / ${t('bathrooms')}</span><b>${num(item.area)} m² • ${item.rooms} / ${item.bathrooms || 0}</b></div>
      <div class="spec-box"><span>${t('finishing')}</span><b>${esc(item.finishing || '-')}</b></div>
      <div class="spec-box"><span>${t('handover')}</span><b>${esc(item.handover || '-')}</b></div>
      <div class="spec-box"><span>${t('owner')}</span><b>${esc(item.owner)} ${item.sellerPhone ? '• ' + esc(item.sellerPhone) : ''}</b></div>
      <div class="spec-box"><span>${t('paymentInfo')}</span><b>${item.monthly > 0 ? `${num(item.downPayment)} + ${num(item.monthly)} × ${item.months}m` : 'Cash / Full'}</b></div>
    </div>
    <div class="rowact">
      <button type="button" class="pri" id="pmApp">${t('approve')}</button>
      <button type="button" class="ghost" id="pmRej">${t('reject')}</button>
      <button type="button" class="danger" id="pmDel">${t('del')}</button>
      <button type="button" class="ghost" id="pmClose" style="margin-inline-start:auto">${t('cancel')}</button>
    </div>
  </div>`;
  document.body.append(m);
  m.querySelector('#pmClose').onclick = () => m.remove();
  m.onclick = e => { if (e.target === m) m.remove(); };
  m.querySelector('#pmApp').onclick = guard(async () => {
    await api('PATCH', `/admin/properties/${item.id}`, { status: 'published' });
    m.remove(); toast(t('saved')); render();
  });
  m.querySelector('#pmRej').onclick = guard(async () => {
    await api('PATCH', `/admin/properties/${item.id}`, { status: 'rejected' });
    m.remove(); toast(t('saved')); render();
  });
  m.querySelector('#pmDel').onclick = guard(async () => {
    if (confirm(t('confirmDel'))) {
      await api('DELETE', `/admin/properties/${item.id}`);
      m.remove(); toast(t('deleted')); render();
    }
  });
}

async function dash() {
  const [s, bk, pr, rq, invUsers, invs, opps] = await Promise.all([
    api('GET', '/admin/stats'),
    api('GET', '/admin/bookings'),
    api('GET', '/admin/properties'),
    api('GET', '/admin/requests'),
    api('GET', '/admin/investor_users'),
    api('GET', '/admin/investments'),
    api('GET', '/admin/opportunities')
  ]);
  cache = pr;
  badgeCounts = {
    properties: s.pendProps,
    bookings: s.pendBookings,
    requests: s.pendPay + s.pendContracts,
    investments: s.pendInvestments || invs.filter(x => x.status === 'pending').length
  };

  const card = (k, v, hot) => `<div class="card stat ${hot ? 'hot' : ''}"><span>${t(k)}</span><b class="n">${num(v)}</b></div>`;
  const rows = (res, items, showThumb = false) => items.length
    ? items.map(x => `<div class="row">
        <div class="row-main">
          ${showThumb ? `<img class="thumb" src="${esc(resolveImg(x.photo))}" onerror="this.src='${FALLBACK_IMG}'" alt="">` : ''}
          <div class="row-info">
            <strong>${esc(L(x.title || x.name || x.investor || x.buyer))}</strong>
            <small>${esc(t(x.status))} ${x.price ? '• ' + num(x.price) + ' EGP' : ''} ${x.amount ? '• ' + num(x.amount) + ' EGP' : ''} ${esc(x.property || L(x.location) || x.email || '')} ${esc(x.date || '')} ${esc(x.slot || '')}</small>
          </div>
        </div>
        <span class="rowact">
          ${res === 'properties' ? `<button type="button" data-inspect="${x.id}" class="ghost sm">👁️ ${t('inspect')}</button>` : ''}
          ${(R[res].quick || []).filter(([, , f]) => !f || f.includes(x.status)).map(([k, p]) => `<button data-r="${res}" data-id="${x.id}" data-p='${JSON.stringify(p)}' class="${GH.includes(k) ? 'ghost' : 'pri'} sm">${t(k)}</button>`).join('')}
          ${res === 'properties' ? `<button type="button" data-delprop="${x.id}" class="danger sm">${t('del')}</button>` : ''}
          ${res === 'investments' ? `<button type="button" data-delres="${res}" data-id="${x.id}" class="danger sm">${t('del')}</button>` : ''}
        </span>
      </div>`).join('')
    : `<p class="empty">${t('empty')}</p>`;

  const pendingProps = pr.filter(p => p.status === 'pending' || p.status === 'draft');
  const pendingBookings = bk.filter(b => b.status === 'pending');
  const investorDealBookings = bk.filter(b =>
    (b.note && b.note.includes('[Investor Viewing]')) ||
    ['approved', 'contracted', 'payment_submitted', 'seller_paid'].includes(b.status)
  );
  const activeRequests = rq.filter(r => ['initiated', 'payment_submitted', 'awaiting_payment', 'payment_pending', 'payment_received', 'contracts_pending', 'payout_processing'].includes(r.status));
  const pendingInvReqs = invs.filter(iv => iv.status === 'pending' || iv.status === 'active');

  shell(`
    <section class="grid">
      ${card('s_buyers', s.buyers ?? s.users)}
      ${card('s_investors', s.investors ?? invUsers.length)}
      ${card('s_props', s.props)}
      ${card('s_mod', s.pendProps, 1)}
      ${card('s_pend', s.pendBookings, 1)}
      ${card('s_inv', s.invested)}
      ${card('s_profit', s.profit)}
    </section>
    <section class="hub-grid">
      <div class="card hub-card">
        <div class="hub-head"><h2>${t('buyerHub')}</h2><span class="hub-tag">${t('g_bs')}</span></div>
        <div>
          <h3>${t('pendingProps')} (${pendingProps.length})</h3>
          ${rows('properties', pendingProps, true)}
        </div>
        <div class="subsec">
          <h3>${t('pendingBookings')} (${pendingBookings.length})</h3>
          ${rows('bookings', pendingBookings)}
        </div>
        <div class="subsec">
          <h3>${t('pendingBuyerOps')} (${activeRequests.length})</h3>
          <p class="note">${t('payRule')}</p>
          ${rows('requests', activeRequests)}
        </div>
      </div>

      <div class="card hub-card">
        <div class="hub-head"><h2>${t('investorHub')}</h2><span class="hub-tag inv">${t('g_inv')}</span></div>
        <div>
          <h3>${t('investorAccounts')} (${invUsers.length})</h3>
          ${rows('investor_users', invUsers)}
        </div>
        <div class="subsec">
          <h3>${t('investorDeals')} (${investorDealBookings.length})</h3>
          ${rows('bookings', investorDealBookings)}
        </div>
        <div class="subsec">
          <h3>${t('investments')} (${pendingInvReqs.length})</h3>
          ${rows('investments', pendingInvReqs)}
        </div>
        <div class="subsec">
          <h3>${t('opportunities')} (${opps.length})</h3>
          ${rows('opportunities', opps)}
        </div>
      </div>
    </section>
  `);

  document.querySelectorAll('[data-inspect]').forEach(b => b.onclick = () => openPropertyModal(cache.find(x => x.id == b.dataset.inspect)));
  document.querySelectorAll('[data-delprop]').forEach(b => b.onclick = guard(async () => {
    if (confirm(t('confirmDel'))) { await api('DELETE', `/admin/properties/${b.dataset.delprop}`); toast(t('deleted')); render(); }
  }));
  document.querySelectorAll('[data-delres]').forEach(b => b.onclick = guard(async () => {
    if (confirm(t('confirmDel'))) { await api('DELETE', `/admin/${b.dataset.delres}/${b.dataset.id}`); toast(t('deleted')); render(); }
  }));
  document.querySelectorAll('[data-r]').forEach(b => b.onclick = guard(async () => {
    await api('PATCH', `/admin/${b.dataset.r}/${b.dataset.id}`, JSON.parse(b.dataset.p));
    toast(t('saved')); render();
  }));
}

function inputFor([n, ty], v, res) {
  const val = typeof v === 'object' && v ? L(v) : v ?? '';
  if (ty === 'status') return `<select name="${n}">${R[res].status.map(s => `<option value="${s}" ${s === v ? 'selected' : ''}>${t(s)}</option>`).join('')}</select>`;
  if (ty === 'role') return `<select name="${n}">${ROLES.map(s => `<option value="${s}" ${s === v ? 'selected' : ''}>${roleL(s)}</option>`).join('')}</select>`;
  return `<input name="${n}" type="${ty}" value="${esc(val)}">`;
}

function form(res, item) {
  const m = document.createElement('div');
  m.className = 'modal';
  m.innerHTML = `<form class="card"><h2>${item ? t('edit') : t('add')}</h2>${R[res].fields.map(f => `<label>${t(f[0])}${inputFor(f, item?.[f[0]], res)}</label>`).join('')}<div class="rowact"><button class="pri">${t('save')}</button><button type="button" class="ghost" id="x">${t('cancel')}</button></div></form>`;
  document.body.append(m);
  m.querySelector('#x').onclick = () => m.remove();
  m.querySelector('form').onsubmit = guard(async e => {
    e.preventDefault();
    const d = Object.fromEntries(new FormData(e.target));
    R[res].fields.forEach(([n, ty]) => {
      if (ty === 'number') d[n] = +d[n];
      else if (item && typeof item[n] === 'object') d[n] = { ...item[n], [getLang()]: d[n] };
    });
    await (item ? api('PATCH', `/admin/${res}/${item.id}`, d) : api('POST', `/admin/${res}`, d));
    m.remove(); toast(t('saved')); render();
  });
}

async function table(res) {
  cache = await api('GET', '/admin/' + res);
  const cfg = R[res];
  const items = cache.filter(x => (!sf || x.status === sf) && JSON.stringify(x).toLowerCase().includes(q.toLowerCase()));
  shell(`<div class="bar"><input id="q" placeholder="${t('search')}" value="${esc(q)}">${cfg.status ? `<select id="sf"><option value="">${t('all')}</option>${cfg.status.map(s => `<option value="${s}" ${s === sf ? 'selected' : ''}>${t(s)}</option>`).join('')}</select>` : ''}${cfg.readonly ? '' : `<button id="add" class="pri">+ ${t('add')}</button>`}</div>
  <div class="card tw"><table><thead><tr>${cfg.cols.map(c => `<th>${t(c)}</th>`).join('')}${cfg.readonly ? '' : `<th>${t('actions')}</th>`}</tr></thead><tbody>${items.map(x => `<tr>${cfg.cols.map(c => `<td>${cell(res, c, x[c])}</td>`).join('')}${cfg.readonly ? '' : `<td class="rowact">${res === 'properties' ? `<button type="button" data-inspect="${x.id}" class="ghost sm">👁️ ${t('inspect')}</button>` : ''}${(cfg.quick || []).filter(([, , f]) => !f || f.includes(x.status)).map(([k, p]) => `<button data-q='${JSON.stringify(p)}' data-id="${x.id}" class="${GH.includes(k) ? 'ghost' : 'pri'} sm">${t(k)}</button>`).join('')}<button data-e="${x.id}" class="ghost sm">${t('edit')}</button><button data-d="${x.id}" class="danger sm">${t('del')}</button></td>`}</tr>`).join('') || `<tr><td colspan="12" class="empty">${t('empty')}</td></tr>`}</tbody></table></div>`);

  $('#q').oninput = e => { q = e.target.value; table(res).then(() => { const i = $('#q'); i.focus(); i.setSelectionRange(q.length, q.length); }); };
  $('#sf') && ($('#sf').onchange = e => { sf = e.target.value; table(res); });
  $('#add') && ($('#add').onclick = () => form(res));
  document.querySelectorAll('[data-inspect]').forEach(b => b.onclick = () => openPropertyModal(cache.find(x => x.id == b.dataset.inspect)));
  document.querySelectorAll('[data-e]').forEach(b => b.onclick = () => form(res, cache.find(x => x.id == b.dataset.e)));
  document.querySelectorAll('[data-q]').forEach(b => b.onclick = guard(async () => { await api('PATCH', `/admin/${res}/${b.dataset.id}`, JSON.parse(b.dataset.q)); toast(t('saved')); render(); }));
  document.querySelectorAll('[data-d]').forEach(b => b.onclick = guard(async () => { if (confirm(t('confirmDel'))) { await api('DELETE', `/admin/${res}/${b.dataset.d}`); toast(t('deleted')); render(); } }));
}

function loginView() {
  $('#app').innerHTML = `<div class="login"><form class="card"><img src="assets/logo.png" alt="AQARI"><h2>AQARI Admin</h2><label>${t('email')}<input name="e" type="email" value="admin@aqari.eg" required></label><label>${t('password')}<input name="p" type="password" required></label><button class="pri">${t('login')}</button><button type="button" id="lang" class="ghost">${t('lang')}</button></form></div>`;
  $('#lang').onclick = () => { setLang(getLang() === 'ar' ? 'en' : 'ar'); render(); };
  $('form').onsubmit = guard(async e => {
    e.preventDefault();
    localStorage.removeItem('aqari_demo_mode');
    refreshMockFlag();
    await login(e.target.elements.e.value, e.target.elements.p.value);
    render();
  });
}

async function render() {
  if (!localStorage.getItem('aqari_token')) { loginView(); return false; }
  try {
    await (route === 'dash' || !R[route] ? dash() : table(route));
    return true;
  } catch (err) {
    shell(`<p class="empty">${esc(err?.message || t('failed'))}</p>`);
    return false;
  }
}

window.onhashchange = () => { route = location.hash.slice(1) || 'dash'; q = sf = ''; render(); };
setInterval(() => {
  if (localStorage.getItem('aqari_token') && document.visibilityState === 'visible' && !document.querySelector('.modal') && !document.activeElement?.matches('input,textarea,select')) {
    render();
  }
}, 15000);
render();
