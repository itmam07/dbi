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

-- W2 - Prevent Update on PKs
Create or Alter Trigger PreventUpdateOnWarehouse
on Warehouse
after Update
as
begin
    if ( UPDATE(WareNum) )
    begin
        rollback;
    end
end
go

Create or Alter Trigger PreventUpdateOnProduct
on Product
after Update
as
begin
    if ( UPDATE(ProdNum) )
    begin
        rollback;
    end
end
go

Create or Alter Trigger PreventUpdateOnSuitability
on Suitability
after Update
as
begin
    if ( UPDATE(ProdNum) or UPDATE(WareNum) )
    begin
        rollback;
    end
end
go

Create or Alter Trigger PreventUpdateOnPriceChangelog
on PriceChangeLog
after Update
as
begin
    if ( UPDATE(ProdNum) or UPDATE(PriceSince) )
    begin
        rollback;
    end
end
go

-- Test Case
Insert Into Product (ProdNum, Name, Price, PriceSince)
Values (1, 'Testprodukt', 10.00, '2024-01-01');
go

Update Product
Set ProdNum = 2
Where ProdNum = 1;
go

-- W3 - Prevent Price Reduction
Create or Alter Trigger PreventProductPriceReduction
on Product
after Update
as
begin
    if exists (
        Select * From inserted i
        Join deleted d on i.ProdNum = d.ProdNum
        Where i.Price < d.Price
    )
    begin
        rollback;
    end
end
go

Create or Alter Trigger PreventUnsuitableShipment
on Shipment
after Update
as
begin
    if exists (
        Select * From inserted i
        Left Join Suitability s on i.ProdNum = s.ProdNum
                               and i.WareNum = s.WareNum
        Where s.ProdNum is null
    )
    begin
        rollback;
    end
end
go

Create or Alter Trigger PreventMoreThanTwoProductsInOneWarehouse
on Suitability
after Insert
as
begin
    if exists (
        Select ProdNum
        From Suitability
        Group By ProdNum
        Having Count(ProdNum) > 2
    )
    begin
        rollback;
    end
end
go

Create or Alter Trigger PreventMaximumCapacity
on Shipment
after Insert
as
begin
    if exists (
        Select * from inserted i
        Join Warehouse w on i.WareNum = w.WareNum
        Where w.Amount + i.Amount > w.Capacity
    )
    begin
        rollback;
    end
end
go

-- W4 - Abgeleitete Attribute
Create or Alter Trigger UpdateWarehouseAmountAfterShipment
on Shipment
after Insert
as
begin
    Update w
    Set w.Amount = w.Amount + i.Amount
    From Warehouse w
    Join inserted i on w.WareNum = i.WareNum
end
go

-- W5 - Audit Trail
Create or Alter Trigger LogPriceChange
on Product
after Update
as
begin
    if Update(Price)
    begin
        -- Add a log for all changed Prices
        Insert Into PriceChangeLog(ProdNum, PriceSince, Price)
        Select i.ProdNum,
               GETDATE(),
               i.Price
        From inserted i
        Join deleted d on i.ProdNum = d.ProdNum
        Where i.Price != d.Price

        -- Update PriceSince on all updated products
        Update Product
        Set PriceSince = GETDATE()
        From inserted i
        Where Product.ProdNum = i.ProdNum
    end
end
go

Create or Alter Trigger BlockManualAmountChange
on Warehouse
instead of UPDATE
as
begin
    if TRIGGER_NESTLEVEL() = 1 and Update(Amount)
    begin
        rollback;
    end
    else
    begin
        Update Warehouse
        Set Location = i.Location,
            Capacity = i.Capacity
        From inserted i
        Where Warehouse.WareNum = i.WareNum;
    end
end
go

Create or Alter Trigger BlockPriceSinceChange
on PriceChangeLog
instead of UPDATE
as
begin
    rollback;
end
go