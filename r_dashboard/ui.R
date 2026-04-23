library(shiny)
library(shinydashboard)
library(plotly)
library(DT)

ui <- dashboardPage(
  skin = "black",
  
  dashboardHeader(
    title = "AI Vision Dashboard",
    titleWidth = 280
  ),
  
  dashboardSidebar(
    width = 280,
    
    div(
      style = "padding:20px 18px 10px 18px;",
      tags$div(
        "AI VISION",
        style = "color:white; font-size:24px; font-weight:800; letter-spacing:1px;"
      ),
      tags$div(
        "Real-time analytics and monitoring",
        style = "color:#9ca3af; font-size:13px; margin-top:6px;"
      )
    ),
    
    sidebarMenu(
      id = "tabs",
      menuItem("Live Overview", tabName = "overview", icon = icon("dashboard")),
      menuItem("Emotions", tabName = "emotions", icon = icon("smile-o")),
      menuItem("Sign Language", tabName = "signs", icon = icon("hand-o-up")),
      menuItem("Raw Log", tabName = "rawlog", icon = icon("table"))
    ),
    
    div(
      style = "padding:18px;",
      div(
        style = "
          background: rgba(255,255,255,0.05);
          border: 1px solid rgba(255,255,255,0.07);
          border-radius: 14px;
          padding: 12px;
          color: #d1d5db;
          font-size: 13px;
          margin-bottom: 14px;
        ",
        icon("refresh"), " Auto-refresh every 3 seconds"
      ),
      
      div(
        style = "text-align: center;",
        
        actionButton(
          "refresh_btn",
          "Force Refresh",
          icon = icon("refresh"),
          width = "80%",
          style = "
      background: linear-gradient(90deg, #7c3aed, #06b6d4);
      color: white;
      border: none;
      border-radius: 12px;
      padding: 10px;
      font-weight: 700;
      margin: auto;
      display: block;
    "
        )
      )
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        body {
          font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
          background: linear-gradient(135deg, #0b1020 0%, #111827 45%, #0f172a 100%);
        }

        .content-wrapper, .right-side {
          background: transparent !important;
        }

        .main-header .logo {
          background: linear-gradient(90deg, #7c3aed, #06b6d4) !important;
          color: white !important;
          border-bottom: none !important;
          font-weight: 800;
          box-shadow: 0 4px 16px rgba(0,0,0,0.18);
        }

        .main-header .navbar {
          background: rgba(10, 15, 28, 0.96) !important;
          border-bottom: 1px solid rgba(255,255,255,0.06);
        }

        .main-sidebar {
          background: rgba(8, 12, 24, 0.98) !important;
          border-right: 1px solid rgba(255,255,255,0.05);
        }

        .sidebar-menu > li > a {
          margin: 6px 12px;
          border-radius: 12px;
          padding: 12px 14px;
          color: #d1d5db !important;
          font-size: 14px;
          font-weight: 600;
          transition: 0.25s ease;
        }

        .sidebar-menu > li > a:hover {
          background: rgba(124,58,237,0.15) !important;
          color: white !important;
        }

        .sidebar-menu > li.active > a {
          background: linear-gradient(90deg, rgba(124,58,237,0.95), rgba(6,182,212,0.95)) !important;
          color: white !important;
          border-left-color: transparent !important;
          box-shadow: 0 8px 18px rgba(6,182,212,0.15);
        }

        .content {
          padding: 22px;
        }

        .hero-card {
          background: linear-gradient(135deg, rgba(124,58,237,0.20), rgba(6,182,212,0.14));
          border: 1px solid rgba(255,255,255,0.08);
          border-radius: 22px;
          padding: 24px;
          margin-bottom: 20px;
          box-shadow: 0 14px 35px rgba(0,0,0,0.18);
        }

        .hero-title {
          color: white;
          font-size: 28px;
          font-weight: 800;
          margin-bottom: 8px;
        }

        .hero-subtitle {
          color: #cbd5e1;
          font-size: 14px;
          line-height: 1.7;
        }

        .small-box {
          border-radius: 18px !important;
          overflow: hidden;
          box-shadow: 0 12px 24px rgba(0,0,0,0.18);
        }

        .small-box h3 {
          font-size: 28px !important;
          font-weight: 800 !important;
        }

        .small-box p {
          font-size: 14px !important;
          font-weight: 600 !important;
        }

        .box {
          background: rgba(17, 24, 39, 0.82) !important;
          border: 1px solid rgba(255,255,255,0.06) !important;
          border-radius: 18px !important;
          box-shadow: 0 12px 28px rgba(0,0,0,0.16);
        }

        .box-header {
          border-bottom: 1px solid rgba(255,255,255,0.06);
          padding: 14px 18px;
        }

        .box-title {
          color: white !important;
          font-weight: 700 !important;
          font-size: 16px !important;
        }

        .box-body {
          color: #e5e7eb;
          padding: 16px;
        }

        table {
          color: #f3f4f6 !important;
        }

        .dataTables_wrapper .dataTables_length,
        .dataTables_wrapper .dataTables_filter,
        .dataTables_wrapper .dataTables_info,
        .dataTables_wrapper .dataTables_paginate {
          color: #d1d5db !important;
        }

        .dataTables_wrapper input,
        .dataTables_wrapper select {
          background: rgba(255,255,255,0.06) !important;
          color: white !important;
          border: 1px solid rgba(255,255,255,0.08) !important;
          border-radius: 8px !important;
        }

        .dataTable thead th {
          background-color: rgba(124,58,237,0.16) !important;
          color: white !important;
        }

        .dataTable tbody td {
          background-color: rgba(255,255,255,0.02) !important;
          color: #e5e7eb !important;
        }
      "))
    ),
    
    tabItems(
      
      tabItem(
        tabName = "overview",
        
        div(
          class = "hero-card",
          div(class = "hero-title", "AI-Powered Vision Monitoring"),
          div(
            class = "hero-subtitle",
            "Monitor face detections, emotion recognition, and sign language insights in a clean and modern real-time dashboard."
          )
        ),
        
        fluidRow(
          valueBoxOutput("total_frames_box", width = 3),
          valueBoxOutput("face_rate_box", width = 3),
          valueBoxOutput("top_emotion_box", width = 3),
          valueBoxOutput("top_sign_box", width = 3)
        ),
        
        fluidRow(
          box(
            title = "Face Detections Over Time",
            width = 8,
            solidHeader = FALSE,
            status = "primary",
            plotlyOutput("face_timeline", height = 320)
          ),
          box(
            title = "Session Summary",
            width = 4,
            solidHeader = FALSE,
            status = "warning",
            tableOutput("summary_table")
          )
        )
      ),
      
      tabItem(
        tabName = "emotions",
        fluidRow(
          box(
            title = "Emotion Distribution",
            width = 6,
            solidHeader = FALSE,
            status = "success",
            plotlyOutput("emotion_pie", height = 360)
          ),
          box(
            title = "Emotion Trend Over Time",
            width = 6,
            solidHeader = FALSE,
            status = "success",
            plotlyOutput("emotion_timeline", height = 360)
          )
        ),
        fluidRow(
          box(
            title = "Emotion Confidence Analysis",
            width = 12,
            solidHeader = FALSE,
            status = "info",
            plotlyOutput("emotion_confidence_box", height = 320)
          )
        )
      ),
      
      tabItem(
        tabName = "signs",
        fluidRow(
          box(
            title = "Most Detected ASL Signs",
            width = 6,
            solidHeader = FALSE,
            status = "danger",
            plotlyOutput("sign_bar", height = 360)
          ),
          box(
            title = "Sign Detection Timeline",
            width = 6,
            solidHeader = FALSE,
            status = "danger",
            plotlyOutput("sign_timeline", height = 360)
          )
        ),
        fluidRow(
          box(
            title = "Sign Confidence Distribution",
            width = 12,
            solidHeader = FALSE,
            status = "warning",
            plotlyOutput("sign_conf_hist", height = 300)
          )
        )
      ),
      
      tabItem(
        tabName = "rawlog",
        fluidRow(
          box(
            title = "Detection Log (Latest 500 Rows)",
            width = 12,
            solidHeader = FALSE,
            status = "primary",
            DTOutput("raw_table")
          )
        )
      )
    )
  )
)