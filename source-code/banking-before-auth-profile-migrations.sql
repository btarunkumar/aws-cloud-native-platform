--
-- PostgreSQL database dump
--

-- Dumped from database version 15.4 (Debian 15.4-2.pgdg120+1)
-- Dumped by pg_dump version 15.4 (Debian 15.4-2.pgdg120+1)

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
-- Name: account_status_enum; Type: TYPE; Schema: public; Owner: dbadmin
--

CREATE TYPE public.account_status_enum AS ENUM (
    'ACTIVE',
    'FROZEN',
    'CLOSED'
);


ALTER TYPE public.account_status_enum OWNER TO dbadmin;

--
-- Name: account_type_enum; Type: TYPE; Schema: public; Owner: dbadmin
--

CREATE TYPE public.account_type_enum AS ENUM (
    'CHECKING',
    'SAVINGS'
);


ALTER TYPE public.account_type_enum OWNER TO dbadmin;

--
-- Name: transaction_type_enum; Type: TYPE; Schema: public; Owner: dbadmin
--

CREATE TYPE public.transaction_type_enum AS ENUM (
    'CREDIT',
    'DEBIT'
);


ALTER TYPE public.transaction_type_enum OWNER TO dbadmin;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: accounts; Type: TABLE; Schema: public; Owner: dbadmin
--

CREATE TABLE public.accounts (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    account_type public.account_type_enum NOT NULL,
    available_balance numeric(19,4) DEFAULT 0.0000 NOT NULL,
    routing_number character varying(9) NOT NULL,
    account_number character varying(20) NOT NULL,
    status public.account_status_enum DEFAULT 'ACTIVE'::public.account_status_enum NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    iban character varying(34)
);


ALTER TABLE public.accounts OWNER TO dbadmin;

--
-- Name: accounts_id_seq; Type: SEQUENCE; Schema: public; Owner: dbadmin
--

CREATE SEQUENCE public.accounts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.accounts_id_seq OWNER TO dbadmin;

--
-- Name: accounts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dbadmin
--

ALTER SEQUENCE public.accounts_id_seq OWNED BY public.accounts.id;


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: dbadmin
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.flyway_schema_history OWNER TO dbadmin;

--
-- Name: flyway_schema_history_auth; Type: TABLE; Schema: public; Owner: dbadmin
--

