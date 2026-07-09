-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.institutions (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'::text),
  plan text NOT NULL DEFAULT 'starter'::text,
  status text NOT NULL DEFAULT 'trial'::text CHECK (status = ANY (ARRAY['trial'::text, 'active'::text, 'suspended'::text, 'closed'::text])),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT institutions_pkey PRIMARY KEY (id)
);
CREATE TABLE public.platform_admins (
  user_id uuid NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT platform_admins_pkey PRIMARY KEY (user_id),
  CONSTRAINT platform_admins_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.institution_members (
  institution_id uuid NOT NULL,
  user_id uuid NOT NULL,
  role text NOT NULL DEFAULT 'admin'::text,
  display_name text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT institution_members_pkey PRIMARY KEY (institution_id, user_id),
  CONSTRAINT institution_members_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id),
  CONSTRAINT institution_members_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.institution_roles (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  name text NOT NULL,
  access jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT institution_roles_pkey PRIMARY KEY (id),
  CONSTRAINT institution_roles_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.provisioning_audit (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  actor_user_id uuid,
  institution_id uuid,
  action text NOT NULL,
  details jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT provisioning_audit_pkey PRIMARY KEY (id),
  CONSTRAINT provisioning_audit_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES auth.users(id),
  CONSTRAINT provisioning_audit_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.students (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  student_no text NOT NULL,
  full_name text NOT NULL,
  class_name text,
  gender text,
  guardian_name text,
  guardian_phone text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  dob date,
  CONSTRAINT students_pkey PRIMARY KEY (id),
  CONSTRAINT students_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.classes (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  name text NOT NULL,
  form_teacher text,
  room text,
  term_fee numeric NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  class_key text,
  status text NOT NULL DEFAULT 'active'::text CHECK (status = ANY (ARRAY['active'::text, 'inactive'::text])),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT classes_pkey PRIMARY KEY (id),
  CONSTRAINT classes_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.staff (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  staff_no text NOT NULL,
  type text NOT NULL CHECK (type = ANY (ARRAY['teaching'::text, 'nonteaching'::text])),
  fname text NOT NULL,
  lname text NOT NULL,
  gender text,
  dob date,
  phone text,
  email text,
  address text,
  emer_name text,
  emer_phone text,
  emp_type text,
  date_employed date,
  grade text,
  salary_step text,
  status text NOT NULL DEFAULT 'active'::text,
  ssnit text,
  national_id text,
  extra jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT staff_pkey PRIMARY KEY (id),
  CONSTRAINT staff_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.fee_records (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  student_no text NOT NULL,
  term text NOT NULL,
  academic_year text NOT NULL,
  fee_amount numeric NOT NULL DEFAULT 0,
  paid_amount numeric NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'pending'::text CHECK (status = ANY (ARRAY['pending'::text, 'paid'::text, 'overdue'::text])),
  last_payment_date date,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT fee_records_pkey PRIMARY KEY (id),
  CONSTRAINT fee_records_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.fee_payments (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  receipt_no integer NOT NULL,
  student_no text NOT NULL,
  term text NOT NULL,
  academic_year text NOT NULL,
  amount numeric NOT NULL,
  method text,
  payment_date date,
  received_by text,
  ref text,
  notes text,
  term_fee numeric NOT NULL DEFAULT 0,
  total_paid numeric NOT NULL DEFAULT 0,
  balance numeric NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT fee_payments_pkey PRIMARY KEY (id),
  CONSTRAINT fee_payments_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.inventory_items (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  item_no text NOT NULL,
  name text NOT NULL,
  category text,
  unit text,
  qty integer NOT NULL DEFAULT 0,
  reorder_level integer NOT NULL DEFAULT 0,
  unit_cost numeric NOT NULL DEFAULT 0,
  supplier text,
  location text,
  notes text,
  last_updated date,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT inventory_items_pkey PRIMARY KEY (id),
  CONSTRAINT inventory_items_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.inventory_issuances (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  item_no text NOT NULL,
  item_name text NOT NULL,
  unit text,
  qty integer NOT NULL,
  issued_to text,
  purpose text,
  issued_by text,
  notes text,
  issue_date date,
  timestamp timestamp with time zone NOT NULL DEFAULT now(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT inventory_issuances_pkey PRIMARY KEY (id),
  CONSTRAINT inventory_issuances_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.inventory_restocks (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  item_no text NOT NULL,
  item_name text NOT NULL,
  unit text,
  qty integer NOT NULL,
  supplier text,
  unit_cost numeric NOT NULL DEFAULT 0,
  total_cost numeric NOT NULL DEFAULT 0,
  received_by text,
  invoice_ref text,
  restock_date date,
  timestamp timestamp with time zone NOT NULL DEFAULT now(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT inventory_restocks_pkey PRIMARY KEY (id),
  CONSTRAINT inventory_restocks_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.library_books (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  book_no text NOT NULL,
  title text NOT NULL,
  author text,
  isbn text,
  category text,
  publisher text,
  year integer,
  copies integer NOT NULL DEFAULT 1,
  location text,
  notes text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT library_books_pkey PRIMARY KEY (id),
  CONSTRAINT library_books_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.library_borrows (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  borrow_no text NOT NULL,
  book_no text NOT NULL,
  student text,
  cls text,
  issue_date date,
  due_date date,
  return_date date,
  condition text,
  status text NOT NULL DEFAULT 'borrowed'::text CHECK (status = ANY (ARRAY['borrowed'::text, 'returned'::text])),
  notes text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT library_borrows_pkey PRIMARY KEY (id),
  CONSTRAINT library_borrows_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.transport_routes (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  route_no text NOT NULL,
  name text NOT NULL,
  bus text,
  plate text,
  driver text,
  phone text,
  capacity integer NOT NULL DEFAULT 0,
  pickup_time text,
  dropoff_time text,
  stops text,
  fee numeric NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'active'::text CHECK (status = ANY (ARRAY['active'::text, 'inactive'::text])),
  notes text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT transport_routes_pkey PRIMARY KEY (id),
  CONSTRAINT transport_routes_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.transport_assignments (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  assign_no text NOT NULL,
  student_no text NOT NULL,
  route_no text NOT NULL,
  stop text,
  service_type text NOT NULL DEFAULT 'both'::text CHECK (service_type = ANY (ARRAY['both'::text, 'pickup'::text, 'dropoff'::text])),
  pickup_time text,
  dropoff_time text,
  start_date date,
  status text NOT NULL DEFAULT 'active'::text CHECK (status = ANY (ARRAY['active'::text, 'inactive'::text])),
  notes text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT transport_assignments_pkey PRIMARY KEY (id),
  CONSTRAINT transport_assignments_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.feeding_plans (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  plan_no text NOT NULL,
  name text NOT NULL,
  breakfast text NOT NULL DEFAULT 'no'::text CHECK (breakfast = ANY (ARRAY['yes'::text, 'no'::text])),
  lunch text NOT NULL DEFAULT 'yes'::text CHECK (lunch = ANY (ARRAY['yes'::text, 'no'::text])),
  snack text NOT NULL DEFAULT 'no'::text CHECK (snack = ANY (ARRAY['yes'::text, 'no'::text])),
  fee numeric NOT NULL DEFAULT 0,
  description text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT feeding_plans_pkey PRIMARY KEY (id),
  CONSTRAINT feeding_plans_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.feeding_meals (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  meal_no text NOT NULL,
  type text NOT NULL CHECK (type = ANY (ARRAY['breakfast'::text, 'lunch'::text, 'snack'::text, 'dinner'::text])),
  day text NOT NULL CHECK (day = ANY (ARRAY['Monday'::text, 'Tuesday'::text, 'Wednesday'::text, 'Thursday'::text, 'Friday'::text])),
  name text NOT NULL,
  serving_time text,
  plans jsonb NOT NULL DEFAULT '["__all__"]'::jsonb,
  notes text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT feeding_meals_pkey PRIMARY KEY (id),
  CONSTRAINT feeding_meals_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.feeding_regs (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  reg_no text NOT NULL,
  student_no text NOT NULL,
  plan_no text NOT NULL,
  start_date date,
  status text NOT NULL DEFAULT 'active'::text CHECK (status = ANY (ARRAY['active'::text, 'inactive'::text])),
  notes text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT feeding_regs_pkey PRIMARY KEY (id),
  CONSTRAINT feeding_regs_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.ledger_entries (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  entry_id bigint NOT NULL,
  type text NOT NULL CHECK (type = ANY (ARRAY['receipt'::text, 'payment'::text])),
  entry_date date NOT NULL,
  category text NOT NULL,
  description text,
  amount numeric NOT NULL,
  method text,
  pv_no text,
  authorised_by text,
  approved_by text,
  payment_note text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ledger_entries_pkey PRIMARY KEY (id),
  CONSTRAINT ledger_entries_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.ledger_budget (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL UNIQUE,
  budget_data jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ledger_budget_pkey PRIMARY KEY (id),
  CONSTRAINT ledger_budget_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.ledger_employees (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  emp_id text NOT NULL,
  name text NOT NULL,
  code text,
  hr_id text,
  type text,
  role text,
  status text,
  basic numeric NOT NULL DEFAULT 0,
  allowance numeric NOT NULL DEFAULT 0,
  housing numeric NOT NULL DEFAULT 0,
  transport numeric NOT NULL DEFAULT 0,
  other_allow numeric NOT NULL DEFAULT 0,
  other_ded numeric NOT NULL DEFAULT 0,
  paye_override boolean NOT NULL DEFAULT false,
  paye_manual numeric NOT NULL DEFAULT 0,
  bank text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ledger_employees_pkey PRIMARY KEY (id),
  CONSTRAINT ledger_employees_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.payroll_runs (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  period text NOT NULL,
  staff_count integer NOT NULL DEFAULT 0,
  gross numeric NOT NULL DEFAULT 0,
  deductions numeric NOT NULL DEFAULT 0,
  net numeric NOT NULL DEFAULT 0,
  er_cost numeric NOT NULL DEFAULT 0,
  run_by text,
  run_date date NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT payroll_runs_pkey PRIMARY KEY (id),
  CONSTRAINT payroll_runs_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.timetables (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  class_name text NOT NULL,
  periods jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT timetables_pkey PRIMARY KEY (id),
  CONSTRAINT timetables_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.appraisals (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  appraisal_no text NOT NULL,
  staff_no text NOT NULL,
  period text NOT NULL,
  appraisal_date date,
  score numeric NOT NULL DEFAULT 0,
  rating text,
  criteria jsonb NOT NULL DEFAULT '{}'::jsonb,
  appraiser text,
  status text NOT NULL DEFAULT 'pending'::text CHECK (status = ANY (ARRAY['draft'::text, 'submitted'::text, 'approved'::text])),
  strengths text,
  improvement text,
  remarks text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT appraisals_pkey PRIMARY KEY (id),
  CONSTRAINT appraisals_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.institution_settings (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL UNIQUE,
  settings_data jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT institution_settings_pkey PRIMARY KEY (id),
  CONSTRAINT institution_settings_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.attendance_records (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  class_key text NOT NULL,
  att_date date NOT NULL,
  records jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT attendance_records_pkey PRIMARY KEY (id),
  CONSTRAINT attendance_records_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.ec_activities (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  activity_no text NOT NULL,
  name text NOT NULL,
  category text,
  status text NOT NULL DEFAULT 'active'::text CHECK (status = ANY (ARRAY['active'::text, 'inactive'::text])),
  day text,
  time text,
  venue text,
  instructor text,
  capacity integer,
  description text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ec_activities_pkey PRIMARY KEY (id),
  CONSTRAINT ec_activities_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.ec_enrolments (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  enrol_no text NOT NULL,
  student_no text NOT NULL,
  activity_no text NOT NULL,
  enrolled_at timestamp with time zone NOT NULL DEFAULT now(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT ec_enrolments_pkey PRIMARY KEY (id),
  CONSTRAINT ec_enrolments_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.grades (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  exam text NOT NULL,
  class_name text NOT NULL,
  student_name text NOT NULL,
  subject text NOT NULL,
  score numeric NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT grades_pkey PRIMARY KEY (id),
  CONSTRAINT grades_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.leave_requests (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  leave_id text NOT NULL,
  staff_id text NOT NULL,
  type text NOT NULL,
  status text NOT NULL DEFAULT 'pending'::text,
  start_date date NOT NULL,
  end_date date NOT NULL,
  days integer NOT NULL DEFAULT 0,
  reason text,
  relief text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT leave_requests_pkey PRIMARY KEY (id),
  CONSTRAINT leave_requests_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.leave_balances (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL UNIQUE,
  balances_data jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT leave_balances_pkey PRIMARY KEY (id),
  CONSTRAINT leave_balances_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.leave_holidays (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL UNIQUE,
  holidays_data jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT leave_holidays_pkey PRIMARY KEY (id),
  CONSTRAINT leave_holidays_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.leave_vacations (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL UNIQUE,
  vacations_data jsonb NOT NULL DEFAULT '[]'::jsonb,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT leave_vacations_pkey PRIMARY KEY (id),
  CONSTRAINT leave_vacations_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);
CREATE TABLE public.staff_promotions (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  promotion_no text NOT NULL,
  staff_no text NOT NULL,
  effective_date date,
  from_grade text,
  to_grade text NOT NULL,
  from_role text,
  to_role text,
  remarks text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT staff_promotions_pkey PRIMARY KEY (id),
  CONSTRAINT staff_promotions_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);