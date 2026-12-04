CREATE TABLE public.categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  name text NOT NULL,
  sort_order integer NOT NULL DEFAULT 0,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.categories TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.categories TO authenticated;
GRANT ALL ON public.categories TO service_role;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.menu_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  category_id uuid NOT NULL REFERENCES public.categories(id) ON DELETE CASCADE,
  name text NOT NULL,
  description text NOT NULL DEFAULT '',
  price_cents integer NOT NULL CHECK (price_cents >= 0),
  image_url text,
  preparation_minutes integer NOT NULL DEFAULT 15 CHECK (preparation_minutes BETWEEN 1 AND 180),
  is_active boolean NOT NULL DEFAULT true,
  is_featured boolean NOT NULL DEFAULT false,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.menu_items TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.menu_items TO authenticated;
GRANT ALL ON public.menu_items TO service_role;
ALTER TABLE public.menu_items ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.item_options (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  menu_item_id uuid NOT NULL REFERENCES public.menu_items(id) ON DELETE CASCADE,
  name text NOT NULL,
  price_cents integer NOT NULL DEFAULT 0 CHECK (price_cents >= 0),
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.item_options TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.item_options TO authenticated;
GRANT ALL ON public.item_options TO service_role;
ALTER TABLE public.item_options ENABLE ROW LEVEL SECURITY;

CREATE INDEX categories_establishment_sort_idx ON public.categories(establishment_id, sort_order);
CREATE INDEX menu_items_establishment_category_idx ON public.menu_items(establishment_id, category_id, sort_order);
CREATE INDEX item_options_menu_item_idx ON public.item_options(menu_item_id);

CREATE POLICY categories_select_members ON public.categories FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY categories_select_public ON public.categories FOR SELECT TO anon USING (is_active = true AND EXISTS (SELECT 1 FROM public.establishments e WHERE e.id = establishment_id AND e.is_active));
CREATE POLICY categories_insert_owner ON public.categories FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY categories_update_owner ON public.categories FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY categories_delete_owner ON public.categories FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));

CREATE POLICY menu_items_select_members ON public.menu_items FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY menu_items_select_public ON public.menu_items FOR SELECT TO anon USING (is_active = true AND EXISTS (SELECT 1 FROM public.establishments e WHERE e.id = establishment_id AND e.is_active));
CREATE POLICY menu_items_insert_owner ON public.menu_items FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY menu_items_update_owner ON public.menu_items FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY menu_items_delete_owner ON public.menu_items FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));

CREATE POLICY item_options_select_members ON public.item_options FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY item_options_select_public ON public.item_options FOR SELECT TO anon USING (is_active = true AND EXISTS (SELECT 1 FROM public.establishments e WHERE e.id = establishment_id AND e.is_active));
CREATE POLICY item_options_insert_owner ON public.item_options FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY item_options_update_owner ON public.item_options FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY item_options_delete_owner ON public.item_options FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
