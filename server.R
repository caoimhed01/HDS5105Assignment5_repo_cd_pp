#HDS5105 SERVER###test

library(shiny)
library(shinydashboard)
library(ggplot2)

dig.df <- read.csv("DIG-1.csv")


### Server Home Page  -

dig.df$TRTMT <- factor(dig.df$TRTMT,
                       levels = c(0, 1),
                       labels = c("Placebo", "Treatment")) 

function(input, output){
  output$Proportion_of_Participants <- renderPlot({
    ggplot(dig.df, aes(x=factor(TRTMT)))+
      geom_bar(aes(y = after_stat(prop), group = 1), fill = c("cyan3", "cyan4") )+
      scale_y_continuous(labels = scales::label_percent()) +
      labs(x = "Treatment group", y = "Percentage of Participants")
  })
}



### Participants Page Server -Caoimhe



### Baseline Characteristics Page Server -Pietro



### Undertsanding the Data Page Server -Caoimhe



### Comparing Characteristics Page Server -Pietro



### Patient Outcome Server Page  -



