# app_student.R
library(shiny)
library(shinydashboard)
library(dplyr)
library(plotly)
library(DT)

# Load student data
STUDENT_CSV_PATH <- "students_dashboard_data.csv"

load_student_data <- function() {
  if (!file.exists(STUDENT_CSV_PATH)) {
    return(data.frame(
      Student_ID = character(),
      Student_Name = character(),
      Math = numeric(),
      Programming = numeric(),
      Database = numeric(),
      Statistics = numeric(),
      Software_Engineering = numeric(),
      Total = numeric(),
      Average = numeric(),
      Grade = character(),
      Attendance_Percentage = numeric(),
      Status = character(),
      stringsAsFactors = FALSE
    ))
  }
  
  df <- read.csv(STUDENT_CSV_PATH, stringsAsFactors = FALSE)
  df
}

# Student Login UI
ui_student_login <- fluidPage(
  tags$head(
    tags$style(HTML("
      body {
        margin: 0;
        min-height: 100vh;
        background: linear-gradient(135deg, #020617 0%, #0f172a 45%, #1e1b4b 100%);
        font-family: 'Segoe UI', Arial, sans-serif;
      }
      .login-wrapper {
        min-height: 100vh;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 30px;
      }
      .login-container {
        width: 950px;
        min-height: 560px;
        display: grid;
        grid-template-columns: 1.1fr 0.9fr;
        background: rgba(15, 23, 42, 0.92);
        border: 1px solid rgba(255,255,255,0.12);
        border-radius: 28px;
        overflow: hidden;
        box-shadow: 0 30px 90px rgba(0,0,0,0.45);
      }
      .login-left {
        padding: 55px;
        background: radial-gradient(circle at top left, rgba(6,182,212,0.28), transparent 35%),
                    radial-gradient(circle at bottom right, rgba(124,58,237,0.28), transparent 35%);
        color: white;
      }
      .brand-badge {
        display: inline-block;
        background: rgba(255,255,255,0.10);
        border: 1px solid rgba(255,255,255,0.14);
        padding: 8px 14px;
        border-radius: 999px;
        font-size: 13px;
        font-weight: 700;
        margin-bottom: 35px;
      }
      .login-main-title {
        font-size: 42px;
        font-weight: 900;
        line-height: 1.15;
        margin-bottom: 18px;
      }
      .login-main-text {
        color: #cbd5e1;
        font-size: 16px;
        line-height: 1.8;
        max-width: 430px;
      }
      .feature-list {
        margin-top: 38px;
      }
      .feature-item {
        display: flex;
        align-items: center;
        gap: 12px;
        margin-bottom: 16px;
        color: #e5e7eb;
        font-size: 15px;
      }
      .feature-icon {
        width: 34px;
        height: 34px;
        border-radius: 10px;
        background: linear-gradient(135deg, #7c3aed, #06b6d4);
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: 900;
      }
      .login-right {
        padding: 55px 45px;
        background: rgba(2, 6, 23, 0.55);
        color: white;
        display: flex;
        flex-direction: column;
        justify-content: center;
      }
      .form-title {
        font-size: 30px;
        font-weight: 850;
        margin-bottom: 8px;
      }
      .form-subtitle {
        color: #94a3b8;
        font-size: 14px;
        margin-bottom: 30px;
      }
      label {
        color: #e5e7eb;
        font-weight: 650;
        margin-bottom: 7px;
      }
      .form-control {
        height: 48px;
        background: rgba(255,255,255,0.07) !important;
        color: white !important;
        border: 1px solid rgba(255,255,255,0.15) !important;
        border-radius: 14px !important;
        box-shadow: none !important;
      }
      .form-control:focus {
        border-color: #06b6d4 !important;
        box-shadow: 0 0 0 3px rgba(6,182,212,0.18) !important;
      }
      .login-btn {
        width: 100%;
        height: 48px;
        background: linear-gradient(90deg, #7c3aed, #06b6d4);
        color: white;
        border: none;
        border-radius: 14px;
        font-weight: 850;
        font-size: 15px;
        margin-top: 12px;
        box-shadow: 0 12px 28px rgba(6,182,212,0.20);
      }
      .secure-note {
        margin-top: 22px;
        color: #94a3b8;
        font-size: 12px;
        text-align: center;
      }
    "))
  ),
  div(
    class = "login-wrapper",
    div(
      class = "login-container",
      div(
        class = "login-left",
        div(class = "brand-badge", "Student Academic Portal"),
        div(class = "login-main-title", "Your Academic Dashboard"),
        div(
          class = "login-main-text",
          "Access your personal academic performance, track your progress across all subjects."
        ),
        div(
          class = "feature-list",
          div(class = "feature-item", div(class = "feature-icon", "📊"), "Real-time grade tracking"),
          div(class = "feature-item", div(class = "feature-icon", "📈"), "Performance analytics"),
          div(class = "feature-item", div(class = "feature-icon", "🎯"), "Personal progress monitoring")
        )
      ),
      div(
        class = "login-right",
        div(class = "form-title", "Student Login"),
        div(class = "form-subtitle", "Enter your name or Student ID"),
        textInput("student_username", "Student Name or ID", placeholder = "e.g., Rawan Atef or STU2026001"),
        actionButton("student_login_btn", "Access Dashboard", icon = icon("graduation-cap"), class = "login-btn"),
        div(class = "secure-note", "🔒 No password required • Just enter your name or student ID")
      )
    )
  )
)

# Student Dashboard UI
student_dashboard_ui <- dashboardPage(
  skin = "black",
  dashboardHeader(title = span("Student Portal", style = "font-weight:900;")),
  dashboardSidebar(
    div(class = "brand-panel",
        div(class = "brand-icon", icon("user-graduate")),
        div(class = "brand-title", "Student Dashboard"),
        div(class = "brand-subtitle", "Academic Performance Tracker")
    ),
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("chart-line")),
      menuItem("Subject Performance", tabName = "subjects", icon = icon("chart-simple")),
      menuItem("Comparative Analysis", tabName = "compare", icon = icon("chart-bar")),
      menuItem("Class Rankings", tabName = "rankings", icon = icon("trophy"))
    ),
    div(style = "padding: 15px; display: flex; justify-content: center;",
        actionButton("student_refresh_btn", "Refresh Data", icon = icon("rotate"), class = "refresh-button", style = "width:85%;")),
    div(class = "sidebar-footer",
        div(class = "live-dot"), span("Live academic data"), br(), br(),
        actionButton("student_logout_btn", "Logout", icon = icon("right-from-bracket"), class = "logout-button"))
  ),
  dashboardBody(
    tags$head(
      tags$style(HTML("
        body, .content-wrapper, .right-side {
          background: radial-gradient(circle at 15% 10%, rgba(6,182,212,0.20), transparent 30%),
                      radial-gradient(circle at 85% 0%, rgba(124,58,237,0.18), transparent 32%),
                      linear-gradient(135deg, #020617 0%, #0f172a 45%, #111827 100%);
          color: #e5e7eb;
        }
        .main-header .logo, .main-header .navbar { background: rgba(2,6,23,0.98) !important; border-bottom: 1px solid rgba(255,255,255,0.08); }
        .main-sidebar { background: rgba(2,6,23,0.98) !important; border-right: 1px solid rgba(255,255,255,0.08); }
        .brand-panel { padding: 26px 18px 18px 18px; text-align: center; }
        .brand-icon { width: 64px; height: 64px; margin: auto; border-radius: 22px; background: linear-gradient(135deg, #06b6d4, #7c3aed); color: white; display: flex; align-items: center; justify-content: center; font-size: 26px; }
        .brand-title { margin-top: 14px; font-size: 17px; font-weight: 900; color: white; }
        .brand-subtitle { font-size: 12px; color: #94a3b8; }
        .sidebar-menu > li > a { color: #cbd5e1 !important; font-weight: 700; margin: 8px 13px; border-radius: 18px; padding: 14px 16px; }
        .sidebar-menu > li.active > a, .sidebar-menu > li:hover > a { background: linear-gradient(90deg, #06b6d4, #7c3aed) !important; color: white !important; }
        .sidebar-footer { position: absolute; bottom: 24px; width: 100%; text-align: center; color: #94a3b8; font-size: 12px; }
        .live-dot { width: 10px; height: 10px; background: #22c55e; display: inline-block; border-radius: 50%; margin-right: 7px; }
        .refresh-button { background: linear-gradient(90deg, #06b6d4, #7c3aed) !important; color: white !important; border: none !important; border-radius: 999px !important; }
        .logout-button { width: 85%; background: linear-gradient(90deg, #dc2626, #991b1b) !important; color: white !important; border: none !important; border-radius: 999px !important; }
        .content-wrapper { padding: 22px; }
        .hero-card { background: linear-gradient(135deg, rgba(6,182,212,0.25), rgba(124,58,237,0.22)), rgba(15,23,42,0.82); border: 1px solid rgba(255,255,255,0.12); border-radius: 30px; padding: 30px; margin-bottom: 24px; }
        .hero-title { font-size: 32px; font-weight: 900; }
        .status-badge { background: rgba(6,182,212,0.16); color: #67e8f9; border: 1px solid rgba(6,182,212,0.40); padding: 10px 18px; border-radius: 999px; }
        .box { background: rgba(15,23,42,0.86); border-radius: 26px; border: 1px solid rgba(255,255,255,0.10); }
      "))
    ),
    tabItems(
      tabItem(tabName = "overview",
              div(class = "hero-card",
                  div(class = "hero-top", div(div(class = "hero-title", textOutput("student_welcome")), div(class = "hero-subtitle", "Your personalized academic dashboard")), div(class = "status-badge", " Active Student"))
              ),
              fluidRow(
                valueBoxOutput("student_avg_box", width = 3),
                valueBoxOutput("student_grade_box", width = 3),
                valueBoxOutput("student_total_box", width = 3),
                valueBoxOutput("student_attendance_box", width = 3)
              ),
              fluidRow(
                box(title = tagList(icon("chart-line"), " Subject Performance"), width = 7, plotlyOutput("student_subject_chart", height = 400)),
                box(title = tagList(icon("clipboard-list"), " Subject Details"), width = 5, DTOutput("student_subject_table"))
              ),
              fluidRow(
                box(title = tagList(icon("chart-pie"), " Performance Gauge"), width = 6, plotlyOutput("student_grade_gauge", height = 300)),
                box(title = tagList(icon("info-circle"), " Recommendations"), width = 6, uiOutput("student_recommendations"))
              )
      ),
      tabItem(tabName = "subjects",
              div(class = "hero-card", div(div(class = "hero-title", "Detailed Subject Analysis"), div(class = "hero-subtitle", "In-depth breakdown of your performance")), div(class = "status-badge", " Analytics")),
              fluidRow(box(title = "All Subject Scores", width = 12, plotlyOutput("student_all_subjects_chart", height = 450))),
              fluidRow(box(title = "Performance Radar Chart", width = 12, plotlyOutput("student_radar_chart", height = 500)))
      ),
      tabItem(tabName = "compare",
              div(class = "hero-card", div(div(class = "hero-title", "Class Comparative Analysis"), div(class = "hero-subtitle", "See how you perform compared to others")), div(class = "status-badge", " Comparison")),
              fluidRow(box(title = "Your Class Standing", width = 12, uiOutput("class_standing_info"))),
              fluidRow(box(title = "Comparison with Class Average", width = 12, plotlyOutput("student_comparison_chart", height = 450)))
      ),
      tabItem(tabName = "rankings",
              div(class = "hero-card", div(div(class = "hero-title", "Class Rankings"), div(class = "hero-subtitle", "Complete class ranking")), div(class = "status-badge", " Rankings")),
              fluidRow(
                box(title = "Top Performers", width = 6, DTOutput("top_performers_table")),
                box(title = "Score Distribution", width = 6, plotlyOutput("score_distribution_chart", height = 400))
              ),
              fluidRow(box(title = "Complete Rankings", width = 12, DTOutput("full_rankings_table")))
      )
    )
  )
)

# Server
server <- function(input, output, session) {
  
  student_logged_in <- reactiveVal(FALSE)
  current_student <- reactiveVal(NULL)
  
  # Student login - NO PASSWORD NEEDED
  observeEvent(input$student_login_btn, {
    student_data <- load_student_data()
    
    student_match <- student_data %>%
      filter(Student_ID == input$student_username | 
               tolower(Student_Name) == tolower(input$student_username))
    
    if (nrow(student_match) > 0) {
      current_student(student_match[1, ])
      student_logged_in(TRUE)
    } else {
      showNotification("Student not found. Please enter a valid Student ID or Name.", type = "error")
    }
  })
  
  observeEvent(input$student_logout_btn, {
    student_logged_in(FALSE)
    current_student(NULL)
  })
  
  output$app_ui <- renderUI({
    if (!student_logged_in()) {
      ui_student_login
    } else {
      student_dashboard_ui
    }
  })
  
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
    
    if(length(weak) > 0) {
      div(h4("Areas for Improvement:"), tags$ul(lapply(weak, function(x) tags$li(x))))
    } else {
      div(h4("Excellent Performance!"), p("Keep up the great work!"))
    }
  })
  
  output$student_all_subjects_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Engineering")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    plot_ly(x = subjects, y = scores, type = "scatter", mode = "lines+markers", line = list(color = "#06b6d4", width = 3)) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", yaxis = list(range = c(0, 100)))
  })
  
  output$student_radar_chart <- renderPlotly({
    req(student_data_reactive())
    s <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Engineering")
    scores <- c(s$Math, s$Programming, s$Database, s$Statistics, s$Software_Engineering)
    plot_ly(type = 'scatterpolar', r = scores, theta = subjects, fill = 'toself', line = list(color = '#06b6d4')) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", polar = list(radialaxis = list(range = c(0, 100))))
  })
  
  output$class_standing_info <- renderUI({
    req(student_data_reactive())
    all_data <- all_student_data()
    student <- student_data_reactive()
    all_data <- all_data %>% mutate(Rank = rank(desc(Total), ties.method = "min"))
    student_rank <- all_data %>% filter(Student_ID == student$Student_ID) %>% pull(Rank)
    total_students <- nrow(all_data)
    div(h3(paste("Your Rank:", student_rank, "out of", total_students)),
        p(paste("Percentile:", round((1 - student_rank/total_students) * 100, 1), "%")))
  })
  
  output$student_comparison_chart <- renderPlotly({
    req(student_data_reactive())
    all_data <- all_student_data()
    student <- student_data_reactive()
    subjects <- c("Math", "Programming", "Database", "Statistics", "Software Engineering")
    student_scores <- c(student$Math, student$Programming, student$Database, student$Statistics, student$Software_Engineering)
    class_avg <- c(mean(all_data$Math), mean(all_data$Programming), mean(all_data$Database), mean(all_data$Statistics), mean(all_data$Software_Engineering))
    plot_ly() %>%
      add_trace(x = subjects, y = student_scores, name = "Your Score", type = "bar", marker = list(color = "#06b6d4")) %>%
      add_trace(x = subjects, y = class_avg, name = "Class Average", type = "bar", marker = list(color = "#7c3aed", opacity = 0.7)) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", barmode = 'group', yaxis = list(range = c(0, 100)))
  })
  
  output$top_performers_table <- renderDT({
    all_student_data() %>% arrange(desc(Total)) %>% head(10) %>% select(Student_Name, Total, Average, Grade) %>%
      datatable(options = list(dom = 't'), rownames = FALSE)
  })
  
  output$score_distribution_chart <- renderPlotly({
    plot_ly(x = all_student_data()$Total, type = "histogram", nbinsx = 15, marker = list(color = "#06b6d4")) %>%
      layout(paper_bgcolor = "rgba(0,0,0,0)", xaxis = list(title = "Total Score"))
  })
  
  output$full_rankings_table <- renderDT({
    all_student_data() %>% mutate(Rank = rank(desc(Total), ties.method = "min")) %>% 
      arrange(Rank) %>% select(Rank, Student_ID, Student_Name, Total, Average, Grade, Status) %>%
      datatable(options = list(pageLength = 15, scrollX = TRUE))
  })
}

# Run the app
ui <- fluidPage(
  uiOutput("app_ui")
)

shinyApp(ui = ui, server = server)

