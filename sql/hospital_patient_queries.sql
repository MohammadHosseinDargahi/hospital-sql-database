-- ============================================================
-- Hospital Database - Patient Data Queries (SQL Server / T-SQL)
-- کوئری‌های داده‌های بیماران دیتابیس Hospital
-- Portfolio project: SQL data analysis on a sample hospital dataset
-- پروژه پورتفولیو: تحلیل داده با SQL روی دیتابیس نمونه Hospital
-- ============================================================
-- Database / دیتابیس: Hospital (SQL Server on localhost,
--                    Windows Authentication)
-- Main table / جدول اصلی: dbo.patients (1,000 generated
--                    sample patient records / رکورد بیمار نمونه)
-- Note / نکته: The data is a generated sample dataset created
--        for demonstration purposes; it does not contain real
--        patient information.
--        داده‌ها مجموعه‌ای نمونه و تولیدشده برای نمایش هستند
--        و شامل اطلاعات واقعی بیماران نیستند.
--
-- How to run / نحوه اجرا:
--   sqlcmd -S localhost -E -C -d Hospital -i sql\hospital_patient_queries.sql
--
-- IMPORTANT ORDER WARNING / هشدار ترتیب اجرا:
--   Run Query 2 BEFORE Query 4.
--   کوئری ۲ را قبل از کوئری ۴ اجرا کنید.
--   Query 4 replaces NULL allergies with 'NKA'. If it is
--   committed permanently, Query 2 will then return 0 rows.
--   کوئری ۴ مقادیر NULL ستون allergies را با 'NKA' جایگزین می‌کند.
--   اگر این به‌روزرسانی به‌صورت دائمی ثبت شود، کوئری ۲ دیگر
--   هیچ رکوردی برنمی‌گرداند. به همین دلیل کوئری ۴ در این فایل
--   داخل یک تراکنش (BEGIN TRAN ... ROLLBACK) قرار گرفته است
--   تا داده‌های اصلی تغییر نکنند.
-- ============================================================

USE Hospital;
GO

-- ============================================================
-- Query 1 / کوئری ۱
-- Goal (EN): First name, last name and gender of patients
--            whose gender is 'M'.
-- هدف (FA): نام، نام خانوادگی و جنسیت بیمارانی که جنسیت
--            آنها 'M' است.
-- Expected / مورد انتظار: 500 rows / رکورد
-- ============================================================
SELECT
    first_name,
    last_name,
    gender
FROM dbo.patients
WHERE gender = 'M'
ORDER BY patient_id;

-- ============================================================
-- Query 2 / کوئری ۲
-- Goal (EN): First name and last name of patients who have
--            no allergies (allergies IS NULL).
-- هدف (FA): نام و نام خانوادگی بیمارانی که آلرژی ندارند
--            (allergies IS NULL).
-- Expected / مورد انتظار: 155 rows / رکورد
-- NOTE / نکته: Run this BEFORE Query 4 (see warning above).
--              این کوئری را قبل از کوئری ۴ اجرا کنید.
-- ============================================================
SELECT
    first_name,
    last_name
FROM dbo.patients
WHERE allergies IS NULL
ORDER BY patient_id;

-- ============================================================
-- Query 3 / کوئری ۳
-- Goal (EN): Name of patients whose first name starts with 'C'.
--            The % wildcard matches any sequence of characters.
-- هدف (FA): نام بیمارانی که نام آنها با حرف 'C' شروع می‌شود.
--            علامت % به معنای «هر تعداد کاراکتر» است.
-- Expected / مورد انتظار: 92 rows / رکورد
-- ============================================================
SELECT
    first_name
FROM dbo.patients
WHERE first_name LIKE 'C%'
ORDER BY patient_id;

-- ============================================================
-- Query 4 / کوئری ۴
-- Goal (EN): Update the patients table: replace NULL values
--            in the allergies column with 'NKA'
--            (NKA = No Known Allergies).
-- هدف (FA): به‌روزرسانی جدول بیماران؛ اگر آلرژی NULL است
--            با 'NKA' (یعنی: بدون آلرژی شناخته‌شده) جایگزین شود.
-- Expected / مورد انتظار: 155 rows updated / رکورد به‌روزرسانی‌شده
--
-- SAFETY / ایمنی داده:
--   This block runs inside a transaction that is ROLLED BACK,
--   so the original data is NOT changed. Run Query 2 again
--   after this block and you will still get 155 rows.
--   این بلوک داخل تراکنش اجرا و در پایان ROLLBACK می‌شود؛
--   بنابراین داده‌های اصلی تغییر نمی‌کنند.
--
-- To apply this update PERMANENTLY, replace ROLLBACK with
-- COMMIT (see the commented version at the end of this block).
-- برای ثبت دائمی این به‌روزرسانی، ROLLBACK را با COMMIT
-- جایگزین کنید (نسخه کامنت‌شده در انتهای این بلوک آمده است).
-- ============================================================
BEGIN TRANSACTION;

