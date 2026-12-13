-- Makon24: boshlang'ich sxema (2026-12-11 holatidagi Hibernate yaratgan jadvallar bilan bir xil).
-- Mavjud bazada Flyway "baseline" (versiya 1) qiladi va bu fayl BAJARILMAYDI.
-- Faqat yangi, bo'sh bazani noldan yaratish uchun ishlatiladi.

CREATE TABLE users (
    id         BIGINT       NOT NULL AUTO_INCREMENT,
    created_at DATETIME(6)  NULL,
    full_name  VARCHAR(100) NOT NULL,
    is_active  BIT(1)       NOT NULL,
    password   VARCHAR(255) NOT NULL,
    phone      VARCHAR(20)  NOT NULL,
    role       VARCHAR(20)  NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uk_users_phone UNIQUE (phone)
);

CREATE TABLE properties (
    id            BIGINT         NOT NULL AUTO_INCREMENT,
    address       VARCHAR(200)   NOT NULL,
    area          DOUBLE         NULL,
    category      VARCHAR(30)    NOT NULL,
    city          VARCHAR(100)   NOT NULL,
    created_at    DATETIME(6)    NULL,
    description   VARCHAR(3000)  NOT NULL,
    latitude      DOUBLE         NULL,
    longitude     DOUBLE         NULL,
    owner_id      BIGINT         NOT NULL,
    price         DECIMAL(15, 2) NOT NULL,
    property_type VARCHAR(30)    NOT NULL,
    rooms         INT            NULL,
    status        VARCHAR(20)    NOT NULL,
    title         VARCHAR(150)   NOT NULL,
    PRIMARY KEY (id)
);

CREATE TABLE property_images (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    created_at  DATETIME(6)  NULL,
    image_url   VARCHAR(500) NOT NULL,
    property_id BIGINT       NOT NULL,
    PRIMARY KEY (id)
);
