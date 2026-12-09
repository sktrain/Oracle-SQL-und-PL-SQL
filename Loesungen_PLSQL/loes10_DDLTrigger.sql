/* Erstellen Sie einen DDL-Trigger auf Ihrem Schema, der nur für CREATE TABLE 
feuert und Informationen (z.B. Tabellenname, Anweisungstext, User, 
Zeitpunkt, ...) in einer vorab zu erstellenden Log-Tabelle festhält.
*/

CREATE TABLE CreateTableLog 
    ( operation VARCHAR2(30),
      obj_owner VARCHAR2(30),
      object_name VARCHAR2(30),
      sql_text VARCHAR2(2000),
      attempt_by VARCHAR2(30),
      attempt_dt TIMESTAMP );



CREATE OR REPLACE TRIGGER create_trigger
  AFTER CREATE ON hr.SCHEMA
  DECLARE
    sql_text ora_name_list_t;  -- Typ kommt aus DBMS_STANDARD
    n PLS_INTEGER;
    v_stmt VARCHAR2(2000);
    tableprops USER_OBJECTS%ROWTYPE;
    columnprops USER_TAB_COLUMNS%ROWTYPE;
  BEGIN
    if lower(ora_dict_obj_type) = 'table' THEN
        -- Statement-Text
        n := ora_sql_txt(sql_text);
        FOR i IN 1..n LOOP
            v_stmt := v_stmt || sql_text(i);
        END LOOP;
    
        INSERT INTO CreateTableLog
            SELECT ora_sysevent, ora_dict_obj_owner,
               ora_dict_obj_name, v_stmt, 
               USER, SYSTIMESTAMP
            FROM DUAL;
        -- Wir können Tabelleneigenschaften hier auch über die Views USER_OBJECTS
        -- und USER_TAB_COLUMNS beschaffen
        -- auch wenn wir anschließend die Aktion noch fehlschlagen lassen
        -- und damit natürlich auch keinen Eintrag in der Log-Tabelle haben
        SELECT * INTO tableprops FROM USER_OBJECTS WHERE object_type = 'TABLE' AND object_name = ora_dict_obj_name;
        SELECT * INTO columnprops FROM USER_TAB_COLUMNS WHERE TABLE_NAME = ora_dict_obj_name FETCH FIRST ROW ONLY;
        dbms_output.put_line(tableprops.object_name);
        dbms_output.put_line(columnprops.column_name);
        --raise_application_error(-20100, 'das war nix');
    END IF;
  END;

/

-- nur zum Test:

Create TABLE xyz (id NUMBER);
DROP TABLE xyz;
CREATE TABLE Z(id Number, txt VARCHAR(25));



                            