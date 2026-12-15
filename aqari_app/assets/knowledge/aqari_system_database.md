# AQARI System Database & Verified Platform Knowledge
Source SQL Schema: database/AQARI_Schema.sql (MySQL 8.0+)

## 1. System Roles & Accounts
- **Unified Account Role (`buyer_owner`) — Buyer & Property Owner / مشتري ومالك عقار**:
  - One unified account allows the user to browse/search/filter properties, view AI price valuations, ask the AQARI Chatbot, book property viewings, request purchases, AND list/manage their own properties (`My Properties`, `Add New Property`, `Viewing Requests`, `Deals & Earnings`).
  - Role is registered once per account during onboarding and cannot be switched after registration.
- **Property Investor (`investor`) — مستثمر عقاري**:
  - Dedicated investment analytics, projected ROI yields, portfolio tracking, and AI market benchmarking.
- **Broker (`broker`) / Admin (`admin`)**:
  - Internal advisory verification and regulatory approvals stored in `brokers` and `roles`.

## 2. Database Tables (`AQARI_Schema.sql`)
- `roles` (`role_id`, `role_name`, `description`): User roles in the system.
- `users` (`user_id`, `full_name`, `email`, `password_hash`, `phone`, `preferred_language`, `account_status`, `created_at`).
- `user_roles` (`user_id`, `role_id`): Assigned account role.
- `developers` (`developer_id`, `company_name`, `logo_url`, `trust_score`): Registered developers (e.g., Emaar Misr, SODIC Prestige, Misr Italia Properties, Palm Hills).
- `sellers` (`seller_id`, `user_id`, `national_id_verified`, `payout_account`): Verified property sellers/owners.
- `locations` (`location_id`, `country`, `governorate`, `city`, `district`, `neighborhood`): Egyptian geographic hierarchy (`Egypt -> Cairo / Giza / Matrouh / Alexandria -> New Cairo / Sheikh Zayed / New Capital / North Coast -> Golden Square / Allegria / R7 Diplomatic / Sidi Abdel Rahman`).
- `projects` (`project_id`, `developer_id`, `location_id`, `project_name`, `completion_status`, `delivery_year`): Residential & mixed-use compounds.
- `units` (`unit_id`, `project_id`, `seller_id`, `title`, `unit_type`, `purpose`, `asking_price_egp`, `area_sqm`, `price_per_sqm` GENERATED AS (`asking_price_egp / NULLIF(area_sqm, 0)`), `bedrooms`, `bathrooms`, `finishing_level`, `furnishing_status`, `handover_status`, `status`).
- `unit_images` (`image_id`, `unit_id`, `image_url`, `is_cover`).
- `payment_plans` (`plan_id`, `unit_id`, `plan_name`, `down_payment_egp`, `installment_years`, `monthly_installment_egp`, `cash_discount_percent`).
- `price_predictions` (`prediction_id`, `unit_id`, `estimated_price_egp`, `confidence_score`, `model_version`, `created_at`) & view `v_price_predictions`.
- `recommendations` (`rec_id`, `user_id`, `unit_id`, `match_score`, `reason`).
- `purchase_requests` (`request_id`, `buyer_id`, `unit_id`, `request_type`, `status`, `preferred_date`).
- `payments`, `commissions`, `seller_payouts`: Milestone payments, AQARI escrow commissions, and seller disbursements.

