#HDS5105 SERVER###test

###load libraries###

library(shiny)
library(shinydashboard)
library(ggplot2)
library(plotly)
library(dplyr)
library(tidyr)

#read df#

dig.df <- read.csv("DIG-1.csv")

##converting into relevant data types##

dig.df<-dig.df%>%
  mutate(ID=as.character(ID), TRTMT=as.factor(TRTMT), 
         AGE= as.numeric(AGE), RACE=as.factor(RACE), SEX= as.factor(SEX), 
         BMI= as.numeric(BMI), KLEVEL=as.numeric(KLEVEL), 
         CREAT=as.numeric(CREAT), DIABP=as.numeric(DIABP), 
         SYSBP=as.numeric(SYSBP), 
         CVD=as.factor(CVD), WHF= as.factor(WHF), DIG=as.factor(DIG), 
         HOSP=as.factor(HOSP), HOSPDAYS=as.numeric(HOSPDAYS), 
         DEATH=as.factor(DEATH), DEATHDAY=as.numeric(DEATHDAY))

##label factor variables appropriately##

dig.df$TRTMT <- factor(dig.df$TRTMT,
                       levels = c(0, 1),
                       labels = c("Placebo", "Digoxin")) 

dig.df$SEX<-factor(dig.df$SEX,
                   levels = c(1, 2 ), 
                   labels = c("Male", "Female"))

dig.df$RACE <-factor(dig.df$RACE, 
                     levels=c(1, 2), 
                     labels = c("White", "Nonwhite"))

dig.df$CVD<- factor(dig.df$CVD, 
                    levels=c(0,1), 
                    labels=c("No", "Yes"))
dig.df$WHF<- factor(dig.df$WHF, 
                    levels=c(0,1), 
                    labels=c("No", "Yes"))
dig.df$DIG<- factor(dig.df$DIG, 
                    levels=c(0,1), 
                    labels=c("No", "Yes"))
dig.df$HOSP<- factor(dig.df$HOSP, 
                     levels=c(0,1), 
                     labels=c("No", "Yes"))

dig.df$DEATH<-factor(dig.df$DEATH, 
                     levels=c(0,1), 
                     labels=c("Alive", "Death"))



variable_labels <- c(AGE = "Age (years)", BMI = "BMI (kg/m²)",
                     SYSBP = "Systolic Blood Pressure (mmHg)", DIABP = "Diastolic Blood Pressure (mmHg)",
                     HEARTRTE = "Heart Rate (beats/min)", CREAT = "Serum Creatinine (mg/dL)",
                     KLEVEL = "Serum Potassium", SEX = "Sex",
                     DIABETES = "Diabetes", HYPERTEN = "Hypertension",
                     FUNCTCLS = "NYHA Functional Class", TRTMT = " Treatment Group", RESTDYS= "Shortness of breath at rest" , 
                     EXERTDYS = "Shortness of breath during activity" , ACTLIMIT = "Activity limitations" , PEDEMA = "Peripherical swelling" , 
                     RALES = "Pulmonary crackles" , ELEVJVP ="Elevated jugular venous pressure" , S3 = "Additional heart sound(S3)" , 
                     PULCONG = "Pulmonary congestion", DEATH = "Mortality", HOSP = "Hospitalisation", RACE = "Race", PREVMI = "Previous Heart Attack",
                     ANGINA = "Angina", DIURETK = "Potassium-sparing diuretics", DIURET = "Other Diuretics", ACEINHIB = "ACE inhibitors",
                     NITRATES = "Nitrates", HYDRAL = "Hydralazine", VASOD = "Other Vasodilators", CVD = "Cardiovascular Disease", WHF = "Worsening Heart Failure",
                     EJF_PER = "Ejection Fraction (%)", CVD = "Cardiovascular Disease Hospitalistaion", WHF = "Worsening Heart Failure Hospitalisation")  
