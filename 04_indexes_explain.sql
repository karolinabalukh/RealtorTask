-- пошук за типом нерухомості та діапазоном цін
EXPLAIN ANALYZE
SELECT property_id, address, area, rooms, price
FROM public.properties
WHERE property_type = 'apartment' AND price BETWEEN 50000 AND 120000;

-- усі угоди конкретного рієлтора за період
EXPLAIN ANALYZE
SELECT d.deal_id, d.deal_date, d.final_price, p.address
FROM public.deals d
JOIN public.properties p ON d.property_id = p.property_id
WHERE d.realtor_id = 1001 AND d.deal_date >= '2026-01-01';

-- заплановані перегляди на найближчі дати
EXPLAIN ANALYZE
SELECT viewing_id, property_id, client_id, viewing_date
FROM public.viewing
WHERE status = 'scheduled'
ORDER BY viewing_date;




CREATE INDEX idx_properties_type_price
ON public.properties (property_type, price);

CREATE INDEX idx_deals_realtor_date
ON public.deals (realtor_id, deal_date DESC);

CREATE INDEX idx_viewing_scheduled_date
ON public.viewing (viewing_date)
WHERE status = 'scheduled';



ANALYZE public.properties;
ANALYZE public.deals;
ANALYZE public.viewing;



EXPLAIN ANALYZE
SELECT property_id, address, area, rooms, price
FROM public.properties
WHERE property_type = 'apartment' AND price BETWEEN 50000 AND 120000;

EXPLAIN ANALYZE
SELECT d.deal_id, d.deal_date, d.final_price, p.address
FROM public.deals d
JOIN public.properties p ON d.property_id = p.property_id
WHERE d.realtor_id = 1001 AND d.deal_date >= '2026-01-01';

EXPLAIN ANALYZE
SELECT viewing_id, property_id, client_id, viewing_date
FROM public.viewing
WHERE status = 'scheduled'
ORDER BY viewing_date;
