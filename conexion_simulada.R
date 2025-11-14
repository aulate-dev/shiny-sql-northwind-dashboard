# ======================================================
# Archivo: conexion_simulada.R
# Descripción:
#   Configuración de conexión simulada utilizada por la 
#   aplicación Shiny del Laboratorio #3 – Minería de Datos.
#   Esta configuración evita exponer credenciales reales.
#
# Autores:
#   Ana Ulate, Irella León, Álvaro Chaverri
# Curso:
#   Minería de Datos (ISW911) – Universidad Técnica Nacional
# ======================================================

# ------------------------------------------------------
# VARIABLES DE CONEXIÓN SIMULADA
# ------------------------------------------------------

# Nombre del servidor
db_server <- "server" 

# Nombre de la base de datos utilizada
db_name <- "Northwind"

# Credenciales ficticias 
db_user <- "user"
db_password <- "pass"

# ------------------------------------------------------
# 💡 NOTAS
# ------------------------------------------------------
# Este archivo es una simulación. 
# La aplicación Shiny no usa directamente estas credenciales, 
# pero las variables son necesarias para la función `obtener_datos()`
# definida en app.R, que establece la conexión con SQL Server.
#
# En el entorno del laboratorio, se requiere conexión real.
# ------------------------------------------------------
