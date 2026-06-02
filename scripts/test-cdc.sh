#!/bin/bash

docker exec -i mysql mysql -uroot -proot inventory <<EOF

INSERT INTO customers(first_name,last_name,email)
VALUES ('Charlie','Brown','charlie@example.com');

UPDATE customers
SET email='alice_new@example.com'
WHERE id=1;

DELETE FROM customers
WHERE id=2;

EOF