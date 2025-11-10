# ======================================================
# Laboratorio #3 – ShinyApp conectada a SQL Server
# Autores: Ana Ulate, Irella León, Álvaro Chaverri
# Curso: Minería de Datos (ISW911) – UTN
# Objetivo:
#   Desarrollar una aplicación interactiva en R Shiny
#   conectada a SQL Server (vista Invoices) para visualizar
#   información de facturas del modelo Northwind.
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
  con <- dbConnect(odbc(),
                   Driver = "SQL Server",
                   Server = db_server,
                   Database = db_name,
                   Trusted_Connection = "Yes")
  datos <- dbGetQuery(con, "SELECT 
      CustomerName, Salesperson,
      OrderDate, ShippedDate, ShipCountry,
      ProductName, Quantity, UnitPrice, Discount, ExtendedPrice
    FROM Invoices")
  dbDisconnect(con)
  return(datos)
}

# ----------------- INTERFAZ (UI) -----------------
ui <- fluidPage(
  useShinyjs(),
  theme = bs_theme(bootswatch = "flatly"),
  
  # ----------- ESTILOS Y JS PERSONALIZADOS -----------
  tags$head(
    
    tags$style(HTML("
      body { background-color: #f8f9fa; }
      .navbar { background-color: #007AC7 !important; }
      h2, h3, h4 { color: #007AC7; }

      .info-box {
        background: white;
        padding: 15px;
        border-radius: 12px;
        box-shadow: 0 2px 6px rgba(0,0,0,0.1);
        margin-bottom: 10px;
      }

      .info-title {
        font-weight: bold;
        color: #555;
        font-size: 15px;
      }

      .info-value {
        font-size: 18px;
        color: #AD5AB8;
      }

      #actualizar {
        background-color: #007AC7;
        color: #FFFFFF;
        font-weight: bold;
        border: none;
        border-radius: 8px;
        padding: 10px 20px;
        width: 100%;
        margin-top: 10px;
        transition: 0.2s ease-in-out;
      }

      #actualizar:hover {
        background-color: #005a99;
        transform: scale(1.03);
        cursor: pointer;
      }

      #actualizar:focus {
        outline: 3px solid #AD5AB8;
        outline-offset: 2px;
      }

      .menu-btn {
        background-color: #E9ECEF;
        border: none;
        border-radius: 6px;
        padding: 8px 14px;
        margin: 4px;
        cursor: pointer;
        transition: all 0.2s;
      }
      .menu-btn:hover {
        background-color: #007AC7;
        color: white;
        transform: scale(1.03);
      }
      /* ==== Mejora visual de la tabla ==== */
  table.dataTable {
    border-collapse: separate !important;
    border-spacing: 0 5px !important;
  }
  
  table.dataTable thead th {
    background-color: #007AC7 !important;
    color: white !important;
    font-weight: bold;
    text-align: center;
    padding: 10px;
    border-bottom: none;
  }
  
  table.dataTable tbody td {
    background-color: #fdfdfd !important;
    padding: 8px;
  }
  
  table.dataTable tbody tr:hover td {
    background-color: #E8F4FB !important;
  }
  
  /* ==== Buscador más visible ==== */
  .dataTables_filter label {
    font-weight: bold;
    color: #007AC7;
  }
  
  .dataTables_filter input {
    border: 2px solid #007AC7 !important;
    border-radius: 8px;
    padding: 6px 10px;
    outline: none;
    box-shadow: 0 0 4px rgba(0,122,199,0.4);
    transition: 0.2s ease-in-out;
  }
  
  .dataTables_filter input:focus {
    box-shadow: 0 0 8px rgba(173,90,184,0.6);
    border-color: #AD5AB8 !important;
  }
  
  /* ==== Paginación accesible ==== */
  .dataTables_wrapper .dataTables_paginate .paginate_button {
    border: none !important;
    background: #E9ECEF !important;
    color: #333 !important;
    border-radius: 6px;
    margin: 2px;
  }
  
  .dataTables_wrapper .dataTables_paginate .paginate_button:hover {
    background: #007AC7 !important;
    color: white !important;
  }
  
  .dataTables_wrapper .dataTables_paginate .paginate_button.current {
    background: #AD5AB8 !important;
    color: white !important;
  }
  
  /* ==== Accesibilidad general ==== */
  table.dataTable td:focus {
    outline: 3px solid #AD5AB8 !important;
    outline-offset: 2px;
  }
"
    ))
  ),
  
  # ----------- TÍTULO PRINCIPAL -----------
  titlePanel(
    div(
      h2("📊 Shiny App – Análisis de Facturas (Northwind)", style="color:#007AC7; font-weight:bold;"),
      p("Esta aplicación se conecta a la base de datos Northwind en SQL Server 
        y permite visualizar información de facturas mediante filtros interactivos.", 
        style="font-size:16px; color:#444;")
    )
  ),
  
  # ----------- LAYOUT PRINCIPAL -----------
  sidebarLayout(
    sidebarPanel(
      h4("🔎 Controles de filtrado"),
      helpText("Filtra los resultados por rango de fechas o país del cliente."),
      dateRangeInput("rango_fechas", "Rango de fechas:",
                     start = "2022-01-01", end = "2022-12-31"),
      textInput("pais", "País del cliente:", value = ""),
      actionButton("actualizar", "Actualizar datos", icon = icon("rotate")),
      hr(),
      h4("Gráficos disponibles"),
      helpText("Ventas por país"),
      br(),
      helpText("Evolución mensual"),
      hr(),
      p("💡 Conectado a: ", strong("SQL Server – Base Northwind")),
      p("Desarrollado con ", strong("R Shiny, Plotly y DT"), "."),
      width = 3
    ),
    
    mainPanel(
      tags$div(
        textOutput("estado"),
        style = "font-weight:bold; color:#007AC7; font-size:16px; margin-bottom:10px;"
      ),
      
      tabsetPanel(
        # ----------- PANEL 1: RESUMEN -----------
        tabPanel("📈 Resumen general",
                 br(),
                 fluidRow(
                   column(3, div(class="info-box",
                                 span("Total Facturas", class="info-title"), br(),
                                 span(textOutput("total_facturas"), class="info-value"))),
                   column(3, div(class="info-box",
                                 span("Clientes únicos", class="info-title"), br(),
                                 span(textOutput("total_clientes"), class="info-value"))),
                   column(3, div(class="info-box",
                                 span("Valor total facturado", class="info-title"), br(),
                                 span(textOutput("valor_total"), class="info-value"))),
                   column(3, div(class="info-box",
                                 span("Promedio por factura", class="info-title"), br(),
                                 span(textOutput("promedio"), class="info-value")))
                 ),
                 br(),
                 
                 # ======== GRÁFICOS COLAPSABLES (Bootstrap 5) ========
                 div(class = "accordion", id = "graficos",
                     
                     div(class = "accordion-item",
                         h2(class = "accordion-header", id = "headingPais",
                            tags$button(class = "accordion-button collapsed",
                                        type = "button",
                                   `data-bs-toggle` = "collapse",
                                   `data-bs-target` = "#collapsePais",
                                   "💬 Distribución de ventas por país")
                         ),
                         div(id = "collapsePais", class = "accordion-collapse collapse",
                             `data-bs-parent` = "#graficos",
                             div(class = "accordion-body",
                                 plotlyOutput("ventas_pais", height = "400px")
                             )
                         )
                     ),
                     
                     div(class = "accordion-item",
                         h2(class = "accordion-header", id = "headingMes",
                            tags$button(class = "accordion-button collapsed",
                                        type = "button",
                                   `data-bs-toggle` = "collapse",
                                   `data-bs-target` = "#collapseMes",
                                   "📅 Evolución mensual de ingresos")
                         ),
                         div(id = "collapseMes", class = "accordion-collapse collapse",
                             `data-bs-parent` = "#graficos",
                             div(class = "accordion-body",
                                 plotlyOutput("evolucion_mensual", height = "400px")
                             )
                         )
                     )
                 )
        ),
        
        # ----------- PANEL 2: DETALLE -----------
        tabPanel("🧾 Detalle de facturas",
                 br(),
                 div(class = "card shadow-sm p-4",
                     style = "background:white; border-radius:12px;",
                     h4("📋 Consulta detallada de facturas",
                        style = "color:#007AC7; font-weight:bold; margin-bottom:10px;"),
                     p("Esta tabla muestra todas las facturas disponibles en la vista 'Invoices' de la base de datos Northwind.",
                       style = "color:#555; font-size:15px;"),
                     DTOutput("tabla_facturas")
                 )
        )
        
      )
    )
  )
)

