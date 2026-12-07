CREATE TABLE customers (
    id            BIGSERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    date_of_birth DATE         NOT NULL,
    phone         VARCHAR(15)  NOT NULL UNIQUE,
    email         VARCHAR(100) NOT NULL UNIQUE,
    address       VARCHAR(255) NOT NULL,
    id_type       VARCHAR(20)  NOT NULL,
    id_number     VARCHAR(30)  NOT NULL UNIQUE,
    kyc_status    VARCHAR(20)  NOT NULL DEFAULT 'PENDING'
                  CHECK (kyc_status IN ('PENDING', 'VERIFIED', 'REJECTED')),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- customer_id is NULL for staff (teller/admin), who are not bank customers
CREATE TABLE users (
    id              BIGSERIAL PRIMARY KEY,
    customer_id     BIGINT REFERENCES customers(id),
    username        VARCHAR(50)  NOT NULL UNIQUE,
    password_hash   VARCHAR(100) NOT NULL,
    role            VARCHAR(20)  NOT NULL
                    CHECK (role IN ('CUSTOMER', 'TELLER', 'ADMIN')),
    failed_attempts INT          NOT NULL DEFAULT 0,
    locked          BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE accounts (
    id             BIGSERIAL PRIMARY KEY,
    account_number VARCHAR(12)   NOT NULL UNIQUE,
    customer_id    BIGINT        NOT NULL REFERENCES customers(id),
    account_type   VARCHAR(20)   NOT NULL
                   CHECK (account_type IN ('SAVINGS', 'CURRENT')),
    balance        NUMERIC(19,4) NOT NULL DEFAULT 0 CHECK (balance >= 0),
    status         VARCHAR(20)   NOT NULL DEFAULT 'PENDING'
                   CHECK (status IN ('PENDING', 'ACTIVE', 'FROZEN', 'CLOSED')),
    opened_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE TABLE transactions (
    id            BIGSERIAL PRIMARY KEY,
    reference_id  VARCHAR(36)   NOT NULL UNIQUE,
    account_id    BIGINT        NOT NULL REFERENCES accounts(id),
    type          VARCHAR(20)   NOT NULL
                  CHECK (type IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER_IN', 'TRANSFER_OUT')),
    amount        NUMERIC(19,4) NOT NULL CHECK (amount > 0),
    balance_after NUMERIC(19,4) NOT NULL,
    description   VARCHAR(255),
    created_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

CREATE TABLE transfers (
    id              BIGSERIAL PRIMARY KEY,
    reference_id    VARCHAR(36)   NOT NULL UNIQUE,
    from_account_id BIGINT        NOT NULL REFERENCES accounts(id),
    to_account_id   BIGINT        NOT NULL REFERENCES accounts(id),
    amount          NUMERIC(19,4) NOT NULL CHECK (amount > 0),
    status          VARCHAR(20)   NOT NULL
                    CHECK (status IN ('COMPLETED', 'FAILED')),
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    CHECK (from_account_id <> to_account_id)
);

CREATE TABLE audit_log (
    id         BIGSERIAL PRIMARY KEY,
    user_id    BIGINT REFERENCES users(id),
    action     VARCHAR(50) NOT NULL,
    details    TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_accounts_customer     ON accounts(customer_id);
CREATE INDEX idx_transactions_account  ON transactions(account_id, created_at DESC);
CREATE INDEX idx_audit_user            ON audit_log(user_id);