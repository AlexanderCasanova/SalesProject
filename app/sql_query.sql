
-- Selecciona la base de datos a usar
use VentasDB;

-- Consulta 1: Top 5 clientes con mayores ventas totales
with filtered as (
	select CustomerID, CustomerName, Sales*Quantity*(1-Discount) as total_price
	from dbo.Ventas
)
select top 5 CustomerID, CustomerName, sum(total_price) as sales_customer
from filtered
group by CustomerID, CustomerName
order by sales_customer desc;



-- Consulta 2: Mes con mayores ventas por año
with filtered as (
	select YEAR(OrderDate) as anio, MONTH(OrderDate) as mes, Sales*Quantity*(1-Discount) as total_price
	from dbo.Ventas
), 
filtered_month as (
	select anio, mes, sum(total_price) as sales_month,
		ROW_NUMBER() over (partition by anio order by sum(total_price) desc) as sales_order
	from filtered
	group by anio, mes
)
select anio, mes, sales_month
from filtered_month
where sales_order = 1;



-- Consulta 3: Clientes con ventas totales superiores al promedio
with filtered as (
	select CustomerID, CustomerName, Sales*Quantity*(1-Discount) as total_price
	from dbo.Ventas
)
select CustomerID, CustomerName, SUM(total_price) as sales_customer
from filtered
group by CustomerID, CustomerName
having SUM(total_price) > avg(total_price)
order by sales_customer desc;