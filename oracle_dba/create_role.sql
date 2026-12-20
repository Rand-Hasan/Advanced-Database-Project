//انشاء الدور
CREATE ROLE homework_role;
//اعطاء الصلاحية العامة
GRANT CREATE SESSION, CREATE ANY INDEX 
TO homework_role;
//انشاء حساب تجرييبي
CREATE USER RAND
IDENTIFIED BY RAND123
DEFAULT TABLESPACE users
QUOTA 10M ON users;

GRANT CREATE SESSION, CREATE TABLE TO RAND;
//اعطاء الصلاحية للدور لجدول الاختبار
GRANT SELECT, INSERT, UPDATE, DELETE
ON RAND.test_account
TO homework_role;
//اسناد الدور للمستخدم
GRANT homework_role TO homeworku;
////////////////الاختبارات//////////////
//القراءة//
SELECT * FROM RAND.test_account;
//INSERT//
INSERT INTO RAND.test_account
VALUES (1002, 3000);
COMMIT;
///update//
UPDATE rand.test_account
SET balance = 4000
WHERE account_id = 1002;
COMMIT;
///delete//
DELETE FROM rand.test_account
WHERE account_id = 1002;

COMMIT;