--
-- PostgreSQL database dump
--

\restrict 6XhcQrpY48iA0PngFbQV2nmhelV8G3wgnNCkygZL8yRWGUIMNVGTS9ZIZBjsccn

-- Dumped from database version 16.13 (Ubuntu 16.13-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.13 (Ubuntu 16.13-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: add_book(text, numeric, integer, text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.add_book(b_name text, b_price numeric, quant integer, a_name text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
b_id BIGINT; a_id BIGINT;
BEGIN
INSERT INTO books(book_name, book_price, quantity)
VALUES(b_name, b_price, quant)
RETURNING book_id INTO b_id;
INSERT INTO authors(author_name)
VALUES(a_name) ON CONFLICT ON CONSTRAINT unique_author DO NOTHING
RETURNING author_id INTO a_id; IF a_id IS NULL THEN SELECT author_id INTO a_id FROM authors WHERE author_name = a_name; END IF;
INSERT INTO book_authors(book_id, author_id)
VALUES(b_id, a_id);
END;
$$;


ALTER FUNCTION public.add_book(b_name text, b_price numeric, quant integer, a_name text) OWNER TO postgres;

--
-- Name: add_existing_customer_order(text, text[], integer[]); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.add_existing_customer_order(name text, book_names text[], quantities integer[]) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE c_id BIGINT; p_id BIGINT; ord_id BIGINT; a_id BIGINT; b_id BIGINT; price NUMERIC(5,2); i INT;
BEGIN
SELECT customer_id INTO c_id FROM customers WHERE customer_name = name; IF c_id IS NULL THEN RAISE EXCEPTION 'Customer nto found: %', name; END IF;
SELECT payment_id INTO p_id FROM payment_methods WHERE customer_id = c_id;
SELECT address_id INTO a_id FROM addresses WHERE customer_id = c_id;
INSERT INTO orders(order_status, customer_id, address_id, payment_id)
VALUES('pending', c_id, a_id, p_id)
RETURNING order_id INTO ord_id;
FOR i IN 1 .. array_length(book_names, 1) LOOP
SELECT book_id, book_price INTO b_id, price FROM books WHERE book_name = book_names[i];
IF b_id IS NULL THEN
RAISE EXCEPTION 'Book Not Found: %', book_names[i];
END IF;
INSERT INTO order_items(order_id, book_id, quantity, book_price_at_purchase)
VALUES(ord_id, b_id, quantities[i], price);
END LOOP;
END;
$$;


ALTER FUNCTION public.add_existing_customer_order(name text, book_names text[], quantities integer[]) OWNER TO postgres;

--
-- Name: add_new_customer_order(text, text, text, text, text, character, character, character varying, character varying, character, text[], integer[]); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.add_new_customer_order(name text, number text, email text, address text, city text, state character, zip character, p_method character varying, p_type character varying, last_four character, book_names text[], quantities integer[]) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
cust_id BIGINT; addr_id BIGINT; p_id BIGINT; ord_id BIGINT; b_id BIGINT; price NUMERIC(5,2); i INT;
BEGIN
INSERT INTO customers(customer_name, customer_number, customer_email)
VALUES(name, number, email)

ON CONFLICT ON CONSTRAINT unique_email_number DO NOTHING
RETURNING customer_id INTO cust_id;
INSERT INTO addresses(street_address, city, state, zip, customer_id)
VALUES(address, city, state, zip, cust_id)
RETURNING address_id INTO addr_id;
INSERT INTO payment_methods(payment_method, card_type, last_four_card, customer_id)
VALUES(p_method, p_type, last_four, cust_id)
RETURNING payment_id INTO p_id;
INSERT INTO orders(order_status, customer_id, address_id, payment_id)
VALUES('pending', cust_id, addr_id, p_id)
RETURNING order_id INTO ord_id;

FOR i IN 1 .. array_length(book_names, 1) LOOP
SELECT book_id, book_price INTO b_id, price FROM books WHERE book_name = book_names[i];
IF b_id IS NULL THEN 
RAISE EXCEPTION 'Book Not Found: %', book_names[i];
END IF;

INSERT INTO order_items(order_id, book_id, quantity, book_price_at_purchase)
VALUES(ord_id, b_id, quantities[i], price);
END LOOP;
END;
$$;


ALTER FUNCTION public.add_new_customer_order(name text, number text, email text, address text, city text, state character, zip character, p_method character varying, p_type character varying, last_four character, book_names text[], quantities integer[]) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: addresses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.addresses (
    address_id bigint NOT NULL,
    street_address character varying(100) NOT NULL,
    city character varying(50) NOT NULL,
    state character(2) NOT NULL,
    zip character(5) NOT NULL,
    customer_id bigint NOT NULL,
    CONSTRAINT state_check CHECK (((state)::text = ANY (ARRAY['AL'::text, 'AK'::text, 'AZ'::text, 'AR'::text, 'AS'::text, 'CA'::text, 'CO'::text, 'CT'::text, 'DE'::text, 'DC'::text, 'FL'::text, 'GA'::text, 'HI'::text, 'ID'::text, 'IL'::text, 'IN'::text, 'IA'::text, 'KS'::text, 'KY'::text, 'LA'::text, 'ME'::text, 'MD'::text, 'MA'::text, 'MI'::text, 'MN'::text, 'MS'::text, 'MO'::text, 'MT'::text, 'NE'::text, 'NV'::text, 'NH'::text, 'NJ'::text, 'NY'::text, 'NM'::text, 'NC'::text, 'ND'::text, 'OH'::text, 'OK'::text, 'OR'::text, 'PA'::text, 'RI'::text, 'SC'::text, 'SD'::text, 'TN'::text, 'TX'::text, 'UT'::text, 'VT'::text, 'VA'::text, 'WA'::text, 'WI'::text, 'WV'::text, 'WY'::text])))
);


ALTER TABLE public.addresses OWNER TO postgres;

--
-- Name: addresses_address_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.addresses_address_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.addresses_address_id_seq OWNER TO postgres;

--
-- Name: addresses_address_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.addresses_address_id_seq OWNED BY public.addresses.address_id;


--
-- Name: authors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.authors (
    author_id bigint NOT NULL,
    author_name character varying(100) NOT NULL
);


ALTER TABLE public.authors OWNER TO postgres;

--
-- Name: authors_author_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.authors_author_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.authors_author_id_seq OWNER TO postgres;

--
-- Name: authors_author_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.authors_author_id_seq OWNED BY public.authors.author_id;


--
-- Name: book_authors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.book_authors (
    book_id bigint NOT NULL,
    author_id bigint NOT NULL
);


ALTER TABLE public.book_authors OWNER TO postgres;

--
-- Name: authors_without_books; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.authors_without_books AS
 SELECT a.author_name
   FROM (public.authors a
     LEFT JOIN public.book_authors ba ON ((ba.author_id = a.author_id)))
  WHERE (ba.book_id IS NULL);


ALTER VIEW public.authors_without_books OWNER TO postgres;

--
-- Name: books; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.books (
    book_id bigint NOT NULL,
    book_name character varying(100) NOT NULL,
    book_price numeric(5,2) NOT NULL,
    quantity integer NOT NULL,
    CONSTRAINT book_price_check CHECK ((book_price > (0)::numeric))
);


ALTER TABLE public.books OWNER TO postgres;

--
-- Name: book_author_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.book_author_view AS
 SELECT b.book_name,
    a.author_name
   FROM ((public.book_authors ba
     JOIN public.books b ON ((ba.book_id = b.book_id)))
     JOIN public.authors a ON ((ba.author_id = a.author_id)));


ALTER VIEW public.book_author_view OWNER TO postgres;

--
-- Name: books_book_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.books_book_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.books_book_id_seq OWNER TO postgres;

--
-- Name: books_book_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.books_book_id_seq OWNED BY public.books.book_id;


--
-- Name: books_without_authors; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.books_without_authors AS
 SELECT b.book_name
   FROM (public.books b
     LEFT JOIN public.book_authors ba ON ((b.book_id = ba.book_id)))
  WHERE (ba.book_id IS NULL);


ALTER VIEW public.books_without_authors OWNER TO postgres;

--
-- Name: customers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customers (
    customer_id bigint NOT NULL,
    customer_name character varying(100) NOT NULL,
    customer_number character varying(20) NOT NULL,
    customer_email character varying(50) NOT NULL
);


ALTER TABLE public.customers OWNER TO postgres;

--
-- Name: order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_items (
    book_id bigint NOT NULL,
    order_id bigint NOT NULL,
    quantity integer NOT NULL,
    book_price_at_purchase numeric(5,2) NOT NULL,
    CONSTRAINT quantity_check CHECK ((quantity > 0))
);


ALTER TABLE public.order_items OWNER TO postgres;

--
-- Name: orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.orders (
    order_id bigint NOT NULL,
    order_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    shipment_date date,
    expected_delivery_date date,
    order_status character varying(30) NOT NULL,
    customer_id bigint,
    address_id bigint,
    payment_id bigint,
    CONSTRAINT check_order_status CHECK (((order_status)::text = ANY (ARRAY[('pending'::character varying)::text, ('awaiting_payment'::character varying)::text, ('paid'::character varying)::text, ('shipped'::character varying)::text, ('delivered'::character varying)::text, ('cancelled'::character varying)::text]))),
    CONSTRAINT delivery_check CHECK ((expected_delivery_date > shipment_date))
);


ALTER TABLE public.orders OWNER TO postgres;

--
-- Name: customer_books; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.customer_books AS
 SELECT c.customer_name,
    o.order_id,
    b.book_name
   FROM (((public.customers c
     JOIN public.orders o ON ((c.customer_id = o.customer_id)))
     JOIN public.order_items oi ON ((o.order_id = oi.order_id)))
     JOIN public.books b ON ((oi.book_id = b.book_id)));


ALTER VIEW public.customer_books OWNER TO postgres;

--
-- Name: customer_orders; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.customer_orders AS
 SELECT c.customer_id,
    c.customer_name,
    o.order_id,
    o.order_date,
    b.book_name
   FROM (((public.customers c
     JOIN public.orders o ON ((c.customer_id = o.customer_id)))
     JOIN public.order_items oi ON ((o.order_id = oi.order_id)))
     JOIN public.books b ON ((oi.book_id = b.book_id)));


ALTER VIEW public.customer_orders OWNER TO postgres;

--
-- Name: customers_customer_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.customers_customer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.customers_customer_id_seq OWNER TO postgres;

--
-- Name: customers_customer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.customers_customer_id_seq OWNED BY public.customers.customer_id;


--
-- Name: orders_order_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.orders_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_order_id_seq OWNER TO postgres;

--
-- Name: orders_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.orders_order_id_seq OWNED BY public.orders.order_id;


--
-- Name: payment_methods; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_methods (
    payment_id bigint NOT NULL,
    payment_method character varying(25) NOT NULL,
    card_type character varying(25) NOT NULL,
    last_four_card character(4) NOT NULL,
    customer_id bigint NOT NULL,
    CONSTRAINT payment_type_check CHECK (((card_type)::text = ANY (ARRAY[('mastercard'::character varying)::text, ('visa'::character varying)::text, ('american express'::character varying)::text, ('chase'::character varying)::text, ('discover'::character varying)::text, ('jcb'::character varying)::text, ('union pay'::character varying)::text])))
);


ALTER TABLE public.payment_methods OWNER TO postgres;

--
-- Name: payment_methods_payment_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.payment_methods_payment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.payment_methods_payment_id_seq OWNER TO postgres;

--
-- Name: payment_methods_payment_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.payment_methods_payment_id_seq OWNED BY public.payment_methods.payment_id;


--
-- Name: addresses address_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.addresses ALTER COLUMN address_id SET DEFAULT nextval('public.addresses_address_id_seq'::regclass);


--
-- Name: authors author_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.authors ALTER COLUMN author_id SET DEFAULT nextval('public.authors_author_id_seq'::regclass);


--
-- Name: books book_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.books ALTER COLUMN book_id SET DEFAULT nextval('public.books_book_id_seq'::regclass);


--
-- Name: customers customer_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers ALTER COLUMN customer_id SET DEFAULT nextval('public.customers_customer_id_seq'::regclass);


--
-- Name: orders order_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders ALTER COLUMN order_id SET DEFAULT nextval('public.orders_order_id_seq'::regclass);


--
-- Name: payment_methods payment_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_methods ALTER COLUMN payment_id SET DEFAULT nextval('public.payment_methods_payment_id_seq'::regclass);


--
-- Data for Name: addresses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.addresses (address_id, street_address, city, state, zip, customer_id) FROM stdin;
3	5602 Oakcrest Drive	Tulsa	OK	45673	6
5	323 Nutjob Lane	Seattle	WA	32499	8
9	44 bald lane	denver	CO	15777	13
\.


--
-- Data for Name: authors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.authors (author_id, author_name) FROM stdin;
1	George Orwell
2	Marcus Aurelius
3	C.S. Lewis
4	John Steinbeck
5	J.K. Rowling
6	J.R.R. Tolkein
7	China Mieville
8	Purna Chander Rao. Kathula
9	Rick Warren
10	Tom Holladay
11	Stu Epperson Jr.
13	Mike Ma
14	Jack Donovan
15	Chad Engellend
16	John Milton
17	Alex Ferguson
18	Arsene Wenger
22	Kieran Vale
\.


--
-- Data for Name: book_authors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.book_authors (book_id, author_id) FROM stdin;
2	1
6	5
7	5
8	5
9	5
10	5
11	5
12	5
14	6
15	6
16	6
20	10
22	13
19	9
4	3
21	11
13	6
5	4
23	16
24	17
26	18
3	2
17	7
25	15
18	8
27	14
33	13
34	22
\.


--
-- Data for Name: books; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.books (book_id, book_name, book_price, quantity) FROM stdin;
2	1984	24.99	100
3	Meditations	27.99	45
4	Mere Christianity	17.99	75
5	The Grapes of Wrath	14.99	25
6	Harry Potter and the Sorcerer's Stone	23.99	100
7	Harry Potter and the Chamber of Secrets	24.99	100
8	Harry Potter and the Prisoner of Azkaban	24.99	100
9	Harry Potter and the Goblet of Fire	27.99	100
10	Harry Potter and the Order of the Phoenix	27.99	100
11	Harry Potter and the Half-Blood Prince	26.99	100
12	Harry Potter and the Deathly Hallows	29.99	100
13	The Hobbit	24.99	200
14	The Lord of the Rings: The Fellowship of the Ring	23.99	70
15	The Lord of the Rings: The Two Towers	24.99	70
16	The Lord of the Rings: The Return of the King	24.99	100
17	October	18.99	21
18	Data Analysis and Visualization with Pandas	30.99	24
19	The Purpose Driven Life	19.99	12
21	The Cradle to the Cross	13.99	11
22	Harassment Architecture	17.99	27
23	Paradise Lost	22.99	29
24	Leading	26.99	63
25	Phenomenology	16.99	24
26	My Life and Lessons in Red and White	23.99	44
20	The Relationship Principles of Jesus	22.99	25
27	The Way of Men	13.99	27
33	Gothic Violence	14.99	5
34	Protocol Black	17.95	23
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customers (customer_id, customer_name, customer_number, customer_email) FROM stdin;
6	Zachary Budday	412-382-2922	zachs_fake_email@gmail.com
8	Christopher Powell	412-382-2923	chris_fake_email@gmail.com
9	Dylan Freese	999-999-9999	dylan_email@gmail.com
13	John Smith	412-666-6666	jsmith@outlook.com
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_items (book_id, order_id, quantity, book_price_at_purchase) FROM stdin;
2	2	1	24.99
13	2	1	27.99
25	4	1	14.99
27	4	1	17.99
4	4	1	19.99
14	7	1	23.99
13	10	1	24.99
19	10	1	19.99
33	10	1	14.99
13	11	1	24.99
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.orders (order_id, order_date, shipment_date, expected_delivery_date, order_status, customer_id, address_id, payment_id) FROM stdin;
2	2026-02-11 07:21:00	\N	\N	pending	6	3	2
4	2026-02-12 12:12:08.576948	\N	\N	pending	8	5	4
7	2026-02-12 12:25:59.163507	\N	\N	pending	6	3	2
10	2026-03-10 19:45:10.207498	\N	\N	pending	13	9	8
11	2026-03-18 18:39:24.991975	\N	\N	pending	6	3	2
\.


--
-- Data for Name: payment_methods; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_methods (payment_id, payment_method, card_type, last_four_card, customer_id) FROM stdin;
2	credit card	visa	4444	6
4	credit card	visa	4562	8
8	credit	visa	4434	13
\.


--
-- Name: addresses_address_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.addresses_address_id_seq', 9, true);


--
-- Name: authors_author_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.authors_author_id_seq', 22, true);


--
-- Name: books_book_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.books_book_id_seq', 34, true);


--
-- Name: customers_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customers_customer_id_seq', 13, true);


--
-- Name: orders_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.orders_order_id_seq', 11, true);


--
-- Name: payment_methods_payment_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.payment_methods_payment_id_seq', 8, true);


--
-- Name: addresses address_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT address_pk PRIMARY KEY (address_id);


--
-- Name: authors author_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.authors
    ADD CONSTRAINT author_pk PRIMARY KEY (author_id);


--
-- Name: books book_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT book_pk PRIMARY KEY (book_id);


--
-- Name: customers customer_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customer_pk PRIMARY KEY (customer_id);


--
-- Name: order_items order_item_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_item_pk PRIMARY KEY (book_id, order_id);


--
-- Name: orders order_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT order_pk PRIMARY KEY (order_id);


--
-- Name: payment_methods payment_pk; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_methods
    ADD CONSTRAINT payment_pk PRIMARY KEY (payment_id);


--
-- Name: authors unique_author; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.authors
    ADD CONSTRAINT unique_author UNIQUE (author_name);


--
-- Name: customers unique_email_number; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT unique_email_number UNIQUE (customer_email, customer_number);


--
-- Name: addresses addresses_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(customer_id);


--
-- Name: book_authors book_authors_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.authors(author_id);


--
-- Name: book_authors book_authors_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id);


--
-- Name: order_items order_fk; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_fk FOREIGN KEY (order_id) REFERENCES public.orders(order_id) ON DELETE CASCADE;


--
-- Name: order_items order_items_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id);


--
-- Name: orders orders_address_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_address_id_fkey FOREIGN KEY (address_id) REFERENCES public.addresses(address_id);


--
-- Name: orders orders_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(customer_id);


--
-- Name: orders orders_payment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payment_methods(payment_id);


--
-- Name: payment_methods payment_methods_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_methods
    ADD CONSTRAINT payment_methods_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(customer_id);


--
-- PostgreSQL database dump complete
--

\unrestrict 6XhcQrpY48iA0PngFbQV2nmhelV8G3wgnNCkygZL8yRWGUIMNVGTS9ZIZBjsccn

