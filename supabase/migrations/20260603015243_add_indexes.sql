-- Indexes for frequently queried columns across all tables

-- institutions
CREATE INDEX IF NOT EXISTS idx_institutions_slug ON public.institutions(slug);

-- institution_members
CREATE INDEX IF NOT EXISTS idx_inst_members_user     ON public.institution_members(user_id);
CREATE INDEX IF NOT EXISTS idx_inst_members_inst      ON public.institution_members(institution_id);

-- students
CREATE INDEX IF NOT EXISTS idx_students_inst       ON public.students(institution_id);
CREATE INDEX IF NOT EXISTS idx_students_no         ON public.students(student_no);
CREATE INDEX IF NOT EXISTS idx_students_class      ON public.students(class_name);
CREATE INDEX IF NOT EXISTS idx_students_phone      ON public.students(guardian_phone);

-- staff
CREATE INDEX IF NOT EXISTS idx_staff_inst          ON public.staff(institution_id);
CREATE INDEX IF NOT EXISTS idx_staff_no            ON public.staff(staff_no);
CREATE INDEX IF NOT EXISTS idx_staff_phone         ON public.staff(phone);
CREATE INDEX IF NOT EXISTS idx_staff_type          ON public.staff(type);

-- classes
CREATE INDEX IF NOT EXISTS idx_classes_inst        ON public.classes(institution_id);
CREATE INDEX IF NOT EXISTS idx_classes_name        ON public.classes(name);

-- fee_records
CREATE INDEX IF NOT EXISTS idx_fee_records_inst    ON public.fee_records(institution_id);
CREATE INDEX IF NOT EXISTS idx_fee_records_student ON public.fee_records(student_no);
CREATE INDEX IF NOT EXISTS idx_fee_records_term    ON public.fee_records(institution_id, term, academic_year);

-- fee_payments
CREATE INDEX IF NOT EXISTS idx_fee_payments_inst   ON public.fee_payments(institution_id);
CREATE INDEX IF NOT EXISTS idx_fee_payments_receipt ON public.fee_payments(receipt_no);
CREATE INDEX IF NOT EXISTS idx_fee_payments_student ON public.fee_payments(student_no);

-- attendance_records
CREATE INDEX IF NOT EXISTS idx_attendance_inst     ON public.attendance_records(institution_id);
CREATE INDEX IF NOT EXISTS idx_attendance_class    ON public.attendance_records(institution_id, class_key, att_date);

-- ec_enrolments
CREATE INDEX IF NOT EXISTS idx_ec_enrol_student    ON public.ec_enrolments(student_no);
CREATE INDEX IF NOT EXISTS idx_ec_enrol_activity   ON public.ec_enrolments(activity_no);

-- grades
CREATE INDEX IF NOT EXISTS idx_grades_inst         ON public.grades(institution_id);
CREATE INDEX IF NOT EXISTS idx_grades_exam         ON public.grades(institution_id, exam, class_name);

-- inventory_items
CREATE INDEX IF NOT EXISTS idx_inventory_inst      ON public.inventory_items(institution_id);

-- library_books
CREATE INDEX IF NOT EXISTS idx_library_inst        ON public.library_books(institution_id);

-- transport_routes / assignments
CREATE INDEX IF NOT EXISTS idx_transport_inst      ON public.transport_routes(institution_id);
CREATE INDEX IF NOT EXISTS idx_transport_assign    ON public.transport_assignments(institution_id);

-- timetables
CREATE INDEX IF NOT EXISTS idx_timetables_inst     ON public.timetables(institution_id);
CREATE INDEX IF NOT EXISTS idx_timetables_class    ON public.timetables(institution_id, class_name);
