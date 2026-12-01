-- вільні нерухомості -> ті яких ще немає в таблиці угод
CREATE OR REPLACE VIEW public.v_available_properties AS
SELECT 
    p.property_id,
    p.property_type,
    p.address,
    p.area,
    p.rooms,
    p.price,
    c.first_name AS owner_first_name,
    c.last_name AS owner_last_name,
    c.phone AS owner_phone,
    r.first_name AS realtor_first_name,
    r.last_name AS realtor_last_name,
    o.city AS office_city
FROM public.properties p
JOIN public.clients c ON p.client_id = c.client_id
LEFT JOIN public.realtors r ON p.realtor_id = r.realtor_id
LEFT JOIN public.offices o ON r.office_id = o.office_id
LEFT JOIN public.deals d ON p.property_id = d.property_id
WHERE d.deal_id IS NULL;

-- угоди -> скільки вже сплачено і скільки залишилося доплатити
CREATE OR REPLACE VIEW public.v_deals_financial_summary AS
SELECT 
    d.deal_id,
    d.deal_date,
    d.deal_type,
    p.address AS property_address,
    c.first_name AS client_first_name,
    c.last_name AS client_last_name,
    r.first_name AS realtor_first_name,
    r.last_name AS realtor_last_name,
    d.final_price,
    d.commission,
    COALESCE(SUM(pay.amount), 0) AS total_paid,
    d.final_price - COALESCE(SUM(pay.amount), 0) AS remaining_balance
FROM public.deals d
JOIN public.properties p ON d.property_id = p.property_id
JOIN public.clients c ON d.client_id = c.client_id
JOIN public.realtors r ON d.realtor_id = r.realtor_id
LEFT JOIN public.payments pay ON d.deal_id = pay.deal_id
GROUP BY d.deal_id, p.address, c.first_name, c.last_name, r.first_name, r.last_name;

-- статистика рієлтора ->  угоди, сума продажів і їх комісія
CREATE OR REPLACE VIEW public.v_realtors_performance AS
SELECT 
    r.realtor_id,
    r.first_name,
    r.last_name,
    o.city AS office_city,
    COUNT(d.deal_id) AS closed_deals,
    COALESCE(SUM(d.final_price), 0) AS total_sales_amount,
    COALESCE(SUM(d.commission), 0) AS total_commission_earned
FROM public.realtors r
LEFT JOIN public.offices o ON r.office_id = o.office_id
LEFT JOIN public.deals d ON r.realtor_id = d.realtor_id
GROUP BY r.realtor_id, o.city;





SELECT * FROM public.v_available_properties;
SELECT * FROM public.v_deals_financial_summary WHERE remaining_balance > 0;
SELECT * FROM public.v_realtors_performance ORDER BY total_sales_amount DESC;