UPDATE dbo.patients
SET allergies = 'NKA'          -- NKA = No Known Allergies
WHERE allergies IS NULL;

-- Number of rows updated by the UPDATE above / تعداد رکوردهای به‌روزرسانی‌شده
SELECT @@ROWCOUNT AS RowsUpdated;

-- Verification inside the transaction / بررسی نتیجه داخل تراکنش
SELECT COUNT(*) AS PatientsWithNKA_InTransaction
FROM dbo.patients
WHERE allergies = 'NKA';

-- Discard the changes so the source data stays intact /
-- لغو تغییرات برای حفظ داده‌های اصلی
ROLLBACK TRANSACTION;

-- Permanent version (do NOT run together with the block above) /
-- نسخه دائمی (همراه با بلوک بالا اجرا نشود):
-- BEGIN TRANSACTION;
-- UPDATE dbo.patients
-- SET allergies = 'NKA'
-- WHERE allergies IS NULL;
-- COMMIT TRANSACTION;

-- ============================================================
-- Query 5 / کوئری ۵
-- Goal (EN): First name and last name of patients whose
--            weight is between 100 and 120 (inclusive).
-- هدف (FA): نام و نام خانوادگی بیمارانی که وزن آنها بین
--            ۱۰۰ تا ۱۲۰ است (شامل خودِ ۱۰۰ و ۱۲۰).
-- Expected / مورد انتظار: 251 rows / رکورد
-- ============================================================
SELECT
    first_name,
    last_name
FROM dbo.patients
WHERE weight BETWEEN 100 AND 120
ORDER BY patient_id;

-- ============================================================
-- Query 6 / کوئری ۶
-- Goal (EN): Patients' first and last names combined into a
--            single column named [Full Name].
-- هدف (FA): نام و نام خانوادگی بیماران به‌صورت ترکیبی در
--            یک ستون با نام Full Name.
-- Expected / مورد انتظار: 1,000 rows / رکورد (all patients)
-- ============================================================
SELECT
    first_name + ' ' + last_name AS [Full Name]
FROM dbo.patients
ORDER BY patient_id;

-- ============================================================
-- Query 7 / کوئری ۷
-- Goal (EN): How many patients were born in 2010?
-- هدف (FA): تعداد بیمارانی که سال تولد آنها ۲۰۱۰ است.
-- Expected / مورد انتظار: 9
-- ============================================================
SELECT
    COUNT(*) AS PatientCount
FROM dbo.patients
WHERE YEAR(birth_date) = 2010;

-- ============================================================
-- Query 8 / کوئری ۸
-- Goal (EN): All columns for patients whose patient_id is
--            one of (1, 45, 534, 879, 1000).
-- هدف (FA): همه ستون‌ها برای بیمارانی که شناسه آنها یکی از
--            (1, 45, 534, 879, 1000) است.
-- Expected / مورد انتظار: 5 rows / رکورد
-- ============================================================
SELECT *
FROM dbo.patients
WHERE patient_id IN (1, 45, 534, 879, 1000)
ORDER BY patient_id;

-- ============================================================
-- Query 9 / کوئری ۹
-- Goal (EN): First name, last name and birth date of patients
--            whose height is greater than 160 AND whose
--            weight is greater than 70.
-- هدف (FA): نام، نام خانوادگی و تاریخ تولد بیمارانی که
--            قد آنها بیشتر از ۱۶۰ و وزن آنها بیشتر از ۷۰ است.
-- Expected / مورد انتظار: 384 rows / رکورد
-- ============================================================
SELECT
    first_name,
    last_name,
    birth_date
FROM dbo.patients
WHERE height > 160
  AND weight > 70
ORDER BY patient_id;

-- ============================================================
-- Verification summary / خلاصه نتایج تست‌شده
-- Q1: 500 rows | Q2: 155 rows | Q3: 92 rows
-- Q4: 155 rows updated inside transaction (rolled back)
--     ۱۵۵ رکورد در تراکنش به‌روزرسانی و سپس Rollback شد
-- Q5: 251 rows | Q6: 1000 rows | Q7: 9
-- Q8: 5 rows   | Q9: 384 rows
-- ============================================================
