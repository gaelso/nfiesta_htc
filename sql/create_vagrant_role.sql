DO $$ BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'vagrant') THEN
        CREATE ROLE vagrant SUPERUSER;
    END IF;

    IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'vagrant') THEN
        ALTER USER vagrant WITH PASSWORD 'vagrant';
    END IF;
END $$;