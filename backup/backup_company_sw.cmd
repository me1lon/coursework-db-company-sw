@echo off
REM Замініть YOUR_PASSWORD та шлях до папки backup за потреби
mysqldump -u sw_admin -pYOUR_PASSWORD -h localhost company_sw > C:\backup\company_sw.sql
pause
