-- ============================================================
-- Phintech LMS — Phase 7: Demo seed data (teachers + students)
--
-- HOW TO RUN: Supabase Dashboard -> SQL Editor -> paste this
-- whole file -> Run. Run it ONCE; it is safe to re-run (accounts
-- whose email already exists are skipped, nothing is duplicated).
--
-- WHAT IT CREATES
--   * 12 teachers — one for every subject in the app
--     (English, Urdu, Mathematics, Science, Physics, Chemistry,
--     Biology, Computer, Islamiyat, Social Studies, Art,
--     Physical Education), each assigned to several classes.
--   * 120 students — exactly 10 in every class
--     (Nursery, Prep, Class 1 .. Class 10), roll numbers 1-10.
--   * Login accounts for all of them, exactly like the Admin
--     panel's create-user function makes them (auth user +
--     profiles row via the handle_new_user trigger +
--     teachers/students record). Email is confirmed, so they
--     can log in immediately.
--
-- LOGIN PATTERN (demo only — see supabase/DEMO_ACCOUNTS.md)
--   Email:    firstname.lastname@gmail.com
--   Password: firstname123        (e.g. fatima123, ahmed123)
--   These are NOT real inboxes; they only work inside Phintech.
--
-- SCOPE: people + class assignments only. No fees, attendance,
-- homework, timetable or results are seeded — create those in
-- the app while testing, exactly like a real school would.
--
-- BEFORE REAL SCHOOL USE: delete this demo data (cleanup block
-- at the bottom of this file) and create real accounts from the
-- Admin panel with real emails and strong passwords.
-- ============================================================

-- Password hashing (Supabase keeps pgcrypto in the extensions schema)
create extension if not exists pgcrypto with schema extensions;

-- Make sure the 12 classes exist (same names the app seeds)
insert into public.classes (name) values
  ('Nursery'), ('Prep'),
  ('Class 1'), ('Class 2'), ('Class 3'), ('Class 4'), ('Class 5'),
  ('Class 6'), ('Class 7'), ('Class 8'), ('Class 9'), ('Class 10')
on conflict (name) do nothing;

-- ============================================================
-- PART 1 — Teachers (one per subject)
-- ============================================================

drop table if exists seed_teachers;
create temp table seed_teachers (
  full_name text, email text, password text, subject text,
  phone text, qualification text, experience_years int,
  gender text, address text, joining_date date, class_names text[]
);

insert into seed_teachers values
  ('Fatima Zahra', 'fatima.zahra@gmail.com', 'fatima123', 'English', '0300-1234501', 'MA English, B.Ed', 8, 'Female', 'House 14, Street 3, Model Town, Lahore', date '2019-08-15', array['Nursery', 'Prep', 'Class 1', 'Class 2', 'Class 3', 'Class 4', 'Class 5']),
  ('Muhammad Imran', 'muhammad.imran@gmail.com', 'muhammad123', 'Urdu', '0301-2345602', 'MA Urdu, B.Ed', 11, 'Male', 'House 7, Block C, Gulberg, Lahore', date '2017-04-01', array['Class 5', 'Class 6', 'Class 7', 'Class 8', 'Class 9', 'Class 10']),
  ('Ali Hassan', 'ali.hassan@gmail.com', 'ali123', 'Mathematics', '0321-3456703', 'MSc Mathematics, B.Ed', 9, 'Male', 'House 22, Street 9, Johar Town, Lahore', date '2018-09-03', array['Class 6', 'Class 7', 'Class 8', 'Class 9', 'Class 10']),
  ('Ayesha Khan', 'ayesha.khan@gmail.com', 'ayesha123', 'Science', '0333-4567804', 'MSc Biology, B.Ed', 6, 'Female', 'House 5, Sector G-9, Islamabad', date '2021-08-16', array['Class 1', 'Class 2', 'Class 3', 'Class 4', 'Class 5']),
  ('Usman Tariq', 'usman.tariq@gmail.com', 'usman123', 'Physics', '0345-5678905', 'MSc Physics', 12, 'Male', 'House 31, Street 2, Satellite Town, Rawalpindi', date '2016-08-22', array['Class 8', 'Class 9', 'Class 10']),
  ('Zainab Ali', 'zainab.ali@gmail.com', 'zainab123', 'Chemistry', '0302-6789006', 'MSc Chemistry, B.Ed', 7, 'Female', 'House 18, Block 4, Gulshan-e-Iqbal, Karachi', date '2020-09-07', array['Class 8', 'Class 9', 'Class 10']),
  ('Hassan Raza', 'hassan.raza@gmail.com', 'hassan123', 'Biology', '0312-7890107', 'MSc Zoology', 10, 'Male', 'House 9, Street 6, Peoples Colony, Faisalabad', date '2018-04-09', array['Class 8', 'Class 9', 'Class 10']),
  ('Bilal Ahmed', 'bilal.ahmed@gmail.com', 'bilal123', 'Computer', '0322-8901208', 'BS Computer Science', 5, 'Male', 'House 44, Street 11, Wapda Town, Lahore', date '2022-08-15', array['Class 3', 'Class 4', 'Class 5', 'Class 6', 'Class 7', 'Class 8']),
  ('Maryam Aslam', 'maryam.aslam@gmail.com', 'maryam123', 'Islamiyat', '0303-9012309', 'MA Islamiyat, B.Ed', 13, 'Female', 'House 3, Street 1, Cantt, Multan', date '2015-08-17', array['Nursery', 'Prep', 'Class 1', 'Class 2', 'Class 3', 'Class 4', 'Class 5', 'Class 6']),
  ('Hamza Sheikh', 'hamza.sheikh@gmail.com', 'hamza123', 'Social Studies', '0334-0123410', 'MA History, B.Ed', 8, 'Male', 'House 27, Block B, Nazimabad, Karachi', date '2019-09-02', array['Class 4', 'Class 5', 'Class 6', 'Class 7', 'Class 8']),
  ('Hira Shahid', 'hira.shahid@gmail.com', 'hira123', 'Art', '0346-1234511', 'BFA Fine Arts', 4, 'Female', 'House 12, Street 5, DHA Phase 5, Lahore', date '2023-08-14', array['Nursery', 'Prep', 'Class 1', 'Class 2', 'Class 3']),
  ('Omar Farooq', 'omar.farooq@gmail.com', 'omar123', 'Physical Education', '0305-2345612', 'MSc Sports Sciences', 9, 'Male', 'House 16, Street 8, Hayatabad, Peshawar', date '2018-08-20', array['Class 5', 'Class 6', 'Class 7', 'Class 8', 'Class 9', 'Class 10']);

