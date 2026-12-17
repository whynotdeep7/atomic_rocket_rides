
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE idempotency_keys (
    id BIGSERIAL PRIMARY KEY,

    user_id BIGINT NOT NULL
        REFERENCES users(id) ON DELETE RESTRICT,

    idempotency_key TEXT NOT NULL,

    request_method TEXT NOT NULL,
    request_path TEXT NOT NULL,
    request_params JSONB NOT NULL,

    recovery_point TEXT NOT NULL DEFAULT 'started'
        CHECK (
            recovery_point IN (
                'started',
                'ride_created',
                'charge_created',
                'finished'
            )
        ),

    response_code INTEGER,
    response_body JSONB,

    locked_at TIMESTAMPTZ,
    last_run_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT idempotency_keys_user_key_unique
        UNIQUE (user_id, idempotency_key)
);

CREATE TABLE rides (
    id BIGSERIAL PRIMARY KEY,

    user_id BIGINT NOT NULL
        REFERENCES users(id) ON DELETE RESTRICT,

    idempotency_key_id BIGINT
        REFERENCES idempotency_keys(id) ON DELETE SET NULL,

    origin TEXT NOT NULL,
    destination TEXT NOT NULL,

    stripe_charge_id TEXT UNIQUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT rides_user_id_idempotency_key_unique
        UNIQUE (user_id, idempotency_key_id)
);

CREATE TABLE audit_records (
    id BIGSERIAL PRIMARY KEY,

    user_id BIGINT NOT NULL
        REFERENCES users(id) ON DELETE RESTRICT,

    action TEXT NOT NULL,
    resource_type TEXT NOT NULL,
    resource_id BIGINT NOT NULL,

    data JSONB NOT NULL DEFAULT '{}'::jsonb,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE staged_jobs (
    id BIGSERIAL PRIMARY KEY,

    job_name TEXT NOT NULL,
    job_args JSONB NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX rides_idempotency_key_id_idx
    ON rides(idempotency_key_id)
    WHERE idempotency_key_id IS NOT NULL;
