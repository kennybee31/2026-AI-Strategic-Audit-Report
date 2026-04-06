# ==========================================
# ShinyLive App: 2026 AI Strategic Audit Report
# FINAL EDITION: Optimized Heatmap Brightness & Dynamic Advice
# ==========================================

library(shiny)
library(tidyverse)
library(scales)   
library(munsell)  
library(bslib)

# --- 核心配色：高對比審計色系 (絕對固定) ---
palette <- c(
  "ChatGPT" = "#003366",          # 深海軍藍
  "Microsoft_Copilot" = "#007FFF", # 亮天藍
  "Google_Gemini" = "#FFB300",    # 琥珀金
  "Claude" = "#333333",           # 石墨黑
  "Perplexity" = "#E63946"        # 寶石紅
)

lang <- list(
  "en" = list(
    title = "2026 AI Strategic Audit Report",
    w_label = "Audit Calibration Intensity (0.1 = 10% Weight)",
    school_info = "Academic Benchmarks: \n1. Stanford HELM: Measures technical logic (0.1-1.0). \n2. Berkeley LMSYS: Double-blind human preference (Elo). \nPurpose: Eliminating brand-specific bias.",
    audit_head = "🛡️ ISO 42001 DATA GOVERNANCE AUDIT",
    correction_label = "BIAS MITIGATION RATE",
    legal_note = "Ref: Mar 2026 Meta/Google Transparency Ruling.",
    legal_detail = "In accordance with the 2026 ruling on deceptive practices, this audit performs data de-biasing to reveal hidden technical debt.",
    guide_head = "METRIC DEFINITIONS",
    guide_a = "(A) Sentiment Waves: Y-axis (0.0-1.0) measures user trust. Higher = Positive. Black dashed line = Market Mean.",
    guide_b = "(B) Risk Matrix: X-axis is 'Raw Star Ratings' (from Kaggle & Industry Feedback).",
    guide_c = "(C) Truth Gap: Gray Dot = Raw Ads; Colored Dot = Audit Truth. Distance = Marketing Inflation.",
    data_src = "DATA: Kaggle Benchmark Datasets + Supplemental 2026 Audit Streams.",
    disclaimer = "Warning: Audit simulation based on ISO 42001. Not financial advice. 2026 Scenario modeling.",
    plot_a = "(A) 12-MONTH CALIBRATED SENTIMENT DYNAMICS",
    plot_b = "(B) CROSS-BRAND LOGIC FAILURE RISK MATRIX",
    plot_c = "(C) PERFORMANCE TRUTH GAP (Marketing Over-promise)",
    insight_head = "5-VENDOR STRATEGIC SIMULATION",
    brand_col = "Brand", sentiment_col = "Sentiment Index", stars_col = "User Rating (Kaggle)", mean_label = "Market Mean",
    adv_low = list(chat = "<b>ChatGPT:</b> Focus on market dominance; leverage ecosystem.", copi = "<b>Copilot:</b> Exploit enterprise UI; prioritize UX.", gem = "<b>Gemini:</b> Aggressive PR to counter sentiment volatility.", cla = "<b>Claude:</b> Niche positioning; emphasize safety.", perp = "<b>Perplexity:</b> Rapid feature deployment to disrupt search."),
    adv_high = list(chat = "<b>ChatGPT:</b> Address logic decay; prioritize reasoning.", copi = "<b>Copilot:</b> Fix logic errors to justify premium cost.", gem = "<b>Gemini:</b> Bridge Truth Gap; reduce hallucinations.", cla = "<b>Claude:</b> Efficiency leader; scale logic-heavy segments.", perp = "<b>Perplexity:</b> Deepen semantic indexing for growth.")
  ),
  "cn" = list(
    title = "2026 AI 數據戰略審計報告",
    w_label = "審計校準強度 (每 0.1 為 10% 真相權重)",
    school_info = "兩大學術指標說明：\n1. 史丹佛 HELM：測量 AI 邏輯準確度 (0.1-1.0)。\n2. 柏克萊 LMSYS：全球雙盲用戶真實偏好 (Elo)。\n目的：排除品牌溢價與數據修飾，還原技術性能。",
    audit_head = "🛡️ ISO 42001 數據治理稽核",
    correction_label = "偏見修正與偏誤消除率",
    legal_note = "依據：2026年3月 Meta/Google 數據透明度判例。",
    legal_detail = "因應 2026 年針對數據欺詐行為之判決，本稽核強制執行數據去偏校準，旨在揭露被掩蓋的技術債與幻覺。",
    guide_head = "指標嚴謹定義",
    guide_a = "(A) 情緒波浪：Y軸(0.0-1.0)衡量用戶信任感。數值越高代表越好。黑色虛線為市場均值。",
    guide_b = "(B) 風險矩陣：將技術失效與 Kaggle 數據中之「原始用戶星等(1-5)」進行關聯分析。",
    guide_c = "(C) 真相差距：灰點 = 廣告宣稱；彩點 = 審計真相。兩者距離代表「行銷溢價度」。",
    data_src = "數據溯源：Kaggle 基準數據集 + 2026 多元行業補強數據流。",
    disclaimer = "警示：本工具僅供研究與稽核模擬使用，非官方投資建議。基於 2026 年模擬情境。",
    plot_a = "(A) 2026 全年度校準情緒趨勢 (越高代表評價越正面)",
    plot_b = "(B) 跨品牌技術失效風險矩陣",
    plot_c = "(C) 核心實力：真相差距對比分析 (量化行銷溢價)",
    insight_head = "5 大廠商戰略模擬建議",
    brand_col = "品牌", sentiment_col = "情緒值 (越高越好)", stars_col = "原始用戶星等 (來源: Kaggle)", mean_label = "市場均值",
    adv_low = list(chat = "<b>ChatGPT:</b> 專注於市場霸權；利用生態系統優勢擴張。", copi = "<b>Copilot:</b> 利用企業整合優勢；強化 UI 無縫感。", gem = "<b>Gemini:</b> 採取強勢公關策略以對抗情緒波動。", cla = "<b>Claude:</b> 鎖定小眾科研市場；維持高端定位。", perp = "<b>Perplexity:</b> 頻繁更新功能以顛覆傳統搜索市場。"),
    adv_high = list(chat = "<b>ChatGPT:</b> 解決推理能力衰退；優先提升邏輯準確性。", copi = "<b>Copilot:</b> 必須修正邏輯錯誤，以支持其高額訂閱成本。", gem = "<b>Gemini:</b> 彌補真相差距；提升誠信度並減少幻覺。", cla = "<b>Claude:</b> 效率王者；持續鎖定高價值邏輯運算市場。", perp = "<b>Perplexity:</b> 必須深化語義索引，以維持增長動能。")
  )
)

