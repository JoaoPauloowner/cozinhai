CREATE TABLE public.establishment_members (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (establishment_id, user_id)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.establishment_members TO authenticated;
GRANT ALL ON public.establishment_members TO service_role;
ALTER TABLE public.establishment_members ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.user_roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  role public.app_role NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, establishment_id, role)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_roles TO authenticated;
GRANT ALL ON public.user_roles TO service_role;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

CREATE INDEX establishments_owner_idx ON public.establishments(owner_id);
CREATE INDEX establishment_members_user_establishment_idx ON public.establishment_members(user_id, establishment_id);
CREATE INDEX establishment_members_establishment_idx ON public.establishment_members(establishment_id);
CREATE INDEX user_roles_user_establishment_idx ON public.user_roles(user_id, establishment_id);
CREATE INDEX user_roles_establishment_role_idx ON public.user_roles(establishment_id, role);

CREATE OR REPLACE FUNCTION public.user_establishment_ids()
RETURNS SETOF uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT establishment_id FROM public.establishment_members WHERE user_id = (select auth.uid());
$$;
REVOKE EXECUTE ON FUNCTION public.user_establishment_ids() FROM public, anon;
GRANT EXECUTE ON FUNCTION public.user_establishment_ids() TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.has_establishment_role(_establishment_id uuid, _roles public.app_role[])
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = (select auth.uid())
      AND establishment_id = _establishment_id
      AND role = ANY(_roles)
  );
$$;
REVOKE EXECUTE ON FUNCTION public.has_establishment_role(uuid, public.app_role[]) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.has_establishment_role(uuid, public.app_role[]) TO authenticated, service_role;
