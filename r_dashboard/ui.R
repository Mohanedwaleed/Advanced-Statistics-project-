library(shiny)
library(shinydashboard)
library(plotly)
library(DT)

ui <- dashboardPage(
  skin = "black",
  
  dashboardHeader(title = "AI Vision Dashboard"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Live Overview",   tabName = "overview",   icon = icon("chart-bar")),
      menuItem("Emotions",        tabName = "emotions",   icon = icon("smile")),
      menuItem("Sign Language",   tabName = "signs",      icon = icon("hand-paper")),
      menuItem("Raw Log",         tabName = "rawlog",     icon = icon("table"))
    ),
    hr(),
    div(style = "padding: 10px; color: #aaa; font-size: 12px;",
        "Auto-refreshes every 3s"),
    actionButton("refresh_btn", "Force Refresh", class = "btn-sm btn-info",
                 style = "margin: 10px;")
  ),
  
  dashboardBody(
    tags$head(tags$style(HTML("
      .content-wrapper { background-color: #1a1a2e; }
      .box { border-top: 3px solid #e94560; }
      .small-box { border-radius: 8px; }
    "))),
    
    tabItems(
      
      # ── Overview Tab ──────────────────────────────────────────────────────────
      tabItem(tabName = "overview",
              fluidRow(
                valueBoxOutput("total_frames_box", width = 3),
                valueBoxOutput("face_rate_box",    width = 3),
                valueBoxOutput("top_emotion_box",  width = 3),
                valueBoxOutput("top_sign_box",     width = 3)
              ),
              fluidRow(
                box(title = "Face Detections Over Time", width = 8, solidHeader = TRUE,
                    status = "primary", plotlyOutput("face_timeline", height = 280)),
                box(title = "Session Summary", width = 4, solidHeader = TRUE,
                    status = "warning", tableOutput("summary_table"))
              )
      ),
      
      # ── Emotions Tab ──────────────────────────────────────────────────────────
      tabItem(tabName = "emotions",
              fluidRow(
                box(title = "Emotion Distribution", width = 6, solidHeader = TRUE,
                    status = "success", plotlyOutput("emotion_pie", height = 350)),
                box(title = "Emotion Over Time", width = 6, solidHeader = TRUE,
                    status = "success", plotlyOutput("emotion_timeline", height = 350))
              ),
              fluidRow(
                box(title = "Confidence by Emotion", width = 12, solidHeader = TRUE,
                    status = "info", plotlyOutput("emotion_confidence_box", height = 300))
              )
      ),
      
      # ── Sign Language Tab ─────────────────────────────────────────────────────
      tabItem(tabName = "signs",
              fluidRow(
                box(title = "Most Detected ASL Signs", width = 6, solidHeader = TRUE,
                    status = "danger", plotlyOutput("sign_bar", height = 350)),
                box(title = "Sign Detections Over Time", width = 6, solidHeader = TRUE,
                    status = "danger", plotlyOutput("sign_timeline", height = 350))
              ),
              fluidRow(
                box(title = "Sign Confidence Distribution", width = 12, solidHeader = TRUE,
                    status = "warning", plotlyOutput("sign_conf_hist", height = 280))
              )
      ),
      
      # ── Raw Log Tab ───────────────────────────────────────────────────────────
      tabItem(tabName = "rawlog",
              fluidRow(
                box(title = "Detection Log (Latest 500 rows)", width = 12,
                    solidHeader = TRUE, status = "primary",
                    DTOutput("raw_table"))
              )
      )
    )
  )
)

