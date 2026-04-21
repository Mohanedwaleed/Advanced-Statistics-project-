library(shiny)
library(dplyr)
library(lubridate)
library(plotly)
library(DT)

CSV_PATH <- file.path("..", "data", "detections_log.csv")

# ── Helper: load and parse CSV ─────────────────────────────────────────────────
load_data <- function() {
  if (!file.exists(CSV_PATH)) {
    return(data.frame(
      timestamp         = character(),
      face_detected     = integer(),
      face_count        = integer(),
      emotion           = character(),
      emotion_confidence = double(),
      sign_label        = character(),
      sign_confidence   = double(),
      stringsAsFactors  = FALSE
    ))
  }
  df <- read.csv(CSV_PATH, stringsAsFactors = FALSE)
  df$timestamp <- as.POSIXct(df$timestamp, format = "%Y-%m-%d %H:%M:%S")
  df
}

server <- function(input, output, session) {
  
  # Auto-refresh every 3 seconds
  auto_invalidate <- reactiveTimer(3000000)
  
  data <- reactive({
    auto_invalidate()
    input$refresh_btn
    load_data()
  })
  
  # ── Value Boxes ──────────────────────────────────────────────────────────────
  output$total_frames_box <- renderValueBox({
    valueBox(nrow(data()), "Total Log Entries", icon = icon("database"),
             color = "blue")
  })
  
  output$face_rate_box <- renderValueBox({
    df <- data()
    rate <- if (nrow(df) > 0) paste0(round(mean(df$face_detected) * 100, 1), "%") else "N/A"
    valueBox(rate, "Face Detection Rate", icon = icon("user"), color = "green")
  })
  
  output$top_emotion_box <- renderValueBox({
    df <- data() %>% filter(emotion != "none")
    top <- if (nrow(df) > 0) names(sort(table(df$emotion), decreasing = TRUE))[1] else "N/A"
    valueBox(top, "Top Emotion", icon = icon("smile"), color = "yellow")
  })
  
  output$top_sign_box <- renderValueBox({
    df <- data() %>% filter(sign_label != "none")
    top <- if (nrow(df) > 0) names(sort(table(df$sign_label), decreasing = TRUE))[1] else "N/A"
    valueBox(top, "Top ASL Sign", icon = icon("hand-paper"), color = "red")
  })
  
  # ── Face Timeline ────────────────────────────────────────────────────────────
  output$face_timeline <- renderPlotly({
    df <- data()
    if (nrow(df) == 0) return(plotly_empty())
    plot_ly(df, x = ~timestamp, y = ~face_count, type = 'scatter', mode = 'lines+markers',
            line = list(color = '#00d4ff'), marker = list(color = '#00d4ff', size = 4)) %>%
      layout(
        paper_bgcolor = '#1a1a2e', plot_bgcolor = '#16213e',
        font = list(color = '#eee'),
        xaxis = list(title = "Time", gridcolor = '#333'),
        yaxis = list(title = "Faces Detected", gridcolor = '#333')
      )
  })
  
  # ── Summary Table ────────────────────────────────────────────────────────────
  output$summary_table <- renderTable({
    df <- data()
    data.frame(
      Metric = c("Total Entries", "Faces Detected", "Unique Emotions", "Unique Signs"),
      Value  = c(
        nrow(df),
        sum(df$face_detected, na.rm = TRUE),
        length(unique(df$emotion[df$emotion != "none"])),
        length(unique(df$sign_label[df$sign_label != "none"]))
      )
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)
  
  # ── Emotion Pie ──────────────────────────────────────────────────────────────
  output$emotion_pie <- renderPlotly({
    df <- data() %>% filter(emotion != "none")
    if (nrow(df) == 0) return(plotly_empty())
    counts <- as.data.frame(table(df$emotion))
    plot_ly(counts, labels = ~Var1, values = ~Freq, type = 'pie',
            marker = list(colors = c('#e94560','#f5a623','#7ed321','#4a90e2','#bd10e0','#50e3c2','#b8e986'))) %>%
      layout(paper_bgcolor = '#1a1a2e', font = list(color = '#eee'),
             showlegend = TRUE)
  })
  
  # ── Emotion Timeline ─────────────────────────────────────────────────────────
  output$emotion_timeline <- renderPlotly({
    df <- data() %>% filter(emotion != "none")
    if (nrow(df) == 0) return(plotly_empty())
    plot_ly(df, x = ~timestamp, y = ~emotion_confidence, color = ~emotion,
            type = 'scatter', mode = 'markers',
            marker = list(size = 6, opacity = 0.8)) %>%
      layout(
        paper_bgcolor = '#1a1a2e', plot_bgcolor = '#16213e',
        font = list(color = '#eee'),
        xaxis = list(title = "Time", gridcolor = '#333'),
        yaxis = list(title = "Confidence (%)", gridcolor = '#333')
      )
  })
  
  # ── Emotion Confidence Boxplot ────────────────────────────────────────────────
  output$emotion_confidence_box <- renderPlotly({
    df <- data() %>% filter(emotion != "none")
    if (nrow(df) == 0) return(plotly_empty())
    plot_ly(df, x = ~emotion, y = ~emotion_confidence, type = 'box',
            color = ~emotion) %>%
      layout(
        paper_bgcolor = '#1a1a2e', plot_bgcolor = '#16213e',
        font = list(color = '#eee'),
        xaxis = list(title = "Emotion", gridcolor = '#333'),
        yaxis = list(title = "Confidence (%)", gridcolor = '#333'),
        showlegend = FALSE
      )
  })
  
  # ── Sign Bar Chart ───────────────────────────────────────────────────────────
  output$sign_bar <- renderPlotly({
    df <- data() %>% filter(sign_label != "none")
    if (nrow(df) == 0) return(plotly_empty())
    counts <- as.data.frame(table(df$sign_label)) %>% arrange(desc(Freq))
    plot_ly(counts, x = ~Var1, y = ~Freq, type = 'bar',
            marker = list(color = '#e94560')) %>%
      layout(
        paper_bgcolor = '#1a1a2e', plot_bgcolor = '#16213e',
        font = list(color = '#eee'),
        xaxis = list(title = "ASL Sign", gridcolor = '#333'),
        yaxis = list(title = "Count", gridcolor = '#333')
      )
  })
  
  # ── Sign Timeline ─────────────────────────────────────────────────────────────
  output$sign_timeline <- renderPlotly({
    df <- data() %>% filter(sign_label != "none")
    if (nrow(df) == 0) return(plotly_empty())
    plot_ly(df, x = ~timestamp, y = ~sign_confidence, color = ~sign_label,
            type = 'scatter', mode = 'markers',
            marker = list(size = 7, opacity = 0.85)) %>%
      layout(
        paper_bgcolor = '#1a1a2e', plot_bgcolor = '#16213e',
        font = list(color = '#eee'),
        xaxis = list(title = "Time", gridcolor = '#333'),
        yaxis = list(title = "Confidence", gridcolor = '#333')
      )
  })
  
  # ── Sign Confidence Histogram ─────────────────────────────────────────────────
  output$sign_conf_hist <- renderPlotly({
    df <- data() %>% filter(sign_label != "none")
    if (nrow(df) == 0) return(plotly_empty())
    plot_ly(df, x = ~sign_confidence, type = 'histogram', nbinsx = 30,
            marker = list(color = '#f5a623', line = list(color = '#1a1a2e', width = 1))) %>%
      layout(
        paper_bgcolor = '#1a1a2e', plot_bgcolor = '#16213e',
        font = list(color = '#eee'),
        xaxis = list(title = "Confidence Score", gridcolor = '#333'),
        yaxis = list(title = "Count", gridcolor = '#333')
      )
  })
  
  # ── Raw Log Table ─────────────────────────────────────────────────────────────
  output$raw_table <- renderDT({
    df <- data() %>% tail(500) %>% arrange(desc(timestamp))
    datatable(df, options = list(pageLength = 20, scrollX = TRUE),
              class = 'table-dark table-bordered table-hover')
  })
}

