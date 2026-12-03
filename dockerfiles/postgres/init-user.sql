CREATE USER app_user WITH PASSWORD 'app_password';
DO $$
BEGIN
  EXECUTE format('GRANT ALL PRIVILEGES ON DATABASE %I TO app_user', current_database());
END $$;
GRANT ALL ON SCHEMA public TO app_user;