-- Notice board persistence + delivery.
-- Notices were in-memory only and never reached teacher/parent portals.
-- Store them per institution with an audience so portals can filter.

CREATE TABLE IF NOT EXISTS public.notices (
  id             uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  notice_no      text NOT NULL,
  title          text NOT NULL,
  body           text NOT NULL,
  type           text NOT NULL DEFAULT 'general',   -- general | urgent | info
  audience       text NOT NULL DEFAULT 'Everyone',  -- Everyone | Students only | Teachers only | Parents only
  posted_by      text,
  posted_at      timestamp with time zone NOT NULL DEFAULT now(),
  created_at     timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT notices_pkey PRIMARY KEY (id),
  CONSTRAINT notices_natural_key UNIQUE (institution_id, notice_no),
  CONSTRAINT notices_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id)
);

CREATE INDEX IF NOT EXISTS idx_notices_institution ON public.notices(institution_id);
CREATE INDEX IF NOT EXISTS idx_notices_audience    ON public.notices(audience);

ALTER TABLE public.notices ENABLE ROW LEVEL SECURITY;

-- Mirror the access pattern used by ec_enrolments (portals read via the anon key).
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'notices' AND policyname = 'authenticated_institution_access') THEN
    CREATE POLICY "authenticated_institution_access" ON public.notices FOR ALL
      USING (institution_id IN (SELECT public.authorized_institution_ids()))
      WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'notices' AND policyname = 'anon_all') THEN
    CREATE POLICY "anon_all" ON public.notices FOR ALL USING (true) WITH CHECK (true);
  END IF;
END $$;
