-- Add missing columns needed for parent/teacher portal functionality
-- These are idempotent (IF NOT EXISTS) so safe to re-run.

ALTER TABLE public.students ADD COLUMN IF NOT EXISTS pin text;
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS feeding text DEFAULT '';
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS transport_distance text DEFAULT '';

ALTER TABLE public.staff ADD COLUMN IF NOT EXISTS pin text;
