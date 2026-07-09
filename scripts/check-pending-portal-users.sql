-- Pending portal users: teaching staff who haven't been linked to portal_users
SELECT s.staff_no, s.fname, s.lname, s.phone
FROM staff s
LEFT JOIN portal_users pu ON pu.institution_id = s.institution_id AND pu.phone = s.phone
WHERE s.institution_id = '<your-institution-uuid>'
  AND s.type = 'teaching'
  AND s.phone IS NOT NULL
  AND s.pin IS NOT NULL
  AND pu.id IS NULL;

-- Pending portal users: student guardians who haven't been linked to portal_users
SELECT s.student_no, s.full_name, s.guardian_name, s.guardian_phone
FROM students s
LEFT JOIN portal_users pu ON pu.institution_id = s.institution_id AND pu.phone = s.guardian_phone
WHERE s.institution_id = '<your-institution-uuid>'
  AND s.guardian_phone IS NOT NULL
  AND s.pin IS NOT NULL
  AND pu.id IS NULL;
