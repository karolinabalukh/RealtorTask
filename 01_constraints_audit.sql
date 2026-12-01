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
    email varchar(100) UNIQUE,
    client_type varchar(50) NOT NULL CHECK (client_type IN ('buyer', 'seller', 'tenant', 'landlord'))
);

CREATE TABLE public.realtors (
    realtor_id serial PRIMARY KEY,
    first_name varchar(100) NOT NULL,
    last_name varchar(100) NOT NULL,
    phone varchar(20),
    email varchar(100) UNIQUE,
    office_id integer REFERENCES public.offices(office_id) ON DELETE SET NULL
);

CREATE TABLE public.properties (
    property_id serial PRIMARY KEY,
    realtor_id integer REFERENCES public.realtors(realtor_id) ON DELETE SET NULL,
    client_id integer NOT NULL REFERENCES public.clients(client_id) ON DELETE RESTRICT,
    property_type varchar(100) NOT NULL CHECK (property_type IN ('apartment', 'house', 'commercial', 'land')),
    address varchar(255) NOT NULL,
    area numeric(8,2) NOT NULL CHECK (area > 0),
    rooms integer NOT NULL CHECK (rooms >= 0),
    price numeric(15,2) NOT NULL CHECK (price > 0)
);

CREATE TABLE public.viewing (
    viewing_id serial PRIMARY KEY,
    property_id integer NOT NULL REFERENCES public.properties(property_id) ON DELETE RESTRICT,
    client_id integer NOT NULL REFERENCES public.clients(client_id) ON DELETE RESTRICT,
    realtor_id integer NOT NULL REFERENCES public.realtors(realtor_id) ON DELETE RESTRICT,
    viewing_date timestamp without time zone NOT NULL,
    status varchar(50) NOT NULL CHECK (status IN ('scheduled', 'completed', 'cancelled'))
);

CREATE TABLE public.deals (
    deal_id serial PRIMARY KEY,
    property_id integer NOT NULL REFERENCES public.properties(property_id) ON DELETE RESTRICT,
    client_id integer NOT NULL REFERENCES public.clients(client_id) ON DELETE RESTRICT,
    realtor_id integer NOT NULL REFERENCES public.realtors(realtor_id) ON DELETE RESTRICT,
    deal_date timestamp without time zone NOT NULL DEFAULT now(),
    deal_type varchar(50) NOT NULL CHECK (deal_type IN ('sale', 'rent')),
    final_price numeric(15,2) NOT NULL CHECK (final_price > 0),
    commission_rate numeric(5,2) NOT NULL DEFAULT 0 CHECK (commission_rate >= 0 AND commission_rate <= 100),
    commission numeric(15,2) NOT NULL DEFAULT 0 CHECK (commission >= 0)
);

CREATE TABLE public.payments (
    payment_id serial PRIMARY KEY,
    deal_id integer NOT NULL REFERENCES public.deals(deal_id) ON DELETE RESTRICT,
    amount numeric(15,2) NOT NULL CHECK (amount > 0),
    payment_date timestamp without time zone NOT NULL DEFAULT now(),
    payment_method varchar(50) NOT NULL CHECK (payment_method IN ('cash', 'card', 'bank_transfer'))
);
