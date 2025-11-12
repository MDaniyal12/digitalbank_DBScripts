CREATE TABLE IF NOT EXISTS digitalbanking.customer_contact (
    id              BIGSERIAL PRIMARY KEY,             -- unique id
    customer_id     BIGINT NOT NULL
                    REFERENCES digitalbanking.customer_info(id)
                    ON UPDATE CASCADE ON DELETE CASCADE,
    contact_type    VARCHAR(20) NOT NULL,              -- EMAIL | MOBILE | WHATSAPP etc.
    contact_value   VARCHAR(150) NOT NULL,             -- actual value (email or number)
    is_primary      BOOLEAN NOT NULL DEFAULT FALSE,    -- only one per type should be true
    is_verified     BOOLEAN NOT NULL DEFAULT FALSE,    -- true when OTP/email confirmed
    verified_dts    TIMESTAMPTZ,                       -- when verified
    created_dts     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_dts     TIMESTAMPTZ,
    is_deleted      BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS digitalbanking.customer_address (
    id            BIGSERIAL PRIMARY KEY,
    customer_id   BIGINT NOT NULL
                  REFERENCES digitalbanking.customer_info(id)
                  ON UPDATE CASCADE ON DELETE CASCADE,

    address_type  VARCHAR(20) NOT NULL,             -- HOME | WORK | MAILING | OTHER
    line1         VARCHAR(150) NOT NULL,
    line2         VARCHAR(150),

    city_id       BIGINT REFERENCES digitalbanking.city(id)
                  ON UPDATE CASCADE ON DELETE SET NULL,
    region_id     BIGINT REFERENCES digitalbanking.region(id)
                  ON UPDATE CASCADE ON DELETE SET NULL,
    country_id    BIGINT REFERENCES digitalbanking.country(id)
                  ON UPDATE CASCADE ON DELETE SET NULL,

    postal_code   VARCHAR(20),
    is_primary    BOOLEAN NOT NULL DEFAULT FALSE,

    created_dts   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_dts   TIMESTAMPTZ,
    is_deleted    BOOLEAN NOT NULL DEFAULT FALSE
);

ALTER TABLE digitalbanking.customer_address
ALTER COLUMN created_dts SET DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE digitalbanking.customer_contact
ALTER COLUMN created_dts SET DEFAULT CURRENT_TIMESTAMP;