-- Add pin column to students table (parent portal PIN)
ALTER TABLE public.students ADD COLUMN IF NOT EXISTS pin text;

-- Add pin column to staff table (teacher portal PIN)
ALTER TABLE public.staff ADD COLUMN IF NOT EXISTS pin text;
