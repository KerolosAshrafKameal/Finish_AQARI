-- =====================================================
-- Migration: Enable Authenticated Owner & Buyer Writes
-- Run this in Supabase -> SQL Editor if updating an existing project
-- =====================================================

-- 1. Allow authenticated users to assign their own role in user_roles
DROP POLICY IF EXISTS "Users insert own roles" ON public.user_roles;
CREATE POLICY "Users insert own roles" ON public.user_roles
  FOR INSERT TO authenticated WITH CHECK (
    EXISTS (SELECT 1 FROM public.users u WHERE u.user_id = user_roles.user_id AND u.auth_uid = (select auth.uid()))
  );

-- 2. Allow authenticated users to create/update their own seller profile
DROP POLICY IF EXISTS "Users manage own seller profile" ON public.sellers;
CREATE POLICY "Users manage own seller profile" ON public.sellers
  FOR ALL TO authenticated USING (
    EXISTS (SELECT 1 FROM public.users u WHERE u.user_id = sellers.user_id AND u.auth_uid = (select auth.uid()))
  ) WITH CHECK (
    EXISTS (SELECT 1 FROM public.users u WHERE u.user_id = sellers.user_id AND u.auth_uid = (select auth.uid()))
  );

-- 3. Allow authenticated sellers to insert, update, delete their own units, images & plans
DROP POLICY IF EXISTS "Sellers manage own units" ON public.units;
CREATE POLICY "Sellers manage own units" ON public.units
  FOR ALL TO authenticated USING (
    EXISTS (
      SELECT 1 FROM public.sellers s
      JOIN public.users u ON u.user_id = s.user_id
      WHERE s.seller_id = units.seller_id AND u.auth_uid = (select auth.uid())
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.sellers s
      JOIN public.users u ON u.user_id = s.user_id
      WHERE s.seller_id = units.seller_id AND u.auth_uid = (select auth.uid())
    )
  );

DROP POLICY IF EXISTS "Sellers manage own unit images" ON public.unit_images;
CREATE POLICY "Sellers manage own unit images" ON public.unit_images
  FOR ALL TO authenticated USING (
    EXISTS (
      SELECT 1 FROM public.units un
      JOIN public.sellers s ON s.seller_id = un.seller_id
      JOIN public.users u ON u.user_id = s.user_id
      WHERE un.unit_id = unit_images.unit_id AND u.auth_uid = (select auth.uid())
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.units un
      JOIN public.sellers s ON s.seller_id = un.seller_id
      JOIN public.users u ON u.user_id = s.user_id
      WHERE un.unit_id = unit_images.unit_id AND u.auth_uid = (select auth.uid())
    )
  );

DROP POLICY IF EXISTS "Sellers manage own payment plans" ON public.payment_plans;
CREATE POLICY "Sellers manage own payment plans" ON public.payment_plans
  FOR ALL TO authenticated USING (
    EXISTS (
      SELECT 1 FROM public.units un
      JOIN public.sellers s ON s.seller_id = un.seller_id
      JOIN public.users u ON u.user_id = s.user_id
      WHERE un.unit_id = payment_plans.unit_id AND u.auth_uid = (select auth.uid())
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.units un
      JOIN public.sellers s ON s.seller_id = un.seller_id
      JOIN public.users u ON u.user_id = s.user_id
      WHERE un.unit_id = payment_plans.unit_id AND u.auth_uid = (select auth.uid())
    )
  );

-- 4. Allow unit sellers to read & update viewing requests for their own properties
DROP POLICY IF EXISTS "Sellers manage unit viewing requests" ON public.viewing_requests;
CREATE POLICY "Sellers manage unit viewing requests" ON public.viewing_requests
  FOR ALL TO authenticated USING (
    EXISTS (
      SELECT 1 FROM public.units un
      JOIN public.sellers s ON s.seller_id = un.seller_id
      JOIN public.users u ON u.user_id = s.user_id
      WHERE un.unit_id = viewing_requests.unit_id AND u.auth_uid = (select auth.uid())
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.units un
      JOIN public.sellers s ON s.seller_id = un.seller_id
      JOIN public.users u ON u.user_id = s.user_id
      WHERE un.unit_id = viewing_requests.unit_id AND u.auth_uid = (select auth.uid())
    )
  );

-- 5. Allow sellers to read & update purchase requests on their units, and buyers to insert payments & commissions
DROP POLICY IF EXISTS "Sellers manage unit purchase requests" ON public.purchase_requests;
CREATE POLICY "Sellers manage unit purchase requests" ON public.purchase_requests
  FOR SELECT TO authenticated USING (
    EXISTS (
      SELECT 1 FROM public.sellers s
      JOIN public.users u ON u.user_id = s.user_id
      WHERE s.seller_id = purchase_requests.seller_id AND u.auth_uid = (select auth.uid())
    )
  );

DROP POLICY IF EXISTS "Buyers create own payments" ON public.payments;
CREATE POLICY "Buyers create own payments" ON public.payments
  FOR INSERT TO authenticated WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.purchase_requests pr
      JOIN public.users u ON u.user_id = pr.buyer_id
      WHERE pr.request_id = payments.request_id AND u.auth_uid = (select auth.uid())
    )
  );

DROP POLICY IF EXISTS "Buyers update own payments" ON public.payments;
CREATE POLICY "Buyers update own payments" ON public.payments
  FOR UPDATE TO authenticated USING (
    EXISTS (
      SELECT 1 FROM public.purchase_requests pr
      JOIN public.users u ON u.user_id = pr.buyer_id
      WHERE pr.request_id = payments.request_id AND u.auth_uid = (select auth.uid())
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.purchase_requests pr
      JOIN public.users u ON u.user_id = pr.buyer_id
      WHERE pr.request_id = payments.request_id AND u.auth_uid = (select auth.uid())
    )
  );

DROP POLICY IF EXISTS "Buyers create own commissions" ON public.commissions;
CREATE POLICY "Buyers create own commissions" ON public.commissions
  FOR INSERT TO authenticated WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.purchase_requests pr
      JOIN public.users u ON u.user_id = pr.buyer_id
      WHERE pr.request_id = commissions.request_id AND u.auth_uid = (select auth.uid())
    )
  );
