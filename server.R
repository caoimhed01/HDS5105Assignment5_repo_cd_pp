#HDS5105 SERVER###test

library(shiny)
library(shinydashboard)
library(ggplot2)
library(dplyr)
library(tidyr)

dig.df <- read.csv("DIG-1.csv")


### Server Home Page  -

dig.df$TRTMT <- factor(dig.df$TRTMT,
                       levels = c(0, 1),
                       labels = c("Placebo", "Treatment")) 

function(input, output){
  output$Proportion_of_Participants <- renderPlot({
    ggplot(dig.df, aes(x=factor(TRTMT)))+
      geom_bar(aes(y = after_stat(prop), group = 1), fill = c("cyan3", "cyan4"))+
      scale_y_continuous(labels = scales::label_percent()) +
      labs(x = "Treatment group", y = "Percentage of Participants")+
      theme_minimal()
  })


age_range <- reactive({ 
  subset(dig.df, AGE >= input$slider[1] & AGE <= input$slider[2])
})

output$placeboBox <- renderInfoBox({
  
  patients <- age_range() 
  
  total <- sum(patients$TRTMT %in% c("Placebo","Treatment"))
  placebo <- sum(patients$TRTMT == "Placebo", na.rm = T)
  
  percentage <- if (total >0) {
    paste0(round(placebo / total * 100, 1), "%")
  } else {
    "N/A"
  }
  
  infoBox( title = "Placebo", value = percentage, icon = icon("users"), color = "blue" ,fill = T)
})

output$digoxinBox <- renderInfoBox({
  
  patients <- age_range()
  
  total <- sum(patients$TRTMT %in% c("Placebo","Treatment"))
  digoxin <- sum(patients$TRTMT == "Treatment", na.rm = T)
  
  percentage <- if (total >0) {
    paste0(round(digoxin / total * 100, 1), "%")
  } else {
    "N/A"
  }
  
  infoBox( title = "Digoxin", value = percentage, icon = icon("pills"), color = "teal" ,fill = T)
})

### Participants Page Server -Caoimhe



### Baseline Characteristics Page Server -Pietro

output$clinicalPlot <- renderPlot({
  measurement <-switch(input$clinicalVariable, "SYSBP" = "Systolic blod pressure (mmHg)", "DIABP" = "Diastolic blod pressure (mmHg)", "CREAT"="Serum creatinine (mg/dL)" , "HEARTRTE" = "Heart Rate (beats/min" )
  ggplot(dig.df, aes(x = .data[[input$clinicalVariable]]))+
    geom_histogram(bins = 50, fill = "#81A1C1", colour = "white", na.rm = T)+
    labs(x = measurement, y = "Number of Participants") + theme_minimal()
})

output$nyhaPlot <- renderPlot({
  nyha <- factor(dig.df$FUNCTCLS, levels = c(1,2,3,4), labels = c("I", "II", "III", "IV"),
                 ordered = T)
  
  ggplot(data.frame(nyha), aes(x = nyha))+
    geom_bar(fill = "#81A1C1", colour = "white")+
    scale_x_discrete(drop = F)+
    labs(x = "NYHA Functional Class", y = "Number of Participants")+
    theme_minimal()
})

output$medicalHistoryPlot <- renderPlot({
  medHistory.df <- dig.df%>%
    filter(DIABETES %in% c(0,1), HYPERTEN %in% c(0,1)) %>%
    group_by(DIABETES, HYPERTEN)%>%
    summarise(n = n(), .groups = "drop")%>%
    mutate(percentage = n / sum(n)*100)%>%
    mutate(condition = factor(paste0(DIABETES, HYPERTEN), levels = c("10", "01", "11", "00"),
                              labels= c ("Diabetes only", "Hypertension only", "Both", "Neither")))
  ggplot(medHistory.df, aes(x=condition, y = percentage))+
    geom_col(fill = "#81A1C1", colour = "white")+
    scale_x_discrete(drop= F)+
    labs(x= NULL, y = "Percentage of Participants (%)", title = "Diabetes and Hypertension at Baseline")+
    theme_minimal()
})


output$history_plot <- renderPlot({
  medhistory.df <- dig.df
  
  if(input$HistoryTreatment != "All"){
    medhistory.df <- medhistory.df%>%
      filter(TRTMT == input$HistoryTreatment)
    
  }
  medhistory.df <- medhistory.df %>%
    select(PREVMI, ANGINA, DIABETES, HYPERTEN)%>%
    pivot_longer(
      cols = everything(),
      names_to = "condition",
      values_to = "status"
    )%>%
    filter(status %in% c(0,1))%>%
    group_by(condition)%>%
    summarise(percentage = sum(status == 1)/n() *100, .groups = "drop")%>%
    mutate(condition = factor(condition, levels = c("PREVMI", "ANGINA" , "DIABETES", "HYPERTEN"),
                               labels = c("Previous heart attack", "Current angina", "Diabetes", "Hypertension" )))
  ggplot(medhistory.df, aes(x = percentage, y = reorder(condition, percentage)))+
    geom_col(fill = "#81A1C1", colour = "white")+
    labs(x= "Percentage of participants with condition (%)",
         y = NULL,
         title= "Medical History at Baseline")+
    theme_minimal()

  }) 

output$symptomsPlot <- renderPlot({
  ggplot(dig.df, aes(y = factor(.data[[input$symptoms_selection]])))+
    geom_bar(fill = "#81A1C1", colour = "white") +
    labs(x = "Number of Participants", y = NULL)+
    theme_minimal()
}
)


output$medCombCount <- renderInfoBox({
  selected <-input$select_meds
  if(length(selected) == 0){
    return(infoBox(title = "Medication Combination",
                   value = "Select at least one Medication",
                   icon = icon("pills")))
  }
  diff_meds <- c("DIURETK", "DIURET", "ACEINHIB", "NITRATES", "HYDRAL", "VASOD")
  med_patients <- dig.df
  for(med in diff_meds){
    if(med %in% selected){
      med_patients <- med_patients%>%
        filter(.data[[med]] == 1)}
    else{ med_patients <- med_patients%>%
      filter(.data[[med]] == 0)
    }
    }
  
  
  percentage <- nrow(med_patients) / nrow(dig.df) *100
  
  infoBox(title = "Exact medication combination", value = nrow(med_patients), subtitle = paste0(round(percentage, 1), "% of all participants"),
          icon =icon("pills"), color = "light-blue")
})

output$medicationPlot <- renderPlot({
  
  meds.df <- dig.df%>%
    select(DIURETK, DIURET, ACEINHIB, NITRATES, HYDRAL, VASOD)%>%
    pivot_longer(
      cols = everything(),
      names_to = "medication",
      values_to = "status")%>%
    filter(status %in% c(0,1))%>%
    group_by(medication)%>%
    summarise(percentage = sum(status == 1) / n() *100, .group = "drop")%>%
    mutate(medication = factor(medication, levels = c("DIURETK", "DIURET", "ACEINHIB", "NITRATES", "HYDRAL", "VASOD"),
                               labels = c("Potassium-sparing diuretics", "Other diuretics" , "ACE inhibitors", "Nitrates", "Hydralazine", "Other vasodilators")))
    ggplot(meds.df, aes(x = percentage, y = reorder(medication, percentage)))+
      geom_col(fill = "#81A1C1", colour = "white")+
      labs(x= "Percentage of Participants using medication(%)", y = NULL,
           title= "Medication Use at Baseline")+
      theme_minimal()
})
### Undertsanding the Data Page Server -Caoimhe



### Comparing Characteristics Page Server  -Pietro


### Patient Outcome Server Page  - Caoimhe


}