Create or replace trigger emp_no_provision
before insert or update of commission_pct on employees
for each row
begin
  