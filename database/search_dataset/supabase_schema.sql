-- =============================================================================
-- AQARI Normal Search PostgreSQL Schema (Supabase Compatible)
-- Preserves all 14 ML feature columns unchanged + bilingual EN/AR search columns
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;

CREATE TABLE IF NOT EXISTS public.real_estate_search_properties (
    property_id          BIGINT PRIMARY KEY,
    -- Original ML Dataset Columns (preserved identically)
    type                 TEXT NOT NULL,
    price_egp            NUMERIC(15, 2) NOT NULL,
    area_sqm             NUMERIC(10, 2) NOT NULL,
    price_per_sqm        NUMERIC(12, 2) NOT NULL,
    beds                 SMALLINT NOT NULL,
    baths                SMALLINT NOT NULL,
    is_studio            SMALLINT NOT NULL DEFAULT 0,
    down_payment_egp     NUMERIC(15, 2) NOT NULL DEFAULT 0,
    down_payment_percent NUMERIC(6, 2) NOT NULL DEFAULT 0,
    has_down_payment     SMALLINT NOT NULL DEFAULT 0,
    plan_type            TEXT NOT NULL,
    compound             TEXT NOT NULL DEFAULT 'No Compound',
    city_district        TEXT NOT NULL,
    governorate          TEXT NOT NULL,
    -- Bilingual Arabic & Search Optimization Columns
    type_ar              TEXT NOT NULL,
    governorate_ar       TEXT NOT NULL,
    city_district_ar     TEXT NOT NULL,
    compound_ar          TEXT NOT NULL,
    plan_type_ar         TEXT NOT NULL,
    search_text_en       TEXT NOT NULL,
    search_text_ar       TEXT NOT NULL,
    search_keywords      TEXT NOT NULL,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable Row-Level Security with read-only public catalog search policy
ALTER TABLE public.real_estate_search_properties ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public read search properties" ON public.real_estate_search_properties;
CREATE POLICY "Public read search properties"
    ON public.real_estate_search_properties
    FOR SELECT
    TO anon, authenticated
    USING (true);

-- Helper RPC function supporting natural Arabic/English search & price/beds filters
CREATE OR REPLACE FUNCTION public.search_aqari_properties(
    q_text TEXT DEFAULT '',
    p_type TEXT DEFAULT NULL,
    p_gov TEXT DEFAULT NULL,
    p_district TEXT DEFAULT NULL,
    p_plan TEXT DEFAULT NULL,
    p_max_price NUMERIC DEFAULT NULL,
    p_min_price NUMERIC DEFAULT NULL,
    p_min_beds SMALLINT DEFAULT NULL,
    p_limit INTEGER DEFAULT 40
)
RETURNS SETOF public.real_estate_search_properties
LANGUAGE sql
STABLE
AS $$
    SELECT *
    FROM public.real_estate_search_properties
    WHERE
        (p_type IS NULL OR type = p_type)
        AND (p_gov IS NULL OR governorate = p_gov)
        AND (p_district IS NULL OR city_district = p_district)
        AND (p_plan IS NULL OR plan_type = p_plan)
        AND (p_max_price IS NULL OR price_egp <= p_max_price)
        AND (p_min_price IS NULL OR price_egp >= p_min_price)
        AND (p_min_beds IS NULL OR beds >= p_min_beds)
        AND (
            TRIM(COALESCE(q_text, '')) = ''
            OR search_keywords ILIKE '%' || TRIM(q_text) || '%'
            OR search_text_ar % TRIM(q_text)
            OR search_text_en % TRIM(q_text)
        )
    ORDER BY
        CASE WHEN TRIM(COALESCE(q_text, '')) = '' THEN 0
             ELSE GREATEST(
                similarity(search_text_ar, TRIM(q_text)),
                similarity(search_text_en, TRIM(q_text))
             )
        END DESC,
        price_egp ASC
    LIMIT GREATEST(1, LEAST(COALESCE(p_limit, 40), 100));
$$;
