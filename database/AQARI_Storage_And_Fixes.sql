-- ============================================================================
-- AQARI Supabase Storage, Real Photo Persistence & Extended Profile Migration
-- Safe & Idempotent — run once in Supabase Dashboard -> SQL Editor
-- ============================================================================

-- 1. Allow full image URLs or compact Base64 thumbnails in unit_images
ALTER TABLE IF EXISTS public.unit_images
  ALTER COLUMN image_url TYPE TEXT;

-- 2. Add extended user profile columns so edits persist across devices
ALTER TABLE IF EXISTS public.users
  ADD COLUMN IF NOT EXISTS avatar_url TEXT,
  ADD COLUMN IF NOT EXISTS city VARCHAR(120),
  ADD COLUMN IF NOT EXISTS gender VARCHAR(40),
  ADD COLUMN IF NOT EXISTS date_of_birth VARCHAR(40);

-- 3. Ensure investments table supports pending -> active/cancelled -> completed workflow
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'investments'
  ) THEN
    ALTER TABLE public.investments DROP CONSTRAINT IF EXISTS investments_status_check;
    ALTER TABLE public.investments
      ADD CONSTRAINT investments_status_check
      CHECK (status IN ('pending', 'active', 'completed', 'cancelled', 'rejected'));
  END IF;
END $$;

-- 4. Create public Storage buckets for Property Photos & Profile Avatars
INSERT INTO storage.buckets (id, name, public)
VALUES
  ('property-images', 'property-images', true),
  ('avatars', 'avatars', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- 5. Storage RLS policies (Public read + Authenticated upload/update/delete)
DROP POLICY IF EXISTS "Public read AQARI images" ON storage.objects;
CREATE POLICY "Public read AQARI images"
  ON storage.objects FOR SELECT
  TO anon, authenticated
  USING (bucket_id IN ('property-images', 'avatars'));

DROP POLICY IF EXISTS "Authenticated upload AQARI images" ON storage.objects;
CREATE POLICY "Authenticated upload AQARI images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id IN ('property-images', 'avatars'));

DROP POLICY IF EXISTS "Authenticated update AQARI images" ON storage.objects;
CREATE POLICY "Authenticated update AQARI images"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id IN ('property-images', 'avatars'));

DROP POLICY IF EXISTS "Authenticated delete AQARI images" ON storage.objects;
CREATE POLICY "Authenticated delete AQARI images"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id IN ('property-images', 'avatars'));

-- 6. Ensure Admin (admin@aqari.eg) can read & moderate unit_images, users & investments
DROP POLICY IF EXISTS "Admin full access unit_images" ON public.unit_images;
CREATE POLICY "Admin full access unit_images"
  ON public.unit_images FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.users u
      WHERE u.auth_uid = (SELECT auth.uid())
        AND (LOWER(u.email) = 'admin@aqari.eg' OR u.locked_role = 'admin')
    )
  )
  WITH CHECK (true);

DROP POLICY IF EXISTS "Users insert own investments" ON public.investments;
CREATE POLICY "Users insert own investments"
  ON public.investments FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.users u
      WHERE u.user_id = investments.investor_user_id
        AND u.auth_uid = (SELECT auth.uid())
    )
  );

DROP POLICY IF EXISTS "Admin full access investments" ON public.investments;
CREATE POLICY "Admin full access investments"
  ON public.investments FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.users u
      WHERE u.auth_uid = (SELECT auth.uid())
        AND (LOWER(u.email) = 'admin@aqari.eg' OR u.locked_role = 'admin')
    )
  )
  WITH CHECK (true);
