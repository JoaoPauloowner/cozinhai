CREATE TYPE public.app_role AS ENUM ('owner', 'attendant', 'kitchen');

CREATE TABLE public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name text NOT NULL DEFAULT 'Novo membro',
  avatar_url text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY profiles_select_own ON public.profiles FOR SELECT TO authenticated USING (id = (select auth.uid()));
CREATE POLICY profiles_update_own ON public.profiles FOR UPDATE TO authenticated USING (id = (select auth.uid())) WITH CHECK (id = (select auth.uid()));

CREATE TABLE public.establishments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  kind text NOT NULL CHECK (kind IN ('pizzeria', 'snack_bar')),
  description text NOT NULL DEFAULT '',
  phone text,
  address text,
  logo_url text,
  cover_url text,
  is_active boolean NOT NULL DEFAULT true,
  kitchen_capacity integer NOT NULL DEFAULT 4 CHECK (kitchen_capacity BETWEEN 1 AND 30),
  delivery_minutes integer NOT NULL DEFAULT 25 CHECK (delivery_minutes BETWEEN 0 AND 180),
  preparation_buffer_minutes integer NOT NULL DEFAULT 5 CHECK (preparation_buffer_minutes BETWEEN 0 AND 60),
  opening_hours jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.establishments TO anon;
GRANT SELECT, UPDATE, DELETE ON public.establishments TO authenticated;
GRANT ALL ON public.establishments TO service_role;
ALTER TABLE public.establishments ENABLE ROW LEVEL SECURITY;
CREATE POLICY establishments_select_public ON public.establishments FOR SELECT TO anon USING (is_active = true);
