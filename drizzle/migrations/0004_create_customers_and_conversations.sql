CREATE TABLE public.customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  name text NOT NULL,
  phone text NOT NULL,
  address text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (establishment_id, phone)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.customers TO authenticated;
GRANT ALL ON public.customers TO service_role;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  customer_id uuid REFERENCES public.customers(id) ON DELETE SET NULL,
  whatsapp_contact text NOT NULL,
  mode text NOT NULL DEFAULT 'agent' CHECK (mode IN ('agent', 'human', 'closed')),
  last_message_at timestamptz NOT NULL DEFAULT now(),
  last_customer_message_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (establishment_id, whatsapp_contact)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.conversations TO authenticated;
GRANT ALL ON public.conversations TO service_role;
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;

CREATE INDEX customers_establishment_phone_idx ON public.customers(establishment_id, phone);
CREATE INDEX conversations_establishment_last_message_idx ON public.conversations(establishment_id, last_message_at DESC);
CREATE INDEX conversations_customer_idx ON public.conversations(customer_id);

CREATE POLICY customers_select_members ON public.customers FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY customers_insert_staff ON public.customers FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY customers_update_staff ON public.customers FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY customers_delete_owner ON public.customers FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY conversations_select_members ON public.conversations FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY conversations_insert_staff ON public.conversations FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY conversations_update_staff ON public.conversations FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY conversations_delete_owner ON public.conversations FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));

ALTER PUBLICATION supabase_realtime ADD TABLE public.conversations;
