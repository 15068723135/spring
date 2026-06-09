CREATE TABLE IF NOT EXISTS users (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    email       VARCHAR(100) NOT NULL UNIQUE,
    role        VARCHAR(20),
    created_at  DATETIME     NOT NULL,
    updated_at  DATETIME     NOT NULL
);
