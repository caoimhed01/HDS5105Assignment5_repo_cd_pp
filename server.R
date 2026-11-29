#HDS5105 SERVER###test

library(shiny)
library(shinydashboard)
library(ggplot2)



function(input, output){
  output$Proportion_of_Participants <- renderPlot({
    ggplot(dig.df, aes(x=factor(TRTMT)))+
      geom_bar(aes(y = after_stat(prop), group = 1), fill = "lightblue2") +
      scale_y_continuous(labels = scales::label_percent()) +
      labs(x = "Treatment group", y = "Percentage of Participants")
  })
}