## 3. Verified Properties Inventory
1. **The Palm Sanctuary Signature Villa** (`فيلا ذا بالم سانكتشواري الفاخرة`)
   - Location: Mivida, Golden Square, New Cairo (`ميفيدا، المربع الذهبي، القاهرة الجديدة`)
   - Developer: Emaar Misr (`إعمار مصر`)
   - Type: Standalone Villa (`فيلا مستقلة`) | Status: Off-Plan • Ready 2026 (`تحت الإنشاء • التسليم 2026`)
   - Specs: 620 m² BUA | 5 Bedrooms | 6 Bathrooms | Ultra Super Lux (`ألترا سوبر لوكس`) | Furnished (`مفروشة`)
   - Asking Price: **34,500,000 EGP** (`55,645 EGP/m²`)
   - Payment Plan: **5,750,000 EGP Down Payment** (16.7%), 8-year installments or full cash option
   - AI Market Benchmark (`v_price_predictions`): **36,200,000 EGP** (Asking price is 4.7% below AI benchmark; +14.2% projected 2-year appreciation, AI Score 9.6)

2. **Skyline Duplex Penthouse with Golf Views** (`بنتهاوس سكاي لاين دوبلكس بإطلالة جولف`)
   - Location: Allegria, Sheikh Zayed (`أليجريا، الشيخ زايد`)
   - Developer: SODIC Prestige (`سوديك برستيج`)
   - Type: Duplex Penthouse (`بنتهاوس دوبلكس`) | Status: Immediate Delivery / Ready to Move (`استلام فوري`)
   - Specs: 410 m² | 4 Bedrooms | 4 Bathrooms | Ultra Super Lux
   - Asking Price: **22,800,000 EGP** (`55,609 EGP/m²`)
   - Payment Plan: Full Cash with cash discount available (`خصم للكاش`)
   - AI Evaluation: 4.8% Under Market Value • High Demand

3. **Verona Heights Luxury Residence** (`مسكن فيرونا هايتس الفاخر`)
   - Location: R7 Diplomatic Quarter, New Administrative Capital (`الحي السابع الدبلوماسي، العاصمة الإدارية الجديدة`)
   - Developer: Misr Italia Properties (`مصر إيطاليا العقارية`)
   - Type: Luxury Apartment (`شقة فاخرة`) | Status: 8-Year Payment Plan
   - Specs: 245 m² | 3 Bedrooms | 3 Bathrooms | Super Lux
   - Asking Price: **16,200,000 EGP** (`66,122 EGP/m²`)
   - Payment Plan: 10% down payment, **168,750 EGP/month** over 8 years
   - AI Evaluation: High Yield 9.8% annual rental + equity blend

4. **Vela Seafront Chalet & Villa Collection** (`مجموعة فيلا وشاليهات فيلا الساحل الشمالي`)
   - Location: Sidi Abdel Rahman / Marassi, North Coast (`سيدي عبد الرحمن / مراسي، الساحل الشمالي`)
   - Specs: 210–380 m² | 3–4 Bedrooms | Finishing: Ultra Super Lux
   - Price Range: 18,500,000 – 42,000,000 EGP

## 4. Regional Market Benchmarks (Active Appraisal Engine v4.8)
- **New Cairo (Golden Square / Fifth Settlement)**: ~76,000 EGP/m² benchmark for luxury finished villas (~1,420+ verified units)
- **Sheikh Zayed (Allegria / Beverly Hills)**: ~72,000 EGP/m² benchmark (~980+ verified units)
- **New Capital (R7 / R8)**: ~62,000 EGP/m² benchmark (~810+ verified units)
- **North Coast (Sidi Abdel Rahman / Marassi)**: ~84,000 EGP/m² benchmark (~640+ verified units)
- **AI Price Prediction Modes**:
  1. Spec estimate **compared against an existing property** (`Compare vs. Existing Property`).
  2. **Standalone** AI price estimate based purely on area, rooms, finishing, type, and location (`No Comparison`).

## 5. Platform Features & Rules
- Languages supported across all screens: **English (LTR)** & **Arabic (RTL)**.
- Purchase & Payment flow: Book Viewing -> Submit Purchase Offer (`purchase_requests`) -> Review Installment / Down-Payment Schedule -> Escrow Payment Verification -> Ownership Handover & Seller Payout (`seller_payouts`).
- Platform Commission: Standard verified transaction escrow & brokerage fee applies per `commissions` ledger.
