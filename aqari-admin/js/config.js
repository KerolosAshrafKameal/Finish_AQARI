// AQARI Shared Supabase Configuration (synced with Flutter Mobile App & .env)
window.AQARI_SUPABASE_URL = 'https://sqehhwktfcnywpulbmgb.supabase.co';
window.AQARI_SUPABASE_KEY = 'sb_publishable_IULcmo3ve6J9PbHIxoydDw_AfbkCmZ6';
window.AQARI_API = window.AQARI_SUPABASE_URL;
window.AQARI_USE_DEMO = localStorage.getItem('aqari_demo_mode') === '1';

window.addEventListener('error', function (e) {
  const el = document.getElementById('app');
  if (el) {
    el.innerHTML = '<pre style="padding:24px;color:#b91c1c;white-space:pre-wrap;font:14px monospace">AQARI Admin error:\n' + e.message + '\n' + (e.filename || '') + ':' + (e.lineno || '') + '</pre>';
  }
});
