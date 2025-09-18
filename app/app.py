
from pyspark.sql import SparkSession
from pyspark.sql.window import Window
from pyspark.sql.functions import (
    sum, desc, first, asc, to_date, year, month, trim, avg, col
)
from pyspark.sql.types import DecimalType
import os
from dotenv import load_dotenv

# Crear sesión de Spark
spark = (
    SparkSession.builder
    .appName("ProyectoVentas")
    .getOrCreate()
)

load_dotenv()

# Acceder a las rutas
data_input_path = os.getenv("DATA_INPUT_PATH")
data_output_order_customer = os.getenv("DATA_OUTPUT_ORDER_CUSTOMER")
data_output_top_products = os.getenv("DATA_OUTPUT_TOP_PRODUCTS")
data_output_monthly_media = os.getenv("DATA_OUTPUT_MONTHLY_MEDIA")

# Leer datos de ventas
df_ventas = spark.read.csv(
    data_input_path,
    header=True,
    inferSchema=True
)

# Calcular precio total
df_ventas_total_prices = df_ventas.withColumn(
    "total_price",
    col("Sales") * (1 - col("Discount")) * col("Quantity")
)

# Agrupar ventas por cliente
df_ventas_sum_sales = df_ventas_total_prices.groupBy("Customer ID").agg(
    sum("total_price").alias("total_sales"),
    first("Customer Name").alias("customer_name")
)
df_ventas_sum_sales = df_ventas_sum_sales.withColumn(
    "total_sales",
    col("total_sales").cast(DecimalType(19, 4))
)
df_ventas_order_customer = df_ventas_sum_sales.orderBy(desc("total_sales"))

# Productos más vendidos
df_top_products = (
    df_ventas.withColumn("Quantity", col("Quantity").cast("int"))
    .groupBy("Product ID")
    .agg(
        sum("Quantity").alias("TotalProducts"),
        first("Product Name").alias("ProductName"),
        first("Sub-Category").alias("SubCategory")
    )
    .orderBy(desc("TotalProducts"), asc("ProductName"))
)

# Procesar fechas y calcular ventas mensuales
df_ventas_total = df_ventas_total_prices.withColumn(
    "Date",
    to_date("Order Date", "M/d/yyyy")
)
df_media_movil = df_ventas_total.groupBy(
    year(col("Date")).alias("year"),
    month(col("Date")).alias("month")
).agg(
    sum("total_price").cast(DecimalType(19, 4)).alias("monthly_total_sales")
)

# Calcular media móvil mensual
window_month_sale = Window.partitionBy("year").orderBy(col("month")).rowsBetween(-11, 0)
df_media_movil_final = df_media_movil.withColumn(
    "avg_sales",
    avg("monthly_total_sales").over(window_month_sale).cast(DecimalType(19, 4))
)

print("DataFrames procesados correctamente.")

# Guardar resultados en archivos CSV
df_ventas_order_customer.coalesce(1).write.csv(
    data_output_order_customer,
    header=True,
    mode="overwrite"
)
df_top_products.coalesce(1).write.csv(
    data_output_top_products,
    header=True,
    mode="overwrite"
)
df_media_movil_final.coalesce(1).write.csv(
    data_output_monthly_media,
    header=True,
    mode="overwrite"
)
print("Data guardada correctamente.")
print("Proceso completado.")