SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: active_storage_attachments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.active_storage_attachments (
    id bigint NOT NULL,
    name character varying NOT NULL,
    record_type character varying NOT NULL,
    record_id bigint NOT NULL,
    blob_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: active_storage_attachments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.active_storage_attachments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: active_storage_attachments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.active_storage_attachments_id_seq OWNED BY public.active_storage_attachments.id;


--
-- Name: active_storage_blobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.active_storage_blobs (
    id bigint NOT NULL,
    key character varying NOT NULL,
    filename character varying NOT NULL,
    content_type character varying,
    metadata text,
    service_name character varying NOT NULL,
    byte_size bigint NOT NULL,
    checksum character varying,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: active_storage_blobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.active_storage_blobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: active_storage_blobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.active_storage_blobs_id_seq OWNED BY public.active_storage_blobs.id;


--
-- Name: active_storage_variant_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.active_storage_variant_records (
    id bigint NOT NULL,
    blob_id bigint NOT NULL,
    variation_digest character varying NOT NULL
);


--
-- Name: active_storage_variant_records_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.active_storage_variant_records_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: active_storage_variant_records_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.active_storage_variant_records_id_seq OWNED BY public.active_storage_variant_records.id;


--
-- Name: ar_internal_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ar_internal_metadata (
    key character varying NOT NULL,
    value character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: catalog_import_rows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.catalog_import_rows (
    id bigint NOT NULL,
    catalog_import_id bigint NOT NULL,
    product_id bigint,
    "position" integer DEFAULT 0 NOT NULL,
    data jsonb DEFAULT '{}'::jsonb NOT NULL,
    issues jsonb DEFAULT '[]'::jsonb NOT NULL,
    status character varying DEFAULT 'needs_review'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    low_confidence boolean DEFAULT false NOT NULL
);


--
-- Name: catalog_import_rows_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.catalog_import_rows_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: catalog_import_rows_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.catalog_import_rows_id_seq OWNED BY public.catalog_import_rows.id;


--
-- Name: catalog_imports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.catalog_imports (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    user_id bigint,
    source_kind character varying DEFAULT 'file'::character varying NOT NULL,
    source_text text,
    status character varying DEFAULT 'pending'::character varying NOT NULL,
    error text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.catalog_imports FORCE ROW LEVEL SECURITY;


--
-- Name: catalog_imports_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.catalog_imports_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: catalog_imports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.catalog_imports_id_seq OWNED BY public.catalog_imports.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    parent_id bigint,
    name_ar character varying NOT NULL,
    name_en character varying,
    description_ar text,
    description_en text,
    "position" integer DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.categories FORCE ROW LEVEL SECURITY;


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    phone character varying NOT NULL,
    name character varying,
    company_name character varying,
    vat_number character varying,
    address jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    email character varying,
    net_terms_days integer
);

ALTER TABLE ONLY public.customers FORCE ROW LEVEL SECURITY;


--
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customers_id_seq OWNED BY public.customers.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id bigint NOT NULL,
    order_id bigint NOT NULL,
    product_id bigint,
    "position" integer DEFAULT 0 NOT NULL,
    sku_snapshot character varying NOT NULL,
    name_ar_snapshot character varying NOT NULL,
    name_en_snapshot character varying,
    quantity integer NOT NULL,
    unit_price_halalas bigint NOT NULL,
    line_total_halalas bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    quote_request_id bigint,
    number character varying NOT NULL,
    status character varying DEFAULT 'pending_payment'::character varying NOT NULL,
    subtotal_halalas bigint DEFAULT 0 NOT NULL,
    discount_halalas bigint DEFAULT 0 NOT NULL,
    shipping_halalas bigint DEFAULT 0 NOT NULL,
    vat_halalas bigint DEFAULT 0 NOT NULL,
    total_halalas bigint DEFAULT 0 NOT NULL,
    paid_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL
);

ALTER TABLE ONLY public.orders FORCE ROW LEVEL SECURITY;


--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: page_visits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.page_visits (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    product_id bigint,
    path character varying NOT NULL,
    visitor_hash character varying NOT NULL,
    visited_on date NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.page_visits FORCE ROW LEVEL SECURITY;


--
-- Name: page_visits_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.page_visits_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: page_visits_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.page_visits_id_seq OWNED BY public.page_visits.id;


--
-- Name: payment_transactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_transactions (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    order_id bigint NOT NULL,
    provider character varying NOT NULL,
    method_type character varying NOT NULL,
    external_id character varying,
    status character varying DEFAULT 'initiated'::character varying NOT NULL,
    amount_halalas bigint NOT NULL,
    currency character varying DEFAULT 'SAR'::character varying NOT NULL,
    checkout_url character varying,
    idempotency_key character varying NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    raw_response jsonb DEFAULT '{}'::jsonb NOT NULL,
    paid_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.payment_transactions FORCE ROW LEVEL SECURITY;


--
-- Name: payment_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payment_transactions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payment_transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payment_transactions_id_seq OWNED BY public.payment_transactions.id;


--
-- Name: phone_otps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.phone_otps (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    phone character varying NOT NULL,
    code_digest character varying NOT NULL,
    expires_at timestamp(6) without time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    verified_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.phone_otps FORCE ROW LEVEL SECURITY;


--
-- Name: phone_otps_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.phone_otps_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: phone_otps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.phone_otps_id_seq OWNED BY public.phone_otps.id;


--
-- Name: pos_sync_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pos_sync_events (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    direction character varying DEFAULT 'outbound'::character varying NOT NULL,
    event_type character varying NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    status character varying DEFAULT 'pending'::character varying NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    last_error text,
    delivered_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.pos_sync_events FORCE ROW LEVEL SECURITY;


--
-- Name: pos_sync_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pos_sync_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pos_sync_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pos_sync_events_id_seq OWNED BY public.pos_sync_events.id;


--
-- Name: price_tiers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.price_tiers (
    id bigint NOT NULL,
    product_id bigint NOT NULL,
    min_quantity integer NOT NULL,
    unit_price_halalas bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT price_tiers_min_quantity_at_least_two CHECK ((min_quantity >= 2)),
    CONSTRAINT price_tiers_price_positive CHECK ((unit_price_halalas > 0))
);


--
-- Name: price_tiers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.price_tiers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: price_tiers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.price_tiers_id_seq OWNED BY public.price_tiers.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    category_id bigint,
    sku character varying NOT NULL,
    name_ar character varying NOT NULL,
    name_en character varying,
    description_ar text,
    description_en text,
    base_price_halalas bigint,
    min_order_qty integer DEFAULT 1 NOT NULL,
    show_price boolean,
    featured boolean DEFAULT false NOT NULL,
    status character varying DEFAULT 'draft'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    stock_qty integer DEFAULT 0 NOT NULL,
    external_pos_sku character varying,
    CONSTRAINT products_moq_positive CHECK ((min_order_qty >= 1)),
    CONSTRAINT products_price_not_negative CHECK ((base_price_halalas >= 0)),
    CONSTRAINT products_stock_not_negative CHECK ((stock_qty >= 0))
);

ALTER TABLE ONLY public.products FORCE ROW LEVEL SECURITY;


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: quote_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quote_events (
    id bigint NOT NULL,
    quote_request_id bigint NOT NULL,
    user_id bigint,
    actor_type character varying NOT NULL,
    action character varying NOT NULL,
    note text,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);


--
-- Name: quote_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.quote_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: quote_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.quote_events_id_seq OWNED BY public.quote_events.id;


--
-- Name: quote_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quote_items (
    id bigint NOT NULL,
    quote_request_id bigint NOT NULL,
    product_id bigint,
    "position" integer DEFAULT 0 NOT NULL,
    sku_snapshot character varying NOT NULL,
    name_ar_snapshot character varying NOT NULL,
    name_en_snapshot character varying,
    requested_qty integer NOT NULL,
    requested_unit_price_halalas bigint,
    quoted_qty integer,
    quoted_unit_price_halalas bigint,
    line_total_halalas bigint,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT quote_items_requested_qty_positive CHECK ((requested_qty >= 1))
);


--
-- Name: quote_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.quote_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: quote_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.quote_items_id_seq OWNED BY public.quote_items.id;


--
-- Name: quote_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quote_requests (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    reference_code character varying NOT NULL,
    public_token character varying NOT NULL,
    status character varying DEFAULT 'submitted'::character varying NOT NULL,
    buyer_notes text,
    merchant_notes text,
    rejection_reason text,
    subtotal_halalas bigint DEFAULT 0 NOT NULL,
    discount_halalas bigint DEFAULT 0 NOT NULL,
    shipping_halalas bigint DEFAULT 0 NOT NULL,
    vat_halalas bigint DEFAULT 0 NOT NULL,
    total_halalas bigint DEFAULT 0 NOT NULL,
    quoted_at timestamp(6) without time zone,
    expires_at timestamp(6) without time zone,
    responded_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.quote_requests FORCE ROW LEVEL SECURITY;


--
-- Name: quote_requests_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.quote_requests_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: quote_requests_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.quote_requests_id_seq OWNED BY public.quote_requests.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    ip_address character varying,
    user_agent character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sessions_id_seq OWNED BY public.sessions.id;


--
-- Name: stock_adjustments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_adjustments (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    product_id bigint NOT NULL,
    user_id bigint,
    delta integer NOT NULL,
    quantity_after integer NOT NULL,
    reason character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.stock_adjustments FORCE ROW LEVEL SECURITY;


--
-- Name: stock_adjustments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_adjustments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_adjustments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_adjustments_id_seq OWNED BY public.stock_adjustments.id;


--
-- Name: store_subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.store_subscriptions (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    plan character varying NOT NULL,
    provider character varying NOT NULL,
    external_customer_id character varying,
    external_subscription_id character varying,
    current_period_end timestamp(6) without time zone,
    cancel_at_period_end boolean DEFAULT false NOT NULL,
    last_event_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.store_subscriptions FORCE ROW LEVEL SECURITY;


--
-- Name: store_subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.store_subscriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: store_subscriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.store_subscriptions_id_seq OWNED BY public.store_subscriptions.id;


--
-- Name: stores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stores (
    id bigint NOT NULL,
    name_ar character varying NOT NULL,
    name_en character varying,
    description_ar text,
    description_en text,
    subdomain character varying NOT NULL,
    custom_domain character varying,
    email character varying,
    phone character varying,
    whatsapp_phone character varying,
    website character varying,
    country_code character varying DEFAULT 'SA'::character varying NOT NULL,
    region character varying,
    city character varying,
    district character varying,
    street character varying,
    building_number character varying,
    postal_code character varying,
    unified_number_700 character varying,
    cr_number character varying,
    vat_number character varying,
    zatca_enabled boolean DEFAULT false NOT NULL,
    show_prices_default boolean DEFAULT true NOT NULL,
    show_stock_default boolean DEFAULT false NOT NULL,
    fina_merchant_id character varying,
    subscription_status character varying DEFAULT 'trialing'::character varying NOT NULL,
    trial_ends_at timestamp(6) without time zone,
    theme_config jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    quote_sequence integer DEFAULT 0 NOT NULL,
    order_sequence integer DEFAULT 0 NOT NULL,
    onboarding_completed_at timestamp(6) without time zone,
    whatsapp_phone_number_id character varying,
    accept_bank_transfer boolean DEFAULT false NOT NULL,
    accept_cod boolean DEFAULT false NOT NULL,
    bank_name character varying,
    bank_account_name character varying,
    iban character varying,
    pos_sync_enabled boolean DEFAULT false NOT NULL,
    pos_endpoint_url character varying,
    pos_secret character varying,
    pos_simulator_offline boolean DEFAULT false NOT NULL
);


--
-- Name: stores_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stores_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stores_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stores_id_seq OWNED BY public.stores.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    name character varying NOT NULL,
    email_address character varying NOT NULL,
    password_digest character varying NOT NULL,
    role character varying DEFAULT 'staff'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.users FORCE ROW LEVEL SECURITY;


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: webhook_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.webhook_events (
    id bigint NOT NULL,
    provider character varying NOT NULL,
    external_id character varying NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    processed_at timestamp(6) without time zone,
    error text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: webhook_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.webhook_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: webhook_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.webhook_events_id_seq OWNED BY public.webhook_events.id;


--
-- Name: whatsapp_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.whatsapp_messages (
    id bigint NOT NULL,
    store_id bigint NOT NULL,
    quote_request_id bigint,
    wa_message_id character varying,
    direction character varying NOT NULL,
    phone character varying NOT NULL,
    delivery_status character varying DEFAULT 'queued'::character varying NOT NULL,
    message_kind character varying DEFAULT 'text'::character varying NOT NULL,
    body text,
    raw_payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);

ALTER TABLE ONLY public.whatsapp_messages FORCE ROW LEVEL SECURITY;


--
-- Name: whatsapp_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.whatsapp_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: whatsapp_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.whatsapp_messages_id_seq OWNED BY public.whatsapp_messages.id;


--
-- Name: active_storage_attachments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_attachments ALTER COLUMN id SET DEFAULT nextval('public.active_storage_attachments_id_seq'::regclass);


--
-- Name: active_storage_blobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_blobs ALTER COLUMN id SET DEFAULT nextval('public.active_storage_blobs_id_seq'::regclass);


--
-- Name: active_storage_variant_records id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_variant_records ALTER COLUMN id SET DEFAULT nextval('public.active_storage_variant_records_id_seq'::regclass);


--
-- Name: catalog_import_rows id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_import_rows ALTER COLUMN id SET DEFAULT nextval('public.catalog_import_rows_id_seq'::regclass);


--
-- Name: catalog_imports id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_imports ALTER COLUMN id SET DEFAULT nextval('public.catalog_imports_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: customers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers ALTER COLUMN id SET DEFAULT nextval('public.customers_id_seq'::regclass);


--
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: page_visits id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.page_visits ALTER COLUMN id SET DEFAULT nextval('public.page_visits_id_seq'::regclass);


--
-- Name: payment_transactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transactions ALTER COLUMN id SET DEFAULT nextval('public.payment_transactions_id_seq'::regclass);


--
-- Name: phone_otps id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phone_otps ALTER COLUMN id SET DEFAULT nextval('public.phone_otps_id_seq'::regclass);


--
-- Name: pos_sync_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_sync_events ALTER COLUMN id SET DEFAULT nextval('public.pos_sync_events_id_seq'::regclass);


--
-- Name: price_tiers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_tiers ALTER COLUMN id SET DEFAULT nextval('public.price_tiers_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: quote_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_events ALTER COLUMN id SET DEFAULT nextval('public.quote_events_id_seq'::regclass);


--
-- Name: quote_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items ALTER COLUMN id SET DEFAULT nextval('public.quote_items_id_seq'::regclass);


--
-- Name: quote_requests id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_requests ALTER COLUMN id SET DEFAULT nextval('public.quote_requests_id_seq'::regclass);


--
-- Name: sessions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions ALTER COLUMN id SET DEFAULT nextval('public.sessions_id_seq'::regclass);


--
-- Name: stock_adjustments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_adjustments ALTER COLUMN id SET DEFAULT nextval('public.stock_adjustments_id_seq'::regclass);


--
-- Name: store_subscriptions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_subscriptions ALTER COLUMN id SET DEFAULT nextval('public.store_subscriptions_id_seq'::regclass);


--
-- Name: stores id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stores ALTER COLUMN id SET DEFAULT nextval('public.stores_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: webhook_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_events ALTER COLUMN id SET DEFAULT nextval('public.webhook_events_id_seq'::regclass);


--
-- Name: whatsapp_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.whatsapp_messages ALTER COLUMN id SET DEFAULT nextval('public.whatsapp_messages_id_seq'::regclass);


--
-- Name: active_storage_attachments active_storage_attachments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_attachments
    ADD CONSTRAINT active_storage_attachments_pkey PRIMARY KEY (id);


--
-- Name: active_storage_blobs active_storage_blobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_blobs
    ADD CONSTRAINT active_storage_blobs_pkey PRIMARY KEY (id);


--
-- Name: active_storage_variant_records active_storage_variant_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_variant_records
    ADD CONSTRAINT active_storage_variant_records_pkey PRIMARY KEY (id);


--
-- Name: ar_internal_metadata ar_internal_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ar_internal_metadata
    ADD CONSTRAINT ar_internal_metadata_pkey PRIMARY KEY (key);


--
-- Name: catalog_import_rows catalog_import_rows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_import_rows
    ADD CONSTRAINT catalog_import_rows_pkey PRIMARY KEY (id);


--
-- Name: catalog_imports catalog_imports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_imports
    ADD CONSTRAINT catalog_imports_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: page_visits page_visits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.page_visits
    ADD CONSTRAINT page_visits_pkey PRIMARY KEY (id);


--
-- Name: payment_transactions payment_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT payment_transactions_pkey PRIMARY KEY (id);


--
-- Name: phone_otps phone_otps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phone_otps
    ADD CONSTRAINT phone_otps_pkey PRIMARY KEY (id);


--
-- Name: pos_sync_events pos_sync_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_sync_events
    ADD CONSTRAINT pos_sync_events_pkey PRIMARY KEY (id);


--
-- Name: price_tiers price_tiers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_tiers
    ADD CONSTRAINT price_tiers_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: quote_events quote_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_events
    ADD CONSTRAINT quote_events_pkey PRIMARY KEY (id);


--
-- Name: quote_items quote_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT quote_items_pkey PRIMARY KEY (id);


--
-- Name: quote_requests quote_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_requests
    ADD CONSTRAINT quote_requests_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: stock_adjustments stock_adjustments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT stock_adjustments_pkey PRIMARY KEY (id);


--
-- Name: store_subscriptions store_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_subscriptions
    ADD CONSTRAINT store_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: stores stores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stores
    ADD CONSTRAINT stores_pkey PRIMARY KEY (id);


--
-- Name: price_tiers uniq_rails_00bf08c90a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_tiers
    ADD CONSTRAINT uniq_rails_00bf08c90a UNIQUE (product_id, min_quantity) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: webhook_events webhook_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_events
    ADD CONSTRAINT webhook_events_pkey PRIMARY KEY (id);


--
-- Name: whatsapp_messages whatsapp_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.whatsapp_messages
    ADD CONSTRAINT whatsapp_messages_pkey PRIMARY KEY (id);


--
-- Name: index_active_storage_attachments_on_blob_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_active_storage_attachments_on_blob_id ON public.active_storage_attachments USING btree (blob_id);


--
-- Name: index_active_storage_attachments_uniqueness; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_active_storage_attachments_uniqueness ON public.active_storage_attachments USING btree (record_type, record_id, name, blob_id);


--
-- Name: index_active_storage_blobs_on_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_active_storage_blobs_on_key ON public.active_storage_blobs USING btree (key);


--
-- Name: index_active_storage_variant_records_uniqueness; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_active_storage_variant_records_uniqueness ON public.active_storage_variant_records USING btree (blob_id, variation_digest);


--
-- Name: index_catalog_import_rows_on_catalog_import_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_catalog_import_rows_on_catalog_import_id ON public.catalog_import_rows USING btree (catalog_import_id);


--
-- Name: index_catalog_import_rows_on_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_catalog_import_rows_on_product_id ON public.catalog_import_rows USING btree (product_id);


--
-- Name: index_catalog_imports_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_catalog_imports_on_store_id ON public.catalog_imports USING btree (store_id);


--
-- Name: index_catalog_imports_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_catalog_imports_on_user_id ON public.catalog_imports USING btree (user_id);


--
-- Name: index_categories_on_parent_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_categories_on_parent_id ON public.categories USING btree (parent_id);


--
-- Name: index_categories_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_categories_on_store_id ON public.categories USING btree (store_id);


--
-- Name: index_categories_on_store_id_and_parent_id_and_position; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_categories_on_store_id_and_parent_id_and_position ON public.categories USING btree (store_id, parent_id, "position");


--
-- Name: index_customers_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_customers_on_store_id ON public.customers USING btree (store_id);


--
-- Name: index_customers_on_store_id_and_phone; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_customers_on_store_id_and_phone ON public.customers USING btree (store_id, phone);


--
-- Name: index_order_items_on_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_order_items_on_order_id ON public.order_items USING btree (order_id);


--
-- Name: index_order_items_on_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_order_items_on_product_id ON public.order_items USING btree (product_id);


--
-- Name: index_orders_on_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_orders_on_customer_id ON public.orders USING btree (customer_id);


--
-- Name: index_orders_on_quote_request_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_orders_on_quote_request_id ON public.orders USING btree (quote_request_id);


--
-- Name: index_orders_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_orders_on_store_id ON public.orders USING btree (store_id);


--
-- Name: index_orders_on_store_id_and_number; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_orders_on_store_id_and_number ON public.orders USING btree (store_id, number);


--
-- Name: index_orders_on_store_id_and_status_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_orders_on_store_id_and_status_and_created_at ON public.orders USING btree (store_id, status, created_at);


--
-- Name: index_page_visits_on_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_page_visits_on_product_id ON public.page_visits USING btree (product_id);


--
-- Name: index_page_visits_on_store_id_and_visited_on; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_page_visits_on_store_id_and_visited_on ON public.page_visits USING btree (store_id, visited_on);


--
-- Name: index_payment_transactions_on_idempotency_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_payment_transactions_on_idempotency_key ON public.payment_transactions USING btree (idempotency_key);


--
-- Name: index_payment_transactions_on_order_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_payment_transactions_on_order_id ON public.payment_transactions USING btree (order_id);


--
-- Name: index_payment_transactions_on_provider_and_external_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_payment_transactions_on_provider_and_external_id ON public.payment_transactions USING btree (provider, external_id);


--
-- Name: index_payment_transactions_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_payment_transactions_on_store_id ON public.payment_transactions USING btree (store_id);


--
-- Name: index_phone_otps_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_phone_otps_on_store_id ON public.phone_otps USING btree (store_id);


--
-- Name: index_phone_otps_on_store_id_and_phone_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_phone_otps_on_store_id_and_phone_and_created_at ON public.phone_otps USING btree (store_id, phone, created_at);


--
-- Name: index_pos_sync_events_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_pos_sync_events_on_store_id ON public.pos_sync_events USING btree (store_id);


--
-- Name: index_pos_sync_events_on_store_id_and_status_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_pos_sync_events_on_store_id_and_status_and_created_at ON public.pos_sync_events USING btree (store_id, status, created_at);


--
-- Name: index_price_tiers_on_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_price_tiers_on_product_id ON public.price_tiers USING btree (product_id);


--
-- Name: index_products_on_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_products_on_category_id ON public.products USING btree (category_id);


--
-- Name: index_products_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_products_on_store_id ON public.products USING btree (store_id);


--
-- Name: index_products_on_store_id_and_external_pos_sku; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_products_on_store_id_and_external_pos_sku ON public.products USING btree (store_id, external_pos_sku) WHERE (external_pos_sku IS NOT NULL);


--
-- Name: index_products_on_store_id_and_sku; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_products_on_store_id_and_sku ON public.products USING btree (store_id, sku);


--
-- Name: index_products_on_store_id_and_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_products_on_store_id_and_status ON public.products USING btree (store_id, status);


--
-- Name: index_quote_events_on_quote_request_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_events_on_quote_request_id ON public.quote_events USING btree (quote_request_id);


--
-- Name: index_quote_events_on_quote_request_id_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_events_on_quote_request_id_and_created_at ON public.quote_events USING btree (quote_request_id, created_at);


--
-- Name: index_quote_events_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_events_on_user_id ON public.quote_events USING btree (user_id);


--
-- Name: index_quote_items_on_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_items_on_product_id ON public.quote_items USING btree (product_id);


--
-- Name: index_quote_items_on_quote_request_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_items_on_quote_request_id ON public.quote_items USING btree (quote_request_id);


--
-- Name: index_quote_requests_on_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_requests_on_customer_id ON public.quote_requests USING btree (customer_id);


--
-- Name: index_quote_requests_on_public_token; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_quote_requests_on_public_token ON public.quote_requests USING btree (public_token);


--
-- Name: index_quote_requests_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_requests_on_store_id ON public.quote_requests USING btree (store_id);


--
-- Name: index_quote_requests_on_store_id_and_reference_code; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_quote_requests_on_store_id_and_reference_code ON public.quote_requests USING btree (store_id, reference_code);


--
-- Name: index_quote_requests_on_store_id_and_status_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_quote_requests_on_store_id_and_status_and_created_at ON public.quote_requests USING btree (store_id, status, created_at);


--
-- Name: index_sessions_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_sessions_on_user_id ON public.sessions USING btree (user_id);


--
-- Name: index_stock_adjustments_on_product_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_stock_adjustments_on_product_id ON public.stock_adjustments USING btree (product_id);


--
-- Name: index_stock_adjustments_on_product_id_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_stock_adjustments_on_product_id_and_created_at ON public.stock_adjustments USING btree (product_id, created_at);


--
-- Name: index_stock_adjustments_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_stock_adjustments_on_store_id ON public.stock_adjustments USING btree (store_id);


--
-- Name: index_stock_adjustments_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_stock_adjustments_on_user_id ON public.stock_adjustments USING btree (user_id);


--
-- Name: index_store_subscriptions_on_external_subscription_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_store_subscriptions_on_external_subscription_id ON public.store_subscriptions USING btree (external_subscription_id);


--
-- Name: index_store_subscriptions_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_store_subscriptions_on_store_id ON public.store_subscriptions USING btree (store_id);


--
-- Name: index_stores_on_custom_domain; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_stores_on_custom_domain ON public.stores USING btree (custom_domain);


--
-- Name: index_stores_on_subdomain; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_stores_on_subdomain ON public.stores USING btree (subdomain);


--
-- Name: index_stores_on_whatsapp_phone_number_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_stores_on_whatsapp_phone_number_id ON public.stores USING btree (whatsapp_phone_number_id);


--
-- Name: index_users_on_email_address; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_email_address ON public.users USING btree (email_address);


--
-- Name: index_users_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_users_on_store_id ON public.users USING btree (store_id);


--
-- Name: index_webhook_events_on_provider_and_external_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_webhook_events_on_provider_and_external_id ON public.webhook_events USING btree (provider, external_id);


--
-- Name: index_whatsapp_messages_on_quote_request_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_whatsapp_messages_on_quote_request_id ON public.whatsapp_messages USING btree (quote_request_id);


--
-- Name: index_whatsapp_messages_on_store_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_whatsapp_messages_on_store_id ON public.whatsapp_messages USING btree (store_id);


--
-- Name: index_whatsapp_messages_on_store_id_and_phone_and_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_whatsapp_messages_on_store_id_and_phone_and_created_at ON public.whatsapp_messages USING btree (store_id, phone, created_at);


--
-- Name: index_whatsapp_messages_on_wa_message_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_whatsapp_messages_on_wa_message_id ON public.whatsapp_messages USING btree (wa_message_id);


--
-- Name: customers fk_rails_088c28e6f7; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT fk_rails_088c28e6f7 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: payment_transactions fk_rails_0a0f26e9e2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT fk_rails_0a0f26e9e2 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: payment_transactions fk_rails_1ccedddf37; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT fk_rails_1ccedddf37 FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: phone_otps fk_rails_2fa49aae27; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.phone_otps
    ADD CONSTRAINT fk_rails_2fa49aae27 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: page_visits fk_rails_32ab180335; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.page_visits
    ADD CONSTRAINT fk_rails_32ab180335 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: catalog_import_rows fk_rails_37425ecffe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_import_rows
    ADD CONSTRAINT fk_rails_37425ecffe FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: orders fk_rails_3dad120da9; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk_rails_3dad120da9 FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: orders fk_rails_40865df908; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk_rails_40865df908 FOREIGN KEY (quote_request_id) REFERENCES public.quote_requests(id);


--
-- Name: quote_requests fk_rails_4434fe8a12; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_requests
    ADD CONSTRAINT fk_rails_4434fe8a12 FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: stock_adjustments fk_rails_49bc36f82a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT fk_rails_49bc36f82a FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: products fk_rails_5cf8ff66a6; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT fk_rails_5cf8ff66a6 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: whatsapp_messages fk_rails_69b1569d39; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.whatsapp_messages
    ADD CONSTRAINT fk_rails_69b1569d39 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: quote_events fk_rails_6d7970dd0a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_events
    ADD CONSTRAINT fk_rails_6d7970dd0a FOREIGN KEY (quote_request_id) REFERENCES public.quote_requests(id) ON DELETE CASCADE;


--
-- Name: categories fk_rails_72b047249d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT fk_rails_72b047249d FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: catalog_imports fk_rails_74c2ce459e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_imports
    ADD CONSTRAINT fk_rails_74c2ce459e FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: price_tiers fk_rails_7551f2e36d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.price_tiers
    ADD CONSTRAINT fk_rails_7551f2e36d FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: sessions fk_rails_758836b4f0; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_rails_758836b4f0 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: catalog_imports fk_rails_7b665f9a27; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_imports
    ADD CONSTRAINT fk_rails_7b665f9a27 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: quote_events fk_rails_800b52e00a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_events
    ADD CONSTRAINT fk_rails_800b52e00a FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: stock_adjustments fk_rails_80858a2323; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT fk_rails_80858a2323 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: categories fk_rails_82f48f7407; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT fk_rails_82f48f7407 FOREIGN KEY (parent_id) REFERENCES public.categories(id);


--
-- Name: store_subscriptions fk_rails_8763055e54; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_subscriptions
    ADD CONSTRAINT fk_rails_8763055e54 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: whatsapp_messages fk_rails_9689b6045b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.whatsapp_messages
    ADD CONSTRAINT fk_rails_9689b6045b FOREIGN KEY (quote_request_id) REFERENCES public.quote_requests(id) ON DELETE SET NULL;


--
-- Name: catalog_import_rows fk_rails_98bd9820a8; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_import_rows
    ADD CONSTRAINT fk_rails_98bd9820a8 FOREIGN KEY (catalog_import_id) REFERENCES public.catalog_imports(id) ON DELETE CASCADE;


--
-- Name: active_storage_variant_records fk_rails_993965df05; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_variant_records
    ADD CONSTRAINT fk_rails_993965df05 FOREIGN KEY (blob_id) REFERENCES public.active_storage_blobs(id);


--
-- Name: quote_items fk_rails_9e8a60b45a; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT fk_rails_9e8a60b45a FOREIGN KEY (quote_request_id) REFERENCES public.quote_requests(id) ON DELETE CASCADE;


--
-- Name: page_visits fk_rails_bf0936de9f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.page_visits
    ADD CONSTRAINT fk_rails_bf0936de9f FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: active_storage_attachments fk_rails_c3b3935057; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.active_storage_attachments
    ADD CONSTRAINT fk_rails_c3b3935057 FOREIGN KEY (blob_id) REFERENCES public.active_storage_blobs(id);


--
-- Name: users fk_rails_c6f326481e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_rails_c6f326481e FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: quote_items fk_rails_ce61c2602d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_items
    ADD CONSTRAINT fk_rails_ce61c2602d FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: pos_sync_events fk_rails_d7ad433134; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pos_sync_events
    ADD CONSTRAINT fk_rails_d7ad433134 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: stock_adjustments fk_rails_e091517d78; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_adjustments
    ADD CONSTRAINT fk_rails_e091517d78 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: order_items fk_rails_e3cb28f071; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT fk_rails_e3cb28f071 FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders fk_rails_f0be2fda72; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk_rails_f0be2fda72 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: order_items fk_rails_f1a29ddd47; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT fk_rails_f1a29ddd47 FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: quote_requests fk_rails_f9ae96fc77; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quote_requests
    ADD CONSTRAINT fk_rails_f9ae96fc77 FOREIGN KEY (store_id) REFERENCES public.stores(id);


--
-- Name: products fk_rails_fb915499a4; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT fk_rails_fb915499a4 FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: catalog_imports; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.catalog_imports ENABLE ROW LEVEL SECURITY;

--
-- Name: categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

--
-- Name: customers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;

--
-- Name: orders; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

--
-- Name: page_visits; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.page_visits ENABLE ROW LEVEL SECURITY;

--
-- Name: payment_transactions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.payment_transactions ENABLE ROW LEVEL SECURITY;

--
-- Name: phone_otps; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.phone_otps ENABLE ROW LEVEL SECURITY;

--
-- Name: pos_sync_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.pos_sync_events ENABLE ROW LEVEL SECURITY;

--
-- Name: products; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

--
-- Name: quote_requests; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.quote_requests ENABLE ROW LEVEL SECURITY;

--
-- Name: stock_adjustments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.stock_adjustments ENABLE ROW LEVEL SECURITY;

--
-- Name: store_subscriptions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.store_subscriptions ENABLE ROW LEVEL SECURITY;

--
-- Name: catalog_imports tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.catalog_imports USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: categories tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.categories USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: customers tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.customers USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: orders tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.orders USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: page_visits tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.page_visits USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: payment_transactions tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.payment_transactions USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: phone_otps tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.phone_otps USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: pos_sync_events tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.pos_sync_events USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: products tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.products USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: quote_requests tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.quote_requests USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: stock_adjustments tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.stock_adjustments USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: store_subscriptions tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.store_subscriptions USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: users tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.users USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: whatsapp_messages tenant_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY tenant_isolation ON public.whatsapp_messages USING (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint))) WITH CHECK (((NULLIF(current_setting('app.current_store_id'::text, true), ''::text) IS NULL) OR (store_id = (NULLIF(current_setting('app.current_store_id'::text, true), ''::text))::bigint)));


--
-- Name: users; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

--
-- Name: whatsapp_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.whatsapp_messages ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--

SET search_path TO "$user", public;

INSERT INTO "schema_migrations" (version) VALUES
('20261219021055'),
('20261218233449'),
('20261218233205'),
('20261218232540'),
('20261218232128'),
('20261218231906'),
('20261218225311'),
('20261218221351'),
('20261218221140'),
('20261218220831'),
('20261218215728'),
('20261218215634'),
('20261218215309'),
('20261218214856'),
('20261127205700'),
('20261127204436'),
('20261127204000'),
('20261127201659'),
('20261127201658'),
('20261127170557'),
('20261127164503'),
('20261127164502'),
('20261127160417'),
('20261127150201'),
('20261127150200'),
('20261120214228');

