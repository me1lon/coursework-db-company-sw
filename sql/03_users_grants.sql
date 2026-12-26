-- Замініть YOUR_PASSWORD перед запуском у MySQL
CREATE USER 'sw_admin'@'%' IDENTIFIED BY 'YOUR_ADMIN_PASSWORD';
GRANT ALL PRIVILEGES ON `company_sw`.* TO 'sw_admin'@'%' WITH GRANT OPTION;

CREATE USER 'sw_reader'@'%' IDENTIFIED BY 'YOUR_READER_PASSWORD';
GRANT SELECT ON `company_sw`.* TO 'sw_reader'@'%';

CREATE USER 'sw_inserter'@'%' IDENTIFIED BY 'YOUR_INSERTER_PASSWORD';
GRANT INSERT ON `company_sw`.* TO 'sw_inserter'@'%';

CREATE USER 'sw_operator'@'%' IDENTIFIED BY 'YOUR_OPERATOR_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON `company_sw`.* TO 'sw_operator'@'%';

FLUSH PRIVILEGES;