function(input, output){
  observeEvent(input$searchButton, {
    print(input$searchText)
  })
### Server Home Page  - Pietro##

##slider for homepage##
age_range <- reactive({ 
  subset(dig.df, AGE >= input$slider[1] & AGE <= input$slider[2])
})
##placebo info box##

output$placeboBox <- renderInfoBox({
  
  patients <- age_range() 
  
  total <- sum(patients$TRTMT %in% c("Placebo","Digoxin"))
  placebo <- sum(patients$TRTMT == "Placebo", na.rm = T)
  
  percentage <- if (total >0) {
    paste0(round(placebo / total * 100, 1), "%")
  } else {
    "N/A"
  }
  
  infoBox( title = "Placebo", value = percentage, icon = icon("users"), color = "teal" ,fill = T)
})

##digoxin info box##

output$digoxinBox <- renderInfoBox({
  
  patients <- age_range()
  
  total <- sum(patients$TRTMT %in% c("Placebo","Digoxin"))
  digoxin <- sum(patients$TRTMT == "Digoxin", na.rm = T)
  
  percentage <- if (total >0) {
    paste0(round(digoxin / total * 100, 1), "%")
  } else {
    "N/A"
  }
  
  infoBox( title = "Digoxin", value = percentage, icon = icon("pills"), color = "blue" ,fill = T)
})



##plot for homepage ##

  output$Proportion_of_Participants <- renderPlotly({
    homepageplot<-ggplot(age_range(), aes(x=TRTMT))+
      geom_bar(aes(y = after_stat(prop), group = 1), fill = c("cyan2", "darkblue"))+
      scale_y_continuous(labels = scales::label_percent()) +
      labs(x = "Treatment group", y = "% of Participantsc in Treatment Groups")
    ggplotly(homepageplot)
  })
  
### Participants Page Server -Caoimhe
##age plotly##
output$agePlot<- renderPlotly({
  age_plot<-ggplot(dig.df,aes(x=AGE, fill=TRTMT))+geom_histogram(binwidth=1, alpha=1)+labs(x="Years", y="Number of Participants", fill="Treatment Group")+scale_fill_manual(values=c("darkturquoise", "cadetblue"))
ggplotly(age_plot)
})

##sex plotly##
output$sexPlot<- renderPlotly({
  sex_plot<-ggplot(dig.df, mapping=aes(x=TRTMT, fill=SEX))+geom_bar(alpha=1, position="dodge")+labs(x="Treatment group", y="Number of Participants", fill="Sex")+scale_fill_manual(values=c("darkblue", "lightpink"))
ggplotly(sex_plot)
})

##race plotly##
output$racePlot<-renderPlotly({
 race_plottt<- ggplot(dig.df,mapping=aes(x=TRTMT, fill=RACE))+geom_bar(alpha=1, position="dodge")+labs(x="Treatment group", y="Number of Participants", fill="Race")+scale_fill_manual(values=c("navy", "lightblue2"))
ggplotly(race_plottt)
})
##bmi plotly##
output$bmiPlot<- renderPlotly({
  bmi_plot<-ggplot(dig.df, aes(x=TRTMT, fill=TRTMT,y=BMI ))+geom_boxplot()+labs(x="Treatment Group", y="Number of Participants", fill="BMI")+theme_classic()+scale_fill_manual(values=c("cornflowerblue", "powderblue"))
ggplotly(bmi_plot)
})



### Baseline Characteristics Page Server -Pietro

output$clinicalPlot <- renderPlotly({
  
  clinical_plot <- ggplot(dig.df, aes(x = .data[[input$clinicalVariable]]))+
    geom_histogram(bins = 50, fill = "#81A1C1", colour = "white", na.rm = T)+
    labs(x = variable_labels[input$clinicalVariable], y = "Number of Participants", title = variable_labels[input$clinicalVariable])

  ggplotly(clinical_plot)
  })
output$NYHABox <- renderInfoBox({
  
  infoBox(title = "NYHA Classification",value = tagList("The New York Association (NYHA) Functional Classification is used to classify the severity of heart failure based on how symptoms affect a patient's ability to perfom physical activity. Participants are classified into four classes (I-IV), ranging from no limitations during physical activity (Class I) to experiencing symptoms even at rest (Class IV)."),
          icon = icon("info-circle"),
          color = "light-blue")
})

output$nyhaPlot <- renderPlotly({
  nyha <- factor(dig.df$FUNCTCLS, levels = c(1,2,3,4), labels = c("I", "II", "III", "IV"),
                 ordered = T)
  
  nyha_plot <- ggplot(data.frame(nyha), aes(y = nyha))+
    geom_bar(fill = "#81A1C1", colour = "white")+
    scale_y_discrete(drop = F)+
    labs(x = "Number of Participants", y = "NYHA Functional Class" )
  
  ggplotly(nyha_plot)
})

output$medicalHistoryPlot <- renderPlotly({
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
    labs(x= NULL, y = "Percentage of Participants (%)", title = "Diabetes and Hypertension at Baseline")
})


output$history_plot <- renderPlotly({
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
         title= "Medical History at Baseline")

  }) 

