CREATE TABLE public.offices (
    office_id serial PRIMARY KEY,
    city varchar(100) NOT NULL,
    address varchar(255) NOT NULL,
    phone varchar(20)
);

CREATE TABLE public.clients (
    client_id serial PRIMARY KEY,
    first_name varchar(100) NOT NULL,
    last_name varchar(100) NOT NULL,
    phone varchar(20),
    email varchar(100),
    client_type varchar(50)
);

CREATE TABLE public.realtors (
    realtor_id serial PRIMARY KEY,
    first_name varchar(100) NOT NULL,
    last_name varchar(100) NOT NULL,
    phone varchar(20),
    email varchar(100),
    office_id integer                    REFERENCES public.offices(office_id)
);

CREATE TABLE public.properties (
    property_id serial PRIMARY KEY,
    realtor_id integer                   REFERENCES public.realtors(realtor_id),
    client_id integer                    REFERENCES public.clients(client_id),
    property_type varchar(100),
    address varchar(255),
    area varchar(50),
    rooms integer,
    price numeric(15,2)
);

CREATE TABLE public.viewing (
    viewing_id serial PRIMARY KEY,
    property_id integer                    REFERENCES public.properties(property_id),
    client_id integer                      REFERENCES public.clients(client_id),
    realtor_id integer                     REFERENCES public.realtors(realtor_id),
    viewing_date timestamp without time zone,
    status varchar(50)
);

CREATE TABLE public.deals (
    deal_id serial PRIMARY KEY,
    property_id integer                     REFERENCES public.properties(property_id),
    client_id integer                       REFERENCES public.clients(client_id),
    realtor_id integer                      REFERENCES public.realtors(realtor_id),
    deal_date timestamp without time zone,
    deal_type varchar(50),
    final_price numeric(15,2),
    commission numeric(15,2)
);

CREATE TABLE public.payments (
    payment_id serial PRIMARY KEY,
    deal_id integer NOT NULL                REFERENCES public.deals(deal_id),
    amount numeric(15,2) NOT NULL,
    payment_date timestamp without time zone,
    payment_method varchar(50)
);
