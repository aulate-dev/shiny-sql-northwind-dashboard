# ======================================================
# GLOBAL – Model & Shared Logic
# ======================================================

# ----------------- LIBRERÍAS -----------------
library(shiny)
library(DBI)
library(odbc)
library(dplyr)
library(DT)
library(plotly)
library(bslib)
library(shinyjs)

# ----------------- CONEXIÓN -----------------
source("conexion_simulada.R")

obtener_datos <- function() {
  con <- dbConnect(
    odbc(),
    Driver = "SQL Server",
    Server = db_server,
    Database = db_name,
    Trusted_Connection = "Yes"
  )
  
  datos <- dbGetQuery(con,
                      "SELECT 
      OrderID,
      CustomerName,
      OrderDate,
      ShippedDate,
      ShipCountry,
      ProductName,
      Quantity,
      UnitPrice,
      Discount,
      ExtendedPrice
   FROM Invoices"
  )
  
  
  dbDisconnect(con)
  return(datos)
}
