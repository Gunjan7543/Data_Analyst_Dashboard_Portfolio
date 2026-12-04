create database Adventure_Works_project;
use Adventure_Works_project;

-- Imported data
load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Dimcustomer.csv'
into table dimcustomer
fields terminated by ','
enclosed by '"'
lines terminated by "\r\n"
ignore 1 rows;

select * from dimcustomer;

load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimDate.csv'
into table dimdate
fields terminated by ','
enclosed by '"'
lines terminated by "\r\n"
ignore 1 rows;

select * from dimdate;

load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimProduct.csv'
into table dimproduct
fields terminated by ','
enclosed by '"'
lines terminated by "\r\n"
ignore 1 rows;

select * from dimproduct;

select * from dimproductcategory;

select * from dimproductsubcategory;

select * from dimsalesterritory;

load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/FactInternetSales.csv'
into table factinternetsales
fields terminated by ','
enclosed by '"'
lines terminated by "\r\n"
ignore 1 rows;

select * from factinternetsales;

load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Fact_Internet_Sales_New.csv'
into table fact_internet_sales_new
fields terminated by ','
enclosed by '"'
lines terminated by "\r\n"
ignore 1 rows;

select * from fact_internet_sales_new;

load data infile 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/FactInternetSales_Combined.csv'
into table factinternetsales_combined
fields terminated by ','
enclosed by '"'
lines terminated by "\r\n"
ignore 1 rows;

select * from factinternetsales_combined;

-- changed the column name it was imported incorrectly

ALTER TABLE dimcustomer
CHANGE `ï»¿CustomerKey` CustomerKey INT;

ALTER TABLE dimdate
CHANGE `ï»¿DateKey` DateKey INT;

ALTER TABLE dimproduct
CHANGE `ï»¿ProductKey` ProductKey INT;

ALTER TABLE dimproductcategory
CHANGE `ï»¿ProductCategoryKey` ProductCategoryKey INT;

ALTER TABLE dimproductsubcategory
CHANGE `ï»¿ProductSubcategoryKey` ProductSubcategoryKey INT;

ALTER TABLE dimsalesterritory
CHANGE `ï»¿SalesTerritoryKey` SalesTerritoryKey INT;

ALTER TABLE fact_internet_sales_new
CHANGE `ï»¿ProductKey` ProductKey INT;

ALTER TABLE factinternetsales
CHANGE `ï»¿ProductKey` ProductKey INT;

ALTER TABLE factinternetsales_combined
CHANGE `ï»¿ProductKey` ProductKey INT;

ALTER TABLE dimproduct
CHANGE `Unit price` unitprice double;

-- Q0. Union of Fact Internet sales and Fact internet sales new

create table Sales
select * from factinternetsales 
union all 
select * from fact_internet_sales_new;

select count(*) as Total_Rows from Sales;

-- Q1. Lookup the productname from the Product sheet to Sales sheet.

select s.*, p.englishproductname as Product_name from sales s
left join dimproduct p
on s.productkey=p.productkey;

-- Q2.Lookup the Customerfullname from the Customer and Unit Price from Product sheet to Sales sheet.

select s.*, concat_ws(" ",c.title,c.Firstname,c.Middlename,c.Lastname) as CustomerFullName, p.unitprice from Sales s
left join dimcustomer c on s.customerkey=c.customerkey
left join dimproduct p on s.productkey=p.productkey;

-- Q3. 3.calcuate the following fields from the Orderdatekey field ( First Create a Date Field from Orderdatekey)

create table Orderdatekey_Date 
select orderdatekey, 
concat(left(cast(orderdatekey as char),4),'-',
substring(cast(orderdatekey as char),5,2),'-',
right(cast(orderdatekey as char),2)) as Order_Date
from sales;

select * from orderdatekey_date;

-- A.Year

select *, year(Order_Date)  as Year from orderdatekey_date;

-- B.Monthno

select *, month(Order_Date)  as Monthno from orderdatekey_date;

-- C.Monthfullname

select *, monthname(Order_Date)  as Monthfullname from orderdatekey_date;

-- D.Quarter(Q1,Q2,Q3,Q4)

select *, concat("Q",quarter(Order_Date)) as Quarter from orderdatekey_date;

-- E. YearMonth (YYYY-MMM)

select *, date_format(Order_Date,'%Y-%b') as YearMonth from orderdatekey_date;

-- F. Weekdayno

select *, dayofweek(Order_Date) as Weekdayno from orderdatekey_date;

-- G.Weekdayname

select *, dayofweek(Order_Date) as Weekdayno, dayname(Order_Date) as Weekdayno from orderdatekey_date;

-- H.FinancialMOnth

select *, 
case 
when month(order_date) >=4
then month(order_date) -3
else month(order_date) +9
end as Financial_Month 
from orderdatekey_date;

-- I. Financial Quarter

select *, concat("Q",
case 
when quarter(order_date) = 2 then 1
when quarter(order_date) = 3 then 2
when quarter(order_date) = 4 then 3
else 4 end) as Financial_Quarter 
from orderdatekey_date;

-- Q4.Calculate the Sales amount using the columns(unit price,order quantity,unit discount)

select round(sum(unitprice*orderquantity*(1-unitpricediscountpct)),2) as Sales_Amount from sales;

-- Q5. Calculate the Productioncost using the columns(unit cost ,order quantity)