-- Login accounts (skips emails that already exist).
-- raw_app_meta_data.created_by_admin = true is the stamp the
-- create-user Edge Function sets, so the handle_new_user trigger
-- honours the teacher role from raw_user_meta_data.
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
  created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new,
  email_change, email_change_token_current,
  phone_change, phone_change_token, reauthentication_token
)
select
  '00000000-0000-0000-0000-000000000000', gen_random_uuid(),
  'authenticated', 'authenticated', s.email,
  extensions.crypt(s.password, extensions.gen_salt('bf')),
  now(),
  '{"provider": "email", "providers": ["email"], "created_by_admin": true}'::jsonb,
  jsonb_build_object('full_name', s.full_name, 'role', 'teacher'),
  now(), now(), '', '', '', '', '', '', '', ''
from seed_teachers s
where not exists (
  select 1 from auth.users u where lower(u.email) = lower(s.email)
);

-- Email identity rows (Supabase email login needs these)
insert into auth.identities (
  id, user_id, provider_id, identity_data, provider,
  last_sign_in_at, created_at, updated_at
)
select gen_random_uuid(), u.id, u.id::text,
       jsonb_build_object('sub', u.id::text, 'email', u.email,
                          'email_verified', true, 'phone_verified', false),
       'email', now(), now(), now()
from auth.users u
join seed_teachers s on lower(s.email) = lower(u.email)
where not exists (
  select 1 from auth.identities i
  where i.provider = 'email' and i.provider_id = u.id::text
);

-- Profiles: the trigger already created them; upsert the role
-- directly too, exactly like the create-user Edge Function does.
insert into public.profiles (id, full_name, email, role)
select u.id, s.full_name, s.email, 'teacher'
from auth.users u
join seed_teachers s on lower(s.email) = lower(u.email)
on conflict (id) do update
  set full_name = excluded.full_name, role = 'teacher';

-- Teacher records
insert into public.teachers (
  profile_id, subject, phone, qualification,
  experience_years, gender, address, joining_date
)
select p.id, s.subject, s.phone, s.qualification,
       s.experience_years, s.gender, s.address, s.joining_date
from seed_teachers s
join public.profiles p on lower(p.email) = lower(s.email)
on conflict (profile_id) do update set
  subject = excluded.subject, phone = excluded.phone,
  qualification = excluded.qualification,
  experience_years = excluded.experience_years,
  gender = excluded.gender, address = excluded.address,
  joining_date = excluded.joining_date;

-- Class assignments (teacher sees only these classes)
insert into public.teacher_classes (teacher_id, class_id)
select p.id, c.id
from seed_teachers s
join public.profiles p on lower(p.email) = lower(s.email)
cross join lateral unnest(s.class_names) as cn(name)
join public.classes c on c.name = cn.name
on conflict (teacher_id, class_id) do nothing;

-- ============================================================
-- PART 2 — Students (10 in every class, 120 total)
-- ============================================================

drop table if exists seed_students;
create temp table seed_students (
  full_name text, email text, password text, class_name text,
  roll_number text, admission_no text, father_name text,
  guardian_phone text, gender text, date_of_birth date, address text
);

