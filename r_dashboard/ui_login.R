library(shiny)
library(shinydashboard)

ui_login <- fluidPage(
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
        background:
          radial-gradient(circle at top left, rgba(6,182,212,0.28), transparent 35%),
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
        div(class = "brand-badge", "AI Vision Academic System"),
        div(class = "login-main-title", "Student Statistics Dashboard"),
        div(
          class = "login-main-text",
          "A secure doctor portal for viewing student analytics, activity monitoring, emotion insights, and real-time detection statistics."
        ),
        
        div(
          class = "feature-list",
          div(class = "feature-item", div(class = "feature-icon", "✓"), "Secure doctor-only access"),
          div(class = "feature-item", div(class = "feature-icon", "✓"), "Real-time student activity overview"),
          div(class = "feature-item", div(class = "feature-icon", "✓"), "Professional academic analytics dashboard")
        )
      ),
      
      div(
        class = "login-right",
        div(class = "form-title", "Welcome Back"),
        div(class = "form-subtitle", "Please sign in to access the doctor dashboard."),
        
        textInput("username", "Username", placeholder = "Enter username"),
        passwordInput("password", "Password", placeholder = "Enter password"),
        
        actionButton(
          "login_btn",
          "Sign In",
          icon = icon("sign-in"),
          class = "login-btn"
        ),
        
        div(class = "secure-note", "Protected academic monitoring system")
      )
    )
  )
)

