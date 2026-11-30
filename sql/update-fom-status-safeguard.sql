CREATE OR REPLACE FUNCTION set_delivered_at_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF LOWER(NEW.fom_delivery_status::text) = 'delivered' THEN
      NEW.delivered_at = COALESCE(NEW.delivered_at, NOW());
    ELSE
      NEW.delivered_at = NULL;
    END IF;
    RETURN NEW;
  END IF;

  IF TG_OP = 'UPDATE' THEN
    IF LOWER(NEW.fom_delivery_status::text) = 'delivered' THEN
      NEW.delivered_at = COALESCE(NEW.delivered_at, OLD.delivered_at, NOW());
    ELSE
      NEW.delivered_at = NULL;
    END IF;
    RETURN NEW;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_set_delivered_at ON public.orders;
CREATE TRIGGER trg_set_delivered_at
BEFORE UPDATE OR INSERT ON public.orders
FOR EACH ROW
EXECUTE FUNCTION set_delivered_at_timestamp();