insert into seed_students values
  ('Ahmed Raza', 'ahmed.raza@gmail.com', 'ahmed123', 'Nursery', '1', 'ADM-2026-1001', 'Muhammad Rafique Raza', '0310-1000000', 'Male', date '2022-01-01', 'House 1, Street 1, Model Town, Lahore'),
  ('Fatima Shah', 'fatima.shah@gmail.com', 'fatima123', 'Nursery', '2', 'ADM-2026-1002', 'Abdul Latif Shah', '0317-1000137', 'Female', date '2022-02-02', 'House 2, Street 2, Johar Town, Lahore'),
  ('Muhammad Butt', 'muhammad.butt@gmail.com', 'muhammad123', 'Nursery', '3', 'ADM-2026-1003', 'Ghulam Waheed Butt', '0324-1000274', 'Male', date '2022-03-03', 'House 3, Street 3, Gulberg, Lahore'),
  ('Ayesha Hashmi', 'ayesha.hashmi@gmail.com', 'ayesha123', 'Nursery', '4', 'ADM-2026-1004', 'Allah Bashir Hashmi', '0331-1000411', 'Female', date '2022-04-04', 'House 4, Street 4, Wapda Town, Lahore'),
  ('Ali Kazmi', 'ali.kazmi@gmail.com', 'ali123', 'Nursery', '5', 'ADM-2026-1005', 'Syed Azam Kazmi', '0338-1000548', 'Male', date '2022-05-05', 'House 5, Street 5, Gulshan-e-Iqbal, Karachi'),
  ('Maryam Gillani', 'maryam.gillani@gmail.com', 'maryam123', 'Nursery', '6', 'ADM-2026-1006', 'Haji Khalil Gillani', '0345-1000685', 'Female', date '2022-06-06', 'House 6, Street 6, Nazimabad, Karachi'),
  ('Hassan Aziz', 'hassan.aziz@gmail.com', 'hassan123', 'Nursery', '7', 'ADM-2026-1007', 'Malik Qadir Aziz', '0352-1000822', 'Male', date '2022-07-07', 'House 7, Street 7, North Karachi, Karachi'),
  ('Zainab Tariq', 'zainab.tariq@gmail.com', 'zainab123', 'Nursery', '8', 'ADM-2026-1008', 'Chaudhry Shafique Tariq', '0359-1000959', 'Female', date '2022-08-08', 'House 8, Street 8, Sector G-9, Islamabad'),
  ('Hussain Khalid', 'hussain.khalid@gmail.com', 'hussain123', 'Nursery', '9', 'ADM-2026-1009', 'Rana Majeed Khalid', '0366-1001096', 'Male', date '2022-09-09', 'House 9, Street 9, Satellite Town, Rawalpindi'),
  ('Hira Jan', 'hira.jan@gmail.com', 'hira123', 'Nursery', '10', 'ADM-2026-1010', 'Mian Saeed Jan', '0373-1001233', 'Female', date '2022-10-10', 'House 10, Street 10, Peoples Colony, Faisalabad'),
  ('Ibrahim Tariq', 'ibrahim.tariq@gmail.com', 'ibrahim123', 'Prep', '1', 'ADM-2026-1011', 'Muhammad Akram Tariq', '0380-1001370', 'Male', date '2021-11-11', 'House 11, Street 11, Cantt, Multan'),
  ('Iqra Butt', 'iqra.butt@gmail.com', 'iqra123', 'Prep', '2', 'ADM-2026-1012', 'Abdul Iqbal Butt', '0387-1001507', 'Female', date '2021-12-12', 'House 12, Street 12, Hayatabad, Peshawar'),
  ('Yusuf Cheema', 'yusuf.cheema@gmail.com', 'yusuf123', 'Prep', '3', 'ADM-2026-1013', 'Ghulam Munir Cheema', '0394-1001644', 'Male', date '2021-01-13', 'House 13, Street 13, Model Town, Lahore'),
  ('Noor Akhtar', 'noor.akhtar@gmail.com', 'noor123', 'Prep', '4', 'ADM-2026-1014', 'Allah Sadiq Akhtar', '0311-1001781', 'Female', date '2021-02-14', 'House 14, Street 14, Johar Town, Lahore'),
  ('Hamza Ali', 'hamza.ali@gmail.com', 'hamza123', 'Prep', '5', 'ADM-2026-1015', 'Syed Hanif Ali', '0318-1001918', 'Male', date '2021-03-15', 'House 15, Street 1, Gulberg, Lahore'),
  ('Areeba Latif', 'areeba.latif@gmail.com', 'areeba123', 'Prep', '6', 'ADM-2026-1016', 'Haji Rasheed Latif', '0325-1002055', 'Female', date '2021-04-16', 'House 16, Street 2, Wapda Town, Lahore'),
  ('Bilal Chaudhry', 'bilal.chaudhry@gmail.com', 'bilal123', 'Prep', '7', 'ADM-2026-1017', 'Malik Naseer Chaudhry', '0332-1002192', 'Male', date '2021-05-17', 'House 17, Street 3, Gulshan-e-Iqbal, Karachi'),
  ('Mahnoor Awan', 'mahnoor.awan@gmail.com', 'mahnoor123', 'Prep', '8', 'ADM-2026-1018', 'Chaudhry Aslam Awan', '0339-1002329', 'Female', date '2021-06-18', 'House 18, Street 4, Nazimabad, Karachi'),
  ('Usman Hashmi', 'usman.hashmi@gmail.com', 'usman123', 'Prep', '9', 'ADM-2026-1019', 'Rana Jamil Hashmi', '0346-1002466', 'Male', date '2021-07-19', 'House 19, Street 5, North Karachi, Karachi'),
  ('Amina Hussain', 'amina.hussain@gmail.com', 'amina123', 'Prep', '10', 'ADM-2026-1020', 'Mian Nazir Hussain', '0353-1002603', 'Female', date '2021-08-20', 'House 20, Street 6, Sector G-9, Islamabad'),
  ('Omar Aslam', 'omar.aslam@gmail.com', 'omar123', 'Class 1', '1', 'ADM-2026-1021', 'Muhammad Rafique Aslam', '0360-1002740', 'Male', date '2020-09-21', 'House 21, Street 7, Satellite Town, Rawalpindi'),
  ('Hafsa Farooqui', 'hafsa.farooqui@gmail.com', 'hafsa123', 'Class 1', '2', 'ADM-2026-1022', 'Abdul Latif Farooqui', '0367-1002877', 'Female', date '2020-10-22', 'House 22, Street 8, Peoples Colony, Faisalabad'),
  ('Talha Javed', 'talha.javed@gmail.com', 'talha123', 'Class 1', '3', 'ADM-2026-1023', 'Ghulam Waheed Javed', '0374-1003014', 'Male', date '2020-11-23', 'House 23, Street 9, Cantt, Multan'),
  ('Khadija Dar', 'khadija.dar@gmail.com', 'khadija123', 'Class 1', '4', 'ADM-2026-1024', 'Allah Bashir Dar', '0381-1003151', 'Female', date '2020-12-24', 'House 24, Street 10, Hayatabad, Peshawar'),
  ('Zaid Sharif', 'zaid.sharif@gmail.com', 'zaid123', 'Class 1', '5', 'ADM-2026-1025', 'Syed Azam Sharif', '0388-1003288', 'Male', date '2020-01-25', 'House 25, Street 11, Model Town, Lahore'),
  ('Amna Sharif', 'amna.sharif@gmail.com', 'amna123', 'Class 1', '6', 'ADM-2026-1026', 'Haji Khalil Sharif', '0395-1003425', 'Female', date '2020-02-26', 'House 26, Street 12, Johar Town, Lahore'),
  ('Arham Bhatti', 'arham.bhatti@gmail.com', 'arham123', 'Class 1', '7', 'ADM-2026-1027', 'Malik Qadir Bhatti', '0312-1003562', 'Male', date '2020-03-27', 'House 27, Street 13, Gulberg, Lahore'),
  ('Sana Hussaini', 'sana.hussaini@gmail.com', 'sana123', 'Class 1', '8', 'ADM-2026-1028', 'Chaudhry Shafique Hussaini', '0319-1003699', 'Female', date '2020-04-01', 'House 28, Street 14, Wapda Town, Lahore'),
  ('Rayyan Ahmed', 'rayyan.ahmed@gmail.com', 'rayyan123', 'Class 1', '9', 'ADM-2026-1029', 'Rana Majeed Ahmed', '0326-1003836', 'Male', date '2020-05-02', 'House 29, Street 1, Gulshan-e-Iqbal, Karachi'),
  ('Hina Chaudhry', 'hina.chaudhry@gmail.com', 'hina123', 'Class 1', '10', 'ADM-2026-1030', 'Mian Saeed Chaudhry', '0333-1003973', 'Female', date '2020-06-03', 'House 30, Street 2, Nazimabad, Karachi'),
  ('Ayaan Qureshi', 'ayaan.qureshi@gmail.com', 'ayaan123', 'Class 2', '1', 'ADM-2026-1031', 'Muhammad Akram Qureshi', '0340-1004110', 'Male', date '2019-07-04', 'House 31, Street 3, North Karachi, Karachi'),
  ('Rabia Abbas', 'rabia.abbas@gmail.com', 'rabia123', 'Class 2', '2', 'ADM-2026-1032', 'Abdul Iqbal Abbas', '0347-1004247', 'Female', date '2019-08-05', 'House 32, Street 4, Sector G-9, Islamabad'),
  ('Daniyal Farooqui', 'daniyal.farooqui@gmail.com', 'daniyal123', 'Class 2', '3', 'ADM-2026-1033', 'Ghulam Munir Farooqui', '0354-1004384', 'Male', date '2019-09-06', 'House 33, Street 5, Satellite Town, Rawalpindi'),
  ('Shazia Khalid', 'shazia.khalid@gmail.com', 'shazia123', 'Class 2', '4', 'ADM-2026-1034', 'Allah Sadiq Khalid', '0361-1004521', 'Female', date '2019-10-07', 'House 34, Street 6, Peoples Colony, Faisalabad'),
  ('Shayan Anwar', 'shayan.anwar@gmail.com', 'shayan123', 'Class 2', '5', 'ADM-2026-1035', 'Syed Hanif Anwar', '0368-1004658', 'Male', date '2019-11-08', 'House 35, Street 7, Cantt, Multan'),
  ('Nadia Zafar', 'nadia.zafar@gmail.com', 'nadia123', 'Class 2', '6', 'ADM-2026-1036', 'Haji Rasheed Zafar', '0375-1004795', 'Female', date '2019-12-09', 'House 36, Street 8, Hayatabad, Peshawar'),
  ('Huzaifa Iqbal', 'huzaifa.iqbal@gmail.com', 'huzaifa123', 'Class 2', '7', 'ADM-2026-1037', 'Malik Naseer Iqbal', '0382-1004932', 'Male', date '2019-01-10', 'House 37, Street 9, Model Town, Lahore'),
  ('Saima Raza', 'saima.raza@gmail.com', 'saima123', 'Class 2', '8', 'ADM-2026-1038', 'Chaudhry Aslam Raza', '0389-1005069', 'Female', date '2019-02-11', 'House 38, Street 10, Johar Town, Lahore'),
  ('Abdullah Saleem', 'abdullah.saleem@gmail.com', 'abdullah123', 'Class 2', '9', 'ADM-2026-1039', 'Rana Jamil Saleem', '0396-1005206', 'Male', date '2019-03-12', 'House 39, Street 11, Gulberg, Lahore'),
  ('Farah Siddiqui', 'farah.siddiqui@gmail.com', 'farah123', 'Class 2', '10', 'ADM-2026-1040', 'Mian Nazir Siddiqui', '0313-1005343', 'Female', date '2019-04-13', 'House 40, Street 12, Wapda Town, Lahore'),
  ('Saad Awan', 'saad.awan@gmail.com', 'saad123', 'Class 3', '1', 'ADM-2026-1041', 'Muhammad Rafique Awan', '0320-1005480', 'Male', date '2018-05-14', 'House 41, Street 13, Gulshan-e-Iqbal, Karachi'),
  ('Mehwish Bashir', 'mehwish.bashir@gmail.com', 'mehwish123', 'Class 3', '2', 'ADM-2026-1042', 'Abdul Latif Bashir', '0327-1005617', 'Female', date '2018-06-15', 'House 42, Street 14, Nazimabad, Karachi'),
  ('Fahad Khan', 'fahad.khan@gmail.com', 'fahad123', 'Class 3', '3', 'ADM-2026-1043', 'Ghulam Waheed Khan', '0334-1005754', 'Male', date '2018-07-16', 'House 43, Street 1, North Karachi, Karachi'),
  ('Anum Saleem', 'anum.saleem@gmail.com', 'anum123', 'Class 3', '4', 'ADM-2026-1044', 'Allah Bashir Saleem', '0341-1005891', 'Female', date '2018-08-17', 'House 44, Street 2, Sector G-9, Islamabad'),
  ('Waleed Sheikh', 'waleed.sheikh@gmail.com', 'waleed123', 'Class 3', '5', 'ADM-2026-1045', 'Syed Azam Sheikh', '0348-1006028', 'Male', date '2018-09-18', 'House 45, Street 3, Satellite Town, Rawalpindi'),
  ('Imaan Gondal', 'imaan.gondal@gmail.com', 'imaan123', 'Class 3', '6', 'ADM-2026-1046', 'Haji Khalil Gondal', '0355-1006165', 'Female', date '2018-10-19', 'House 46, Street 4, Peoples Colony, Faisalabad'),
  ('Kashif Siddiqui', 'kashif.siddiqui@gmail.com', 'kashif123', 'Class 3', '7', 'ADM-2026-1047', 'Malik Qadir Siddiqui', '0362-1006302', 'Male', date '2018-11-20', 'House 47, Street 5, Cantt, Multan'),
  ('Laiba Qureshi', 'laiba.qureshi@gmail.com', 'laiba123', 'Class 3', '8', 'ADM-2026-1048', 'Chaudhry Shafique Qureshi', '0369-1006439', 'Female', date '2018-12-21', 'House 48, Street 6, Hayatabad, Peshawar'),
  ('Noman Akhtar', 'noman.akhtar@gmail.com', 'noman123', 'Class 3', '9', 'ADM-2026-1049', 'Rana Majeed Akhtar', '0376-1006576', 'Male', date '2018-01-22', 'House 1, Street 7, Model Town, Lahore'),
  ('Emaan Zaidi', 'emaan.zaidi@gmail.com', 'emaan123', 'Class 3', '10', 'ADM-2026-1050', 'Mian Saeed Zaidi', '0383-1006713', 'Female', date '2018-02-23', 'House 2, Street 8, Johar Town, Lahore'),
  ('Adnan Hanif', 'adnan.hanif@gmail.com', 'adnan123', 'Class 4', '1', 'ADM-2026-1051', 'Muhammad Akram Hanif', '0390-1006850', 'Male', date '2017-03-24', 'House 3, Street 9, Gulberg, Lahore'),
  ('Zoya Javed', 'zoya.javed@gmail.com', 'zoya123', 'Class 4', '2', 'ADM-2026-1052', 'Abdul Iqbal Javed', '0397-1006987', 'Female', date '2017-04-25', 'House 4, Street 10, Wapda Town, Lahore'),
  ('Imran Rafique', 'imran.rafique@gmail.com', 'imran123', 'Class 4', '3', 'ADM-2026-1053', 'Ghulam Munir Rafique', '0314-1007124', 'Male', date '2017-05-26', 'House 5, Street 11, Gulshan-e-Iqbal, Karachi'),
  ('Aiza Younas', 'aiza.younas@gmail.com', 'aiza123', 'Class 4', '4', 'ADM-2026-1054', 'Allah Sadiq Younas', '0321-1007261', 'Female', date '2017-06-27', 'House 6, Street 12, Nazimabad, Karachi'),
  ('Shahid Zafar', 'shahid.zafar@gmail.com', 'shahid123', 'Class 4', '5', 'ADM-2026-1055', 'Syed Hanif Zafar', '0328-1007398', 'Male', date '2017-07-01', 'House 7, Street 13, North Karachi, Karachi'),
  ('Minahil Ali', 'minahil.ali@gmail.com', 'minahil123', 'Class 4', '6', 'ADM-2026-1056', 'Haji Rasheed Ali', '0335-1007535', 'Female', date '2017-08-02', 'House 8, Street 14, Sector G-9, Islamabad'),
  ('Tariq Jan', 'tariq.jan@gmail.com', 'tariq123', 'Class 4', '7', 'ADM-2026-1057', 'Malik Naseer Jan', '0342-1007672', 'Male', date '2017-09-03', 'House 9, Street 1, Satellite Town, Rawalpindi'),
  ('Hoorain Ansari', 'hoorain.ansari@gmail.com', 'hoorain123', 'Class 4', '8', 'ADM-2026-1058', 'Chaudhry Aslam Ansari', '0349-1007809', 'Female', date '2017-10-04', 'House 10, Street 2, Peoples Colony, Faisalabad'),
  ('Asad Malik', 'asad.malik@gmail.com', 'asad123', 'Class 4', '9', 'ADM-2026-1059', 'Rana Jamil Malik', '0356-1007946', 'Male', date '2017-11-05', 'House 11, Street 3, Cantt, Multan'),
  ('Aleena Aziz', 'aleena.aziz@gmail.com', 'aleena123', 'Class 4', '10', 'ADM-2026-1060', 'Mian Nazir Aziz', '0363-1008083', 'Female', date '2017-12-06', 'House 12, Street 4, Hayatabad, Peshawar'),
  ('Junaid Ansari', 'junaid.ansari@gmail.com', 'junaid123', 'Class 5', '1', 'ADM-2026-1061', 'Muhammad Rafique Ansari', '0370-1008220', 'Male', date '2016-01-07', 'House 13, Street 5, Model Town, Lahore'),
  ('Dua Rafique', 'dua.rafique@gmail.com', 'dua123', 'Class 5', '2', 'ADM-2026-1062', 'Abdul Latif Rafique', '0377-1008357', 'Female', date '2016-02-08', 'House 14, Street 6, Johar Town, Lahore'),
  ('Kamran Abbas', 'kamran.abbas@gmail.com', 'kamran123', 'Class 5', '3', 'ADM-2026-1063', 'Ghulam Waheed Abbas', '0384-1008494', 'Male', date '2016-03-09', 'House 15, Street 7, Gulberg, Lahore'),
  ('Inaya Dogar', 'inaya.dogar@gmail.com', 'inaya123', 'Class 5', '4', 'ADM-2026-1064', 'Allah Bashir Dogar', '0391-1008631', 'Female', date '2016-04-10', 'House 16, Street 8, Wapda Town, Lahore'),
  ('Rizwan Gillani', 'rizwan.gillani@gmail.com', 'rizwan123', 'Class 5', '5', 'ADM-2026-1065', 'Syed Azam Gillani', '0398-1008768', 'Male', date '2016-05-11', 'House 17, Street 9, Gulshan-e-Iqbal, Karachi'),
  ('Maha Sheikh', 'maha.sheikh@gmail.com', 'maha123', 'Class 5', '6', 'ADM-2026-1066', 'Haji Khalil Sheikh', '0315-1008905', 'Female', date '2016-06-12', 'House 18, Street 10, Nazimabad, Karachi'),
  ('Salman Nawaz', 'salman.nawaz@gmail.com', 'salman123', 'Class 5', '7', 'ADM-2026-1067', 'Malik Qadir Nawaz', '0322-1009042', 'Male', date '2016-07-13', 'House 19, Street 11, North Karachi, Karachi'),
  ('Rania Rizvi', 'rania.rizvi@gmail.com', 'rania123', 'Class 5', '8', 'ADM-2026-1068', 'Chaudhry Shafique Rizvi', '0329-1009179', 'Female', date '2016-08-14', 'House 20, Street 12, Sector G-9, Islamabad'),
  ('Adeel Younas', 'adeel.younas@gmail.com', 'adeel123', 'Class 5', '9', 'ADM-2026-1069', 'Rana Majeed Younas', '0336-1009316', 'Male', date '2016-09-15', 'House 21, Street 13, Satellite Town, Rawalpindi'),
  ('Sarah Iqbal', 'sarah.iqbal@gmail.com', 'sarah123', 'Class 5', '10', 'ADM-2026-1070', 'Mian Saeed Iqbal', '0343-1009453', 'Female', date '2016-10-16', 'House 22, Street 14, Peoples Colony, Faisalabad'),
  ('Faisal Hussaini', 'faisal.hussaini@gmail.com', 'faisal123', 'Class 6', '1', 'ADM-2026-1071', 'Muhammad Akram Hussaini', '0350-1009590', 'Male', date '2015-11-17', 'House 23, Street 1, Cantt, Multan'),
  ('Tayyaba Waseem', 'tayyaba.waseem@gmail.com', 'tayyaba123', 'Class 6', '2', 'ADM-2026-1072', 'Abdul Iqbal Waseem', '0357-1009727', 'Female', date '2015-12-18', 'House 24, Street 2, Hayatabad, Peshawar'),
  ('Nasir Shah', 'nasir.shah@gmail.com', 'nasir123', 'Class 6', '3', 'ADM-2026-1073', 'Ghulam Munir Shah', '0364-1009864', 'Male', date '2015-01-19', 'House 25, Street 3, Model Town, Lahore'),
  ('Umme Ahmed', 'umme.ahmed@gmail.com', 'umme123', 'Class 6', '4', 'ADM-2026-1074', 'Allah Sadiq Ahmed', '0371-1010001', 'Female', date '2015-02-20', 'House 26, Street 4, Johar Town, Lahore'),
  ('Waqas Baig', 'waqas.baig@gmail.com', 'waqas123', 'Class 6', '5', 'ADM-2026-1075', 'Syed Hanif Baig', '0378-1010138', 'Male', date '2015-03-21', 'House 27, Street 5, Gulberg, Lahore'),
  ('Wareesha Baig', 'wareesha.baig@gmail.com', 'wareesha123', 'Class 6', '6', 'ADM-2026-1076', 'Haji Rasheed Baig', '0385-1010275', 'Female', date '2015-04-22', 'House 28, Street 6, Wapda Town, Lahore'),
  ('Haroon Zaidi', 'haroon.zaidi@gmail.com', 'haroon123', 'Class 6', '7', 'ADM-2026-1077', 'Malik Naseer Zaidi', '0392-1010412', 'Male', date '2015-05-23', 'House 29, Street 7, Gulshan-e-Iqbal, Karachi'),
  ('Yumna Aslam', 'yumna.aslam@gmail.com', 'yumna123', 'Class 6', '8', 'ADM-2026-1078', 'Chaudhry Aslam Aslam', '0399-1010549', 'Female', date '2015-06-24', 'House 30, Street 8, Nazimabad, Karachi'),
  ('Irfan Dar', 'irfan.dar@gmail.com', 'irfan123', 'Class 6', '9', 'ADM-2026-1079', 'Rana Jamil Dar', '0316-1010686', 'Male', date '2015-07-25', 'House 31, Street 9, North Karachi, Karachi'),
  ('Zunaira Nawaz', 'zunaira.nawaz@gmail.com', 'zunaira123', 'Class 6', '10', 'ADM-2026-1080', 'Mian Nazir Nawaz', '0323-1010823', 'Female', date '2015-08-26', 'House 32, Street 10, Sector G-9, Islamabad'),
  ('Shoaib Mahmood', 'shoaib.mahmood@gmail.com', 'shoaib123', 'Class 7', '1', 'ADM-2026-1081', 'Muhammad Rafique Mahmood', '0330-1010960', 'Male', date '2014-09-27', 'House 33, Street 11, Satellite Town, Rawalpindi'),
  ('Abeer Cheema', 'abeer.cheema@gmail.com', 'abeer123', 'Class 7', '2', 'ADM-2026-1082', 'Abdul Latif Cheema', '0337-1011097', 'Female', date '2014-10-01', 'House 34, Street 12, Peoples Colony, Faisalabad'),
  ('Zeeshan Waseem', 'zeeshan.waseem@gmail.com', 'zeeshan123', 'Class 7', '3', 'ADM-2026-1083', 'Ghulam Waheed Waseem', '0344-1011234', 'Male', date '2014-11-02', 'House 35, Street 13, Cantt, Multan'),
  ('Bushra Malik', 'bushra.malik@gmail.com', 'bushra123', 'Class 7', '4', 'ADM-2026-1084', 'Allah Bashir Malik', '0351-1011371', 'Female', date '2014-12-03', 'House 36, Street 14, Hayatabad, Peshawar'),
  ('Ammar Gondal', 'ammar.gondal@gmail.com', 'ammar123', 'Class 7', '5', 'ADM-2026-1085', 'Syed Azam Gondal', '0358-1011508', 'Male', date '2014-01-04', 'House 37, Street 1, Model Town, Lahore'),
  ('Eshal Kazmi', 'eshal.kazmi@gmail.com', 'eshal123', 'Class 7', '6', 'ADM-2026-1086', 'Haji Khalil Kazmi', '0365-1011645', 'Female', date '2014-02-05', 'House 38, Street 2, Johar Town, Lahore'),
  ('Basit Hussain', 'basit.hussain@gmail.com', 'basit123', 'Class 7', '7', 'ADM-2026-1087', 'Malik Qadir Hussain', '0372-1011782', 'Male', date '2014-03-06', 'House 39, Street 3, Gulberg, Lahore'),
  ('Fariha Hanif', 'fariha.hanif@gmail.com', 'fariha123', 'Class 7', '8', 'ADM-2026-1088', 'Chaudhry Shafique Hanif', '0379-1011919', 'Female', date '2014-04-07', 'House 40, Street 4, Wapda Town, Lahore'),
  ('Owais Mirza', 'owais.mirza@gmail.com', 'owais123', 'Class 7', '9', 'ADM-2026-1089', 'Rana Majeed Mirza', '0386-1012056', 'Male', date '2014-05-08', 'House 41, Street 5, Gulshan-e-Iqbal, Karachi'),
  ('Gul Usmani', 'gul.usmani@gmail.com', 'gul123', 'Class 7', '10', 'ADM-2026-1090', 'Mian Saeed Usmani', '0393-1012193', 'Female', date '2014-06-09', 'House 42, Street 6, Nazimabad, Karachi'),
  ('Rayan Rizvi', 'rayan.rizvi@gmail.com', 'rayan123', 'Class 8', '1', 'ADM-2026-1091', 'Muhammad Akram Rizvi', '0310-1012330', 'Male', date '2013-07-10', 'House 43, Street 7, North Karachi, Karachi'),
  ('Hadia Khan', 'hadia.khan@gmail.com', 'hadia123', 'Class 8', '2', 'ADM-2026-1092', 'Abdul Iqbal Khan', '0317-1012467', 'Female', date '2013-08-11', 'House 44, Street 8, Sector G-9, Islamabad'),
  ('Subhan Bashir', 'subhan.bashir@gmail.com', 'subhan123', 'Class 8', '3', 'ADM-2026-1093', 'Ghulam Munir Bashir', '0324-1012604', 'Male', date '2013-09-12', 'House 45, Street 9, Satellite Town, Rawalpindi'),
  ('Javeria Mirza', 'javeria.mirza@gmail.com', 'javeria123', 'Class 8', '4', 'ADM-2026-1094', 'Allah Sadiq Mirza', '0331-1012741', 'Female', date '2013-10-13', 'House 46, Street 10, Peoples Colony, Faisalabad'),
  ('Anas Latif', 'anas.latif@gmail.com', 'anas123', 'Class 8', '5', 'ADM-2026-1095', 'Syed Hanif Latif', '0338-1012878', 'Male', date '2013-11-14', 'House 47, Street 11, Cantt, Multan'),
  ('Kinza Anwar', 'kinza.anwar@gmail.com', 'kinza123', 'Class 8', '6', 'ADM-2026-1096', 'Haji Rasheed Anwar', '0345-1013015', 'Female', date '2013-12-15', 'House 48, Street 12, Hayatabad, Peshawar'),
  ('Musa Usmani', 'musa.usmani@gmail.com', 'musa123', 'Class 8', '7', 'ADM-2026-1097', 'Malik Naseer Usmani', '0352-1013152', 'Male', date '2013-01-16', 'House 1, Street 13, Model Town, Lahore'),
  ('Lubna Mahmood', 'lubna.mahmood@gmail.com', 'lubna123', 'Class 8', '8', 'ADM-2026-1098', 'Chaudhry Aslam Mahmood', '0359-1013289', 'Female', date '2013-02-17', 'House 2, Street 14, Johar Town, Lahore'),
  ('Idrees Dogar', 'idrees.dogar@gmail.com', 'idrees123', 'Class 8', '9', 'ADM-2026-1099', 'Rana Jamil Dogar', '0366-1013426', 'Male', date '2013-03-18', 'House 3, Street 1, Gulberg, Lahore'),
  ('Maria Bhatti', 'maria.bhatti@gmail.com', 'maria123', 'Class 8', '10', 'ADM-2026-1100', 'Mian Nazir Bhatti', '0373-1013563', 'Female', date '2013-04-19', 'House 4, Street 2, Wapda Town, Lahore'),
  ('Sufyan Raza', 'sufyan.raza@gmail.com', 'sufyan123', 'Class 9', '1', 'ADM-2026-1101', 'Muhammad Rafique Raza', '0380-1013700', 'Male', date '2012-05-20', 'House 5, Street 3, Gulshan-e-Iqbal, Karachi'),
  ('Nimra Shah', 'nimra.shah@gmail.com', 'nimra123', 'Class 9', '2', 'ADM-2026-1102', 'Abdul Latif Shah', '0387-1013837', 'Female', date '2012-06-21', 'House 6, Street 4, Nazimabad, Karachi'),
  ('Taha Butt', 'taha.butt@gmail.com', 'taha123', 'Class 9', '3', 'ADM-2026-1103', 'Ghulam Waheed Butt', '0394-1013974', 'Male', date '2012-07-22', 'House 7, Street 5, North Karachi, Karachi'),
  ('Palwasha Hashmi', 'palwasha.hashmi@gmail.com', 'palwasha123', 'Class 9', '4', 'ADM-2026-1104', 'Allah Bashir Hashmi', '0311-1014111', 'Female', date '2012-08-23', 'House 8, Street 6, Sector G-9, Islamabad'),
  ('Yahya Kazmi', 'yahya.kazmi@gmail.com', 'yahya123', 'Class 9', '5', 'ADM-2026-1105', 'Syed Azam Kazmi', '0318-1014248', 'Male', date '2012-09-24', 'House 9, Street 7, Satellite Town, Rawalpindi'),
  ('Qurat Gillani', 'qurat.gillani@gmail.com', 'qurat123', 'Class 9', '6', 'ADM-2026-1106', 'Haji Khalil Gillani', '0325-1014385', 'Female', date '2012-10-25', 'House 10, Street 8, Peoples Colony, Faisalabad'),
  ('Zakariya Aziz', 'zakariya.aziz@gmail.com', 'zakariya123', 'Class 9', '7', 'ADM-2026-1107', 'Malik Qadir Aziz', '0332-1014522', 'Male', date '2012-11-26', 'House 11, Street 9, Cantt, Multan'),
  ('Rimsha Tariq', 'rimsha.tariq@gmail.com', 'rimsha123', 'Class 9', '8', 'ADM-2026-1108', 'Chaudhry Shafique Tariq', '0339-1014659', 'Female', date '2012-12-27', 'House 12, Street 10, Hayatabad, Peshawar'),
  ('Ilyas Khalid', 'ilyas.khalid@gmail.com', 'ilyas123', 'Class 9', '9', 'ADM-2026-1109', 'Rana Majeed Khalid', '0346-1014796', 'Male', date '2012-01-01', 'House 13, Street 11, Model Town, Lahore'),
  ('Sadia Jan', 'sadia.jan@gmail.com', 'sadia123', 'Class 9', '10', 'ADM-2026-1110', 'Mian Saeed Jan', '0353-1014933', 'Female', date '2012-02-02', 'House 14, Street 12, Johar Town, Lahore'),
  ('Qasim Tariq', 'qasim.tariq@gmail.com', 'qasim123', 'Class 10', '1', 'ADM-2026-1111', 'Muhammad Akram Tariq', '0360-1015070', 'Male', date '2011-03-03', 'House 15, Street 13, Gulberg, Lahore'),
  ('Tehreem Butt', 'tehreem.butt@gmail.com', 'tehreem123', 'Class 10', '2', 'ADM-2026-1112', 'Abdul Iqbal Butt', '0367-1015207', 'Female', date '2011-04-04', 'House 16, Street 14, Wapda Town, Lahore'),
  ('Haris Cheema', 'haris.cheema@gmail.com', 'haris123', 'Class 10', '3', 'ADM-2026-1113', 'Ghulam Munir Cheema', '0374-1015344', 'Male', date '2011-05-05', 'House 17, Street 1, Gulshan-e-Iqbal, Karachi'),
  ('Uzma Akhtar', 'uzma.akhtar@gmail.com', 'uzma123', 'Class 10', '4', 'ADM-2026-1114', 'Allah Sadiq Akhtar', '0381-1015481', 'Female', date '2011-06-06', 'House 18, Street 2, Nazimabad, Karachi'),
  ('Moeen Ali', 'moeen.ali@gmail.com', 'moeen123', 'Class 10', '5', 'ADM-2026-1115', 'Syed Hanif Ali', '0388-1015618', 'Male', date '2011-07-07', 'House 19, Street 3, North Karachi, Karachi'),
  ('Warda Latif', 'warda.latif@gmail.com', 'warda123', 'Class 10', '6', 'ADM-2026-1116', 'Haji Rasheed Latif', '0395-1015755', 'Female', date '2011-08-08', 'House 20, Street 4, Sector G-9, Islamabad'),
  ('Shahmeer Chaudhry', 'shahmeer.chaudhry@gmail.com', 'shahmeer123', 'Class 10', '7', 'ADM-2026-1117', 'Malik Naseer Chaudhry', '0312-1015892', 'Male', date '2011-09-09', 'House 21, Street 5, Satellite Town, Rawalpindi'),
  ('Yusra Awan', 'yusra.awan@gmail.com', 'yusra123', 'Class 10', '8', 'ADM-2026-1118', 'Chaudhry Aslam Awan', '0319-1016029', 'Female', date '2011-10-10', 'House 22, Street 6, Peoples Colony, Faisalabad'),
  ('Areeb Hashmi', 'areeb.hashmi@gmail.com', 'areeb123', 'Class 10', '9', 'ADM-2026-1119', 'Rana Jamil Hashmi', '0326-1016166', 'Male', date '2011-11-11', 'House 23, Street 7, Cantt, Multan'),
  ('Zahra Hussain', 'zahra.hussain@gmail.com', 'zahra123', 'Class 10', '10', 'ADM-2026-1120', 'Mian Nazir Hussain', '0333-1016303', 'Female', date '2011-12-12', 'House 24, Street 8, Hayatabad, Peshawar');