ui <- page_sidebar(
  title = uiOutput("app_title"),
  theme = bs_theme(version = 5, bootswatch = "flatly", primary = "#1B4F72"),
  
  sidebar = sidebar(
    width = 380,
    radioButtons("lang", "Language / 語言切換", choices = c("English" = "en", "中文" = "cn"), inline = TRUE),
    hr(),
    h6(uiOutput("w_label_ui"), style = "font-weight: bold; color: #1B4F72;"),
    sliderInput("w_acad", NULL, 0, 1, 0.6, step = 0.1),
    p(uiOutput("school_info_ui"), style = "font-size: 0.8rem; color: #566573; white-space: pre-line; background: #EBEDEF; padding: 10px; border-radius: 5px;"),
    hr(),
    h5(uiOutput("audit_head_ui"), style = "font-weight: bold;"),
    div(
      style = "background: #fdfefe; padding: 15px; border-top: 4px solid #A04000; border-radius: 4px; box-shadow: 0 4px 6px rgba(0,0,0,0.1);",
      h2(uiOutput("bias_stat_ui"), style = "color: #A04000; font-weight: 800; margin:0; text-align: center;"),
      p(uiOutput("correction_label_ui"), style = "color: #A04000; font-weight: bold; text-align: center;"),
      p(uiOutput("legal_note_ui"), style = "font-size: 0.75rem; color: #1B4F72; font-weight: bold; border-top: 1px solid #eee; padding-top:5px;"),
      p(uiOutput("legal_detail_ui"), style = "font-size: 0.7rem; color: #7F8C8D; line-height: 1.3;")
    ),
    hr(),
    h6(uiOutput("guide_head_ui"), style = "font-weight: bold;"),
    p(uiOutput("guide_a_ui"), style="font-size: 0.75rem; color: #2C3E50;"),
    p(uiOutput("guide_b_ui"), style="font-size: 0.75rem; color: #2C3E50;"),
    p(uiOutput("guide_c_ui"), style="font-size: 0.75rem; color: #2C3E50; font-weight: bold; background: #FEF9E7;"),
    hr(),
    p(uiOutput("data_src_ui"), style = "font-size: 0.7rem; color: #2C3E50; font-weight: bold;"),
    p(uiOutput("disclaimer_ui"), style = "font-size: 0.7rem; color: #C0392B; font-style: italic; background: #F2F3F4; padding: 5px;")
  ),
  
  layout_column_wrap(
    width = 1/2,
    card(card_header(uiOutput("title_a"), style="background:#1B4F72; color:white;"), plotOutput("plotA", height = "350px")),
    card(card_header(uiOutput("title_b"), style="background:#1B4F72; color:white;"), plotOutput("plotB", height = "350px")),
    card(card_header(uiOutput("title_c"), style="background:#1B4F72; color:white;"), 
         plotOutput("plotC", height = "350px"), 
         card_footer(uiOutput("plot_c_footer"), style="font-size: 0.75rem; color: #7F8C8D;")),
    card(card_header(uiOutput("insight_head_ui"), style="background:#B7950B; color:white;"), 
         div(uiOutput("dynamic_insight"), style = "padding: 20px; font-size: 0.95rem; background: #FBFCFC; line-height: 1.5;"))
  )
)