output$symptomsPlot <- renderPlotly({
  
  ggplot(dig.df, aes(y = factor(.data[[input$symptoms_selection]])))+
    geom_bar(fill = "#81A1C1", colour = "white") +
    labs(x = "Number of Participants", y = variable_labels[input$symptoms_selection])
}
)
output$symptomsBox <- renderInfoBox({
  
  infoBox(title = "Signs and Symptoms Classification",value = tagList("Classification: 0-3", subtitle = br(), "0 - No sign/symptom", br(),
                                                                      "1 - Low level of sign/symptom", br(),
                                                                      "2 - Mild level of sign/symptom", br(),
                                                                      "3 - Severe level of sign/symptom"),
          icon = icon("info-circle"),
          color = "light-blue")
})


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




output$medicationPlot <- renderPlotly({
  
  meds.df <- dig.df%>%
    select(DIURETK, DIURET, ACEINHIB, NITRATES, HYDRAL, VASOD)%>%
    pivot_longer(
      cols = everything(),
      names_to = "medication",
      values_to = "status")%>%
    filter(status %in% c(0,1))%>%
    group_by(medication)%>%
    summarise(percentage = sum(status == 1) / n() *100, .groups = "drop")%>%
    mutate(medication = factor(medication, levels = c("DIURETK", "DIURET", "ACEINHIB", "NITRATES", "HYDRAL", "VASOD"),
                               labels = c("Potassium-sparing diuretics", "Other diuretics" , "ACE inhibitors", "Nitrates", "Hydralazine", "Other vasodilators")))
    ggplot(meds.df, aes(x = percentage, y = reorder(medication, percentage)))+
      geom_col(fill = "#81A1C1", colour = "white")+
      labs(x= "Percentage of Participants using medication(%)", y = NULL,
           title= "Medication Use at Baseline")
})




### Undertsanding the Data Page Server -Caoimhe

demographics_page<-reactive({
  
  demographics.df <- dig.df
  if(input$TRTMT != "All"){
    demographics.df <- demographics.df%>%
      filter(TRTMT == input$TRTMT)
  }
  
  if(input$SEX != "All"){
    demographics.df <- demographics.df%>%
      filter(SEX == input$SEX)
    
  }
  if(input$RACE !="All"){
    demographics.df<-demographics.df%>%
      filter(RACE==input$RACE)
  }
  demographics.df%>%
    filter(BMI>= input$BMI[1] & BMI<= input$BMI[2])%>%
    filter(AGE>=input$AGE[1] & AGE <= input$AGE[2])
})

output$demographicsplot1<- renderPlotly({
  
  demoplot<-ggplot(data=demographics_page(), aes(x=AGE, y=BMI))+
    geom_point(alpha=1, colour = "blue")
  
  ggplotly(demoplot)
})

output$table1<- DT::renderDT({
  demographics_page()%>%
    select(TRTMT, SEX, BMI, AGE)
  })



### Comparing Characteristics Page Server  -Pietro


