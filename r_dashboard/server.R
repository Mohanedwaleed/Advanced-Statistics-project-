library(shiny)
library(shinydashboard)
library(dplyr)
library(plotly)
library(DT)

# Use relative path so it works on any machine
CSV_PATH <- "students_dashboard_data.csv"

load_data <- function() {
  if (!file.exists(CSV_PATH)) {
    return(data.frame(
      Student_ID            = character(),
      Student_Name          = character(),
      Math                  = integer(),
      Programming           = integer(),
      Database              = integer(),
      Statistics            = integer(),
      Software_Engineering  = integer(),
      Total                 = integer(),
      Average               = double(),
      Grade                 = character(),
      Attendance_Percentage = double(),
      Status                = character(),
      stringsAsFactors      = FALSE
    ))
  }
  
  df <- read.csv(CSV_PATH, stringsAsFactors = FALSE)
  df
}

server <- function(input, output, session) {
  
  logged_in <- reactiveVal(FALSE)
  
  observeEvent(input$login_btn, {
    if (input$username == "Mohamed fathy" && input$password == "1234") {
      logged_in(TRUE)
    } else {
      showNotification("Invalid username or password", type = "error")
    }
  })
  
  observeEvent(input$logout_btn, {
    logged_in(FALSE)
  })
  
  output$app_ui <- renderUI({
    if (!logged_in()) {
      ui_login
    } else {
      dashboard_ui
    }
  })
  
  data <- eventReactive(input$refresh_btn, {
    load_data()
  }, ignoreNULL = FALSE)
  
  # ── Value boxes ────────────────────────────────────────────────────────────
  
  output$total_students_box <- renderValueBox({
    valueBox(nrow(data()), "Total Students",
             icon = icon("users"), color = "blue")
  })
  
  output$avg_score_box <- renderValueBox({
    df  <- data()
    val <- if (nrow(df) > 0) round(mean(df$Average, na.rm = TRUE), 1) else "N/A"
    valueBox(val, "Class Average Score",
             icon = icon("graduation-cap"), color = "green")
  })
  
  output$top_grade_box <- renderValueBox({
    df  <- data()
    top <- if (nrow(df) > 0) names(sort(table(df$Grade), decreasing = TRUE))[1] else "N/A"
    valueBox(top, "Most Common Grade",
             icon = icon("star"), color = "yellow")
  })
  
  output$attendance_box <- renderValueBox({
    df  <- data()
    val <- if (nrow(df) > 0) paste0(round(mean(df$Attendance_Percentage, na.rm = TRUE), 1), "%") else "N/A"
    valueBox(val, "Avg Attendance",
             icon = icon("calendar-check"), color = "red")
  })
  
  # ── Overview tab ───────────────────────────────────────────────────────────
  
  # Bar chart: average score per subject
  output$subject_avg_chart <- renderPlotly({
    df <- data()
    if (nrow(df) == 0) return(plotly_empty())
    
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software_Engineering")
    avgs     <- sapply(subjects, function(s) round(mean(df[[s]], na.rm = TRUE), 1))
    labels   <- c("Math", "Programming", "Database", "Statistics", "Soft. Eng.")
    
    plot_ly(
      x    = labels,
      y    = avgs,
      type = "bar",
      marker = list(
        color = c("#2563eb", "#7c3aed", "#06b6d4", "#22c55e", "#f59e0b")
      )
    ) %>%
      layout(
        paper_bgcolor = "rgba(0,0,0,0)",
        plot_bgcolor  = "rgba(15,23,42,0.4)",
        font  = list(color = "#e5e7eb"),
        xaxis = list(title = "Subject",  gridcolor = "rgba(255,255,255,0.08)"),
        yaxis = list(title = "Avg Score", gridcolor = "rgba(255,255,255,0.08)",
                     range = c(0, 100))
      )
  })
  
  # Summary table
  output$summary_table <- renderTable({
    df <- data()
    
    data.frame(
      Metric = c("Total Students", "Class Average", "Pass Rate", "Avg Attendance"),
      Value  = c(
        nrow(df),
        if (nrow(df) > 0) round(mean(df$Average, na.rm = TRUE), 1) else "N/A",
        if (nrow(df) > 0) paste0(round(mean(df$Status != "Fail") * 100, 1), "%") else "N/A",
        if (nrow(df) > 0) paste0(round(mean(df$Attendance_Percentage, na.rm = TRUE), 1), "%") else "N/A"
      )
    )
  }, striped = FALSE, hover = FALSE, bordered = TRUE)
  
  # ── Grades tab ─────────────────────────────────────────────────────────────
  
  # Pie chart: grade distribution
  output$grade_pie <- renderPlotly({
    df <- data()
    if (nrow(df) == 0) return(plotly_empty())
    
    counts <- as.data.frame(table(df$Grade))
    plot_ly(counts, labels = ~Var1, values = ~Freq, type = "pie") %>%
      layout(
        paper_bgcolor = "rgba(0,0,0,0)",
        font          = list(color = "#e5e7eb"),
        showlegend    = TRUE
      )
  })
  
  # Scatter: Average vs Attendance
  output$avg_attendance_scatter <- renderPlotly({
    df <- data()
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(
      df,
      x    = ~Attendance_Percentage,
      y    = ~Average,
      type = "scatter",
      mode = "markers",
      color = ~Grade,
      text  = ~Student_Name,
      marker = list(size = 9, opacity = 0.85)
    ) %>%
      layout(
        paper_bgcolor = "rgba(0,0,0,0)",
        plot_bgcolor  = "rgba(15,23,42,0.4)",
        font  = list(color = "#e5e7eb"),
        xaxis = list(title = "Attendance (%)", gridcolor = "rgba(255,255,255,0.08)"),
        yaxis = list(title = "Average Score",  gridcolor = "rgba(255,255,255,0.08)")
      )
  })
  
  # Box plot: score distribution by grade
  output$grade_score_box <- renderPlotly({
    df <- data()
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(df, x = ~Grade, y = ~Average, type = "box", color = ~Grade) %>%
      layout(
        paper_bgcolor = "rgba(0,0,0,0)",
        plot_bgcolor  = "rgba(15,23,42,0.4)",
        font     = list(color = "#e5e7eb"),
        xaxis    = list(title = "Grade",         gridcolor = "rgba(255,255,255,0.08)"),
        yaxis    = list(title = "Average Score", gridcolor = "rgba(255,255,255,0.08)"),
        showlegend = FALSE
      )
  })
  
  # ── Performance tab ────────────────────────────────────────────────────────
  
  # Bar: subject averages (wider view)
  output$subject_bar <- renderPlotly({
    df       <- data()
    if (nrow(df) == 0) return(plotly_empty())
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software_Engineering")
    avgs     <- sapply(subjects, function(s) round(mean(df[[s]], na.rm = TRUE), 1))
    labels   <- c("Math", "Programming", "Database", "Statistics", "Soft. Eng.")
    
    plot_ly(x = labels, y = avgs, type = "bar",
            marker = list(color = "#7c3aed")) %>%
      layout(
        paper_bgcolor = "rgba(0,0,0,0)",
        plot_bgcolor  = "rgba(15,23,42,0.4)",
        font  = list(color = "#e5e7eb"),
        xaxis = list(title = "Subject",   gridcolor = "rgba(255,255,255,0.08)"),
        yaxis = list(title = "Avg Score", gridcolor = "rgba(255,255,255,0.08)",
                     range = c(0, 100))
      )
  })
  
  # Histogram: Average score distribution
  output$avg_hist <- renderPlotly({
    df <- data()
    if (nrow(df) == 0) return(plotly_empty())
    
    plot_ly(df, x = ~Average, type = "histogram", nbinsx = 15,
            marker = list(color = "#38bdf8")) %>%
      layout(
        paper_bgcolor = "rgba(0,0,0,0)",
        plot_bgcolor  = "rgba(15,23,42,0.4)",
        font  = list(color = "#e5e7eb"),
        xaxis = list(title = "Average Score", gridcolor = "rgba(255,255,255,0.08)"),
        yaxis = list(title = "Count",         gridcolor = "rgba(255,255,255,0.08)")
      )
  })
  
  # ── Raw log tab ────────────────────────────────────────────────────────────
  
  output$raw_table <- renderDT({
    df <- data()
    
    datatable(
      df,
      options = list(pageLength = 20, scrollX = TRUE),
      class   = "table-dark table-bordered table-hover"
    )
  })
}

