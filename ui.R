##this is for the ui##

#packages required installed and loaded# 

library(fresh)
library(shiny)
library(shinythemes)
library(bslib)
library(ggplot2)
library(shinydashboard)
library(plotly)
library(DT)

dig.df <- read.csv("DIG-1.csv")

##start on UI#caoimhe##

##dashboard##
dashboard_theme<- create_theme(adminlte_color(light_blue="#434C5E"), 
                               adminlte_sidebar(width="250px", dark_bg = "#D8DEE9", dark_hover_bg = "#81A1C1", dark_color = "#2E3440"), adminlte_global(content_bg = "#FFF", box_bg = "#D8DEE9", info_box_bg="#D8DEE9"))

##sidebar##
sidebar<-dashboardSidebar(width=250,sidebarSearchForm(textId="searchText", buttonId ="searchButton", label="Search..."),
sidebarMenu(id="navigation",
    menuItem("Home", tabName ="Home", icon=icon("home")), 
    menuItem("Participants Demographics", tabName = "Participants", icon=icon("id-card")), 
    menuItem("Clinical and health status", tabName = "Baseline_Characteristics", icon=icon("notes-medical")), 
    menuItem("Understanding the Data", tabName = "Understanding_the_data", icon=icon("chart-simple")),
    menuItem("Comparing the Data", tabName = "comparing_characteristics", icon=icon("chart-line")),
    menuItem("Participant Ouctomes", tabName = "_outcomes", icon=icon("heart-pulse")))
  )

##body##

