-- інформація про всі угоди
SELECT 
    d.deal_id,
    d.deal_date,
    d.deal_type,
    p.property_type,
    p.address AS property_address,
    c.first_name AS client_first_name,
    c.last_name AS client_last_name,
    r.first_name AS realtor_first_name,
    r.last_name AS realtor_last_name,
    o.city AS office_city,
    d.final_price,
    d.commission
FROM public.deals d
JOIN public.properties p ON d.property_id = p.property_id
JOIN public.clients c ON d.client_id = c.client_id
JOIN public.realtors r ON d.realtor_id = r.realtor_id
LEFT JOIN public.offices o ON r.office_id = o.office_id
ORDER BY d.deal_date DESC;

-- статистика продажів та комісій по кожному рієлтору
SELECT 
    r.realtor_id,
    r.first_name,
    r.last_name,
    o.city AS office_city,
    COUNT(d.deal_id) AS total_deals,
    SUM(d.final_price) AS total_sales_volume,
    SUM(d.commission) AS total_commission,
    ROUND(AVG(d.final_price), 2) AS avg_deal_price
FROM public.realtors r
LEFT JOIN public.offices o ON r.office_id = o.office_id
JOIN public.deals d ON r.realtor_id = d.realtor_id
GROUP BY r.realtor_id, r.first_name, r.last_name, o.city
HAVING COUNT(d.deal_id) >= 1
ORDER BY total_sales_volume DESC;

-- групи за типом  та угоди -> середня ціна за квадратний метр
SELECT 
    p.property_type,
    d.deal_type,
    COUNT(d.deal_id) AS deals_count,
    ROUND(AVG(p.area), 2) AS avg_area,
    ROUND(AVG(d.final_price), 2) AS avg_final_price,
    ROUND(AVG(d.final_price / p.area), 2) AS avg_price_per_sqm
FROM public.deals d
JOIN public.properties p ON d.property_id = p.property_id
GROUP BY p.property_type, d.deal_type
ORDER BY p.property_type, d.deal_type;

-- нерухомості, ціна яких вища за середню по їхньому типу
SELECT 
    p.property_id,
    p.property_type,
    p.address,
    p.area,
    p.rooms,
    p.price
FROM public.properties p
WHERE p.price > (
    SELECT AVG(p2.price)
    FROM public.properties p2
    WHERE p2.property_type = p.property_type
)
ORDER BY p.property_type, p.price DESC;

-- ходили на перегляди, але ще не уклали жодної угоди
SELECT 
    c.client_id,
    c.first_name,
    c.last_name,
    c.phone,
    c.email,
    COUNT(v.viewing_id) AS viewings_count
FROM public.clients c
JOIN public.viewing v ON c.client_id = v.client_id
WHERE c.client_id NOT IN (
    SELECT d.client_id 
    FROM public.deals d
)
GROUP BY c.client_id, c.first_name, c.last_name, c.phone, c.email
ORDER BY viewings_count DESC;