-- Login accounts (skips emails that already exist)
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
  created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new,
  email_change, email_change_token_current,
  phone_change, phone_change_token, reauthentication_token
)
select
  '00000000-0000-0000-0000-000000000000', gen_random_uuid(),
  'authenticated', 'authenticated', s.email,
  extensions.crypt(s.password, extensions.gen_salt('bf')),
  now(),
  '{"provider": "email", "providers": ["email"], "created_by_admin": true}'::jsonb,
  jsonb_build_object('full_name', s.full_name, 'role', 'student'),
  now(), now(), '', '', '', '', '', '', '', ''
from seed_students s
where not exists (
  select 1 from auth.users u where lower(u.email) = lower(s.email)
);

-- Email identity rows
insert into auth.identities (
  id, user_id, provider_id, identity_data, provider,
  last_sign_in_at, created_at, updated_at
)
select gen_random_uuid(), u.id, u.id::text,
       jsonb_build_object('sub', u.id::text, 'email', u.email,
                          'email_verified', true, 'phone_verified', false),
       'email', now(), now(), now()
from auth.users u
join seed_students s on lower(s.email) = lower(u.email)
where not exists (
  select 1 from auth.identities i
  where i.provider = 'email' and i.provider_id = u.id::text
);

-- Profiles (trigger + direct upsert, like create-user)
insert into public.profiles (id, full_name, email, role)
select u.id, s.full_name, s.email, 'student'
from auth.users u
join seed_students s on lower(s.email) = lower(u.email)
on conflict (id) do update
  set full_name = excluded.full_name, role = 'student';

