# Облік роботи з різним ПЗ у фірмі (Варіант 5)

Курсовий проєкт з дисципліни «Реляційні бази даних» (MySQL 8 / PHP / PDO).

## Структура репозиторію
- `sql/01_schema.sql` — створення бази даних, таблиць, індексів, представлення `user_software_view`, секціонованої таблиці `korystuvachprogram_pt` та журналу змін `kp_log`.
- `sql/02_triggers_routines.sql` — тригери, збережені процедури (`Insert_KP_LOG`, `Assign_Software_To_User`, `license_encrypt`, `license_decrypt`) і функція `Count_Active_Programs`.
- `sql/03_users_grants.sql` — ролі користувачів (`sw_admin`, `sw_reader`, `sw_inserter`, `sw_operator`) та розмежування прав.
- `backup/backup_company_sw.cmd` — скрипт резервного копіювання `mysqldump` (замініть `YOUR_PASSWORD` на ваш пароль).
- `web/index.php` — базовий веб-інтерфейс для перегляду `user_software_view`.
- `docs/` — сюди покладіть фінальний звіт `Марченко_611пст_КПРБД.docx` (або `621пст`, залежно від вашої групи).

## Запуск
1. Виконайте SQL-скрипти у MySQL 8 / phpMyAdmin у порядку `01` → `02` → `03`.
2. Для запуску веб-інтерфейсу налаштуйте підключення до БД у `web/index.php` і відкрийте через локальний PHP-сервер (`php -S localhost:8000 -t web`).
