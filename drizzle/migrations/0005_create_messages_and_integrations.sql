CREATE TABLE public.messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
  direction text NOT NULL CHECK (direction IN ('inbound', 'outbound')),
  provider_message_id text UNIQUE,
  body text NOT NULL DEFAULT '',
  message_type text NOT NULL DEFAULT 'text',
  delivery_status text NOT NULL DEFAULT 'accepted',
  provider_timestamps jsonb NOT NULL DEFAULT '{}'::jsonb,
  error jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.messages TO authenticated;
GRANT ALL ON public.messages TO service_role;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.establishment_integrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid NOT NULL REFERENCES public.establishments(id) ON DELETE CASCADE,
  provider text NOT NULL CHECK (provider IN ('whatsapp', 'pos')),
  external_account_id text,
  status text NOT NULL DEFAULT 'disconnected' CHECK (status IN ('connected', 'disconnected', 'error')),
  config jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.establishment_integrations TO authenticated;
GRANT ALL ON public.establishment_integrations TO service_role;
ALTER TABLE public.establishment_integrations ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.whatsapp_webhook_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  establishment_id uuid REFERENCES public.establishments(id) ON DELETE SET NULL,
  delivery_id text NOT NULL UNIQUE,
  event text NOT NULL,
  payload jsonb NOT NULL,
  received_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz,
  processing_error text,
  attempts integer NOT NULL DEFAULT 0,
  next_retry_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.whatsapp_webhook_events TO authenticated;
GRANT ALL ON public.whatsapp_webhook_events TO service_role;
ALTER TABLE public.whatsapp_webhook_events ENABLE ROW LEVEL SECURITY;

CREATE INDEX messages_conversation_created_idx ON public.messages(conversation_id, created_at);
CREATE INDEX messages_establishment_idx ON public.messages(establishment_id);
CREATE INDEX establishment_integrations_establishment_idx ON public.establishment_integrations(establishment_id);
CREATE INDEX establishment_integrations_provider_external_idx ON public.establishment_integrations(provider, external_account_id);
CREATE INDEX whatsapp_webhook_events_establishment_idx ON public.whatsapp_webhook_events(establishment_id);
CREATE INDEX whatsapp_webhook_events_pending_idx ON public.whatsapp_webhook_events(processed_at, next_retry_at) WHERE processed_at IS NULL;

CREATE POLICY messages_select_members ON public.messages FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY messages_insert_staff ON public.messages FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY messages_update_staff ON public.messages FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY messages_delete_owner ON public.messages FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY integrations_select_owner ON public.establishment_integrations FOR SELECT TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY integrations_insert_owner ON public.establishment_integrations FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY integrations_update_owner ON public.establishment_integrations FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY integrations_delete_owner ON public.establishment_integrations FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY webhook_events_select_members ON public.whatsapp_webhook_events FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));

ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
