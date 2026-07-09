CREATE TABLE public.portal_users (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  institution_id uuid NOT NULL,
  phone text NOT NULL,
  role text NOT NULL CHECK (role IN ('teacher', 'parent')),
  display_name text,
  auth_user_id uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT portal_users_pkey PRIMARY KEY (id),
  CONSTRAINT portal_users_institution_id_fkey FOREIGN KEY (institution_id) REFERENCES public.institutions(id),
  CONSTRAINT portal_users_auth_user_id_fkey FOREIGN KEY (auth_user_id) REFERENCES auth.users(id),
  CONSTRAINT portal_users_phone_inst_unique UNIQUE (institution_id, phone)
);

ALTER TABLE public.portal_users ENABLE ROW LEVEL SECURITY;

-- Authenticated users who are members of the institution can read portal_users
CREATE POLICY "authenticated_institution_access" ON public.portal_users FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
