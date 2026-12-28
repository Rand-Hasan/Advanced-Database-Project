SELECT log_id,
       operation,
       JSON_VALUE(old_values, '$.balance' RETURNING NUMBER) AS old_balance,
       JSON_VALUE(new_values, '$.balance' RETURNING NUMBER) AS new_balance,
       CAST(changed_by AS VARCHAR2(12)) AS changed_by,
       TO_CHAR(changed_at, 'HH24:MI:SS') AS change_time
FROM audit_log
WHERE table_name = 'ACCOUNT'
  AND record_id = 1001
  AND operation = 'UPDATE'
ORDER BY changed_at DESC, log_id DESC;
