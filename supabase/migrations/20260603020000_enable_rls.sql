CREATE OR REPLACE FUNCTION public.authorized_institution_ids()
RETURNS SETOF uuid
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT institution_id FROM public.institution_members WHERE user_id = auth.uid()
$$;

ALTER TABLE public.institutions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.institutions FOR ALL
USING (id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_select" ON public.institutions FOR SELECT USING (true);

ALTER TABLE public.platform_admins ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_self" ON public.platform_admins FOR ALL
USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

ALTER TABLE public.institution_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.institution_members FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()) OR user_id = auth.uid())
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));

ALTER TABLE public.institution_roles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.institution_roles FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));

ALTER TABLE public.provisioning_audit ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.provisioning_audit FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()) OR actor_user_id = auth.uid())
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));


-- Students
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.students FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.students FOR ALL USING (true) WITH CHECK (true);

-- Classes
ALTER TABLE public.classes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.classes FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.classes FOR ALL USING (true) WITH CHECK (true);

-- Staff
ALTER TABLE public.staff ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.staff FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.staff FOR ALL USING (true) WITH CHECK (true);

-- Fee Records
ALTER TABLE public.fee_records ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.fee_records FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.fee_records FOR ALL USING (true) WITH CHECK (true);

-- Fee Payments
ALTER TABLE public.fee_payments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.fee_payments FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.fee_payments FOR ALL USING (true) WITH CHECK (true);

-- Inventory Items
ALTER TABLE public.inventory_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.inventory_items FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.inventory_items FOR ALL USING (true) WITH CHECK (true);

-- Inventory Issuances
ALTER TABLE public.inventory_issuances ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.inventory_issuances FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.inventory_issuances FOR ALL USING (true) WITH CHECK (true);

-- Inventory Restocks
ALTER TABLE public.inventory_restocks ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.inventory_restocks FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.inventory_restocks FOR ALL USING (true) WITH CHECK (true);

-- Library Books
ALTER TABLE public.library_books ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.library_books FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.library_books FOR ALL USING (true) WITH CHECK (true);

-- Library Borrows
ALTER TABLE public.library_borrows ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.library_borrows FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.library_borrows FOR ALL USING (true) WITH CHECK (true);

-- Transport Routes
ALTER TABLE public.transport_routes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.transport_routes FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.transport_routes FOR ALL USING (true) WITH CHECK (true);

-- Transport Assignments
ALTER TABLE public.transport_assignments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.transport_assignments FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.transport_assignments FOR ALL USING (true) WITH CHECK (true);

-- Feeding Plans
ALTER TABLE public.feeding_plans ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.feeding_plans FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.feeding_plans FOR ALL USING (true) WITH CHECK (true);

-- Feeding Meals
ALTER TABLE public.feeding_meals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.feeding_meals FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.feeding_meals FOR ALL USING (true) WITH CHECK (true);

-- Feeding Regs
ALTER TABLE public.feeding_regs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.feeding_regs FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.feeding_regs FOR ALL USING (true) WITH CHECK (true);

-- Ledger Entries
ALTER TABLE public.ledger_entries ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.ledger_entries FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.ledger_entries FOR ALL USING (true) WITH CHECK (true);

-- Ledger Budget
ALTER TABLE public.ledger_budget ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.ledger_budget FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.ledger_budget FOR ALL USING (true) WITH CHECK (true);

-- Ledger Employees
ALTER TABLE public.ledger_employees ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.ledger_employees FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.ledger_employees FOR ALL USING (true) WITH CHECK (true);

-- Payroll Runs
ALTER TABLE public.payroll_runs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.payroll_runs FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.payroll_runs FOR ALL USING (true) WITH CHECK (true);

-- Timetables
ALTER TABLE public.timetables ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.timetables FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.timetables FOR ALL USING (true) WITH CHECK (true);

-- Appraisals
ALTER TABLE public.appraisals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.appraisals FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.appraisals FOR ALL USING (true) WITH CHECK (true);

-- Institution Settings
ALTER TABLE public.institution_settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.institution_settings FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.institution_settings FOR ALL USING (true) WITH CHECK (true);

-- Attendance Records
ALTER TABLE public.attendance_records ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.attendance_records FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.attendance_records FOR ALL USING (true) WITH CHECK (true);

-- EC Activities
ALTER TABLE public.ec_activities ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.ec_activities FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.ec_activities FOR ALL USING (true) WITH CHECK (true);

-- EC Enrolments
ALTER TABLE public.ec_enrolments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.ec_enrolments FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.ec_enrolments FOR ALL USING (true) WITH CHECK (true);

-- Grades
ALTER TABLE public.grades ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.grades FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.grades FOR ALL USING (true) WITH CHECK (true);

-- Leave Requests
ALTER TABLE public.leave_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.leave_requests FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.leave_requests FOR ALL USING (true) WITH CHECK (true);

-- Leave Balances
ALTER TABLE public.leave_balances ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.leave_balances FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.leave_balances FOR ALL USING (true) WITH CHECK (true);

-- Leave Holidays
ALTER TABLE public.leave_holidays ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.leave_holidays FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.leave_holidays FOR ALL USING (true) WITH CHECK (true);

-- Leave Vacations
ALTER TABLE public.leave_vacations ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.leave_vacations FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.leave_vacations FOR ALL USING (true) WITH CHECK (true);

-- Staff Promotions
ALTER TABLE public.staff_promotions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "authenticated_institution_access" ON public.staff_promotions FOR ALL
USING (institution_id IN (SELECT public.authorized_institution_ids()))
WITH CHECK (institution_id IN (SELECT public.authorized_institution_ids()));
CREATE POLICY "anon_all" ON public.staff_promotions FOR ALL USING (true) WITH CHECK (true);
