/*
Create a package called TABLE_PKG that uses Native Dynamic SQL to create or drop a
table, and to populate, modify, and delete rows from the table. The subprograms
should manage optional default parameters with NULL values.
*/

/* a. Create a package specification with the following procedures: */

CREATE OR REPLACE PACKAGE table_pkg IS
  PROCEDURE make(p_table_name VARCHAR2, p_col_specs VARCHAR2);
  PROCEDURE add_row(p_table_name VARCHAR2, p_col_values VARCHAR2,
    p_cols VARCHAR2 := NULL);
  PROCEDURE upd_row(p_table_name VARCHAR2, p_set_values VARCHAR2,
    p_conditions VARCHAR2 := NULL);
  PROCEDURE del_row(p_table_name VARCHAR2, p_conditions VARCHAR2 := NULL);
  PROCEDURE remove(p_table_name VARCHAR2);
END table_pkg;



/* b. Create the package body that accepts the parameters and dynamically constructs the
appropriate SQL statements that are executed using Native Dynamic SQL, except
for the remove procedure. This procedure should be written using the DBMS_SQL
package.
*/

CREATE OR REPLACE PACKAGE BODY table_pkg IS
  PROCEDURE execute(p_stmt VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(p_stmt);
    EXECUTE IMMEDIATE p_stmt;
  END;

  PROCEDURE make(p_table_name VARCHAR2, p_col_specs VARCHAR2) IS
    v_stmt VARCHAR2(200) := 'CREATE TABLE '|| p_table_name ||
                          ' (' || p_col_specs || ')';
  BEGIN
    execute(v_stmt);
  END;

  PROCEDURE add_row(p_table_name VARCHAR2, p_col_values VARCHAR2, 
    p_cols VARCHAR2 := NULL) IS
    v_stmt VARCHAR2(200) := 'INSERT INTO '|| p_table_name;
  BEGIN
    IF p_cols IS NOT NULL THEN
       v_stmt := v_stmt || ' (' || p_cols || ')';
    END IF;
    v_stmt := v_stmt || ' VALUES (' || p_col_values || ')';
    execute(v_stmt);
  END;

  PROCEDURE upd_row(p_table_name VARCHAR2, p_set_values VARCHAR2,
    p_conditions VARCHAR2 := NULL) IS
    v_stmt VARCHAR2(200) := 'UPDATE '|| p_table_name || ' SET ' || p_set_values;
  BEGIN
    IF p_conditions IS NOT NULL THEN
       v_stmt := v_stmt || ' WHERE ' || p_conditions;
    END IF;
    execute(v_stmt);
  END;

  PROCEDURE del_row(p_table_name VARCHAR2, p_conditions VARCHAR2 := NULL) IS
    v_stmt VARCHAR2(200) := 'DELETE FROM '|| p_table_name;
  BEGIN
    IF p_conditions IS NOT NULL THEN
       v_stmt := v_stmt || ' WHERE ' || p_conditions;
    END IF;    
    execute(v_stmt);
  END;

  PROCEDURE remove(p_table_name VARCHAR2) IS
    cur_id INTEGER;
    v_stmt VARCHAR2(100) := 'DROP TABLE '||p_table_name;
  BEGIN
    cur_id := DBMS_SQL.OPEN_CURSOR;
    DBMS_OUTPUT.PUT_LINE(v_stmt);
    DBMS_SQL.PARSE(cur_id, v_stmt, DBMS_SQL.NATIVE);
    -- Parse executes DDL statements,no EXECUTE is required.
    DBMS_SQL.CLOSE_CURSOR(cur_id);
  END;

END table_pkg;



/* c. Execute the MAKE package procedure to create a table as follows: */

EXECUTE table_pkg.make('my_contacts', 'id number(4), name varchar2(40)');



/* d. Describe the MY_CONTACTS table structure. */
-- SQL+-Anweisung
DESCRIBE my_contacts



/* e. Execute the ADD_ROW package procedure to add the following rows:*/

BEGIN
  table_pkg.add_row('my_contacts','1,''Lauran Serhal''','id, name');
  table_pkg.add_row('my_contacts','2,''Nancy''','id, name');
  table_pkg.add_row('my_contacts','3,''Sunitha Patel''','id,name');
  table_pkg.add_row('my_contacts','4,''Valli Pataballa''','id,name');
END;



/* f. Query the MY_CONTACTS table contents to verify the additions.*/

SELECT * FROM my_contacts;



/* g. Execute the DEL_ROW package procedure to delete a contact with ID value 3.*/

EXECUTE table_pkg.del_row('my_contacts', 'id=3');



/* h. Execute the UPD_ROW procedure with the following row data:*/

EXEC table_pkg.upd_row('my_contacts','name=''Nancy Greenberg''','id=2');


/* i. Query the MY_CONTACTS table contents to verify the changes.*/

SELECT * FROM my_contacts;


/* j. Drop the table by using the remove procedure and describe the MY_CONTACTS
table.
*/

EXECUTE table_pkg.remove('my_contacts');
DESCRIBE my_contacts;