# ----------------- SERVIDOR (SERVER) -----------------
server <- function(input, output, session) {
  datos <- reactiveVal(obtener_datos())
  mensaje_estado <- reactiveVal("")
  
  observeEvent(list(input$actualizar, input$rango_fechas, input$pais), {
    mensaje_estado("⏳ Cargando datos desde SQL Server...")
    shinyjs::disable("actualizar")
    updateActionButton(session, "actualizar", label = "Cargando datos...")
    
    Sys.sleep(1.5)
    datos(obtener_datos())
    
    shinyjs::enable("actualizar")
    updateActionButton(session, "actualizar", label = "Actualizar datos")
    mensaje_estado("✅ Datos actualizados correctamente.")
  })
  
  output$estado <- renderText({ mensaje_estado() })
  
  datos_filtrados <- reactive({
    df <- datos()
    if (!is.null(input$rango_fechas)) {
      df <- df %>%
        filter(OrderDate >= input$rango_fechas[1],
               OrderDate <= input$rango_fechas[2])
    }
    if (input$pais != "") {
      df <- df %>%
        filter(grepl(input$pais, ShipCountry, ignore.case = TRUE))
    }
    df
  })
  
  output$total_facturas <- renderText(nrow(datos_filtrados()))
  output$total_clientes <- renderText(length(unique(datos_filtrados()$CustomerName)))
  output$valor_total <- renderText(round(sum(datos_filtrados()$ExtendedPrice, na.rm = TRUE), 2))
  output$promedio <- renderText(round(mean(datos_filtrados()$ExtendedPrice, na.rm = TRUE), 2))
  
  output$ventas_pais <- renderPlotly({
    df <- datos_filtrados() %>%
      group_by(ShipCountry) %>%
      summarise(Total = sum(ExtendedPrice, na.rm = TRUE)) %>%
      arrange(desc(Total))
    p <- ggplot(df, aes(x = reorder(ShipCountry, Total), y = Total, fill = ShipCountry)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      labs(title = "Total de ventas por país", x = "País", y = "Ventas") +
      theme_minimal()
    ggplotly(p)
  })
  
  output$evolucion_mensual <- renderPlotly({
    df <- datos_filtrados() %>%
      mutate(Mes = format(as.Date(OrderDate), "%Y-%m")) %>%
      group_by(Mes) %>%
      summarise(Total = sum(ExtendedPrice, na.rm = TRUE))
    p <- ggplot(df, aes(x = Mes, y = Total, group = 1)) +
      geom_line(color = "#007AC7", linewidth = 1.2) +
      geom_point(color = "#AD5AB8", size = 3) +
      labs(title = "Evolución mensual de ingresos", x = "Mes", y = "Total") +
      theme_minimal()
    ggplotly(p)
  })
  
  output$tabla_facturas <- renderDT({
    datatable(
      datos_filtrados()[, c("CustomerName", "Salesperson", 
                            "OrderDate", "ShipCountry", 
                            "ProductName", "Quantity", "UnitPrice", "Discount", "ExtendedPrice")],
      options = list(pageLength = 10, scrollX = TRUE)
    )
  })
  
  observeEvent(input$btn_pais, {
    runjs("var el = document.getElementById('collapsePais'); 
           if (el && !el.classList.contains('show')) el.classList.add('show');")
    session$sendCustomMessage(type = "scrollTo", message = "ventas_pais")
  })
  
  observeEvent(input$btn_mes, {
    runjs("var el = document.getElementById('collapseMes'); 
           if (el && !el.classList.contains('show')) el.classList.add('show');")
    session$sendCustomMessage(type = "scrollTo", message = "evolucion_mensual")
  })
}

# ----------------- EJECUTAR APP -----------------
shinyApp(ui, server)
