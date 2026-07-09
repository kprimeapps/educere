-- Update authorized_institution_ids() to also check JWT user_metadata
-- This allows portal users (teachers, parents) who authenticate via phone+PIN
-- to be scoped to their institution via the JWT claim.
CREATE OR REPLACE FUNCTION public.authorized_institution_ids()
RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT (auth.jwt() -> 'user_metadata' ->> 'institution_id')::uuid
  WHERE auth.role() = 'authenticated'
    AND (auth.jwt() -> 'user_metadata' ->> 'institution_id') IS NOT NULL
  UNION
  SELECT institution_id FROM public.institution_members WHERE user_id = auth.uid()
    AND auth.role() = 'authenticated'
$$;
