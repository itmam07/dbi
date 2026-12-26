-- Übung 1

CREATE OR REPLACE TRIGGER parts_aft_ins_upd_row
AFTER INSERT OR UPDATE ON parts
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    DBMS_OUTPUT.PUT_LINE('Yikes! Insert on table parts detected.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Hey, update on table parts detected.');
  END IF;
END;
/

INSERT INTO parts (PartID, PartName, PartColor) VALUES (999, 'TestPart', 'red');
UPDATE parts SET PartColor = 'blue' WHERE PartID = 999;
ROLLBACK;

-- Übung 2

CREATE OR REPLACE TRIGGER neris_aft_upd_row
AFTER UPDATE OF PartColor ON parts
FOR EACH ROW
BEGIN
  DBMS_OUTPUT.PUT_LINE('Attention, part has changed color!');
END;
/

UPDATE parts SET PartColor = 'green' WHERE PartID = 1;
UPDATE parts SET PartName = 'NewName' WHERE PartID = 1;
ROLLBACK;

-- Übung 3

CREATE OR REPLACE TRIGGER parts_aft_upd_color_row
AFTER UPDATE OF PartColor ON parts
FOR EACH ROW
BEGIN
  DBMS_OUTPUT.PUT_LINE('Attention, part has changed color from ' || :old.PartColor || ' to ' || :new.PartColor);
END;
/

UPDATE parts SET PartColor = 'yellow' WHERE PartID = 1;
ROLLBACK;

-- Übung 4

CREATE OR REPLACE TRIGGER suppliers_aft_dml_row
AFTER INSERT OR UPDATE OR DELETE ON Suppliers
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    DBMS_OUTPUT.PUT_LINE('Triggered by INSERT');
  ELSIF UPDATING THEN
    DBMS_OUTPUT.PUT_LINE('Triggered by UPDATE');
  ELSIF DELETING THEN
    DBMS_OUTPUT.PUT_LINE('Triggered by DELETE');
  END IF;
  
  DBMS_OUTPUT.PUT_LINE('SupplierID OLD: ' || :old.SupplierID || ' NEW: ' || :new.SupplierID);
  DBMS_OUTPUT.PUT_LINE('SupplierName OLD: ' || :old.SupplierName || ' NEW: ' || :new.SupplierName);
  DBMS_OUTPUT.PUT_LINE('SupplierCity OLD: ' || :old.SupplierCity || ' NEW: ' || :new.SupplierCity);
  DBMS_OUTPUT.PUT_LINE('SupplierDiscount OLD: ' || :old.SupplierDiscount || ' NEW: ' || :new.SupplierDiscount);
END;
/

INSERT INTO Suppliers (SupplierID, SupplierName, SupplierCity, SupplierDiscount) VALUES ('L6', 'Miller', 'York', 10);
UPDATE Suppliers SET SupplierCity = 'Dublin' WHERE SupplierID = 'L6';
DELETE FROM Suppliers WHERE SupplierID = 'L6';
ROLLBACK;

-- Übung 5

CREATE OR REPLACE TRIGGER parts_aft_upd_when
AFTER UPDATE OF PartColor ON parts
FOR EACH ROW
WHEN (new.PartColor = 'pink')
BEGIN
  DBMS_OUTPUT.PUT_LINE('I am a trigger and I hate PINK');
END;
/

UPDATE parts SET PartColor = 'pink' WHERE PartID = 1;
UPDATE parts SET PartColor = 'black' WHERE PartID = 2;
ROLLBACK;


---Übung 6

ALTER TRIGGER parts_aft_upd_when DISABLE;
UPDATE parts SET PartColor = 'pink' WHERE PartID = 1;

ALTER TRIGGER parts_aft_upd_when ENABLE;
UPDATE parts SET PartColor = 'pink' WHERE PartID = 1;

ALTER TABLE parts DISABLE ALL TRIGGERS;
UPDATE parts SET PartColor = 'pink' WHERE PartID = 1;

ALTER TABLE parts ENABLE ALL TRIGGERS;
UPDATE parts SET PartColor = 'pink' WHERE PartID = 1;

DROP TRIGGER parts_aft_upd_when;


---Übung 7

CREATE OR REPLACE TRIGGER parts_bef_upd_pink_row
BEFORE UPDATE OF PartColor ON parts
FOR EACH ROW
WHEN (new.PartColor = 'pink')
BEGIN
  DBMS_OUTPUT.PUT_LINE('Color pink detected, changing to lila.');
  :new.PartColor := 'lila';
END;
/

UPDATE parts SET PartColor = 'pink' WHERE PartID = 1;
UPDATE parts SET PartColor = 'blue' WHERE PartID = 2;
SELECT * FROM parts WHERE PartID = 1;
ROLLBACK;

-- Übung 8

CREATE OR REPLACE TRIGGER parts_bef_upd_block_pink_row
BEFORE UPDATE OF PartColor ON parts
FOR EACH ROW
WHEN (new.PartColor = 'pink')
BEGIN
  RAISE_APPLICATION_ERROR(-20001, 'There is already enough pink in the world. Choose another color. Operation blocked.');
END;
/

UPDATE parts SET PartColor = 'pink' WHERE PartID = 1;
UPDATE parts SET PartColor = 'grey' WHERE PartID = 2;
SELECT * FROM parts WHERE PartID = 1;
ROLLBACK;