ui <- fluidPage(
  useShinyjs(),
  theme = bs_theme(bootswatch = "flatly"),
  
  tags$head(
    tags$title("📊 ShinyApp – Análisis de Facturas (Northwind)"),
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
      .info-title { font-weight: bold; color: #555; font-size: 15px; }
      .info-value { font-size: 18px; color: #AD5AB8; }
      #actualizar {
        background-color: #007AC7; color: #FFFFFF; font-weight: bold;
        border: none; border-radius: 8px; padding: 10px 20px;
        width: 100%; margin-top: 10px; transition: 0.2s;
      }
      #actualizar:hover {
        background-color: #005a99; transform: scale(1.03); cursor: pointer;
      }
    "))
  ),
  
  titlePanel(div(
    h2("📊 Shiny App – Análisis de Facturas (Northwind)",
       style="color:#007AC7; font-weight:bold;"),
    p("Esta aplicación se conecta a la base de datos Northwind en SQL Server 
       y permite visualizar información de facturas mediante filtros interactivos.",
      style="font-size:16px; color:#444;")
  )),
  
  sidebarLayout(
    sidebarPanel(
      h4("🔎 Controles de filtrado"),
      dateRangeInput("rango_fechas", "Rango de fechas:",
                     start="2022-01-01", end="2022-12-31"),
      textInput("pais", "País del cliente:", value = ""),
      actionButton("actualizar", "Actualizar datos", icon = icon("rotate")),
      width = 3
    ),
    
    mainPanel(
      textOutput("estado"),
      
      tabsetPanel(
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
                 plotlyOutput("ventas_pais", height="400px"),
                 br(),
                 plotlyOutput("evolucion_mensual", height="400px")
        ),
        
        tabPanel("🧾 Detalle de facturas",
                 br(),
                 div(class="card shadow-sm p-4",
                     h4("📋 Consulta detallada de facturas",
                        style="color:#007AC7; font-weight:bold;"),
                     DTOutput("tabla_facturas")
                 )
        )
      )
    )
  )
)
