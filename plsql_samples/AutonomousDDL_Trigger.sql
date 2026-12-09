/* In this example, an autonomous ddl-trigger uses native dynamic SQL 
(an EXECUTE IMMEDIATE statement) to drop a temporary table after 
a table is created on schema. */ 

DROP TABLE temp;
CREATE TABLE temp (
  temp_id NUMBER(6),
  up_date DATE
);

CREATE OR REPLACE TRIGGER createtable_trigger
  AFTER CREATE ON hr.SCHEMA
  DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    if lower(ora_dict_obj_type) = 'table' THEN
         EXECUTE IMMEDIATE 'DROP TABLE temp';  
    END IF;
    COMMIT;
  END;


-- Show how trigger works
DROP TABLE XYZ;
CREATE TABLE XYZ(id Number);