output$comp_scatter <- renderPlotly({
  ggplot(dig.df, aes(x = .data[[input$x_axis]], y = .data[[input$y_axis]]))+
    geom_point(colour = "#81a1c1", alpha = 0.5)+
                 labs(x = variable_labels[input$x_axis], y = variable_labels[input$y_axis],
                      title = paste(variable_labels[input$x_axis], "vs", variable_labels[input$y_axis]))
                 
})

output$comp_boxplot <- renderPlotly({
  dig.df %>%
    filter(KLEVEL < 10)%>%
    gather(key = "Variable", value= "value", AGE, BMI, KLEVEL, CREAT, DIABP, SYSBP, EJF_PER)%>%
    boxplot_comp<- ggplot(aes(x= TRTMT, y = value, fill = TRTMT)) +
    geom_boxplot()+
    facet_wrap(~ Variable, scales = "free_y")+
    labs(x = "Treatment Group", y = "Value") +
    scale_fill_manual(values = c("cyan2", "cyan4"))
    ggplotly(boxplot_comp)
})


output$char_comp <- renderPlot({
  
  char.df <- dig.df%>%
    mutate(HYPERTEN = factor(HYPERTEN, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")),
    DIABETES = factor(DIABETES, 
                      levels=c(0,1), 
                      labels=c("No", "Yes")))
    char.df%>%
    filter(!is.na(.data[[input$char_select]]))%>%
    ggplot(aes(x = factor(.data[[input$char_select]]), y = .data[[input$measurent_select]], fill = factor(.data[[input$char_select]])))+
    geom_boxplot(colour = "black", na.rm = T)+
    scale_fill_manual(values = c("cyan2", "cyan4", "cyan", "cyan3"))+
    labs(title = paste(variable_labels[input$measurent_select], "by", variable_labels[input$char_select]),
         x = variable_labels[input$char_select], y = variable_labels[input$measurent_select])+
    theme(legend.position ="none")
})


output$cat_comp <- renderPlotly({
  
  cat.df<- dig.df%>%
    mutate(HYPERTEN = factor(HYPERTEN, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")),
           DIABETES = factor(DIABETES, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")))
  cat.df%>%
    filter(!is.na(.data[[input$cat_x]]),
           !is.na(.data[[input$cat_y]]))%>%
   ggplot(aes(x= factor(.data[[input$cat_x]]), fill =factor(.data[[input$cat_y]])))+
    geom_bar(position = "fill", colour ="white")+
    scale_y_continuous(labels= scales::label_percent())+
    scale_fill_manual(values = c("cyan2", "cyan4", "cyan", "cyan3"))+
    labs(title = paste(variable_labels[input$cat_y], "by", variable_labels[input$cat_x]),
         x= variable_labels[input$cat_x], y = "Percentage of Participants",
         fill = variable_labels[input$cat_y])
})
### Patient Outcome Server Page  -


### Comparing Char vs Outcome


outcomes_data <- reactive({
  outcomes.df <- dig.df
  if(input$outcomes_treatment != "All"
  ){
    outcomes.df <- outcomes.df%>%
      filter(TRTMT == input$outcomes_treatment)
      
  }
  outcomes.df
})


## num vs outcome
output$outcome_boxplot <- renderPlotly({
  outcomes_data()%>%
    filter(!is.na(.data[[input$outcomes_num]]))%>%
    
    ggplot(aes(x = factor(.data[[input$outcomes_num]]), y = .data[[input$outcome_measurement]],
               fill = factor(.data[[input$outcomes_num]])))+
    geom_boxplot(colour = "black", na.rm = T)+
    scale_fill_manual(values = c("cyan2", "cyan4"))+
    labs(title = paste(variable_labels[input$outcome_measurement], "by", variable_labels[input$outcomes_num]),
                       x = variable_labels[input$outcomes_num], y = variable_labels[input$outcome_measurement])+
    theme(legend.position ="none")
})

## cat vs outcomes

output$outcomes_barplot <- renderPlotly({
  outcomes_cat.df <- outcomes_data()%>%
    mutate(HYPERTEN = factor(HYPERTEN, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")),
           DIABETES = factor(DIABETES, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")),
           PREVMI = factor(PREVMI, 
                          levels=c(0,1), 
                          labels=c("No", "Yes")),
            ANGINA = factor(ANGINA, 
                            levels=c(0,1), 
                            labels=c("No", "Yes")),
           FUNCTCLS = factor(FUNCTCLS, 
                             levels=c(1,2,3,4), 
                             labels=c("I", "II", "III", "IV")),
           DIURETK = factor(DIURETK, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")),
           DIURET = factor(DIURET, 
                           levels=c(0,1), 
                           labels=c("No", "Yes")),
           ACEINHIB = factor(ACEINHIB, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")),
           NITRATES = factor(NITRATES, 
                             levels=c(0,1), 
                             labels=c("No", "Yes")),
           HYDRAL = factor(HYDRAL, 
                           levels=c(0,1), 
                           labels=c("No", "Yes")),
           VASOD = factor(VASOD, 
                           levels=c(0,1), 
                           labels=c("No", "Yes")),
           )
  outcomes_cat.df%>%
    filter(!is.na(.data[[input$outcome_char]]),
           !is.na(.data[[input$outcome_cat]]))%>%
    ggplot(aes(x= factor(.data[[input$outcome_char]]), fill = factor(.data[[input$outcome_cat]])))+
    geom_bar(position = "fill", colour = "white")+
    scale_y_continuous(labels = scales::label_percent())+
    scale_fill_manual(values = c("cyan2", "cyan4"))+
    labs(title=paste(variable_labels[input$outcome_char], "by", variable_labels[input$outcome_cat]),
         x= variable_labels[input$outcome_char], y = "Percentage of participants(%)", fill = variable_labels[input$outcome_cat])
    
})

outcomeplot_page<-reactive({
  
  outcomeplotpage.df <- dig.df%>%
  filter(DEATH==input$DEATH_outcome)
  
  if(input$TRTMT_outcome != "All"){
    outcomeplotpage.df <- outcomeplotpage.df%>%
      filter(TRTMT == input$TRTMT_outcome)
  }
  
  if(input$RACE_outcome != "All"){
    outcomeplotpage.df <- outcomeplotpage.df%>%
      filter(RACE == input$RACE_outcome)
    
  }
  if(input$SEX_outcome !="All"){
    outcomeplotpage.df<-outcomeplotpage.df%>%
      filter(SEX == input$SEX_outcome)
  }
  outcomeplotpage.df
})

output$outcomeplot1<-renderPlotly({
  outcome_1<- ggplot(data=outcomeplot_page(), aes(x=TRTMT, fill=TRTMT))+
    geom_bar(alpha=1, position="dodge")+labs(title="Overall Patient Outcomes", x="Treatment Group", y="Number of Patients", fill="Treatments")+scale_fill_manual(values=c("lightblue", "navy"))+facet_wrap(~SEX)
  
  ggplotly(outcome_1)
  
})


outcomeplot_overall<-reactive({
  
  outcomeplot_overall.df <- dig.df%>%
    filter(DEATH=="Death")
  
  if(input$TRTMT_overall != "All"){
    outcomeplot_overall.df <- outcomeplot_overall.df%>%
      filter(TRTMT == input$TRTMT_overall)
  }
  
  if(input$RACE_overall != "All"){
    outcomeplot_overall.df <- outcomeplot_overall.df%>%
      filter(RACE == input$RACE_overall)
    
  }
  if(input$SEX_overall !="All"){
    outcomeplot_overall.df<-outcomeplot_overall.df%>%
      filter(SEX == input$SEX_overall)
  }
  outcomeplot_overall.df
})

output$overallmortality<-renderPlotly({
  overallmortality<- ggplot(data=outcomeplot_overall(), aes(x=factor(REASON), fill=TRTMT))+
    geom_bar(alpha=1, position="dodge")+labs(title="Overall Patient Outcomes", x="Cause of Deaths", y="Number of Death", fill="Treatments")+scale_fill_manual(values=c( "cyan", "royalblue"))+facet_wrap(~TRTMT)
  
  ggplotly(overallmortality)
  
})





}