-- Fix extra-curricular billing over-counts.
-- The parent bill counts distinct activities in ec_enrolments; stale/duplicate rows
-- inflate it. Enforce one enrolment per (institution, student, activity) so upserts
-- de-duplicate and duplicates can't recur.

-- 1) Collapse any existing duplicate (institution, student, activity) rows,
--    keeping the earliest enrolment.
DELETE FROM public.ec_enrolments a
USING public.ec_enrolments b
WHERE a.institution_id = b.institution_id
  AND a.student_no     = b.student_no
  AND a.activity_no    = b.activity_no
  AND a.enrolled_at    > b.enrolled_at;

-- Tie-break rows with identical enrolled_at by physical row id.
DELETE FROM public.ec_enrolments a
USING public.ec_enrolments b
WHERE a.institution_id = b.institution_id
  AND a.student_no     = b.student_no
  AND a.activity_no    = b.activity_no
  AND a.enrolled_at    = b.enrolled_at
  AND a.ctid           > b.ctid;

-- 2) Natural-key uniqueness (idempotent).
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'ec_enrolments_natural_key'
  ) THEN
    ALTER TABLE public.ec_enrolments
      ADD CONSTRAINT ec_enrolments_natural_key
      UNIQUE (institution_id, student_no, activity_no);
  END IF;
END $$;
