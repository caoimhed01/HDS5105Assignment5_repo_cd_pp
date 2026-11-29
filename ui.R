##this is for the ui##test##############

#packages required installed and loaded 

library(fresh)
library(shiny)
library(shinythemes)
library(bslib)
library(ggplot2)
library(shinydashboard)

#start on UI#
dashboard_theme<- create_theme(adminlte_color(light_blue="#434C5E"), 
                               adminlte_sidebar(width="400px", dark_bg = "#D8DEE9", dark_hover_bg = "#81A1C1", dark_color = "#2E3440"), adminlte_global(content_bg = "#FFF", box_bg = "#D8DEE9", info_box_bg="#D8DEE9"))


sidebar<-dashboardSidebar(width=250,sidebarSearchForm(textId="searchText", buttonId ="searchButton", label="Search..."),
sidebarMenu(id="navigation",
    menuItem("Home", tabName ="Home", icon=icon("home")), 
    menuItem("Participants", tabName = "Participants", icon=icon("users")), 
    menuItem("Baseline Characteristics", tabName = "Baseline_Characteristics", icon=icon("clipboard-list"
                                                                                         )), 
    menuItem("Understanding the Data", tabName = "Understanding_the_data", icon=icon("chart-simple")),
    menuItem("Comparing Characteristics", tabName = "comparing_characteristics", icon=icon("chart-line")),
    menuItem("Patient Ouctomes", tabName = "patient_outcomes", icon=icon("heart-pulse")))
  )
body<-dashboardBody(use_theme(dashboard_theme), fluidRow(infoBox("Men", value="70%", icon=icon("mars"), fill=TRUE)), 
                    infoBoxOutput("progressBox"),infoBoxOutput("approvalBox"),
    tags$head(tags$style(HTML('.main-header .logo{
                              font-family: "Georgia", Times, "Times New Roman", serif;
                              font-weight: bold;
                              font-size:32px;}'))),
<<<<<<< HEAD
    tabItems(tabItem(tabName = "Home",h2("Welcome to The Digoxin Trial Dataset app"), p("Welcome to the Digoxin Trial dataset! Here the Digoixn Trial can be explored along with the participant's baseline characteristics. The participants characteristics can be compared and the outcomes of the Digoxin Trial explored."),
                     fluidRow(box(title = "Proportion of Participants in Trial",background="teal", solidHeader=TRUE,width = 7, plotOutput("Proportion_of_Participants"), height=500)),
    box(title="Select Patients Age:", sliderInput("slider","Age range:", min=21, max=90, value=c(30-40)))
=======
    tabItems(tabItem(tabName = "Home",
                     fluidRow(box(title = "Proportion of Participants in Trial",background="teal", solidHeader=TRUE,width = 7, plotOutput("Proportion_of_Participants"), height= 400)),
    box(title="Select Patients Age:", sliderInput("slider","Age range:", min=21, max=90, value=45))
>>>>>>> 600e8675e79610bbb3a1fd8e4c4c3917ba555e14
), 
tabItem(tabName = "Participants", h2("Participants of the Trial Information")), 
tabItem(tabName = "Baseline_Characteristics", h2("Baseline Characteristics content")),
tabItem(tabName= "Understanding_the_data", h2("Understanding the data")),
tabItem(tabName = "comparing_characteristics", h2("Comparing Characteristics")), 
tabItem(tabName = "patient_outcomes", h2("Patient Outcomes"))))

ui <- dashboardPage(dashboardHeader(title = "Digoxin Trial", titleWidth = 250),sidebar, body)
