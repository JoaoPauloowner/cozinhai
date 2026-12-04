CREATE POLICY orders_select_members ON public.orders FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY orders_insert_staff ON public.orders FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY orders_update_staff ON public.orders FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY orders_delete_owner ON public.orders FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY order_items_select_members ON public.order_items FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY order_items_insert_staff ON public.order_items FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY order_items_update_staff ON public.order_items FOR UPDATE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[])) WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));
CREATE POLICY order_items_delete_owner ON public.order_items FOR DELETE TO authenticated USING (public.has_establishment_role(establishment_id, array['owner']::public.app_role[]));
CREATE POLICY history_select_members ON public.order_status_history FOR SELECT TO authenticated USING (establishment_id IN (select public.user_establishment_ids()));
CREATE POLICY history_insert_staff ON public.order_status_history FOR INSERT TO authenticated WITH CHECK (public.has_establishment_role(establishment_id, array['owner', 'attendant']::public.app_role[]));

CREATE OR REPLACE FUNCTION public.change_order_status(_order_id uuid, _new_status public.order_status, _note text DEFAULT NULL)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  target_order public.orders%ROWTYPE;
  allowed boolean := false;
BEGIN
  SELECT * INTO target_order FROM public.orders WHERE id = _order_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Order not found';
  END IF;
  IF NOT public.has_establishment_role(target_order.establishment_id, array['owner', 'attendant', 'kitchen']::public.app_role[]) THEN
    RAISE EXCEPTION 'Forbidden';
  END IF;
  allowed := CASE target_order.status
    WHEN 'received' THEN _new_status IN ('confirmed', 'cancelled')
    WHEN 'confirmed' THEN _new_status IN ('preparing', 'cancelled')
    WHEN 'preparing' THEN _new_status IN ('ready', 'cancelled')
    WHEN 'ready' THEN _new_status IN ('out_for_delivery', 'completed')
    WHEN 'out_for_delivery' THEN _new_status = 'completed'
    ELSE false
  END;
  IF NOT allowed THEN
    RAISE EXCEPTION 'Invalid status transition from % to %', target_order.status, _new_status;
  END IF;
  UPDATE public.orders
  SET status = _new_status,
      confirmed_at = CASE WHEN _new_status = 'confirmed' THEN now() ELSE confirmed_at END,
      completed_at = CASE WHEN _new_status IN ('completed', 'cancelled') THEN now() ELSE completed_at END,
      updated_at = now()
  WHERE id = _order_id;
  INSERT INTO public.order_status_history (establishment_id, order_id, status, note, changed_by)
  VALUES (target_order.establishment_id, _order_id, _new_status, _note, auth.uid());
  RETURN _order_id;
END;
$$;
REVOKE EXECUTE ON FUNCTION public.change_order_status(uuid, public.order_status, text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.change_order_status(uuid, public.order_status, text) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.touch_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;
CREATE TRIGGER profiles_touch BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER establishments_touch BEFORE UPDATE ON public.establishments FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER menu_items_touch BEFORE UPDATE ON public.menu_items FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER customers_touch BEFORE UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER conversations_touch BEFORE UPDATE ON public.conversations FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER orders_touch BEFORE UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();
CREATE TRIGGER integrations_touch BEFORE UPDATE ON public.establishment_integrations FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();

CREATE INDEX item_options_establishment_idx ON public.item_options(establishment_id);
CREATE INDEX menu_items_category_idx ON public.menu_items(category_id);
