CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name TEXT,
    email TEXT,
    role TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users_audit (
    id SERIAL PRIMARY KEY,
    user_id INTEGER,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT,
    field_changed TEXT,
    old_value TEXT,
    new_value TEXT
);


CREATE OR REPLACE FUNCTION log_user_update()
RETURNS TRIGGER AS $$
BEGIN
	IF NEW.name IS DISTINCT FROM OLD.name THEN
	    INSERT INTO users_audit(user_id, changed_at, changed_by, field_changed, old_value, new_value)
	    VALUES (OLD.id, CURRENT_TIMESTAMP, USER, 'name', OLD.name, NEW.name);
	END IF;

	IF NEW.email IS DISTINCT FROM OLD.email THEN
	    INSERT INTO users_audit(user_id, changed_at, changed_by, field_changed, old_value, new_value)
	    VALUES (OLD.id, CURRENT_TIMESTAMP, USER, 'email', OLD.email, NEW.email);
	END IF;

	IF NEW.email IS DISTINCT FROM OLD.role THEN
	    INSERT INTO users_audit(user_id, changed_at, changed_by, field_changed, old_value, new_value)
	    VALUES (OLD.id, CURRENT_TIMESTAMP, USER, 'role', OLD.role, NEW.role);
	END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER users_audit_trigger
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION log_user_update();

INSERT INTO users (name, email, role)
VALUES ('Alice', 'alice43@mail.ru','admin')

INSERT INTO users (name, email, role)
VALUES ('Bob', 'bob_martin@mail.ru','user')

UPDATE users
SET role = 'user',
	name = 'BOB'
WHERE name = 'Bob'

CREATE OR REPLACE FUNCTION export_audit_to_csv()
RETURNS VOID
AS $$
DECLARE
	filename text;
BEGIN
	filename := '/tmp/users_audit_export_' || NOW()::TIMESTAMP - INTERVAL '1 day' || '.csv';
	EXECUTE format('COPY (SELECT * 
						  FROM users_audit 
						  WHERE changed_at::date = CURRENT_DATE -1
						  )
				    TO %L WITH CSV HEADER', filename);
END;
$$
LANGUAGE plpgsql;
END

select export_audit_to_csv();

select CURRENT_TIMESTAMP

select cron.schedule(
	'daily_audir_export',
	'30 16 * * *',
	'select export_audit_to_csv();'
);

select * from cron.job;

SELECT jobid,
       runid,
       job_pid,
       database,
       username,
       command,
       status,
       return_message,
       start_time,
       end_time
FROM cron.job_run_details
ORDER BY start_time DESC
LIMIT 10;

SELECT cron.schedule('test_job', '* * * * *', 'SELECT 1');
SELECT cron.unschedule('test_job');

