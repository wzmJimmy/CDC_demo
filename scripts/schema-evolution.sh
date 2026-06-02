#!/bin/bash

docker exec -i mysql mysql -uroot -proot inventory <<EOF

ALTER TABLE customers
ADD COLUMN loyalty_tier VARCHAR(50) default 'BRONZE';

INSERT INTO customers(
  first_name,last_name,email,loyalty_tier
)
VALUES (
  'Daisy',
  'Johnson',
  'daisy@example.com',
  'GOLD'
);

EOF