body<-dashboardBody(use_theme(dashboard_theme), 
    tags$head(tags$style(HTML('.main-header .logo{
                              font-family: "Georgia", Times, "Times New Roman", serif;
                              font-weight: bold;
                              font-size:32px;}'))),
   
     ### Home Ui Page -Caoimhe##
#tabs#

tabItems(tabItem(tabName = "Home",
                 h2("Welcome to the DIG Trial!"), p("The Digitalis Investigation Group (DIG) was carried out previously as a multicenter trial with greater than 300 participating centers in the US and Canada. 
DIG trial was carried out as a randomized and double-blind trial. The trial was carried out in participants to examine the safety and efficacy of using Digoxin as treatment in participants specifically with congestive heart failure in sinus rhythm. 
On this app the data from the DIG trial can be explored specifically the outcomes and baseline data. Below the proportion of participants who received the placebo and whom received the Digoxin treatment is visualised. You can select an age range and visualise the percentage of participants within that range participating in the trial."),
                 fluidRow(infoBox("Total Participants in the Trial", nrow(dig.df), icon=icon("users-rays"), width=8, color="black")),
fluidRow(column(width=8,box(title = "About the Digoxin Trial", background="light-blue", solidHeader=TRUE,width = NULL, 
            p("Participants were randomly assigned to received Digoxin or Placebo treatment. The percentage of participant's in both groups is visualised."), 
            plotlyOutput("Proportion_of_Participants"), height=550, p("Figure 1: The barchart displays the distribution of participants in the trial."))),
column(width=4,box(width=NULL, title="Select Participants Age:", sliderInput("slider","Age range:", min= min(dig.df$AGE), max= max(dig.df$AGE), value=c(30,40))), 
       infoBoxOutput("digoxinBox", width=12), infoBoxOutput("placeboBox", width=12)))), 


###participants demographics in the trial -caoimhe###
#first tab participants, plotlys#
tabItem(tabName = "Participants", 
        h2("Participants of the Trial Information Page"), p("At the start of the DIG trial baseline measurements were taken from the participants, here you can explore the participants demographic measurements. The participants demographics include: Age, Sex, Race and BMI."),
        fluidRow(tabBox(width=12, 
                        
#participants age plot#
            tabPanel("Participants Age", h3("Age distribution in both treatment groups"), plotlyOutput("agePlot"),  p("Figure 2: The histogram displays the distribution of age per year across participants.")), 

#participants sex plot#
tabPanel("Participants Sex", h3("Sex distribution in the treatment groups"), plotlyOutput("sexPlot"), p("Figure 3: The barchart displays the distribution of sex across participants in the trial.")), 

#participants race plot#
tabPanel("Participants Race", h3("Race distribution in the treatment groups"), plotlyOutput("racePlot"), p("Figure 4: The barchart displays the distribution of race across participants in the trial.")), 

#participants bmi plot#
tabPanel("Participants BMI", h3("BMI distribution in both treatment groups"), plotlyOutput("bmiPlot"), p("Figure 5: The boxplot displays the distribution of BMI across participants in the trial."))))), 



### Baseline Characteristics UI Page -Pietro
tabItem(tabName = "Baseline_Characteristics", 
        h2("Baseline Characteristics content"), p("Here the participants' clinical measurements at the beginning of the Digoxin Trial can be explored, including heart health, symptoms, medical history, and medication use. Below you can choose a section to see what was recorded."),
  fluidRow(tabBox(width = 12, 

### Heart and health tab
                  
                  tabPanel("Heart Health and Measurements", selectInput("clinicalVariable", "Select a measurement:", choices = c("Ejection Fraction (%)" = "EJF_PER" , "Systolic blood pressure (mmHg)" = "SYSBP", "Diastolic blood pressure (mmHg)" = "DIABP", "Serum creatinine (mg/dL)" = "CREAT", "Heart Rate (beats/min)" = "HEARTRTE", "Serum Potassium (mg/dL)" = "KLEVEL" )) ,plotlyOutput("clinicalPlot"),
                           p("Figure 6: The histogram displays the distribution of the selected clinical measurement across participants."), hr(),
                           h3("NYHA Functional Class"),fluidRow(infoBoxOutput("NYHABox", width=12)), plotlyOutput("nyhaPlot"), p("Figure 7: The chart displays the number of participants in each NYHA functional class.")),

### Signs and symptoms tab

                  tabPanel("Signs and Symptoms", h3("Signs and Symptoms at Baseline"),p("Here the signs and symptoms recorded when the participants entered the trial can be explored"), selectInput("symptoms_selection", "Select a sign or symptom:", choices = c("Shortness of breath at rest" = "RESTDYS", "Shortness of breath during activity" = "EXERTDYS", "Activity limitations" = "ACTLIMIT", "Peripheral swelling" = "PEDEMA", "Pulmonary crackles" = "RALES", "Elevated jugular venous pressure" = "ELEVJVP", "Additional heart sound(S3)" = "S3", "Pulmonary congestion" = "PULCONG" )),fluidRow(infoBoxOutput("symptomsBox", width=12)), plotlyOutput("symptomsPlot"), p("Figure 8: The chart displays the number of participants recorded in each category of the selected sign or symptom.")),

### Medical history tab

                  tabPanel("Medical History", h3("Medical History Overview"), selectInput("HistoryTreatment", "Select treatment group:", choices = c("All participants" = "All", "Placebo"= "Placebo", "Digoxin" = "Digoxin")), plotlyOutput("history_plot"), p("Figure 9: The chart compares the percentage of participants with a previous medical history (Can be filtered by treatment group)."), hr(), h3("Diabetes and Hypertension"), plotlyOutput("medicalHistoryPlot"), p("Figure 10: The chart shows the percentage of participants with diabetes only, hypertension only, both conditions, or neither.")),

### medication use history

                  tabPanel("Medication Use", h3("Medication Combinations"), p("Select medications to see how many participants took exactly that combination."), checkboxGroupInput("select_meds", "Select medications:", choices = c("Potassium-sparing diuretics" = "DIURETK", "Other diuretics" = "DIURET", "ACE inhibitors" = "ACEINHIB", "Nitrates" = "NITRATES", "Hydralazine" = "HYDRAL", "Other vasodilators" = "VASOD")),fluidRow(infoBoxOutput("medCombCount", width = 12)), hr(), plotlyOutput("medicationPlot"), p("Figure 11: The chart shows the percentage of participants taking each medication at baseline."))))),






### understanding the data UI Page -Caoimhe
tabItem(tabName= "Understanding_the_data", 
        h2("Understanding the data"), p("Below you can select and compare some of the participants baseline demographic characteristics which was recorded at the start of the trial."),
        fluidRow(tabBox(width=12,
          tabPanel("Participants Characteristics",
          fluidRow(column(width=4, 
            selectInput(inputId="TRTMT", label="Select Treatment Group:", choices=c("All", "Placebo", "Digoxin"), multiple=FALSE), 
            radioButtons(inputId="SEX", label="Select Participant Sex:", choices=c("All","Female", "Male")),
            radioButtons(inputId="RACE", label="Select Participant Race:", choices=c("All", "White", "Nonwhite")),
          sliderInput("BMI", "Select Participant BMI Range:", min=14, max=64, value=c(30,40)), 
          sliderInput("AGE", "Select Participant Age Range:", min=21, max=90, value=c(30,40))), 
          column(width=8, box(width=12, title ="Scatter Plot", collapsible=TRUE,background="light-blue", solidHeader = TRUE, 
                       plotlyOutput("demographicsplot1"), p("Figure 12: The scatterplot displays the distribution of demographic characteristics across participants in the trial.")))), 
                   fluidRow(box(width=12, title="Data", collapsible=TRUE, solidHeader = TRUE, DT::DTOutput("table1"))))))),

### comparing characteristics UI Page -Pietro

tabItem(tabName = "comparing_characteristics", h2("Comparing the Data"), p("Here you can compare different characteristics of participants in the trial."),
        fluidRow(tabBox(width = 12,
                        
###Comparing measurements 
                        
                        tabPanel("Comparing Measurements", selectInput("x_axis", "Select first measurement:", choices = c("Ejection Fraction (%)" = "EJF_PER" ,"Age" = "AGE","BMI" = "BMI", "Systolic blood pressure" = "SYSBP", "Diastolic blood pressure" = "DIABP", "Heart rate" = "HEARTRTE", "Serum creatinine" = "CREAT", "Serum Potassium" = "KLEVEL")),
                                  selectInput("y_axis", "Select second measurement:", choices = c("Ejection Fraction (%)" = "EJF_PER" ,"Age" = "AGE","BMI" = "BMI", "Systolic blood pressure" = "SYSBP", "Diastolic blood pressure" = "DIABP", "Heart rate" = "HEARTRTE", "Serum creatinine" = "CREAT", "Serum Potassium" = "KLEVEL"), selected = "BMI"), plotlyOutput("comp_scatter"), p("Figure 13: Each point represents an individual participant, allowing the relationship between the two selected measurements"), hr(), h3("Baseline Characteristics by Treatment Group"), plotlyOutput("comp_boxplot"), p("Figure 14: The boxplots compare the distribution of selected clinical measurements between the Placebo and Digoxin treatment groups.")),
                


### comparing categoricals


                        tabPanel("Categorical Comparisons", h3("Comparing Categorical Characteristics"), p("Here the relationship between different participant characteristics can be explored."),
                                  selectInput("cat_x", "Select first characteristic:", choices = c("Sex" = "SEX", "Diabetes" = "DIABETES", "Hypertension" = "HYPERTEN", "NYHA Functional Class" = "FUNCTCLS", "Treatment Group" = "TRTMT")),
                                  selectInput("cat_y", "Select second characteristic:", choices = c("Sex" = "SEX", "Diabetes" = "DIABETES", "Hypertension" = "HYPERTEN", "NYHA Functional Class" = "FUNCTCLS", "Treatment Group" = "TRTMT"), selected = "DIABETES"), plotlyOutput("cat_comp"), p("Figure 15: The chart displays the percentage distribution of one selected categorical characteristic across the categories of another characteristic.")),        
### comparing Characteristics
                        
                        
                        tabPanel("Participant Characteristics", h3("Comparing Participant Characteristics"), p("Here how clinical measurements differ between groups of participants can be explored."),
                                 selectInput("char_select", "Select a characteristic:", choices = c("Sex" = "SEX", "Diabetes" = "DIABETES", "Hypertension" = "HYPERTEN", "NYHA Functional Class" = "FUNCTCLS")),
                                 selectInput("measurent_select", "Select a measurement:", choices = c("Ejection Fraction (%)" = "EJF_PER" ,"Age" = "AGE","BMI" = "BMI", "Systolic blood pressure" = "SYSBP", "Diastolic blood pressure" = "DIABP", "Heart rate" = "HEARTRTE", "Serum creatinine" = "CREAT", "Serum Potassium" = "KLEVEL")), plotOutput("char_comp"), p("Figure 16: The boxplots compare the distribution of the selected numerical measurement between the different participant groups."))
        


        ))),
### Outcomes UI Page -

tabItem(tabName = "_outcomes", h2("Participant Outcomes"), p("On this page you can explore the participants outcomes following the trial and their cause of death."), 
        fluidRow(tabBox(width=12,
                        tabPanel("Participant outcomes", p("Here you can explore the participants outcomes in the trial."), 
                                 fluidRow(column(width=4, 
                                selectInput(inputId="TRTMT_outcome", label="Select Treatment Group:", choices=c("All", "Placebo", "Digoxin"), multiple=FALSE), 
                                 selectInput(inputId="DEATH_outcome", label="Select Participant outcome:", choices=c("Alive", "Death"), multiple=FALSE), 
                                 radioButtons(inputId="RACE_outcome", label="Select Participant Race:", choices=c("All","White", "Nonwhite")),
                                radioButtons(inputId="SEX_outcome", label="Select Participant Sex:", choices=c("All", "Male", "Female"))), 
                        column(width=8, box(width=12, title ="Bar chart of Participant Outcomes", collapsible=TRUE,background="light-blue", solidHeader = TRUE, 
                                            plotlyOutput("outcomeplot1"), p("Figure 17: The barchart displays the participants overall outcomes following the trial."))))),
                        ### comparing characteristics vs outcomes
                        tabPanel("Characteristics vs Outcomes",
                                 p("Here how baseline participant characteristics and measurements are associated with participant outcomes during the DIG trial can be explored."),
                                 selectInput("outcomes_treatment", "Select Treatment Group:", choices = c("All", "Placebo", "Digoxin")),
                                 ## numerical vs outcome
                                 h3("Measurements vs Participant Outcomes"), 
                                 p("Compare the distribution of baseline measurements between participants with different outcomes."),
                                 fluidRow(column(width = 6, 
                                    selectInput("outcome_measurement", "Select Measurement:",
                                      choices = list("Demographics" = c("Age" = "AGE", "BMI" = "BMI"),
                                                                                       "Heart Health" = c("Ejection Fraction (%)" = "EJF_PER" ,"Systolic blood pressure (mmHg)" = "SYSBP", "Diastolic blood pressure (mmHg)" = "DIABP", "Heart rate" = "HEARTRTE"),
                                                                                       "Blood Measurement" = c("Serum creatinine" = "CREAT", "Serum Potassium" = "KLEVEL")))),
                                          column(width = 6, 
                                                 selectInput("outcomes_num", "Select Participant Outcome:",
                                                                        choices = c("Mortality" = "DEATH",
                                                                                    "Hospitalisation" = "HOSP", "Cardiovascular Disease" = "CVD",
                                                                                    "Worsening Heart Failure" = "WHF")))),
                                 plotlyOutput("outcome_boxplot"), p("Figure 18: The boxplots compare baseline measurements between participants who experienced different participant outcomes during the trial."), hr(),
                                 ## Cat vs Outcomes
                                 h3("Categorical Characteristics vs Participant Outcomes"), p("Compare the proportion of participants experiencing different outcomes according to their baseline characteristics."),
                                 fluidRow(column(width = 6, selectInput("outcome_char", "Select Characteristic:",
                                                                        choices = list("Demographics" = c("Sex" = "SEX", "Race" = "RACE"),
                                                                                       "Heart Health" = c("NYHA Functional Class" = "FUNCTCLS"),
                                                                                       "Medical History" = c("Diabetes" = "DIABETES", "Hypertension" = "HYPERTEN", "Previous Heart Attack" = "PREVMI", "Angina" = "ANGINA"),
                                                                                       "Signs and symptoms" = c("Shortness of breath at rest" = "RESTDYS", "Shortness of breath during activity" = "EXERTDYS", "Activity limitations" = "ACTLIMIT", "Peripheral swelling" = "PEDEMA", "Pulmonary crackles" = "RALES", "Elevated jugular venous pressure" = "ELEVJVP", "Additional heart sound(S3)" = "S3", "Pulmonary congestion" = "PULCONG" ),
                                                                                       "Medication Use" = c("Potassium-sparing diuretics" = "DIURETK", "Other diuretics" = "DIURET", "ACE inhibitors" = "ACEINHIB", "Nitrates" = "NITRATES", "Hydralazine" = "HYDRAL", "Other vasodilators" = "VASOD")))),
                                          column(width = 6, selectInput("outcome_cat", "Select Participant Outcome:",
                                                                        choices = c("Mortality" = "DEATH",
                                                                                    "Hospitalisation" = "HOSP", "Cardiovascular Disease" = "CVD",
                                                                                    "Worsening Heart Failure" = "WHF")))), plotlyOutput("outcomes_barplot"), p("Figure 19: The chart displays the percentage of participants experiencing each selected outcome across the categories of the chosen baseline characteristic.")),
tabPanel("Participant overall Death", p("Here you can explore the participants overall deaths within the trial."), 
         fluidRow(column(width=4, 
                         selectInput(inputId="TRTMT_overall", label="Select Treatment Group:", choices=c("All", "Placebo", "Digoxin"), multiple=FALSE), 
                         radioButtons(inputId="RACE_overall", label="Select Participant Race:", choices=c("All","White", "Nonwhite")),
                         radioButtons(inputId="SEX_overall", label="Seclect Participant Sex:", choices=c("All", "Male", "Female"))), 
                  column(width=8, box(width=12, title ="Bar chart of Participant Overall Deaths.", collapsible=TRUE,background="light-blue", solidHeader = TRUE, 
                                      plotlyOutput("overallmortality"), p("Figure 20: The barchart displays the participants overall cause of death following the trial. The number [1] cause of death was worsening heart failure, [2] other cardic reasons, [3] other vascular reasons, [4] unknown and [5] non-cardic and non-vascular, this is as per the offical article on the effects of digoxin on mortality (The Digitalis Investigation Group(1997))"))))))))))


#ui#

ui <- dashboardPage(dashboardHeader(title = "Digoxin Trial", titleWidth = 250),sidebar, body)
