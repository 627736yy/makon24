-- Makon24 V2: sevimlilar, murojaatlar, indekslar va bog'lanishlar (FK).
-- Faqat qo'shimcha o'zgarishlar: hech qanday ma'lumot o'chirilmaydi.
-- Qo'llashdan oldin yetim yozuvlar yo'qligi tekshirilgan (2026-12-11).

ALTER TABLE properties ADD COLUMN updated_at DATETIME(6) NULL;

CREATE INDEX idx_properties_status_created ON properties (status, created_at);
CREATE INDEX idx_properties_owner ON properties (owner_id);
CREATE INDEX idx_properties_city ON properties (city);
CREATE INDEX idx_property_images_property ON property_images (property_id);

ALTER TABLE properties
    ADD CONSTRAINT fk_properties_owner FOREIGN KEY (owner_id) REFERENCES users (id);

ALTER TABLE property_images
    ADD CONSTRAINT fk_property_images_property FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE CASCADE;

CREATE TABLE favorites (
    id          BIGINT      NOT NULL AUTO_INCREMENT,
    user_id     BIGINT      NOT NULL,
    property_id BIGINT      NOT NULL,
    created_at  DATETIME(6) NULL,
    PRIMARY KEY (id),
    CONSTRAINT uk_favorites_user_property UNIQUE (user_id, property_id),
    CONSTRAINT fk_favorites_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_favorites_property FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE CASCADE
);

CREATE INDEX idx_favorites_property ON favorites (property_id);

CREATE TABLE inquiries (
    id            BIGINT        NOT NULL AUTO_INCREMENT,
    property_id   BIGINT        NOT NULL,
    sender_id     BIGINT        NOT NULL,
    owner_id      BIGINT        NOT NULL,
    message       VARCHAR(1000) NOT NULL,
    contact_phone VARCHAR(20)   NULL,
    status        VARCHAR(20)   NOT NULL,
    reply         VARCHAR(1000) NULL,
    created_at    DATETIME(6)   NULL,
    updated_at    DATETIME(6)   NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_inquiries_property FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE CASCADE,
    CONSTRAINT fk_inquiries_sender FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
    CONSTRAINT fk_inquiries_owner FOREIGN KEY (owner_id) REFERENCES users (id) ON DELETE CASCADE
);

CREATE INDEX idx_inquiries_sender_created ON inquiries (sender_id, created_at);
CREATE INDEX idx_inquiries_owner_created ON inquiries (owner_id, created_at);
