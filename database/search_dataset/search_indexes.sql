-- =============================================================================
-- AQARI Normal Search PostgreSQL Indexes (Full-Text + Trigram + Filter B-Trees)
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- 1. Trigram GIN indexes for fuzzy Arabic/English/colloquial partial matching
CREATE INDEX IF NOT EXISTS idx_resp_search_keywords_trgm
    ON public.real_estate_search_properties USING GIN (search_keywords gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_resp_search_text_ar_trgm
    ON public.real_estate_search_properties USING GIN (search_text_ar gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_resp_search_text_en_trgm
    ON public.real_estate_search_properties USING GIN (search_text_en gin_trgm_ops);

-- 2. Full-Text GIN indexes for multi-word English & Arabic tokenized queries
CREATE INDEX IF NOT EXISTS idx_resp_fts_en
    ON public.real_estate_search_properties USING GIN (to_tsvector('english', search_text_en));

CREATE INDEX IF NOT EXISTS idx_resp_fts_ar_simple
    ON public.real_estate_search_properties USING GIN (to_tsvector('simple', search_text_ar));

-- 3. Structured B-Tree & composite indexes for range/filter predicates
CREATE INDEX IF NOT EXISTS idx_resp_type_gov_dist_plan
    ON public.real_estate_search_properties (type, governorate, city_district, plan_type);

CREATE INDEX IF NOT EXISTS idx_resp_price_egp
    ON public.real_estate_search_properties (price_egp);

CREATE INDEX IF NOT EXISTS idx_resp_beds_area
    ON public.real_estate_search_properties (beds, area_sqm);

CREATE INDEX IF NOT EXISTS idx_resp_compound
    ON public.real_estate_search_properties (compound);
