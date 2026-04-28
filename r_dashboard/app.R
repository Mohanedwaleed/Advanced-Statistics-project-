library(shiny)
library(shinydashboard)
library(dplyr)
library(shinyjs)

source("ui_login.R")
source("ui.R")
source("student Dashboard.R")

# Create unified login page with toggle switch
ui_unified_login <- fluidPage(
  useShinyjs(),
  tags$head(
    tags$style(HTML("
      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }
      
      body {
        min-height: 100vh;
        background: linear-gradient(135deg, #020617 0%, #0f172a 45%, #1e1b4b 100%);
        font-family: 'Segoe UI', Arial, sans-serif;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 20px;
      }
      
      .unified-login-wrapper {
        width: 100%;
        max-width: 600px;
      }
      
      .login-header {
        text-align: center;
        margin-bottom: 40px;
        color: white;
      }
      
      .login-header-title {
        font-size: 42px;
        font-weight: 900;
        margin-bottom: 12px;
        background: linear-gradient(90deg, #7c3aed, #06b6d4, #22c55e);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
        background-clip: text;
      }
      
      .login-header-subtitle {
        font-size: 18px;
        color: #94a3b8;
      }
      
      .toggle-switch-container {
        display: flex;
        justify-content: center;
        margin-bottom: 40px;
        gap: 20px;
        align-items: center;
      }
      
      .toggle-label {
        font-size: 14px;
        font-weight: 650;
        color: #cbd5e1;
      }
      
      .toggle-switch {
        position: relative;
        width: 120px;
        height: 50px;
        background: rgba(255,255,255,0.1);
        border: 2px solid rgba(255,255,255,0.15);
        border-radius: 999px;
        cursor: pointer;
        display: flex;
        align-items: center;
        padding: 3px;
        transition: all 0.3s ease;
      }
      
      .toggle-switch.doctor {
        border-color: rgba(124,58,237,0.3);
        background: rgba(124,58,237,0.1);
      }
      
      .toggle-switch.student {
        border-color: rgba(34,197,85,0.3);
        background: rgba(34,197,85,0.1);
      }
      
      .toggle-knob {
        width: 42px;
        height: 42px;
        background: linear-gradient(135deg, #7c3aed, #06b6d4);
        border-radius: 999px;
        position: absolute;
        left: 4px;
        transition: all 0.3s ease;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 20px;
        box-shadow: 0 4px 12px rgba(124,58,237,0.3);
      }
      
      .toggle-switch.student .toggle-knob {
        left: calc(100% - 46px);
        background: linear-gradient(135deg, #06b6d4, #22c55e);
        box-shadow: 0 4px 12px rgba(34,197,85,0.3);
      }
      
      .login-card {
        background: rgba(15, 23, 42, 0.92);
        border: 1px solid rgba(255,255,255,0.12);
        border-radius: 28px;
        padding: 45px;
        box-shadow: 0 30px 90px rgba(0,0,0,0.45);
        animation: fadeIn 0.4s ease-in-out;
      }
      
      .login-card.doctor {
        border-color: rgba(124,58,237,0.3);
      }
      
      .login-card.student {
        border-color: rgba(34,197,85,0.3);
      }
      
      @keyframes fadeIn {
        from {
          opacity: 0;
          transform: translateY(10px);
        }
        to {
          opacity: 1;
          transform: translateY(0);
        }
      }
      
      .card-header {
        display: flex;
        align-items: center;
        gap: 16px;
        margin-bottom: 30px;
        padding-bottom: 20px;
        border-bottom: 2px solid rgba(255,255,255,0.08);
      }
      
      .card-icon {
        width: 60px;
        height: 60px;
        border-radius: 16px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 32px;
        flex-shrink: 0;
      }
      
      .card-icon.doctor {
        background: linear-gradient(135deg, #7c3aed, #06b6d4);
      }
      
      .card-icon.student {
        background: linear-gradient(135deg, #06b6d4, #22c55e);
      }
      
      .card-titles {
        flex: 1;
      }
      
      .card-title {
        font-size: 24px;
        font-weight: 900;
        color: white;
        margin-bottom: 4px;
      }
      
      .card-subtitle {
        font-size: 13px;
        color: #94a3b8;
      }
      
      .form-group {
        margin-bottom: 18px;
      }
      
      label {
        display: block;
        color: #e5e7eb;
        font-weight: 650;
        margin-bottom: 8px;
        font-size: 14px;
      }
      
      .form-control {
        width: 100%;
        height: 48px;
        background: rgba(255,255,255,0.07) !important;
        color: white !important;
        border: 1px solid rgba(255,255,255,0.15) !important;
        border-radius: 14px !important;
        padding: 12px 16px !important;
        font-size: 14px !important;
        box-shadow: none !important;
        font-family: 'Segoe UI', Arial, sans-serif !important;
      }
      
      .form-control::placeholder {
        color: rgba(255,255,255,0.4) !important;
      }
      
      .form-control:focus {
        border-color: #06b6d4 !important;
        box-shadow: 0 0 0 3px rgba(6,182,212,0.18) !important;
        outline: none !important;
      }
      
      .login-card.student .form-control:focus {
        border-color: #22c55e !important;
        box-shadow: 0 0 0 3px rgba(34,197,85,0.18) !important;
      }
      
      .login-btn {
        width: 100%;
        height: 48px;
        border: none;
        border-radius: 14px;
        font-weight: 850;
        font-size: 15px;
        color: white;
        cursor: pointer;
        transition: all 0.2s;
        margin-top: 8px;
        font-family: 'Segoe UI', Arial, sans-serif;
      }
      
      .login-btn.doctor {
        background: linear-gradient(90deg, #7c3aed, #06b6d4);
        box-shadow: 0 12px 28px rgba(124,58,237,0.2);
      }
      
      .login-btn.doctor:hover {
        transform: translateY(-2px);
        box-shadow: 0 16px 36px rgba(124,58,237,0.3);
      }
      
      .login-btn.student {
        background: linear-gradient(90deg, #06b6d4, #22c55e);
        box-shadow: 0 12px 28px rgba(34,197,85,0.2);
      }
      
      .login-btn.student:hover {
        transform: translateY(-2px);
        box-shadow: 0 16px 36px rgba(34,197,85,0.3);
      }
      
      .secure-note {
        margin-top: 20px;
        color: #94a3b8;
        font-size: 12px;
        text-align: center;
      }
      
      .shiny-input-container {
        margin-bottom: 0 !important;
      }
      
      .hidden {
        display: none !important;
      }
    "))
  ),
  
  div(
    class = "unified-login-wrapper",
    
    div(
      class = "login-header",
      div(class = "login-header-title", "AI Vision Dashboard"),
      div(class = "login-header-subtitle", "Student Statistics & Emotion Detection System")
    ),
    
    # Toggle Switch
    div(
      class = "toggle-switch-container",
      div(class = "toggle-label", "👨‍⚕️ Doctor"),
      div(
        class = "toggle-switch doctor",
        id = "loginToggle",
        div(class = "toggle-knob", "👨‍⚕️")
      ),
      div(class = "toggle-label", "Student 👨‍🎓")
    ),
    
    # Doctor Login Card
    div(
      class = "login-card doctor",
      id = "doctorCard",
      div(
        class = "card-header",
        div(class = "card-icon doctor", "👨‍⚕️"),
        div(
          class = "card-titles",
          div(class = "card-title", "Doctor Access"),
          div(class = "card-subtitle", "Instructor Dashboard")
        )
      ),
      
      div(class = "form-group",
          tags$label("Username"),
          textInput("username", NULL, placeholder = "Enter username")
      ),
      
      div(class = "form-group",
          tags$label("Password"),
          passwordInput("password", NULL, placeholder = "Enter password")
      ),
      
      actionButton(
        "login_btn",
        "Sign In as Doctor",
        class = "login-btn doctor",
        icon = icon("sign-in")
      ),
      
      div(class = "secure-note", "🔒 Secure instructor-only access")
    ),
    
    # Student Login Card (hidden by default)
    div(
      class = "login-card student hidden",
      id = "studentCard",
      div(
        class = "card-header",
        div(class = "card-icon student", "👨‍🎓"),
        div(
          class = "card-titles",
          div(class = "card-title", "Student Access"),
          div(class = "card-subtitle", "Personal Dashboard")
        )
      ),
      
      div(class = "form-group",
          tags$label("Student Name or ID"),
          textInput("student_username", NULL, placeholder = "e.g., Rawan Atef or STU2026001")
      ),
      
      actionButton(
        "student_login_btn",
        "Access Dashboard",
        class = "login-btn student",
        icon = icon("graduation-cap")
      ),
      
      div(class = "secure-note", "🔓 No password required • Just enter your name or ID")
    )
  )
)

ui <- fluidPage(
  uiOutput("main_ui")
)

# Unified server
server <- function(input, output, session) {
  
  # Toggle state
  toggle_state <- reactiveVal("doctor")  # "doctor" or "student"
  
  # Doctor login state
  doctor_logged_in <- reactiveVal(FALSE)
  
  # Student login state
  student_logged_in <- reactiveVal(FALSE)
  current_student <- reactiveVal(NULL)
  
  # Active portal (NULL = login page, "doctor" or "student")
  active_portal <- reactiveVal(NULL)
  
  # Handle toggle switch click
  observeEvent(TRUE, {
    runjs("
      document.getElementById('loginToggle').addEventListener('click', function() {
        var toggle = document.getElementById('loginToggle');
        var doctorCard = document.getElementById('doctorCard');
        var studentCard = document.getElementById('studentCard');
        
        if (toggle.classList.contains('doctor')) {
          toggle.classList.remove('doctor');
          toggle.classList.add('student');
          toggle.querySelector('.toggle-knob').textContent = '👨‍🎓';
          doctorCard.classList.add('hidden');
          studentCard.classList.remove('hidden');
        } else {
          toggle.classList.remove('student');
          toggle.classList.add('doctor');
          toggle.querySelector('.toggle-knob').textContent = '👨‍⚕️';
          doctorCard.classList.remove('hidden');
          studentCard.classList.add('hidden');
        }
      });
    ")
  }, once = TRUE)
  
  # Doctor login logic
  observeEvent(input$login_btn, {
    if (input$username == "Mohamed fathy" && input$password == "1234") {
      doctor_logged_in(TRUE)
      active_portal("doctor")
    } else {
      showNotification("Invalid username or password", type = "error")
    }
  })
  
  observeEvent(input$logout_btn, {
    doctor_logged_in(FALSE)
    active_portal(NULL)
  })
  
  # Student login logic
  observeEvent(input$student_login_btn, {
    if (input$student_username == "" || is.null(input$student_username)) {
      showNotification("Please enter a Student Name or ID", type = "error")
      return()
    }
    
    student_data <- load_student_data()
    
    student_match <- student_data %>%
      filter(Student_ID == input$student_username | 
               tolower(Student_Name) == tolower(input$student_username))
    
    if (nrow(student_match) > 0) {
      current_student(student_match[1, ])
      student_logged_in(TRUE)
      active_portal("student")
    } else {
      showNotification("Student not found. Please enter a valid Student ID or Name.", type = "error")
    }
  })
  
  observeEvent(input$student_logout_btn, {
    student_logged_in(FALSE)
    current_student(NULL)
    active_portal(NULL)
  })
  
  # Main UI router
  output$main_ui <- renderUI({
    portal <- active_portal()
    
    if (is.null(portal)) {
      ui_unified_login
    } else if (portal == "doctor" && doctor_logged_in()) {
      dashboard_ui
    } else if (portal == "student" && student_logged_in()) {
      student_dashboard_ui
    } else {
      ui_unified_login
    }
  })
  
  # ========== DOCTOR DASHBOARD LOGIC (from server.R) ==========
  
  load_data <- function() {
    CSV_PATH <- "students_dashboard_data.csv"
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
    read.csv(CSV_PATH, stringsAsFactors = FALSE)
  }
  
  data <- eventReactive(input$refresh_btn, {
    load_data()
  }, ignoreNULL = FALSE)
  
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
  
  output$raw_table <- renderDT({
    df <- data()
    
    datatable(
      df,
      options = list(pageLength = 20, scrollX = TRUE),
      class   = "table-dark table-bordered table-hover"
    )
  })
  
  # ========== STUDENT DASHBOARD LOGIC (from student Dashboard.R) ==========
  
  all_student_data <- reactive({
    input$student_refresh_btn
    load_student_data()
  })
  
  student_data_reactive <- reactive({
    req(current_student())
    current_student()
  })
  
  output$student_welcome <- renderText({
    req(student_data_reactive())
    paste("Welcome,", student_data_reactive()$Student_Name)
  })
  
  output$student_avg_box <- renderValueBox({
    req(student_data_reactive())
    avg <- student_data_reactive()$Average
    valueBox(paste0(avg, " / 100"), "Overall Average", icon = icon("calculator"), 
             color = if(avg >= 85) "green" else if(avg >= 70) "blue" else if(avg >= 60) "yellow" else "red")
  })
  
  output$student_grade_box <- renderValueBox({
    req(student_data_reactive())
    valueBox(student_data_reactive()$Grade, "Current Grade", icon = icon("award"), color = "purple")
  })
  
  output$student_total_box <- renderValueBox({
    req(student_data_reactive())
    valueBox(paste0(student_data_reactive()$Total, " / 500"), "Total Score", icon = icon("chart-line"), color = "blue")
  })
  
  output$student_attendance_box <- renderValueBox({
    req(student_data_reactive())
    att <- student_data_reactive()$Attendance_Percentage
    valueBox(paste0(att, "%"), "Attendance", icon = icon("calendar-check"),
             color = if(att >= 85) "green" else if(att >= 70) "yellow" else "red")
  })
  
  output$student_subject_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Engineering")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    colors <- ifelse(scores >= 85, "#4ade80", ifelse(scores >= 70, "#60a5fa", ifelse(scores >= 60, "#fbbf24", "#f87171")))
    plot_ly(x = subjects, y = scores, type = "bar", marker = list(color = colors)) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", yaxis = list(title = "Score", range = c(0, 100)))
  })
  
  output$student_subject_table <- renderDT({
    req(student_data_reactive())
    s <- student_data_reactive()
    df <- data.frame(
      Subject = c("Mathematics", "Programming", "Database", "Statistics", "Software Engineering"),
      Score = c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering),
      Status = ifelse(c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering) >= 60, "✅ Pass", "❌ Fail")
    )
    datatable(df, options = list(dom = 't'), rownames = FALSE)
  })
  
  output$student_grade_gauge <- renderPlotly({
    req(student_data_reactive())
    avg <- student_data_reactive()$Average
    plot_ly(type = "indicator", mode = "gauge+number", value = avg,
            gauge = list(axis = list(range = list(0, 100)), bar = list(color = if(avg >= 85) "#4ade80" else if(avg >= 70) "#60a5fa" else "#fbbf24"))) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)")
  })
  
  output$student_recommendations <- renderUI({
    req(student_data_reactive())
    s <- student_data_reactive()
    weak <- c()
    if(s$Math < 70) weak <- c(weak, "Mathematics")
    if(s$Programming < 70) weak <- c(weak, "Programming")
    if(s$Database < 70) weak <- c(weak, "Database")
    if(s$Statistics < 70) weak <- c(weak, "Statistics")
    if(s$Software_Engineering < 70) weak <- c(weak, "Software Engineering")
    
    if (length(weak) == 0) {
      tags$div(style = "color: #4ade80; font-size: 16px; font-weight: bold;", "🎉 Excellent performance in all subjects!")
    } else {
      tags$div(
        tags$p(style = "color: #fbbf24; font-weight: bold;", "📌 Areas for improvement:"),
        tags$ul(lapply(weak, function(w) tags$li(w)))
      )
    }
  })
  
  output$student_all_subjects_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Engineering")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    plot_ly(x = subjects, y = scores, type = "bar", marker = list(color = "#7c3aed")) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", yaxis = list(title = "Score", range = c(0, 100)))
  })
  
  output$student_radar_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Eng")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    plot_ly(type = 'scatterpolar', r = scores, theta = subjects, fill = 'toself', name = s$Student_Name) %>%
      layout(polar = list(radialaxis = list(visible = T, range = c(0, 100))), paper_bgcolor = "rgba(0,0,0,0)")
  })
  
  output$class_standing_info <- renderUI({
    req(student_data_reactive())
    all_students <- load_student_data()
    current_avg <- student_data_reactive()$Average
    rank <- sum(all_students$Average > current_avg) + 1
    total <- nrow(all_students)
    class_avg <- mean(all_students$Average, na.rm = TRUE)
    
    tags$div(
      tags$p(tags$strong("Your Rank:"), paste(rank, "out of", total)),
      tags$p(tags$strong("Class Average:"), round(class_avg, 1)),
      tags$p(tags$strong("Your Average:"), round(current_avg, 1)),
      tags$p(tags$strong("Difference:"), round(current_avg - class_avg, 1), if(current_avg > class_avg) tags$span("✅ Above", style = "color: #4ade80") else tags$span("❌ Below", style = "color: #f87171"))
    )
  })
  
  output$student_comparison_chart <- renderPlotly({
    req(student_data_reactive())
    all_students <- load_student_data()
    current_avg <- student_data_reactive()$Average
    class_avg <- mean(all_students$Average, na.rm = TRUE)
    
    plot_ly(x = c("You", "Class Average"), y = c(current_avg, class_avg), type = "bar",
            marker = list(color = c("#7c3aed", "#cbd5e1"))) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", yaxis = list(title = "Average Score", range = c(0, 100)))
  })
  
  output$top_performers_table <- renderDT({
    all_students <- load_student_data()
    top <- all_students %>% arrange(desc(Average)) %>% head(5) %>% select(Student_Name, Average, Grade)
    datatable(top, options = list(dom = 't'), rownames = FALSE)
  })
  
  output$score_distribution_chart <- renderPlotly({
    all_students <- load_student_data()
    plot_ly(all_students, x = ~Average, type = "histogram", nbinsx = 15, marker = list(color = "#38bdf8")) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", xaxis = list(title = "Score"), yaxis = list(title = "Count"))
  })
  
  output$full_rankings_table <- renderDT({
    all_students <- load_student_data() %>% arrange(desc(Average)) %>% mutate(Rank = row_number())
    datatable(all_students %>% select(Rank, Student_Name, Average, Grade, Status), options = list(pageLength = 20))
  })
}

shinyApp(ui = ui, server = server)
  
  # ========== DOCTOR DASHBOARD LOGIC (from server.R) ==========
  
  load_data <- function() {
    CSV_PATH <- "students_dashboard_data.csv"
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
    read.csv(CSV_PATH, stringsAsFactors = FALSE)
  }
  
  data <- eventReactive(input$refresh_btn, {
    load_data()
  }, ignoreNULL = FALSE)
  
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
  
  output$raw_table <- renderDT({
    df <- data()
    
    datatable(
      df,
      options = list(pageLength = 20, scrollX = TRUE),
      class   = "table-dark table-bordered table-hover"
    )
  })
  
  # ========== STUDENT DASHBOARD LOGIC (from student Dashboard.R) ==========
  
  all_student_data <- reactive({
    input$student_refresh_btn
    load_student_data()
  })
  
  student_data_reactive <- reactive({
    req(current_student())
    current_student()
  })
  
  output$student_welcome <- renderText({
    req(student_data_reactive())
    paste("Welcome,", student_data_reactive()$Student_Name)
  })
  
  output$student_avg_box <- renderValueBox({
    req(student_data_reactive())
    avg <- student_data_reactive()$Average
    valueBox(paste0(avg, " / 100"), "Overall Average", icon = icon("calculator"), 
             color = if(avg >= 85) "green" else if(avg >= 70) "blue" else if(avg >= 60) "yellow" else "red")
  })
  
  output$student_grade_box <- renderValueBox({
    req(student_data_reactive())
    valueBox(student_data_reactive()$Grade, "Current Grade", icon = icon("award"), color = "purple")
  })
  
  output$student_total_box <- renderValueBox({
    req(student_data_reactive())
    valueBox(paste0(student_data_reactive()$Total, " / 500"), "Total Score", icon = icon("chart-line"), color = "blue")
  })
  
  output$student_attendance_box <- renderValueBox({
    req(student_data_reactive())
    att <- student_data_reactive()$Attendance_Percentage
    valueBox(paste0(att, "%"), "Attendance", icon = icon("calendar-check"),
             color = if(att >= 85) "green" else if(att >= 70) "yellow" else "red")
  })
  
  output$student_subject_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Engineering")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    colors <- ifelse(scores >= 85, "#4ade80", ifelse(scores >= 70, "#60a5fa", ifelse(scores >= 60, "#fbbf24", "#f87171")))
    plot_ly(x = subjects, y = scores, type = "bar", marker = list(color = colors)) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", yaxis = list(title = "Score", range = c(0, 100)))
  })
  
  output$student_subject_table <- renderDT({
    req(student_data_reactive())
    s <- student_data_reactive()
    df <- data.frame(
      Subject = c("Mathematics", "Programming", "Database", "Statistics", "Software Engineering"),
      Score = c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering),
      Status = ifelse(c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering) >= 60, "✅ Pass", "❌ Fail")
    )
    datatable(df, options = list(dom = 't'), rownames = FALSE)
  })
  
  output$student_grade_gauge <- renderPlotly({
    req(student_data_reactive())
    avg <- student_data_reactive()$Average
    plot_ly(type = "indicator", mode = "gauge+number", value = avg,
            gauge = list(axis = list(range = list(0, 100)), bar = list(color = if(avg >= 85) "#4ade80" else if(avg >= 70) "#60a5fa" else "#fbbf24"))) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)")
  })
  
  output$student_recommendations <- renderUI({
    req(student_data_reactive())
    s <- student_data_reactive()
    weak <- c()
    if(s$Math < 70) weak <- c(weak, "Mathematics")
    if(s$Programming < 70) weak <- c(weak, "Programming")
    if(s$Database < 70) weak <- c(weak, "Database")
    if(s$Statistics < 70) weak <- c(weak, "Statistics")
    if(s$Software_Engineering < 70) weak <- c(weak, "Software Engineering")
    
    if (length(weak) == 0) {
      tags$div(style = "color: #4ade80; font-size: 16px; font-weight: bold;", "🎉 Excellent performance in all subjects!")
    } else {
      tags$div(
        tags$p(style = "color: #fbbf24; font-weight: bold;", "📌 Areas for improvement:"),
        tags$ul(lapply(weak, function(w) tags$li(w)))
      )
    }
  })
  
  output$student_all_subjects_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Engineering")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    plot_ly(x = subjects, y = scores, type = "bar", marker = list(color = "#7c3aed")) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", yaxis = list(title = "Score", range = c(0, 100)))
  })
  
  output$student_radar_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Eng")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    plot_ly(type = 'scatterpolar', r = scores, theta = subjects, fill = 'toself', name = s$Student_Name) %>%
      layout(polar = list(radialaxis = list(visible = T, range = c(0, 100))), paper_bgcolor = "rgba(0,0,0,0)")
  })
  
  output$class_standing_info <- renderUI({
    req(student_data_reactive())
    all_students <- load_student_data()
    current_avg <- student_data_reactive()$Average
    rank <- sum(all_students$Average > current_avg) + 1
    total <- nrow(all_students)
    class_avg <- mean(all_students$Average, na.rm = TRUE)
    
    tags$div(
      tags$p(tags$strong("Your Rank:"), paste(rank, "out of", total)),
      tags$p(tags$strong("Class Average:"), round(class_avg, 1)),
      tags$p(tags$strong("Your Average:"), round(current_avg, 1)),
      tags$p(tags$strong("Difference:"), round(current_avg - class_avg, 1), if(current_avg > class_avg) tags$span("✅ Above", style = "color: #4ade80") else tags$span("❌ Below", style = "color: #f87171"))
    )
  })
  
  output$student_comparison_chart <- renderPlotly({
    req(student_data_reactive())
    all_students <- load_student_data()
    current_avg <- student_data_reactive()$Average
    class_avg <- mean(all_students$Average, na.rm = TRUE)
    
    plot_ly(x = c("You", "Class Average"), y = c(current_avg, class_avg), type = "bar",
            marker = list(color = c("#7c3aed", "#cbd5e1"))) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", yaxis = list(title = "Average Score", range = c(0, 100)))
  })
  
  output$top_performers_table <- renderDT({
    all_students <- load_student_data()
    top <- all_students %>% arrange(desc(Average)) %>% head(5) %>% select(Student_Name, Average, Grade)
    datatable(top, options = list(dom = 't'), rownames = FALSE)
  })
  
  output$score_distribution_chart <- renderPlotly({
    all_students <- load_student_data()
    plot_ly(all_students, x = ~Average, type = "histogram", nbinsx = 15, marker = list(color = "#38bdf8")) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(15,23,42,0.4)", xaxis = list(title = "Score"), yaxis = list(title = "Count"))
  })
  
  output$full_rankings_table <- renderDT({
    all_students <- load_student_data() %>% arrange(desc(Average)) %>% mutate(Rank = row_number())
    datatable(all_students %>% select(Rank, Student_Name, Average, Grade, Status), options = list(pageLength = 20))
  })

shinyApp(ui = ui, server = server)
