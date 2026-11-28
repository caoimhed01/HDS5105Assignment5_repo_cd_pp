##this is for the ui##test##############

#packages required installed and loaded 
library(shiny)
library(shinythemes)
library(bslib)
library(ggplot2)
library(shinydashboard)

#start on UI#

sidebar<-dashboardSidebar(width=250,sidebarSearchForm(textId="searchText", buttonId ="searchButton", label="Search..."),sidebarMenu(
    menuItem("Home", tabName ="Home", icon=icon("home")), 
    menuItem("Participants", tabName = "Participants", icon=icon("users")), 
    menuItem("Baseline Characteristics", tabName = "Baseline_Characteristics", icon=icon("heart-pulse")))
  )
body<-dashboardBody(fluidRow(infoBox("Men", value="70%", icon=icon("mars"), fill=TRUE)), 
                    infoBoxOutput("progressBox"),infoBoxOutput("approvalBox"),
    tags$head(tags$style(HTML('.main-header .logo{
                              font-family: "Georgia", Times, "Times New Roman", serif;
                              font-weight: bold;
                              font-size:32px;}'))),
    tabItems(tabItem(tabName = "Home",
                     fluidRow(box(title = "Proportion  of Participants in Trial",background="fuchsia", solidHeader=TRUE,width = 7, plotOutput("Proportion _of_Participants"), height=250)),
    box(title="Select Patients Age:", background="black", sliderInput("slider","Patients Age:", min=10, max=100, value=45))
), 
tabItem(tabName = "Participants", h2("Participants of the Trial Information")), 
tabItem(tabName = "Baseline_Characteristics", h2("Baseline Characteristics content"))))

ui <- dashboardPage(skin="black",
              dashboardHeader(title = "Digoxin Trial", titleWidth = 250),sidebar, body)