-- Student records, placed in their class
insert into public.students (
  profile_id, class_id, roll_number, admission_no,
  father_name, guardian_phone, gender, date_of_birth, address
)
select p.id, c.id, s.roll_number, s.admission_no,
       s.father_name, s.guardian_phone, s.gender,
       s.date_of_birth, s.address
from seed_students s
join public.profiles p on lower(p.email) = lower(s.email)
join public.classes c on c.name = s.class_name
on conflict (profile_id) do update set
  class_id = excluded.class_id,
  roll_number = excluded.roll_number,
  admission_no = excluded.admission_no,
  father_name = excluded.father_name,
  guardian_phone = excluded.guardian_phone,
  gender = excluded.gender,
  date_of_birth = excluded.date_of_birth,
  address = excluded.address;

drop table if exists seed_teachers;
drop table if exists seed_students;

-- ============================================================
-- Quick check (optional): counts after seeding
-- ============================================================
-- select role, count(*) from public.profiles group by role;
-- select c.name, count(s.profile_id) as students
-- from public.classes c
-- left join public.students s on s.class_id = c.id
-- group by c.name order by c.name;

-- ============================================================
-- CLEANUP — remove ALL demo data later (before real use).
-- Uncomment and run. Deleting the auth users cascades to
-- profiles, teachers, students and teacher_classes.
-- Demo admission numbers are ADM-2026-1001 .. ADM-2026-1120 and
-- demo teacher emails are listed in supabase/DEMO_ACCOUNTS.md.
-- ============================================================
-- delete from auth.users
-- where id in (
--   select profile_id from public.students
--   where admission_no like 'ADM-2026-1%'
-- );
-- delete from auth.users where lower(email) in (
--   'fatima.zahra@gmail.com',
--   'muhammad.imran@gmail.com',
--   'ali.hassan@gmail.com',
--   'ayesha.khan@gmail.com',
--   'usman.tariq@gmail.com',
--   'zainab.ali@gmail.com',
--   'hassan.raza@gmail.com',
--   'bilal.ahmed@gmail.com',
--   'maryam.aslam@gmail.com',
--   'hamza.sheikh@gmail.com',
--   'hira.shahid@gmail.com',
--   'omar.farooq@gmail.com'
-- );
