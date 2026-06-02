CREATE DATABASE inventory;

CREATE USER IF NOT EXISTS 'debezium'@'%' IDENTIFIED BY 'dbz';

GRANT SELECT, RELOAD, SHOW DATABASES, REPLICATION SLAVE, REPLICATION CLIENT, LOCK TABLES
ON *.* TO 'debezium'@'%';

FLUSH PRIVILEGES;


USE inventory;

CREATE TABLE customers (
  id INT PRIMARY KEY AUTO_INCREMENT,
  first_name VARCHAR(255),
  last_name VARCHAR(255),
  email VARCHAR(255)
);

INSERT INTO customers(first_name,last_name,email)
VALUES
('Alice','Smith','alice@example.com'),
('Bob','Taylor','bob@example.com'),
('Alice2','Smith','alice2@example.com'),
('Bob2','Taylor','bob2@example.com');


CREATE TABLE orders (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  status VARCHAR(20) DEFAULT 'NEW',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

INSERT INTO orders(customer_id, amount)
VALUES
(1, 120.50),
(2, 89.99),
(3, 12.50),
(4, 8.99);