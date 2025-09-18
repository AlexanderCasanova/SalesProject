# 📊 Proyecto Semana 1 – Análisis de Ventas con SQL + PySpark

Este proyecto forma parte de mi plan de aprendizaje en **Big Data (Semana 1)**.  
Integra **SQL Server (CTEs y subqueries)** y **PySpark (window functions)** sobre un dataset de ventas.

---

## 🎯 Objetivos
1. Cargar dataset de ventas en SQL Server y practicar consultas avanzadas:
   - Common Table Expressions (CTEs).
   - Subqueries correlacionadas.
2. Analizar el mismo dataset en PySpark aplicando:
   - Funciones de ventana (`dense_rank`, `row_number`, medias móviles).
3. Exportar resultados procesados a CSV.

---

## 📂 Estructura del proyecto

```
├── app/
│   ├── app.py                # Script principal PySpark
│   ├── pyspark_analysis.ipynb # Notebook de análisis PySpark
│   └── sql_query.sql         # Consultas SQL usadas en el proyecto
├── data/
│   ├── raw/                  # Datos originales (CSV)
│   └── processed/            # Resultados procesados (CSV)
│       ├── customer_sales/
│       ├── top_products/
│       └── monthly_media/
├── scripts/
│   └── load_sqlserver.sql    # Script para cargar datos en SQL Server
├── requirements.txt          # Dependencias del proyecto
└── README.md                 # Este archivo
```

---

## 📊 Dataset

Usamos el dataset público de Kaggle:  
🔗 [Superstore Dataset](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final)  

Descargar y colocar en `data/raw/sales_data.csv`.

---

## 🛠️ Instrucciones

### 1. Crear entorno virtual e instalar dependencias
```bash
python -m venv venv_spark
venv_spark\Scripts\activate      # Windows

pip install -r requirements.txt
```

### 2. Cargar datos en SQL Server

Ejecuta el script de carga:
```sql
scripts/load_sqlserver.sql
```
Esto crea la base de datos, tablas y carga los datos desde `data/raw/dataStore_Quotes.csv`.

### 3. Ejecutar análisis PySpark

Puedes correr el análisis desde el script principal:
```bash
python app/app.py
```
O explorar y modificar el flujo en el notebook:
```bash
jupyter notebook app/pyspark_analysis.ipynb
```

Los resultados se guardan en la carpeta `data/processed/`.
