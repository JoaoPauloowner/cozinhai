CREATE TYPE public.order_status AS ENUM ('received', 'confirmed', 'preparing', 'ready', 'out_for_delivery', 'completed', 'cancelled');
CREATE TYPE public.order_channel AS ENUM ('digital', 'whatsapp');
CREATE TYPE public.fulfillment_type AS ENUM ('pickup', 'delivery');

CREATE TABLE public.orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  customer_id uuid REFERENCES public.customers(id) ON DELETE SET NULL,
  conversation_id uuid REFERENCES public.conversations(id) ON DELETE SET NULL,
  code text NOT NULL DEFAULT ('FP-' || upper(substr(gen_random_uuid()::text, 1, 6))),
  tracking_token uuid NOT NULL DEFAULT gen_random_uuid() UNIQUE,
  channel public.order_channel NOT NULL DEFAULT 'digital',
  fulfillment public.fulfillment_type NOT NULL DEFAULT 'pickup',
  status public.order_status NOT NULL DEFAULT 'received',
  total_cents integer NOT NULL CHECK (total_cents >= 0),
  preparation_minutes integer NOT NULL DEFAULT 15 CHECK (preparation_minutes BETWEEN 1 AND 240),
  estimated_wait_min integer NOT NULL CHECK (estimated_wait_min >= 0),
  estimated_wait_max integer NOT NULL CHECK (estimated_wait_max >= estimated_wait_min),
  manual_wait_adjustment integer NOT NULL DEFAULT 0,
  wait_reason text,
  delivery_address text,
  notes text,
  payment_method text NOT NULL DEFAULT 'na_entrega',
  confirmed_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (establishment_id, code)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.orders TO authenticated;
GRANT ALL ON public.orders TO service_role;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  order_id uuid NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  menu_item_id uuid REFERENCES public.menu_items(id) ON DELETE SET NULL,
  name_snapshot text NOT NULL,
  unit_price_cents integer NOT NULL CHECK (unit_price_cents >= 0),
  quantity integer NOT NULL CHECK (quantity BETWEEN 1 AND 50),
  notes text,
  options jsonb NOT NULL DEFAULT '[]'::jsonb,
  line_total_cents integer NOT NULL CHECK (line_total_cents >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.order_items TO authenticated;
GRANT ALL ON public.order_items TO service_role;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.order_status_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  order_id uuid NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  status public.order_status NOT NULL,
  note text,
  changed_by uuid,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.order_status_history TO authenticated;
GRANT ALL ON public.order_status_history TO service_role;
ALTER TABLE public.order_status_history ENABLE ROW LEVEL SECURITY;

CREATE INDEX orders_establishment_status_created_idx ON public.orders(establishment_id, status, created_at);
CREATE INDEX orders_customer_idx ON public.orders(customer_id);
CREATE INDEX orders_conversation_idx ON public.orders(conversation_id);
CREATE INDEX order_items_order_idx ON public.order_items(order_id);
CREATE INDEX order_items_establishment_idx ON public.order_items(establishment_id);
CREATE INDEX order_items_menu_item_idx ON public.order_items(menu_item_id);
CREATE INDEX order_status_history_order_created_idx ON public.order_status_history(order_id, created_at);
CREATE INDEX order_status_history_establishment_idx ON public.order_status_history(establishment_id);

ALTER PUBLICATION supabase_realtime ADD TABLE public.orders;
