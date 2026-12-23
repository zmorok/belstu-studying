SET SERVEROUTPUT ON
SET FEEDBACK ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER SESSION SET CONTAINER = CDB$ROOT;

DECLARE
    v_pdb_count  NUMBER;
    v_user_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_user_count FROM DBA_USERS WHERE USERNAME = 'C##DSZ';

    IF v_user_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'User C##DSZ does not exist in Oracle CDB.');
    END IF;

    SELECT COUNT(*) INTO v_pdb_count FROM DBA_PDBS WHERE PDB_NAME = 'REALTOR_PDB';

    IF v_pdb_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Creating PDB REALTOR_PDB...');

        EXECUTE IMMEDIATE '
            CREATE PLUGGABLE DATABASE REALTOR_PDB
            ADMIN USER PDB_ADMIN IDENTIFIED BY "125634"
            ROLES = (DBA)
            FILE_NAME_CONVERT = (''pdbseed'', ''REALTOR_PDB'')
        ';

        DBMS_OUTPUT.PUT_LINE('PDB REALTOR_PDB created.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('PDB REALTOR_PDB already exists.');
    END IF;
END;
/

DECLARE
    v_mode VARCHAR2(30);
BEGIN
    SELECT OPEN_MODE INTO v_mode FROM V$PDBS WHERE NAME = 'REALTOR_PDB';

    IF v_mode <> 'READ WRITE' THEN
        DBMS_OUTPUT.PUT_LINE('Opening PDB REALTOR_PDB...');
        EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE REALTOR_PDB OPEN';
        DBMS_OUTPUT.PUT_LINE('PDB REALTOR_PDB opened.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('PDB REALTOR_PDB is already open.');
    END IF;
END;
/

ALTER PLUGGABLE DATABASE REALTOR_PDB SAVE STATE;
ALTER SESSION SET CONTAINER = REALTOR_PDB;


DECLARE
    v_ts_count      NUMBER;
    v_file_name     VARCHAR2(4000);
    v_file_bytes    NUMBER;
    v_system_file   VARCHAR2(4000);
    v_new_file_name VARCHAR2(4000);
    v_last_sep_pos  NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_ts_count
    FROM DBA_TABLESPACES
    WHERE TABLESPACE_NAME = 'REALTOR_DATA';

    IF v_ts_count = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Creating tablespace REALTOR_DATA...');

        SELECT file_name
        INTO v_system_file
        FROM DBA_DATA_FILES
        WHERE TABLESPACE_NAME = 'SYSTEM'
        FETCH FIRST 1 ROW ONLY;

        v_last_sep_pos := GREATEST(
            INSTR(v_system_file, '/', -1),
            INSTR(v_system_file, '\', -1)
        );

        IF v_last_sep_pos = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20002,
                'Cannot determine datafile directory from SYSTEM datafile: ' || v_system_file
            );
        END IF;

        v_new_file_name :=
            SUBSTR(v_system_file, 1, v_last_sep_pos) || 'realtor_data.dbf';

        DBMS_OUTPUT.PUT_LINE('New datafile: ' || v_new_file_name);

        EXECUTE IMMEDIATE
            'CREATE TABLESPACE REALTOR_DATA ' ||
            'DATAFILE ''' || REPLACE(v_new_file_name, '''', '''''') || ''' SIZE 512M ' ||
            'AUTOEXTEND ON NEXT 10M ' ||
            'MAXSIZE UNLIMITED ' ||
            'EXTENT MANAGEMENT LOCAL ' ||
            'SEGMENT SPACE MANAGEMENT AUTO';

        DBMS_OUTPUT.PUT_LINE('Tablespace REALTOR_DATA created with initial size 512M, autoextend 10M.');

    ELSE
        DBMS_OUTPUT.PUT_LINE('Tablespace REALTOR_DATA already exists.');

        SELECT file_name, bytes
        INTO v_file_name, v_file_bytes
        FROM DBA_DATA_FILES
        WHERE TABLESPACE_NAME = 'REALTOR_DATA'
        FETCH FIRST 1 ROW ONLY;

        IF v_file_bytes < 512 * 1024 * 1024 THEN
            DBMS_OUTPUT.PUT_LINE('Resizing REALTOR_DATA datafile to 512M...');

            EXECUTE IMMEDIATE
                'ALTER DATABASE DATAFILE ''' ||
                REPLACE(v_file_name, '''', '''''') ||
                ''' RESIZE 512M';

            DBMS_OUTPUT.PUT_LINE('REALTOR_DATA datafile resized to 512M.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('REALTOR_DATA datafile is already 512M or larger. Size will not be reduced automatically.');
        END IF;

        EXECUTE IMMEDIATE
            'ALTER DATABASE DATAFILE ''' ||
            REPLACE(v_file_name, '''', '''''') ||
            ''' AUTOEXTEND ON NEXT 10M MAXSIZE UNLIMITED';

        DBMS_OUTPUT.PUT_LINE('AUTOEXTEND enabled for REALTOR_DATA with NEXT 10M.');
    END IF;
END;
/

ALTER USER C##DSZ ACCOUNT UNLOCK;

ALTER USER C##DSZ DEFAULT TABLESPACE REALTOR_DATA TEMPORARY TABLESPACE TEMP;
ALTER USER C##DSZ QUOTA UNLIMITED ON REALTOR_DATA;

GRANT CREATE SESSION TO C##DSZ;
GRANT CREATE TABLE TO C##DSZ;
GRANT CREATE VIEW TO C##DSZ;
GRANT CREATE PROCEDURE TO C##DSZ;
GRANT CREATE TRIGGER TO C##DSZ;
GRANT CREATE SEQUENCE TO C##DSZ;
GRANT CREATE SYNONYM TO C##DSZ;
GRANT CREATE TYPE TO C##DSZ;
GRANT UNLIMITED TABLESPACE TO C##DSZ;

GRANT PDB_DBA TO C##DSZ;


SHOW CON_NAME;
SELECT tablespace_name, contents, status FROM dba_tablespaces ORDER BY tablespace_name;

SELECT file_name,
       tablespace_name,
       bytes / 1024 / 1024 AS size_mb,
       autoextensible,
       increment_by,
       maxbytes / 1024 / 1024 AS max_size_mb
FROM dba_data_files
WHERE tablespace_name = 'REALTOR_DATA';

SELECT username,
       account_status,
       default_tablespace,
       temporary_tablespace
FROM dba_users
WHERE username = 'C##DSZ';

ALTER SESSION SET CONTAINER = CDB$ROOT;

SHOW CON_NAME;
SELECT name, open_mode FROM v$pdbs;


--------------------------------------------------------------------------------
--
-- ALTER SESSION SET CONTAINER = CDB$ROOT;
-- ALTER PLUGGABLE DATABASE REALTOR_PDB CLOSE IMMEDIATE;
-- DROP PLUGGABLE DATABASE REALTOR_PDB INCLUDING DATAFILES;
--
--------------------------------------------------------------------------------