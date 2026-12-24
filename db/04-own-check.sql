\set ON_ERROR_STOP on

BEGIN;

DO $$
DECLARE
    student_id INTEGER;
    violated TEXT;
BEGIN
    SELECT id INTO STRICT student_id
    FROM users
    WHERE email = 'student01@example.invalid';

    BEGIN
        INSERT INTO tasks (title, priority, owner_id)
        VALUES ('Invalid priority test', 'urgent', student_id);

        RAISE EXCEPTION 'FAIL: urgent priority accepted';
    EXCEPTION
        WHEN check_violation THEN
            GET STACKED DIAGNOSTICS violated = CONSTRAINT_NAME;

            IF violated <> 'tasks_priority_check' THEN
                RAISE;
            END IF;

            RAISE NOTICE 'PASS 6: urgent priority rejected (%)', violated;
    END;
END
$$;

ROLLBACK;

SELECT t.id, t.title, t.status, t.priority, u.email AS owner
FROM tasks AS t
JOIN users AS u ON u.id = t.owner_id
WHERE t.status = 'in_progress'
ORDER BY t.id;

SELECT COUNT(*) AS tasks_count FROM tasks;
