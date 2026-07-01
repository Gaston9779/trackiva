create extension if not exists "pgcrypto";

create type sync_status as enum ('pending', 'synced', 'conflict', 'error');
create type fuel_type as enum ('benzina', 'diesel', 'gpl', 'metano', 'hybrid', 'elettrico');
create type trip_classification as enum ('lavoro', 'privato', 'da_verificare');
create type expense_category as enum (
  'carburante', 'pedaggio', 'parcheggio', 'ristorante', 'bar_autogrill',
  'hotel', 'dogana', 'vignetta', 'traforo', 'traghetto', 'ztl',
  'lavaggio', 'manutenzione', 'ricarica_elettrica', 'altro'
);

create table user_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade unique,
  profile_type text not null check (profile_type in ('agente_commercio','piva_ordinaria','piva_forfettaria','dipendente_rimborso','azienda_team')),
  full_name text not null,
  email text not null,
  vat_number text check (vat_number is null or vat_number ~ '^[0-9]{11}$'),
  fiscal_code text,
  accountant_email text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'synced'
);

create table vehicles (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  plate text not null,
  make text not null,
  model text not null,
  year int,
  fuel_type fuel_type not null,
  consumption_per_100km numeric,
  manual_cost_per_km numeric,
  aci_cost_per_km numeric,
  energy_cost_per_unit numeric,
  toll_class text not null default 'A',
  bluetooth_device_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table clients (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  mandate_id uuid,
  name text not null,
  address text,
  vat_number text check (vat_number is null or vat_number ~ '^[0-9]{11}$'),
  contact_name text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table mandates (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  vat_number text check (vat_number is null or vat_number ~ '^[0-9]{11}$'),
  contact_email text,
  reimbursement_policy jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

alter table clients add constraint clients_mandate_fk
  foreign key (mandate_id) references mandates(id) on delete set null;

create table trips (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  vehicle_id uuid not null references vehicles(id),
  client_id uuid references clients(id),
  mandate_id uuid references mandates(id),
  started_at timestamptz not null,
  ended_at timestamptz,
  origin_lat double precision,
  origin_lng double precision,
  destination_lat double precision,
  destination_lng double precision,
  origin_label text,
  destination_label text,
  distance_gps_km numeric not null default 0,
  distance_routing_km numeric,
  distance_final_km numeric,
  duration_minutes int,
  avg_speed_kmh numeric,
  polyline text,
  toll_detected boolean not null default false,
  toll_estimated_amount numeric,
  fuel_or_energy_estimated_cost numeric,
  reimbursement_estimated_amount numeric,
  total_trip_estimated_cost numeric,
  classification trip_classification not null default 'da_verificare',
  purpose text,
  notes text,
  confidence numeric not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table trip_points (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  trip_id uuid not null references trips(id) on delete cascade,
  captured_at timestamptz not null,
  lat double precision not null,
  lng double precision not null,
  accuracy_m numeric,
  speed_kmh numeric,
  heading numeric,
  battery_level numeric,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table trip_segments (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  trip_id uuid not null references trips(id) on delete cascade,
  kind text not null,
  started_at timestamptz not null,
  ended_at timestamptz,
  distance_km numeric,
  polyline text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table trip_stops (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  trip_id uuid not null references trips(id) on delete cascade,
  started_at timestamptz not null,
  ended_at timestamptz,
  lat double precision,
  lng double precision,
  place_label text,
  stop_type text,
  suggestion text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table receipts (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  storage_path text,
  raw_ocr_text text,
  ocr_json jsonb,
  ocr_confidence numeric,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table expenses (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  trip_id uuid references trips(id) on delete set null,
  receipt_id uuid references receipts(id) on delete set null,
  category expense_category not null,
  amount numeric not null check (amount >= 0),
  occurred_at timestamptz not null,
  merchant_name text,
  merchant_vat_number text check (merchant_vat_number is null or merchant_vat_number ~ '^[0-9]{11}$'),
  payment_method text not null default 'unknown',
  reimbursable boolean not null default true,
  documented boolean not null default false,
  needs_recovery boolean not null default false,
  confidence numeric not null default 1,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table toll_estimates (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  trip_id uuid not null references trips(id) on delete cascade,
  provider text not null,
  amount numeric,
  currency text not null default 'EUR',
  confidence numeric not null,
  status text not null default 'da_confermare',
  route_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table monthly_reports (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  period_month date not null,
  status text not null default 'draft',
  summary jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending',
  unique (user_id, period_month, deleted_at)
);

create table report_versions (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  monthly_report_id uuid not null references monthly_reports(id) on delete cascade,
  version_number int not null,
  pdf_storage_path text,
  xlsx_storage_path text,
  zip_storage_path text,
  change_summary text,
  generated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'synced',
  unique (monthly_report_id, version_number)
);

create table anomalies (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  entity_type text not null,
  entity_id uuid not null,
  severity text not null default 'medium',
  code text not null,
  message text not null,
  suggested_action text,
  status text not null default 'open',
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table sync_queue (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  entity_type text not null,
  entity_id uuid not null,
  operation text not null,
  payload jsonb not null,
  attempts int not null default 0,
  last_error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table fuel_cost_profiles (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  vehicle_id uuid references vehicles(id) on delete cascade,
  source text not null,
  cost_per_km numeric,
  fuel_price_per_liter numeric,
  energy_price_per_kwh numeric,
  valid_from date,
  valid_to date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table privacy_zones (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  zone_type text not null,
  lat double precision not null,
  lng double precision not null,
  radius_m numeric not null default 150,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table tracking_events (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  trip_id uuid references trips(id) on delete set null,
  event_type text not null,
  event_at timestamptz not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'pending'
);

create table audit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  actor text not null default 'user',
  action text not null,
  entity_type text not null,
  entity_id uuid,
  before jsonb,
  after jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  client_updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  sync_status sync_status not null default 'synced'
);

create index trips_user_period_idx on trips (user_id, started_at) where deleted_at is null;
create index expenses_user_period_idx on expenses (user_id, occurred_at) where deleted_at is null;
create index anomalies_user_status_idx on anomalies (user_id, status) where deleted_at is null;

alter table user_profiles enable row level security;
alter table vehicles enable row level security;
alter table clients enable row level security;
alter table mandates enable row level security;
alter table trips enable row level security;
alter table trip_points enable row level security;
alter table trip_segments enable row level security;
alter table trip_stops enable row level security;
alter table receipts enable row level security;
alter table expenses enable row level security;
alter table toll_estimates enable row level security;
alter table monthly_reports enable row level security;
alter table report_versions enable row level security;
alter table anomalies enable row level security;
alter table sync_queue enable row level security;
alter table fuel_cost_profiles enable row level security;
alter table privacy_zones enable row level security;
alter table tracking_events enable row level security;
alter table audit_logs enable row level security;

create policy "own rows user_profiles" on user_profiles for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows vehicles" on vehicles for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows clients" on clients for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows mandates" on mandates for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows trips" on trips for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows trip_points" on trip_points for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows trip_segments" on trip_segments for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows trip_stops" on trip_stops for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows receipts" on receipts for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows expenses" on expenses for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows toll_estimates" on toll_estimates for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows monthly_reports" on monthly_reports for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows report_versions" on report_versions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows anomalies" on anomalies for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows sync_queue" on sync_queue for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows fuel_cost_profiles" on fuel_cost_profiles for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows privacy_zones" on privacy_zones for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows tracking_events" on tracking_events for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows audit_logs" on audit_logs for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

