# AQARI Bilingual Normal Search Dataset & Supabase Import Guide

## 1. Dataset Analysis Summary (`real_estate_data_bayut_cleaned.csv`)
- **Total raw records:** 45,739
- **Exact duplicates identified & removed before sampling:** 5,248 rows
- **Unique deduplicated records:** 40,491
- **Missing/null values:** 0 across all 14 columns
- **Anomalies verified (preserved as genuine records):**
  - 33 rows with `baths = 0` correspond legitimately to `type = 'Residential Land'`.
  - 3 rows with `area_sqm > 5000` (9,000–64,749 m²) also belong to `Residential Land`.
  - 67 rows with `is_studio = 1` belong to `Room` / studio entries.
  - All `price_per_sqm` calculations match `price_egp / area_sqm` within rounding tolerance (`0` mismatches).

## 2. Stratified Subset vs Full Dataset Recommendation
- **Generated Subset (`real_estate_search_dataset.csv`):** 15,000 balanced records sampled via stratified sampling across `(type, governorate, city_district, plan_type, price quartile, bedrooms)`, plus guaranteed representation for every unique compound and district.
- **Recommendation:** In production on **Supabase PostgreSQL**, keeping the **full 40,491 deduplicated records** (or full 45,739 rows) is **actually better and completely fast** (~18–25 MB total with GIN trigram + B-Tree indexes, returning queries in `< 10 ms` well inside Supabase Free Tier's 500 MB database limit), ensuring buyers never miss niche listings in smaller districts or specific compounds. You can use the 15,000-row file for lightweight staging/demos or load all 40,491 rows with the exact same script.

## 3. Bilingual Columns Added
- `property_id` (`1..15,000`): Unique primary key.
- `type_ar`, `governorate_ar`, `city_district_ar`, `compound_ar`, `plan_type_ar`.
- `search_text_en`, `search_text_ar`, `search_keywords` (supporting Western digits `123`, Arabic-Indic digits `١٢٣`, written numbers `ثلاث غرف`, price brackets `< 10M` / `أقل من 10 مليون`, and Egyptian colloquial terms like `شقه، التجمع، زايد، الساحل، لسه بيتبني`).
- All 14 original ML columns remain untouched for independent price prediction.

## 4. How to Import into Supabase
1. Open **Supabase Dashboard -> SQL Editor**.
2. Run [`supabase_schema.sql`](supabase_schema.sql) to create `public.real_estate_search_properties`, RLS read policy, and `search_aqari_properties(...)` RPC.
3. Open **Table Editor -> `real_estate_search_properties` -> Import data from CSV** and upload [`real_estate_search_dataset.csv`](real_estate_search_dataset.csv).
4. Run [`search_indexes.sql`](search_indexes.sql) in the SQL Editor to build trigram, FTS, and composite filter indexes.