Select round(sum(productstandardcost*orderquantity),2) as Production_cost from sales;

-- Q6.Calculate the profit.

select round(sum(unitprice*orderquantity*(1-unitpricediscountpct))-sum(productstandardcost*orderquantity),2) as Profit from sales;

-- Another method to update column instead of using select query,
-- we can directly update calculated column into the table using Alter and Update.

alter table sales
add column Sales_Amount decimal,
add column Production_Cost Decimal,
add column Profit Decimal;

update sales
set
sales_amount = unitprice*orderquantity*(1-unitpricediscountpct),
Production_Cost = productstandardcost*orderquantity;

update sales
set profit=sales_amount-production_cost;

select * from sales;

-- Q7.Create a Pivot table for month and sales (provide the Year as filter to select a particular Year)

select d.englishmonthname as Monthname,round(sum(s.salesamount),2) as Sales_Amount from sales s
join dimdate d on s.orderdatekey=d.datekey
group by d.monthnumberofyear, monthname
order by d.monthnumberofyear;

Set @year = 2013;
select d.englishmonthname as Monthname,round(sum(s.salesamount),2) as Sales_Amount from sales s
join dimdate d on s.orderdatekey=d.datekey
where d.CalendarYear = @year
group by d.monthnumberofyear, monthname
order by d.monthnumberofyear;

-- Q8.Create a Bar chart to show yearwise Sales

select d.calendaryear as Year,round(sum(s.salesamount),2) as Sales_Amount from sales s
join dimdate d on s.orderdatekey=d.datekey
group by Year
order by Year;

-- Q9.Create a Line Chart to show Monthwise sales

select d.calendaryear as year, d.englishmonthname as Monthname,round(sum(s.salesamount),2) as Sales_Amount from sales s
join dimdate d on s.orderdatekey=d.datekey
group by year, d.monthnumberofyear, monthname
order by year, d.monthnumberofyear;

-- Q10.Create a Pie chart to show Quarterwise sales

select d.calendaryear as year, concat("Q",d.calendarquarter) as Quarterno, round(sum(s.salesamount),2) as Sales_Amount from sales s
join dimdate d on s.orderdatekey=d.datekey
group by year, quarterno
order by year, quarterno;

-- 11.Create a combinational chart (bar and Line) to show Salesamount and Productioncost together

select d.calendaryear as year, d.englishmonthname as Monthname,
round(sum(s.salesamount),2) as Sales_Amount, 
round(sum(s.productstandardcost*s.orderquantity),2) as Production_Cost from sales s
join dimdate d on s.orderdatekey=d.datekey
group by year, d.monthnumberofyear, monthname
order by year, d.monthnumberofyear;

-- Q12. Build addtional KPI /Charts for Performance by Products, Customers, Region

Select round(sum(unitprice*orderquantity*(1-unitpricediscountpct))-sum(productstandardcost*orderquantity),2)
/round(sum(unitprice*orderquantity*(1-unitpricediscountpct)),2) as Profit_Margin from sales;

select count(distinct salesordernumber) as Total_Orders from sales;

Select round(sum(unitprice*orderquantity*(1-unitpricediscountpct))/Count(distinct salesordernumber),2) as Average_Sales_per_Order from sales;

select sum(orderquantity) as Total_Quantity_Sold from sales;

select count(distinct customerkey) as Total_Customers from dimcustomer;

select count(distinct productkey) as Total_Products_Sold from sales;

-- Product Performance - Top 10 Products by Sales, Production cost and Profit

select p.EnglishProductName as ProductName,
round(SUM(s.SalesAmount),2) as Sales_Amount,
round(SUM(s.productstandardcost*s.orderquantity),2) as ProductionCost,
round(SUM(s.SalesAmount - s.productstandardcost*s.orderquantity),2) as Profit from Sales s
join dimproduct p on s.ProductKey = p.ProductKey
group by ProductName
order by Sales_amount desc
limit 10;


-- Product Category wise sales

select pc.EnglishProductCategoryName as Product_Category,
ROUND(SUM(s.SalesAmount), 2) as Sales_amount from sales s
join dimproduct p on s.ProductKey = p.ProductKey
join dimproductsubcategory ps on p.ProductSubcategoryKey = ps.ProductSubcategoryKey
join dimproductcategory pc on ps.ProductCategoryKey = pc.ProductCategoryKey
group by Product_category
order by Sales_amount desc;

-- Customer Performance - Top 10 Customers

select CONCAT_WS(' ',c.FirstName,c.MiddleName,c.LastName) as CustomerFullName,
round(SUM(s.salesamount),2) as Sales_Amount,
round(SUM(s.productstandardcost*s.orderquantity),2) as ProductionCost,
round(SUM(s.salesamount- s.productstandardcost*s.orderquantity),2) as Profit from sales s
join dimcustomer c on s.CustomerKey = c.CustomerKey
group by c.CustomerKey, customerfullname
order by sales_amount desc
limit 10;

-- Regional Performance

select t.salesterritoryregion as Region,
round(SUM(s.salesamount),2) as Sales_Amount,
round(SUM(s.productstandardcost*s.orderquantity),2) as ProductionCost,
round(SUM(s.salesamount- s.productstandardcost*s.orderquantity),2) as Profit from sales s
join dimsalesterritory t on s.salesterritorykey = t.salesterritorykey
group by Region
order by sales_amount desc;

