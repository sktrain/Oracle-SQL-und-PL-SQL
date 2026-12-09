/*********************************************************************
2. Create a COMPILE_PKG package that compiles the PL/SQL code in your schema.
***********************************************************************/


/* a. In the specification, create a package procedure called MAKE that accepts
the name of a PL/SQL program unit to be compiled.
*/
CREATE OR REPLACE PACKAGE compile_pkg IS
  PROCEDURE make(p_name VARCHAR2);
END compile_pkg;



/* b. In the package body, include the following:

i. The EXECUTE procedure used in the TABLE_PKG procedure in step 1 of this
practice.

ii. A private function named GET_TYPE to determine the PL/SQL object type 
from the data dictionary.
  - The function returns the type name (use PACKAGE for a package with a
    body) if the object exists; otherwise, it should return a NULL.
  - In the WHERE clause condition, add the following to the condition to ensure
    only one row is returned if the name represents a PACKAGE, which may
    also have a PACKAGE BODY. In this case, you can only compile the
    complete package, but not the specification or body as separate components:
    rownum = 1

iii. Create the MAKE procedure using the following information:
    - The MAKE procedure accepts one argument, name, which represents the
      object name.
    - The MAKE procedure should call the GET_TYPE function. If the object
      exists, MAKE dynamically compiles it with the ALTER statement.
*/

CREATE OR REPLACE PACKAGE BODY compile_pkg IS

  PROCEDURE execute(p_stmt VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(p_stmt);
    EXECUTE IMMEDIATE p_stmt;
  END;

  FUNCTION get_type(p_name VARCHAR2) RETURN VARCHAR2 IS
    v_proc_type VARCHAR2(30) := NULL;
  BEGIN
    /*
     * The ROWNUM = 1 is added to the condition
     * to ensure only one row is returned if the
     * name represents a PACKAGE, which may also
     * have a PACKAGE BODY. In this case, we can
     * only compile the complete package, but not
     * the specification or body as separate
     * components.
     */
    SELECT object_type INTO v_proc_type
    FROM user_objects
    WHERE object_name = UPPER(p_name)
    AND ROWNUM = 1;
    RETURN v_proc_type;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN NULL;
  END;
  
  PROCEDURE make(p_name VARCHAR2) IS
    v_stmt       VARCHAR2(100);
    v_proc_type  VARCHAR2(30) := get_type(p_name);
  BEGIN
    IF v_proc_type IS NOT NULL THEN
      v_stmt := 'ALTER '|| v_proc_type ||' '|| p_name ||' COMPILE';
      execute(v_stmt);
    ELSE
      RAISE_APPLICATION_ERROR(-20001, 
         'Subprogram '''|| p_name ||''' does not exist');
    END IF;
  END make;
END compile_pkg;



/*c. Use the COMPILE_PKG.MAKE procedure to compile the following:
- The EMPLOYEE_REPORT procedure
- The EMP_PKG package
- A nonexistent object called EMP_DATA */

EXECUTE compile_pkg.make('employee_report')
EXECUTE compile_pkg.make('emp_pkg')
EXECUTE compile_pkg.make('emp_data')
