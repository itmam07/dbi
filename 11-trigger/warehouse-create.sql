Create Database Warehouse;
go

use Warehouse;
go

Create Table Product (
    ProdNum int primary Key,
    Name varchar(100) not null,
    Price decimal(10, 2) not null,
    PriceSince date not null
);

Create Table PriceChangeLog (
    ProdNum int,
    PriceSince date,
    Price decimal(10, 2) not null,
    primary Key (ProdNum, PriceSince),
    foreign Key (ProdNum) references Product(ProdNum)
);

Create Table Warehouse (
    WareNum int primary Key,
    Location varchar(100) not null,
    Capacity int not null,
    Amount int not null
);

Create Table Suitability (
    ProdNum int,
    WareNum int,
    primary Key (ProdNum, WareNum),
    foreign Key (ProdNum) references Product(ProdNum),
    foreign Key (WareNum) references Warehouse(WareNum)
);

Create Table Shipment (
    WareNum int,
    OrderNum int,
    ProdNum int,
    DeliveryDate date not null,
    Amount int not null,
    primary key (WareNum, OrderNum),
    foreign Key (WareNum) references Warehouse(WareNum),
    foreign Key (ProdNum) references Product(ProdNum)
);