-- розрахунок ціни за 1 кв. метр
CREATE OR REPLACE FUNCTION public.price_per_sqm(p_price numeric, p_area numeric)
RETURNS numeric
LANGUAGE sql
AS $$
    SELECT ROUND(p_price / p_area, 2);
$$;



-- залишок боргу за угодою
CREATE OR REPLACE FUNCTION public.deal_remaining_balance(p_deal_id integer)
RETURNS numeric
LANGUAGE sql
AS $$
    SELECT d.final_price - COALESCE(SUM(pay.amount), 0)
    FROM public.deals d
    LEFT JOIN public.payments pay ON d.deal_id = pay.deal_id
    WHERE d.deal_id = p_deal_id
    GROUP BY d.final_price;
$$;


-- створення нової угоди з автоматичним розрахунком суми комісії
CREATE OR REPLACE PROCEDURE public.create_deal(
    p_property_id integer,
    p_client_id integer,
    p_realtor_id integer,
    p_deal_type varchar,
    p_final_price numeric,
    p_commission_rate numeric
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_commission numeric(15,2);
BEGIN
    v_commission := ROUND(p_final_price * (p_commission_rate / 100), 2);

    INSERT INTO public.deals (
        property_id, client_id, realtor_id, deal_type, final_price, commission_rate, commission
    )
    VALUES (
        p_property_id, p_client_id, p_realtor_id, p_deal_type, p_final_price, p_commission_rate, v_commission
    );
END;
$$;



-- зміна статусу перегляду 
CREATE OR REPLACE PROCEDURE public.update_viewing_status(
    p_viewing_id integer,
    p_new_status varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE public.viewing
    SET status = p_new_status
    WHERE viewing_id = p_viewing_id;
END;
$$;









SELECT 
    property_id, 
    address, 
    price, 
    area, 
    public.price_per_sqm(price, area) AS price_per_sqm
FROM public.properties;


CREATE OR REPLACE VIEW public.v_deals_with_debt AS
SELECT 
    deal_id,
    deal_date,
    final_price,
    public.deal_remaining_balance(deal_id) AS remaining_balance
FROM public.deals;

SELECT * FROM public.v_deals_with_debt;

CALL public.create_deal(1000, 1001, 1000, 'sale', 120000.00, 3.0);
CALL public.update_viewing_status(1000, 'completed');
