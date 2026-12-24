\set ON_ERROR_STOP on

BEGIN;

DO $$
DECLARE
    student_id INTEGER;
    missing_id INTEGER;
    violated TEXT;
BEGIN
    SELECT id INTO STRICT student_id
    FROM users
    WHERE email = 'student01@example.invalid';

    SELECT COALESCE(MAX(id), 0) + 1 INTO missing_id
    FROM users;

    BEGIN
        INSERT INTO users (name, email)
        VALUES ('Duplicate user', 'student01@example.invalid');

        RAISE EXCEPTION 'FAIL: duplicate email accepted';
    EXCEPTION
        WHEN unique_violation THEN
            GET STACKED DIAGNOSTICS violated = CONSTRAINT_NAME;
            IF violated <> 'users_email_key' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS 1: duplicate email rejected (%)', violated;
    END;

    BEGIN
        INSERT INTO tasks (title, owner_id)
        VALUES ('Unknown owner test', missing_id);

        RAISE EXCEPTION 'FAIL: unknown owner accepted';
    EXCEPTION
        WHEN foreign_key_violation THEN
            GET STACKED DIAGNOSTICS violated = CONSTRAINT_NAME;
            IF violated <> 'tasks_owner_fk' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS 2: unknown owner rejected (%)', violated;
    END;

    BEGIN
        INSERT INTO tasks (title, status, owner_id)
        VALUES ('Invalid status test', 'closed', student_id);

        RAISE EXCEPTION 'FAIL: invalid status accepted';
    EXCEPTION
        WHEN check_violation THEN
            GET STACKED DIAGNOSTICS violated = CONSTRAINT_NAME;
            IF violated <> 'tasks_status_check' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS 3: invalid status rejected (%)', violated;
    END;

    BEGIN
        INSERT INTO tasks (title, owner_id)
        VALUES ('', student_id);

        RAISE EXCEPTION 'FAIL: empty title accepted';
    EXCEPTION
        WHEN check_violation THEN
            GET STACKED DIAGNOSTICS violated = CONSTRAINT_NAME;
            IF violated <> 'tasks_title_check' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS 4: empty title rejected (%)', violated;
    END;

    BEGIN
        DELETE FROM users WHERE id = student_id;

        RAISE EXCEPTION 'FAIL: owner with tasks deleted';
    EXCEPTION
        WHEN foreign_key_violation THEN
            GET STACKED DIAGNOSTICS violated = CONSTRAINT_NAME;
            IF violated <> 'tasks_owner_fk' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS 5: owner deletion rejected (%)', violated;
    END;
END
$$;

ROLLBACK;

SELECT COUNT(*) AS users_count FROM users;
SELECT COUNT(*) AS tasks_count FROM tasks;

SELECT id, title, status, priority, owner_id
FROM tasks
ORDER BY id;
