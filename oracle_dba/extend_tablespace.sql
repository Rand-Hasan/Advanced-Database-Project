ALTER TABLESPACE homeworkts
ADD DATAFILE
    '/u01/app/oracle/oradata/EE/homeworkts04.dbf'
    SIZE 100M
    AUTOEXTEND ON
    NEXT 10M
    MAXSIZE 500M;