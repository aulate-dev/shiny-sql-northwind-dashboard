server <- function(input, output, session) {
  
  datos <- reactiveVal(obtener_datos())
  mensaje_estado <- reactiveVal("")
  
  # EVENTO DE ACTUALIZAR
  observeEvent(list(input$actualizar, input$rango_fechas, input$pais), {
    mensaje_estado("⏳ Cargando datos desde SQL Server...")
    shinyjs::disable("actualizar")
    updateActionButton(session, "actualizar", label = "Cargando datos...")
    
    Sys.sleep(1.2)
    datos(obtener_datos())
    
    shinyjs::enable("actualizar")
    updateActionButton(session, "actualizar", label = "Actualizar datos")
    mensaje_estado("✅ Datos actualizados correctamente.")
  })
  
  output$estado <- renderText(mensaje_estado())
  
  # FILTROS
  datos_filtrados <- reactive({
    df <- datos()
    df$OrderDate <- as.Date(df$OrderDate)
    
    if (!is.null(input$rango_fechas)) {
      df <- df %>% filter(
        OrderDate >= input$rango_fechas[1],
        OrderDate <= input$rango_fechas[2]
      )
    }
    
    if (input$pais != "") {
      df <- df %>% filter(grepl(input$pais, ShipCountry, ignore.case = TRUE))
    }
    
    df
  })
  
  # MÉTRICAS
  output$total_facturas <- renderText(nrow(datos_filtrados()))
  output$total_clientes <- renderText(length(unique(datos_filtrados()$CustomerName)))
  output$valor_total <- renderText(round(sum(datos_filtrados()$ExtendedPrice), 2))
  output$promedio <- renderText(round(mean(datos_filtrados()$ExtendedPrice), 2))
  
  # GRÁFICO: ventas por país
  output$ventas_pais <- renderPlotly({
    df <- datos_filtrados() %>%
      group_by(ShipCountry) %>%
      summarise(Total = sum(ExtendedPrice, na.rm = TRUE))
    
    p <- ggplot(df, aes(x = reorder(ShipCountry, Total), y = Total)) +
      geom_col(fill="#007AC7") +
      coord_flip() +
      labs(title="Ventas por país", x="País", y="Total") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # GRÁFICO: evolución mensual
  output$evolucion_mensual <- renderPlotly({
    df <- datos_filtrados() %>%
      mutate(Mes = format(as.Date(OrderDate), "%Y-%m")) %>%
      group_by(Mes) %>%
      summarise(Total = sum(ExtendedPrice, na.rm = TRUE))
    
    p <- ggplot(df, aes(x = Mes, y = Total, group=1)) +
      geom_line(color="#007AC7", linewidth=1.2) +
      geom_point(color="#AD5AB8", size=3) +
      labs(title="Evolución mensual", x="Mes", y="Ingresos") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # TABLA
  output$tabla_facturas <- renderDT({
    
    df <- datos_filtrados() %>%
      mutate(
        Fecha = format(as.Date(OrderDate), "%d %b %Y"),  
        Descuento = round(Discount, 2),
        Total = round(ExtendedPrice, 2)
      ) %>%
      select(
        Cliente        = CustomerName,
        Fecha,
        País           = ShipCountry,
        Producto       = ProductName,
        Cantidad       = Quantity,
        Precio_Unidad = UnitPrice,
        Descuento,
        Total
      )
    
    datatable(
      df,
      options = list(
        pageLength = 10,
        scrollX = TRUE,
        autoWidth = TRUE
      )
    )
  })
  
  
}
