library(shiny)
library(shinydashboard)
library(dplyr)
library(lubridate)
library(plotly)
library(DT)

find_csv_path <- function() {
  possible_paths <- c(
    "data/detections_log.csv",
    "../data/detections_log.csv",
    "detections_log.csv",
    "./detections_log.csv",
    file.path(getwd(), "data", "detections_log.csv"),
    file.path(getwd(), "detections_log.csv"),
    file.path(dirname(getwd()), "data", "detections_log.csv")
  )
  
  existing <- possible_paths[file.exists(possible_paths)]
  
  if (length(existing) > 0) {
    return(existing[1])
  } else {
    return(NA_character_)
  }
}

empty_data <- function() {
  data.frame(
    timestamp = as.POSIXct(character()),
    face_detected = numeric(),
    face_count = numeric(),
    emotion = character(),
    emotion_confidence = numeric(),
    sign_label = character(),
    sign_confidence = numeric(),
    stringsAsFactors = FALSE
  )
}

load_data <- function() {
  csv_path <- find_csv_path()
  
  if (is.na(csv_path)) {
    message("[R] CSV file not found.")
    return(empty_data())
  }
  
  message("[R] Reading CSV from: ", csv_path)
  
  df <- tryCatch(
    read.csv(csv_path, stringsAsFactors = FALSE),
    error = function(e) {
      message("[R] Failed to read CSV: ", e$message)
      return(empty_data())
    }
  )
  
  if (!is.data.frame(df) || nrow(df) == 0) {
    return(empty_data())
  }
  
  # Ensure required columns exist
  if (!"timestamp" %in% names(df)) df$timestamp <- NA
  if (!"face_detected" %in% names(df)) df$face_detected <- 0
  if (!"face_count" %in% names(df)) df$face_count <- 0
  if (!"emotion" %in% names(df)) df$emotion <- "none"
  if (!"emotion_confidence" %in% names(df)) df$emotion_confidence <- 0
  if (!"sign_label" %in% names(df)) df$sign_label <- "none"
  if (!"sign_confidence" %in% names(df)) df$sign_confidence <- 0
  
  # Parse timestamp in more than one format
  raw_ts <- df$timestamp
  
  ts1 <- as.POSIXct(raw_ts, format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
  ts2 <- as.POSIXct(raw_ts, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  ts3 <- suppressWarnings(lubridate::ymd_hms(raw_ts, tz = "UTC", quiet = TRUE))
  
  final_ts <- ts1
  final_ts[is.na(final_ts)] <- ts2[is.na(final_ts)]
  final_ts[is.na(final_ts)] <- ts3[is.na(final_ts)]
  
  df$timestamp <- final_ts
  
  # Numeric cleanup
  df$face_detected <- suppressWarnings(as.numeric(df$face_detected))
  df$face_count <- suppressWarnings(as.numeric(df$face_count))
  df$emotion_confidence <- suppressWarnings(as.numeric(df$emotion_confidence))
  df$sign_confidence <- suppressWarnings(as.numeric(df$sign_confidence))
  
  df$face_detected[is.na(df$face_detected)] <- 0
  df$face_count[is.na(df$face_count)] <- 0
  df$emotion_confidence[is.na(df$emotion_confidence)] <- 0
  df$sign_confidence[is.na(df$sign_confidence)] <- 0
  
  # Character cleanup
  df$emotion <- trimws(as.character(df$emotion))
  df$sign_label <- trimws(as.character(df$sign_label))
  
  df$emotion[df$emotion == "" | is.na(df$emotion)] <- "none"
  df$sign_label[df$sign_label == "" | is.na(df$sign_label)] <- "none"
  
  df
}

server <- function(input, output, session) {
  
  auto_invalidate <- reactiveTimer(3000)
  
  data <- reactive({
    auto_invalidate()
    input$refresh_btn
    load_data()
  })
  
  output$total_frames_box <- renderValueBox({
    valueBox(
      nrow(data()),
      "Total Entries",
      icon = icon("database"),
      color = "purple"
    )
  })
  
  output$face_rate_box <- renderValueBox({
    df <- data()
    
    rate <- if (nrow(df) > 0) {
      paste0(round(mean(df$face_detected, na.rm = TRUE) * 100, 1), "%")
    } else {
      "N/A"
    }
    
    valueBox(
      rate,
      "Face Detection",
      icon = icon("user"),
      color = "aqua"
    )
  })
  
  output$top_emotion_box <- renderValueBox({
    df <- data() %>% filter(tolower(emotion) != "none")
    
    top <- if (nrow(df) > 0) {
      names(sort(table(df$emotion), decreasing = TRUE))[1]
    } else {
      "N/A"
    }
    
    valueBox(
      top,
      "Top Emotion",
      icon = icon("smile-o"),
      color = "yellow"
    )
  })
  
  output$top_sign_box <- renderValueBox({
    df <- data() %>% filter(tolower(sign_label) != "none")
    
    top <- if (nrow(df) > 0) {
      names(sort(table(df$sign_label), decreasing = TRUE))[1]
    } else {
      "N/A"
    }
    
    valueBox(
      top,
      "Top Sign",
      icon = icon("hand-o-up"),
      color = "red"
    )
  })
  
  output$face_timeline <- renderPlotly({
    df <- data() %>% filter(!is.na(timestamp))
    
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(
      df,
      x = ~timestamp,
      y = ~face_count,
      type = "scatter",
      mode = "lines+markers",
      line = list(color = "#06b6d4"),
      marker = list(color = "#06b6d4", size = 5)
    ) %>%
      layout(
        paper_bgcolor = "#0f172a",
        plot_bgcolor = "#0f172a",
        font = list(color = "#ffffff"),
        xaxis = list(title = "Time", gridcolor = "#2a3446"),
        yaxis = list(title = "Faces Detected", gridcolor = "#2a3446")
      )
  })
  
  output$summary_table <- renderTable({
    df <- data()
    
    data.frame(
      Metric = c("Total", "Faces", "Emotions", "Signs"),
      Value = c(
        nrow(df),
        sum(df$face_detected, na.rm = TRUE),
        length(unique(df$emotion[tolower(df$emotion) != "none"])),
        length(unique(df$sign_label[tolower(df$sign_label) != "none"]))
      )
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)
  
  output$emotion_pie <- renderPlotly({
    df <- data() %>% filter(tolower(emotion) != "none")
    
    if (nrow(df) == 0) return(plotly_empty())
    
    counts <- as.data.frame(table(df$emotion), stringsAsFactors = FALSE)
    colnames(counts) <- c("emotion", "count")
    
    plot_ly(
      counts,
      labels = ~emotion,
      values = ~count,
      type = "pie"
    ) %>%
      layout(
        paper_bgcolor = "#0f172a",
        font = list(color = "#ffffff")
      )
  })
  
  output$emotion_timeline <- renderPlotly({
    df <- data() %>%
      filter(tolower(emotion) != "none", !is.na(timestamp))
    
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(
      df,
      x = ~timestamp,
      y = ~emotion_confidence,
      color = ~emotion,
      type = "scatter",
      mode = "markers"
    ) %>%
      layout(
        paper_bgcolor = "#0f172a",
        plot_bgcolor = "#0f172a",
        font = list(color = "#ffffff"),
        xaxis = list(title = "Time", gridcolor = "#2a3446"),
        yaxis = list(title = "Confidence", gridcolor = "#2a3446")
      )
  })
  
  output$emotion_confidence_box <- renderPlotly({
    df <- data() %>% filter(tolower(emotion) != "none")
    
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(
      df,
      x = ~emotion,
      y = ~emotion_confidence,
      color = ~emotion,
      type = "box"
    ) %>%
      layout(
        paper_bgcolor = "#0f172a",
        plot_bgcolor = "#0f172a",
        font = list(color = "#ffffff"),
        xaxis = list(title = "Emotion", gridcolor = "#2a3446"),
        yaxis = list(title = "Confidence", gridcolor = "#2a3446"),
        showlegend = FALSE
      )
  })
  
  output$sign_bar <- renderPlotly({
    df <- data() %>% filter(tolower(sign_label) != "none")
    
    if (nrow(df) == 0) return(plotly_empty())
    
    counts <- as.data.frame(table(df$sign_label), stringsAsFactors = FALSE)
    colnames(counts) <- c("sign", "count")
    
    plot_ly(
      counts,
      x = ~sign,
      y = ~count,
      type = "bar",
      marker = list(color = "#e94560")
    ) %>%
      layout(
        paper_bgcolor = "#0f172a",
        plot_bgcolor = "#0f172a",
        font = list(color = "#ffffff"),
        xaxis = list(title = "ASL Sign", gridcolor = "#2a3446"),
        yaxis = list(title = "Count", gridcolor = "#2a3446")
      )
  })
  
  output$sign_timeline <- renderPlotly({
    df <- data() %>%
      filter(tolower(sign_label) != "none", !is.na(timestamp))
    
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(
      df,
      x = ~timestamp,
      y = ~sign_confidence,
      color = ~sign_label,
      type = "scatter",
      mode = "markers"
    ) %>%
      layout(
        paper_bgcolor = "#0f172a",
        plot_bgcolor = "#0f172a",
        font = list(color = "#ffffff"),
        xaxis = list(title = "Time", gridcolor = "#2a3446"),
        yaxis = list(title = "Confidence", gridcolor = "#2a3446")
      )
  })
  
  output$sign_conf_hist <- renderPlotly({
    df <- data() %>% filter(tolower(sign_label) != "none")
    
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(
      df,
      x = ~sign_confidence,
      type = "histogram",
      marker = list(color = "#f59e0b")
    ) %>%
      layout(
        paper_bgcolor = "#0f172a",
        plot_bgcolor = "#0f172a",
        font = list(color = "#ffffff"),
        xaxis = list(title = "Confidence Score", gridcolor = "#2a3446"),
        yaxis = list(title = "Count", gridcolor = "#2a3446")
      )
  })
  
  output$raw_table <- renderDT({
    df <- data()
    
    datatable(
      tail(df, 500),
      options = list(pageLength = 10, scrollX = TRUE),
      rownames = FALSE,
      class = "cell-border stripe hover"
    )
  })
}