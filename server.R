#HDS5105 SERVER###test

library(shiny)
library(shinydashboard)
library(ggplot2)

dig.df <- read.csv("DIG-1.csv")

server<- function(input, output){
  output$progressBox <- renderInfoBox({
    infoBox(title = "Selected Age", value = input$slider, icon = icon("users"), color = "blue")
  })
  
}