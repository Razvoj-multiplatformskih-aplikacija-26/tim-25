CREATE TABLE cancellation_receipts (
  user_id text NOT NULL REFERENCES users(id),
  operation_key text NOT NULL,
  request jsonb NOT NULL,
  error_json text,
  PRIMARY KEY (user_id, operation_key)
);
