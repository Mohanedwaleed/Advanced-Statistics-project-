library(shiny)
library(shinydashboard)
library(plotly)
library(DT)

dashboard_ui <- dashboardPage(
  skin = "black",
  
  dashboardHeader(
    title = span("AI Vision", style = "font-weight:900; letter-spacing:0.5px;")
  ),
  
  dashboardSidebar(
    div(class = "brand-panel",
        div(class = "brand-icon", icon("eye")),
        div(class = "brand-title", "AI Vision Dashboard"),
        div(class = "brand-subtitle", "Student Analytics Portal")
    ),
    
    sidebarMenu(
      menuItem("Live Overview",  tabName = "overview",     icon = icon("chart-line")),
      menuItem("Grades",         tabName = "grades",       icon = icon("graduation-cap")),
      menuItem("Performance",    tabName = "performance",  icon = icon("chart-bar")),
      menuItem("Raw Log",        tabName = "rawlog",       icon = icon("database"))
    ),
    
    div(
      style = "padding: 15px; display: flex; justify-content: center;",
      actionButton(
        "refresh_btn",
        "Force Refresh",
        icon  = icon("rotate"),
        class = "refresh-button",
        style = "width:85%;"
      )
    ),
    
    div(class = "sidebar-footer",
        div(class = "live-dot"),
        span("Manual refresh mode"),
        br(), br(),
        actionButton(
          "logout_btn",
          "Logout",
          icon  = icon("right-from-bracket"),
          class = "logout-button"
        )
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        body, .content-wrapper, .right-side {
          background:
            radial-gradient(circle at 15% 10%, rgba(37,99,235,0.30), transparent 30%),
            radial-gradient(circle at 85% 0%, rgba(147,51,234,0.28), transparent 32%),
            linear-gradient(135deg, #020617 0%, #0f172a 45%, #111827 100%);
          color: #e5e7eb;
          font-family: 'Segoe UI', Arial, sans-serif;
        }

        .main-header .logo,
        .main-header .navbar {
          background: rgba(2,6,23,0.98) !important;
          border-bottom: 1px solid rgba(255,255,255,0.08);
        }

        .main-sidebar {
          background: rgba(2,6,23,0.98) !important;
          border-right: 1px solid rgba(255,255,255,0.08);
          box-shadow: 10px 0 35px rgba(0,0,0,0.40);
        }

        .brand-panel {
          padding: 26px 18px 18px 18px;
          text-align: center;
        }

        .brand-icon {
          width: 64px;
          height: 64px;
          margin: auto;
          border-radius: 22px;
          background: linear-gradient(135deg, #2563eb, #7c3aed);
          color: white;
          display: flex;
          align-items: center;
          justify-content: center;
          font-size: 26px;
          box-shadow: 0 16px 35px rgba(37,99,235,0.45);
        }

        .brand-title {
          margin-top: 14px;
          font-size: 17px;
          font-weight: 900;
          color: white;
        }

        .brand-subtitle {
          font-size: 12px;
          color: #94a3b8;
          margin-top: 5px;
        }

        .sidebar-menu > li > a {
          color: #cbd5e1 !important;
          font-weight: 700;
          margin: 8px 13px;
          border-radius: 18px;
          padding: 14px 16px;
        }

        .sidebar-menu > li.active > a,
        .sidebar-menu > li:hover > a {
          background: linear-gradient(90deg, #2563eb, #7c3aed) !important;
          color: white !important;
          border-left: none !important;
          box-shadow: 0 12px 24px rgba(37,99,235,0.32);
        }

        .sidebar-footer {
          position: absolute;
          bottom: 24px;
          width: 100%;
          text-align: center;
          color: #94a3b8;
          font-size: 12px;
          padding: 12px;
        }

        .live-dot {
          width: 10px;
          height: 10px;
          background: #22c55e;
          display: inline-block;
          border-radius: 50%;
          box-shadow: 0 0 16px #22c55e;
          margin-right: 7px;
        }

        .refresh-button {
          background: linear-gradient(90deg, #2563eb, #7c3aed) !important;
          color: white !important;
          border: none !important;
          border-radius: 999px !important;
          padding: 11px 24px !important;
          font-weight: 900;
          box-shadow: 0 12px 28px rgba(37,99,235,0.38);
        }

        .logout-button {
          width: 85%;
          background: linear-gradient(90deg, #dc2626, #991b1b) !important;
          color: white !important;
          border: none !important;
          border-radius: 999px !important;
          padding: 11px 24px !important;
          font-weight: 900;
          box-shadow: 0 12px 28px rgba(220,38,38,0.30);
        }

        .content-wrapper {
          padding: 22px;
        }

        .hero-card {
          background:
            linear-gradient(135deg, rgba(37,99,235,0.25), rgba(124,58,237,0.22)),
            rgba(15,23,42,0.82);
          border: 1px solid rgba(255,255,255,0.12);
          border-radius: 30px;
          padding: 30px;
          margin-bottom: 24px;
          box-shadow: 0 28px 70px rgba(0,0,0,0.42);
          backdrop-filter: blur(16px);
        }

        .hero-top {
          display: flex;
          justify-content: space-between;
          align-items: center;
          gap: 15px;
        }

        .hero-title {
          font-size: 32px;
          font-weight: 900;
          color: white;
          margin-bottom: 8px;
        }

        .hero-subtitle {
          color: #cbd5e1;
          font-size: 14px;
          line-height: 1.7;
        }

        .status-badge {
          background: rgba(34,197,94,0.16);
          color: #86efac;
          border: 1px solid rgba(34,197,94,0.40);
          padding: 10px 18px;
          border-radius: 999px;
          font-weight: 800;
          white-space: nowrap;
        }

        .box {
          background: rgba(15,23,42,0.86);
          border-radius: 26px;
          border: 1px solid rgba(255,255,255,0.10);
          box-shadow: 0 20px 50px rgba(0,0,0,0.36);
          border-top: none !important;
          overflow: hidden;
          backdrop-filter: blur(14px);
        }

        .box-header {
          color: white;
          background: rgba(255,255,255,0.04);
          border-bottom: 1px solid rgba(255,255,255,0.08);
          padding: 16px 20px;
        }

        .box-title {
          font-weight: 900;
          font-size: 16px;
        }

        .box-body {
          color: #e5e7eb;
          padding: 20px;
        }

        .small-box {
          border-radius: 26px;
          box-shadow: 0 20px 45px rgba(0,0,0,0.36);
          overflow: hidden;
          border: 1px solid rgba(255,255,255,0.12);
        }

        .small-box h3 {
          font-weight: 900;
          font-size: 32px;
        }

        .small-box p {
          font-weight: 800;
        }

        .small-box .icon {
          opacity: 0.24;
        }

        #summary_table table,
        #summary_table .table {
          width: 100%;
          color: #e5e7eb !important;
          background: transparent !important;
          border-collapse: collapse;
        }

        #summary_table th {
          background: linear-gradient(90deg, #1d4ed8, #7c3aed) !important;
          color: white !important;
          font-weight: 900 !important;
          padding: 14px !important;
          border: 1px solid rgba(255,255,255,0.22) !important;
        }

        #summary_table td {
          background: rgba(15,23,42,0.88) !important;
          color: #e5e7eb !important;
          font-weight: 700 !important;
          padding: 14px !important;
          border: 1px solid rgba(255,255,255,0.18) !important;
        }

        #summary_table tr:nth-child(even) td {
          background: rgba(30,41,59,0.90) !important;
        }

        .dataTables_wrapper {
          color: #e5e7eb;
        }

        .dataTables_wrapper input,
        .dataTables_wrapper select {
          color: #111827;
          border-radius: 10px;
          border: none;
          padding: 6px 8px;
        }

        .dataTables_wrapper .dataTables_paginate .paginate_button {
          color: white !important;
          border-radius: 8px;
        }

        .dataTables_wrapper .dataTables_paginate .paginate_button.current {
          background: linear-gradient(90deg, #2563eb, #7c3aed) !important;
          color: white !important;
          border: none !important;
        }
      "))
    ),
    
    tabItems(
      
      # ── Overview ────────────────────────────────────────────────────────────
      tabItem(
        tabName = "overview",
        
        div(class = "hero-card",
            div(class = "hero-top",
                div(
                  div(class = "hero-title", "Student Analytics Overview"),
                  div(class = "hero-subtitle",
                      "A premium analytics dashboard for student performance, grade distribution, attendance tracking, and subject insights.")
                ),
                div(class = "status-badge", icon("circle-check"), " System Live")
            )
        ),
        
        fluidRow(
          valueBoxOutput("total_students_box", width = 3),
          valueBoxOutput("avg_score_box",      width = 3),
          valueBoxOutput("top_grade_box",      width = 3),
          valueBoxOutput("attendance_box",     width = 3)
        ),
        
        fluidRow(
          box(title = tagList(icon("chart-bar"), " Average Score by Subject"),
              width = 8, solidHeader = FALSE,
              plotlyOutput("subject_avg_chart", height = 330)),
          
          box(title = tagList(icon("clipboard-list"), " Session Summary"),
              width = 4, solidHeader = FALSE,
              tableOutput("summary_table"))
        )
      ),
      
      # ── Grades ──────────────────────────────────────────────────────────────
      tabItem(
        tabName = "grades",
        
        div(class = "hero-card",
            div(class = "hero-top",
                div(
                  div(class = "hero-title", "Grade Intelligence"),
                  div(class = "hero-subtitle",
                      "Analyze grade distributions, attendance correlation, and score spread across student cohorts.")
                ),
                div(class = "status-badge", icon("graduation-cap"), " Grade AI")
            )
        ),
        
        fluidRow(
          box(title = tagList(icon("chart-pie"), " Grade Distribution"),
              width = 6, solidHeader = FALSE,
              plotlyOutput("grade_pie", height = 380)),
          
          box(title = tagList(icon("arrows-to-dot"), " Average Score vs Attendance"),
              width = 6, solidHeader = FALSE,
              plotlyOutput("avg_attendance_scatter", height = 380))
        ),
        
        fluidRow(
          box(title = tagList(icon("signal"), " Score Distribution by Grade"),
              width = 12, solidHeader = FALSE,
              plotlyOutput("grade_score_box", height = 350))
        )
      ),
      
      # ── Performance ─────────────────────────────────────────────────────────
      tabItem(
        tabName = "performance",
        
        div(class = "hero-card",
            div(class = "hero-top",
                div(
                  div(class = "hero-title", "Subject Performance"),
                  div(class = "hero-subtitle",
                      "Monitor subject averages, score distributions, and overall class performance in real time.")
                ),
                div(class = "status-badge", icon("chart-bar"), " Performance AI")
            )
        ),
        
        fluidRow(
          box(title = tagList(icon("ranking-star"), " Subject Average Scores"),
              width = 6, solidHeader = FALSE,
              plotlyOutput("subject_bar", height = 380)),
          
          box(title = tagList(icon("chart-column"), " Average Score Distribution"),
              width = 6, solidHeader = FALSE,
              plotlyOutput("avg_hist", height = 380))
        )
      ),
      
      # ── Raw Log ─────────────────────────────────────────────────────────────
      tabItem(
        tabName = "rawlog",
        
        div(class = "hero-card",
            div(class = "hero-top",
                div(
                  div(class = "hero-title", "Student Records"),
                  div(class = "hero-subtitle",
                      "View the full student dataset with scores, grades, attendance, and status.")
                ),
                div(class = "status-badge", icon("database"), " Live Data")
            )
        ),
        
        fluidRow(
          box(title = tagList(icon("table"), " All Student Records"),
              width = 12, solidHeader = FALSE,
              DTOutput("raw_table"))
        )
      )
    )
  )
)

