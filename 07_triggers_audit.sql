-- автоматичний розрахунок суми комісії при створенні або зміні угоди         (якщо вказано фінальну ціну та відсоток комісії, сума рахується сама)
CREATE OR REPLACE FUNCTION public.trg_calculate_commission()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.commission_rate IS NOT NULL AND NEW.commission_rate > 0 THEN
        NEW.commission := ROUND(NEW.final_price * (NEW.commission_rate / 100), 2);
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_deals_calculate_commission
BEFORE INSERT OR UPDATE OF final_price, commission_rate ON public.deals
FOR EACH ROW
EXECUTE FUNCTION public.trg_calculate_commission();



-- заборона оформлення повторної угоди на вже проданий об'єкт         (якщо по цій нерухомості вже є угода продажу, база заблокує нову вставку)
CREATE OR REPLACE FUNCTION public.trg_prevent_double_sale()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1 
        FROM public.deals 
        WHERE property_id = NEW.property_id 
          AND deal_type = 'sale'
    ) THEN
        RAISE EXCEPTION 'Об’єкт нерухомості з ID % вже продано!', NEW.property_id;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_deals_prevent_double_sale
BEFORE INSERT ON public.deals
FOR EACH ROW
EXECUTE FUNCTION public.trg_prevent_double_sale();


-- автоматичне закриття запланованих переглядів після укладення угоди        (коли об'єкт купують/орендують, усі його активні перегляди стають 'cancelled')
CREATE OR REPLACE FUNCTION public.trg_cancel_viewings_after_deal()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE public.viewing
    SET status = 'cancelled'
    WHERE property_id = NEW.property_id
      AND status = 'scheduled';
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_deals_cancel_viewings
AFTER INSERT ON public.deals
FOR EACH ROW
EXECUTE FUNCTION public.trg_cancel_viewings_after_deal();