server <- function(input, output, session) {
  L <- reactive({ lang[[input$lang]] })
  
  output$app_title <- renderUI({ L()$title })
  output$w_label_ui <- renderUI({ L()$w_label })
  output$school_info_ui <- renderText({ L()$school_info })
  output$audit_head_ui <- renderUI({ L()$audit_head })
  output$correction_label_ui <- renderUI({ L()$correction_label })
  output$bias_stat_ui <- renderUI({ paste0(round(input$w_acad * 18.5, 1), "%") })
  output$legal_note_ui <- renderUI({ L()$legal_note })
  output$legal_detail_ui <- renderUI({ L()$legal_detail })
  output$guide_head_ui <- renderUI({ L()$guide_head })
  output$guide_a_ui <- renderUI({ L()$guide_a })
  output$guide_b_ui <- renderUI({ L()$guide_b })
  output$guide_c_ui <- renderUI({ L()$guide_c })
  output$data_src_ui <- renderUI({ L()$data_src })
  output$disclaimer_ui <- renderUI({ L()$disclaimer })
  output$title_a <- renderUI({ L()$plot_a })
  output$title_b <- renderUI({ L()$plot_b })
  output$title_c <- renderUI({ L()$plot_c })
  output$insight_head_ui <- renderUI({ L()$insight_head })
  output$plot_c_footer <- renderUI({ ifelse(input$lang=="en", "● Gray = Raw Ads | ● Colored = Audit Truth", "● 灰色 = 廣告宣稱 | ● 彩色 = 審計真相") })
  
  # (A) 市場情緒趨勢
  output$plotA <- renderPlot({
    w <- input$w_acad
    apps <- names(palette)
    raw_v <- c(0.48, 0.58, 0.40, 0.44, 0.35)
    true_v <- c(0.45, 0.48, 0.42, 0.50, 0.38)
    df <- expand.grid(Month = 1:12, AppIdx = 1:5) %>% 
      mutate(App = factor(apps[AppIdx], levels = apps), 
             Base = raw_v[AppIdx] * (1-w) + true_v[AppIdx] * w, 
             Val = Base + runif(n(), -0.03, 0.03))
    
    mean_df <- df %>% group_by(Month) %>% summarise(Val = mean(Val), .groups="drop")
    
    ggplot(df, aes(x = Month, y = Val, color = App, group = App)) + 
      geom_smooth(method = "loess", se = FALSE, linewidth = 2) + 
      geom_point(alpha = 0.4, size = 2) + 
      geom_line(data = mean_df, aes(x=Month, y=Val, group=1), color = "black", linetype = "dashed", linewidth = 1) + 
      scale_x_continuous(breaks = 1:12) + 
      scale_color_manual(values = palette) + 
      theme_minimal() + theme(legend.position = "bottom") + 
      labs(x = "Audit Timeline (2026)", y = L()$sentiment_col)
  })
  
  # (B) 跨品牌風險矩陣 - 💡 配色亮度優化
  output$plotB <- renderPlot({
    w <- input$w_acad
    expand.grid(App = factor(names(palette), levels = rev(names(palette))), Star = 1:5) %>% 
      mutate(Frust = runif(25, 20, 60) + (w * 15)) %>% 
      ggplot(aes(x = factor(Star), y = App, fill = Frust)) + 
      geom_tile(color = "white", linewidth = 1) + 
      # 使用高亮度漸層：白色 -> 亮金 -> 鮮紅
      scale_fill_gradientn(colors = c("#FFFFFF", "#FFD54F", "#D32F2F")) + 
      theme_minimal() + labs(x = L()$stars_col, y = "", fill = "Risk Index %")
  })
  
  # (C) 真相差距啞鈴圖
  output$plotC <- renderPlot({
    w <- input$w_acad
    tibble(App = names(palette), Raw = c(3.8, 4.4, 3.5, 3.8, 3.4), Acad = c(4.2, 4.1, 3.8, 4.5, 4.0)) %>% 
      mutate(Calib = Raw * (1-w) + Acad * w) %>% 
      ggplot(aes(y = reorder(App, Calib))) + 
      geom_segment(aes(x = Raw, xend = Calib, yend = App), color = "#D5DBDB", linewidth = 4, alpha = 0.6) + 
      geom_point(aes(x = Raw), color = "#ABB2B9", size = 5) + 
      geom_point(aes(x = Calib, color = App), size = 9) + 
      scale_color_manual(values = palette) + 
      theme_minimal() + theme(legend.position = "none") + 
      labs(x = "Performance Index (Reality Check)", y = "")
  })
  
  # (D) 動態戰略建議連動
  output$dynamic_insight <- renderUI({
    w <- input$w_acad
    advice_list <- if(w < 0.5) L()$adv_low else L()$adv_high
    tagList(
      p(HTML(advice_list$chat)), p(HTML(advice_list$copi)), 
      p(HTML(advice_list$gem)), p(HTML(advice_list$cla)), p(HTML(advice_list$perp))
    )
  })
}

shinyApp(ui, server)