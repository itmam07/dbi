-- Übung 1

create or replace trigger parts_aft_ins_upd_row
after insert or update
on parts
for each row
begin
 if inserting then
 dbms_output.put_line('Yikes! Insert on table parts detected.');
 else
 dbms_output.put_line('Hey, update on table parts detected.');
 end if;
end;
/
show errors

insert into parts (partid, partname, partcolor, partprice, partcity)
values ('T7', 'Ritzel', 'gelb', 15, 'Rom');

update parts set partcolor = 'grün' where partid = 'T7';
