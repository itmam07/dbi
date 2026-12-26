use lt;

--Benutzerdefinierten Datentyp "Prozent" anlegen
CREATE TYPE Prozent FROM int NOT NULL;
GO

drop table if exists lt;
drop table if exists l;
drop table if exists t;

create table l (
  lnr    varchar(2) not null primary key
, lname  varchar(6) not null unique
, rabatt Prozent not null DEFAULT 0 CHECK(rabatt BETWEEN 0 AND 100)
, stadt  varchar(6) not null
);

create table t (
  tnr    varchar(2)    not null primary key
, tname  varchar(8)    not null
, farbe  varchar(5)    not null
, preis  decimal(4, 2) not null
, stadt  varchar(6)    not null
, check(stadt <> farbe)
);

create table lt (
  lnr    varchar(2) not null references l
, tnr    varchar(2) not null references t
, menge  decimal(4) not null check(menge > 0)
, primary key (lnr, tnr)
);

insert into l
  (lnr,  lname   , rabatt, stadt   )
values
  ('L1', 'Schmid',     20, 'London')
, ('L2',  'Jonas',     10, 'Paris' )
, ('L3', 'Berger',     30, 'Paris' )
, ('L4',  'Klein',     20, 'London')
, ('L5',   'Adam',     30, 'Athen' )
;

insert into t
  (tnr , tname     , farbe  , preis, stadt   )
values
  ('T1', 'Mutter'  , 'rot'  ,    12, 'London')
, ('T2', 'Bolzen'  , 'gelb' ,    17, 'Paris' )
, ('T3', 'Schraube', 'blau' ,    17, 'Rom'   )
, ('T4', 'Schraube', 'rot'  ,    14, 'London')
, ('T5', 'Welle'   , 'blau' ,    12, 'Paris' )
, ('T6', 'Zahnrad' , 'rot'  ,    19, 'London')
;

insert into lt
  (lnr , tnr,  menge)
values
  ('L1', 'T1',   300)
, ('L1', 'T2',   200)
, ('L1', 'T3',   400)
, ('L1', 'T4',   200)
, ('L1', 'T5',   100)
, ('L1', 'T6',   100)
, ('L2', 'T1',   300)
, ('L2', 'T2',   400)
, ('L3', 'T2',   200)
, ('L4', 'T2',   200)
, ('L4', 'T4',   300)
, ('L4', 'T5',   400)
;

--View LTX erstellen
DROP VIEW IF EXISTS LTX;
CREATE OR ALTER VIEW LTX AS
	SELECT T.tnr, T.tname, L.lnr, L.lname, LT.menge
	FROM LT
	JOIN T ON LT.tnr = T.tnr
	JOIN L ON LT.lnr = L.lnr;
Go

--a) Welche Spalten enthält die Tabelle L?

--b) Welche Tabellen / Views / Tabellen oder Views enthalten eine Spalte STADT?

--c) Wieviele Spalten enthält die Tabelle LT?

--d) Wieviele Spalten haben die einzelnen Tabellen / Views?

--e) Wieviele Fremdschlüssel sind in der Tabelle LT enthalten?

--f) Welche Tabellen haben einen zusammengesetzten Primärschlüssel?

--g) Welche Tabellen haben einen zusammengesetzten Fremdschlüssel?

--h) Welche Tabellen enthalten keinen Unique-Constraint?

--i) Welche Tabellen kommen in der View LTX vor?

--j) In welchen Views kommt die Tabelle L vor?

--k) In welchen Views kommen die Tabellen L und T vor?

--l) In welchen / wievielen Tabellen kommt eine Spalte mit dem Datentyp DECIMAL vor?

--m) Welche Spalten (Tabellen- und Spaltenname) dürfen nicht NULL sein?

--n) In welchen Check-Constraints kommt die Spalte STADT vor?

--o) Welche Tabellen werden von einem Fremdschlüssel referenziert?

