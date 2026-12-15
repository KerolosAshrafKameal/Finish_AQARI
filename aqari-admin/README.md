# AQARI Admin (Web)

Static Admin Control Center for AQARI (`aqari-db`), connected directly to the shared **Supabase** PostgreSQL database (`https://sqehhwktfcnywpulbmgb.supabase.co`).

## Setup & Database Synchronization
1. Run [`database/AQARI_Supabase_Schema.sql`](../database/AQARI_Supabase_Schema.sql) (if starting fresh) and [`database/AQARI_Admin_Full_Sync_Migration.sql`](../database/AQARI_Admin_Full_Sync_Migration.sql) inside **Supabase Dashboard -> SQL Editor -> New Query**.
2. Create an Admin Auth user in **Supabase Dashboard -> Authentication -> Users** (e.g., `admin@aqari.eg`) with `Auto Confirm User` enabled. The SQL migration automatically assigns the `admin` role in `public.user_roles` to `admin@aqari.eg`.
3. Serve `aqari-admin/` using any static server (`npx serve .` or `python -m http.server 8080`) or open `standalone/aqari-admin.html`.

## Synchronized Resources (Shared with Flutter Mobile App)
- **Buyer & Seller App:** `properties` (`units`), `locations`, `projects`, `plans` (`payment_plans`), `bookings` (`viewing_requests` with slot exclusivity), `requests` (`purchase_requests`), `predictions` (`v_price_predictions`).
- **Investor App:** `opportunities` (`investment_opportunities`), `investments`.
- **Finance:** `payments`, `payouts` (`seller_payouts`), `deals`, `commissions` (`commission_rules`).
- **Platform:** `users` (including unified `buyer_owner`, `investor`, `broker`, `admin`), `staff` (`brokers`), `disputes`, `notifications`, `chats` (`chatbot_logs`), `aimodels` (`ai_models`), `audit` (`audit_logs`).

Bilingual EN/AR interface (`js/i18n.js`) + offline Demo Mode button on the login screen.
