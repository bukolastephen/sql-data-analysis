-- Check SQL Server version
SELECT @@VERSION;

-- Check current database
SELECT DB_NAME() AS CurrentDatabase;

-- List available databases
SELECT name
FROM sys.databases;

USE master
SELECT * FROM dbo.spt_fallback_db

SELECT name
FROM sys.databases;

USE master

RESTORE FILELISTONLY
FROM DISK = 'C:\Users\Esteavo\Desktop\backup\Database development\sql\sql-ultimate-course\datasets\sql-server\MyDatabase.bak';


RESTORE DATABASE MyDatabase
FROM DISK = 'C:\Users\Esteavo\Desktop\backup\Database development\sql\sql-ultimate-course\datasets\sql-server\MyDatabase.bak'
WITH
    MOVE 'MyDatabase'
    TO 'C:\Users\Esteavo\MyDatabase.mdf',

    MOVE 'MyDatabase_log'
    TO 'C:\Users\Esteavo\MyDatabase_log.ldf',

    RECOVERY,
    STATS = 10;
