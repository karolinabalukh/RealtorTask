-- додавання нового клієнта-продавця та його об'єкта нерухомості 
BEGIN;

INSERT INTO public.clients (first_name, last_name, phone, email, client_type)
VALUES ('Олена', 'Ковальчук', '+380671112233', 'olena.kovalchuk@example.com', 'seller');

INSERT INTO public.properties (realtor_id, client_id, property_type, address, area, rooms, price)
VALUES (
    1000,
    currval('public.clients_client_id_seq'),
    'apartment',
    'м. Львів, вул. Городоцька 120',
    72.50,
    3,
    98000.00
);

COMMIT;


-- 2. Оформлення угоди продажу та першого платежу за нею (підстав вільний property_id)
BEGIN;

INSERT INTO public.deals (property_id, client_id, realtor_id, deal_type, final_price, commission_rate)
VALUES (1005, 1003, 1001, 'sale', 85000.00, 3.0);

INSERT INTO public.payments (deal_id, amount, payment_method)
VALUES (
    currval('public.deals_deal_id_seq'),
    25000.00,
    'bank_transfer'
);

COMMIT;







-- від'ємна ціна -> Тарас Бондаренко НЕ збережеться завдяки ROLLBACK
BEGIN;

INSERT INTO public.clients (first_name, last_name, phone, email, client_type)
VALUES ('Тарас', 'Бондаренко', '+380509998877', 'taras.bond@example.com', 'seller');

INSERT INTO public.properties (realtor_id, client_id, property_type, address, area, rooms, price)
VALUES (1000, currval('public.clients_client_id_seq'), 'apartment', 'м. Київ, вул. Хрещатик 1', 50.0, 2, -5000.00);

ROLLBACK;


-- неіснуючий client_id = 999999
BEGIN;

INSERT INTO public.viewing (property_id, client_id, realtor_id, viewing_date, status)
VALUES (1002, 999999, 1002, '2026-12-01 14:00:00', 'scheduled');

ROLLBACK;


-- повторний продаж уже проданого об'єкта 1005
BEGIN;

INSERT INTO public.deals (property_id, client_id, realtor_id, deal_type, final_price, commission_rate)
VALUES (1005, 1005, 1002, 'sale', 86000.00, 3.0);

ROLLBACK;