CREATE TABLE public.flyway_schema_history_auth (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.flyway_schema_history_auth OWNER TO dbadmin;

--
-- Name: flyway_schema_history_profile; Type: TABLE; Schema: public; Owner: dbadmin
--

CREATE TABLE public.flyway_schema_history_profile (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


ALTER TABLE public.flyway_schema_history_profile OWNER TO dbadmin;

--
-- Name: transactions; Type: TABLE; Schema: public; Owner: dbadmin
--

CREATE TABLE public.transactions (
    id bigint NOT NULL,
    account_id bigint NOT NULL,
    transaction_type public.transaction_type_enum NOT NULL,
    amount numeric(19,4) NOT NULL,
    description character varying(255) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    idempotency_key character varying(255),
    CONSTRAINT transactions_amount_check CHECK ((amount >= (0)::numeric))
);


ALTER TABLE public.transactions OWNER TO dbadmin;

--
-- Name: transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: dbadmin
--

CREATE SEQUENCE public.transactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.transactions_id_seq OWNER TO dbadmin;

--
-- Name: transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: dbadmin
--

ALTER SEQUENCE public.transactions_id_seq OWNED BY public.transactions.id;


--
-- Name: accounts id; Type: DEFAULT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.accounts ALTER COLUMN id SET DEFAULT nextval('public.accounts_id_seq'::regclass);


--
-- Name: transactions id; Type: DEFAULT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.transactions ALTER COLUMN id SET DEFAULT nextval('public.transactions_id_seq'::regclass);


--
-- Data for Name: accounts; Type: TABLE DATA; Schema: public; Owner: dbadmin
--

COPY public.accounts (id, user_id, account_type, available_balance, routing_number, account_number, status, created_at, updated_at, iban) FROM stdin;
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: dbadmin
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	0	<< Flyway Baseline >>	BASELINE	<< Flyway Baseline >>	\N	dbadmin	2026-12-10 13:24:28.739546	0	t
2	1	Create Accounts Table	SQL	V1__Create_Accounts_Table.sql	1332148521	dbadmin	2026-12-10 13:24:29.094095	46	t
3	2	Create Transactions Table	SQL	V2__Create_Transactions_Table.sql	1549792133	dbadmin	2026-12-10 13:24:29.279882	36	t
4	6	Add Iban To Accounts	SQL	V6__Add_Iban_To_Accounts.sql	-866035514	dbadmin	2026-12-10 13:24:29.357886	24	t
5	8	Add Idempotency Key To Transactions	SQL	V8__Add_Idempotency_Key_To_Transactions.sql	-904466716	dbadmin	2026-12-10 13:24:29.421894	25	t
\.


--
-- Data for Name: flyway_schema_history_auth; Type: TABLE DATA; Schema: public; Owner: dbadmin
--

COPY public.flyway_schema_history_auth (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
\.


--
-- Data for Name: flyway_schema_history_profile; Type: TABLE DATA; Schema: public; Owner: dbadmin
--

COPY public.flyway_schema_history_profile (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	3	<< Flyway Baseline >>	BASELINE	<< Flyway Baseline >>	\N	dbadmin	2026-12-10 13:22:01.593803	0	t
\.


--
-- Data for Name: transactions; Type: TABLE DATA; Schema: public; Owner: dbadmin
--

COPY public.transactions (id, account_id, transaction_type, amount, description, created_at, idempotency_key) FROM stdin;
\.


--
-- Name: accounts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dbadmin
--

SELECT pg_catalog.setval('public.accounts_id_seq', 1, false);


--
-- Name: transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: dbadmin
--

SELECT pg_catalog.setval('public.transactions_id_seq', 1, false);


--
-- Name: accounts accounts_account_number_key; Type: CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_account_number_key UNIQUE (account_number);


--
-- Name: accounts accounts_iban_key; Type: CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_iban_key UNIQUE (iban);


--
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_auth flyway_schema_history_auth_pk; Type: CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.flyway_schema_history_auth
    ADD CONSTRAINT flyway_schema_history_auth_pk PRIMARY KEY (installed_rank);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: flyway_schema_history_profile flyway_schema_history_profile_pk; Type: CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.flyway_schema_history_profile
    ADD CONSTRAINT flyway_schema_history_profile_pk PRIMARY KEY (installed_rank);


--
-- Name: transactions transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_auth_s_idx; Type: INDEX; Schema: public; Owner: dbadmin
--

CREATE INDEX flyway_schema_history_auth_s_idx ON public.flyway_schema_history_auth USING btree (success);


--
-- Name: flyway_schema_history_profile_s_idx; Type: INDEX; Schema: public; Owner: dbadmin
--

CREATE INDEX flyway_schema_history_profile_s_idx ON public.flyway_schema_history_profile USING btree (success);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: dbadmin
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_accounts_user_id; Type: INDEX; Schema: public; Owner: dbadmin
--

CREATE INDEX idx_accounts_user_id ON public.accounts USING btree (user_id);


--
-- Name: idx_transactions_account_created; Type: INDEX; Schema: public; Owner: dbadmin
--

CREATE INDEX idx_transactions_account_created ON public.transactions USING btree (account_id, created_at DESC);


--
-- Name: ux_transactions_idempotency_key; Type: INDEX; Schema: public; Owner: dbadmin
--

CREATE UNIQUE INDEX ux_transactions_idempotency_key ON public.transactions USING btree (idempotency_key);


--
-- Name: transactions fk_transactions_account; Type: FK CONSTRAINT; Schema: public; Owner: dbadmin
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_account FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

