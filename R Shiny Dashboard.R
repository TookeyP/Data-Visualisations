library(shiny)
library(tidyverse) 
library(sf)
library(bslib)
library(RColorBrewer)
library(leaflet)

stats19Data <- read_csv("Data\\dft-road-casualty-statistics-collision-2021.csv", show_col_types = FALSE)
vehicleData <- read_csv("Data\\dft-road-casualty-statistics-vehicle-2021.csv", show_col_types = FALSE)
uk_LA_boundaries <- read_sf("Data\\LAD_MAY_2025_UK_BGC_V2_1110015208521213948.geojson")

#-----------------DATA PROCESSING-----------------------------------------------

#creating new Dataframes with a smaller selection of columns
reducedStats19Data <- stats19Data %>%
  select(collision_index, longitude, latitude, local_authority_ons_district,
         collision_severity, date, day_of_week, time, road_type)

reducedVehicleData <- vehicleData %>%
  select(collision_index, vehicle_type, sex_of_driver, age_band_of_driver)

#Create combined dataframe linked through collision ID
combinedData <- inner_join(reducedStats19Data,
                           reducedVehicleData, 
                           by = "collision_index")

#renaming column names in dataframe
combinedData <- combinedData %>%
  rename(collisionID = collision_index,
         local_authority = local_authority_ons_district,
         severity = collision_severity,
         sex = sex_of_driver,
         ageBand = age_band_of_driver)

#checking for any duplicated rows
combinedData %>%
  group_by_all() %>%
  filter(n()>1) %>% #select unique groups that appear more than once
  ungroup()
#removing duplicates
combinedData <- combinedData %>% distinct()

#checking for missing data in the new dataframe
combinedData %>% summarise(across(everything(), ~ sum(.x == -1, na.rm = TRUE)))
combinedData %>% summarise(across(everything(), ~ sum(is.na(.))))

#removing rows with NA for longitude and latitude
combinedData <- combinedData %>%
  filter(
    !(is.na(latitude) & is.na(longitude))
  )

#removing rows with missing values in vehicle type and sex
combinedData <- combinedData %>%
  filter(
    !(vehicle_type == -1)
  )

combinedData <- combinedData %>%
  filter(
    !(sex == -1)
  )


# vehicle_type values 97,98,103,104,105,106,108,109,110,113 represent deprecated values
# these are changed to their current values below
#Unknown values (9) for road_type are changed to the most frequent road_type

combinedData <- combinedData %>%
  mutate(
    vehicle_type = ifelse(vehicle_type == 97, 5, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 98, 20, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 103, 2, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 104, 5, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 105, 4, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 106, 4, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 108, 8, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 109, 9, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 110, 10, vehicle_type),
    vehicle_type = ifelse(vehicle_type == 113, 21, vehicle_type),
    road_type = ifelse(road_type == 9, 6, road_type)
  )

# missing values for ageBand are changed to be the average ageBand value
# rounded to nearest integer to fit the categorical values

combinedData <- combinedData %>%
  mutate(
    ageBand = ifelse(ageBand == -1, round(mean(ageBand)), ageBand)
  )

#Splitting date into year, month, day
#so that month can be used as a filter on the dashboard
combinedData <- combinedData %>%
  separate(date, into = c("Day", "Month", "Year"), sep = "/")
  
#adding a time of day column
#to be used as a more broad time filter 
combinedData <- combinedData %>%
  mutate(time_of_day = case_when(
    time >= "05:00:00" & time < "12:00:00" ~ "Morning",
    time >= "12:00:00" & time < "17:00:00" ~ "Afternoon",
    time >= "17:00:00" & time < "21:00:00" ~ "Evening",
    TRUE ~ "Night"
  ))

#Age band has 3 levels for underage drivers
#converting this 1 level for all ages 0-15 

combinedData <- combinedData %>%
  mutate(
    ageBand = ifelse(ageBand == 1 | ageBand == 2 | ageBand == 3, 1, ageBand)
  )

#changing values from numeric representations to actual character values
#all these values are taken from the metadata document for the dataset
cleanStats19Data <- combinedData %>%
  mutate(
    severity = recode(severity,"1" = "Fatal","2" = "Serious","3" = "Slight"),
    Month = recode(Month,"01" = "Jan","02" = "Feb","03" = "Mar","04" = "Apr",
                   "05" = "May","06" = "Jun","07" = "Jul","08" = "Aug",
                   "09" = "Sept","10"="Oct", "11" ="Nov", "12" = "Dec"),
    day_of_week = recode(day_of_week,"1" = "Sunday", "2" = "Monday", 
                   "3" = "Tuesday","4" = "Wednesday", "5" = "Thursday", 
                   "6" = "Friday", "7" = "Saturday"),
    road_type = recode(road_type,"1" = "Roundabout","2" = "One way street",
                   "3" = "Dual carriageway", "6" = "Single carriageway",
                   "7" = "Slip road", "12" = "One way street / slip road"),
    vehicle_type = recode(vehicle_type,"1"="Bicycle","2"="Motorcycle upto 50cc",
                          "3"="Motorcycle 50-125cc","4"="Motorcycle 125-500cc",
                          "5"="Motorcycle over 500cc","8"="Taxi","9"="Car",
                          "10"="Minibus","11"="Bus / Coach","16"="Horse",
                          "17"="Agricultural Vehicle","18"="Tram","19"="Van",
                          "20"="Light Goods vehicle","21"="Heavy Goods Vehicle",
                          "22"="Mobility Scooter","23"="eBike","90"="Other"),
    sex = recode(sex,"1"="Male","2"="Female","3"="Not Known"),
    ageBand = recode(ageBand,"1"="0-15","4"="16-20","5"="21-25","6"="26-35",
                     "7"="36-45","8"="46-55","9"="56-65","10"="66-75",
                     "11"="Over 75")
  )

#Change all character data types to factors
#Factors are preferred data type for categorical values

finalData <- cleanStats19Data %>%
  mutate(
    severity = as.factor(severity),
    Month = as.factor(Month),
    day_of_week = as.factor(day_of_week),
    road_type = as.factor(road_type),
    vehicle_type = as.factor(vehicle_type),
    sex = as.factor(sex),
    ageBand = as.factor(ageBand),
    time_of_day = as.factor(time_of_day)
  )

#Last step is to order some the factors 
#so that they display in the correct order in visualisations 

finalData$Month <- factor(finalData$Month, levels = 
                            c("Jan","Feb","Mar","Apr","May","Jun","Jul",
                              "Aug","Sept","Oct","Nov","Dec"))
finalData$day_of_week <- factor(finalData$day_of_week, levels = c("Monday",
                                "Tuesday","Wednesday","Thursday","Friday",
                                "Saturday","Sunday"))
finalData$time_of_day <- factor(finalData$time_of_day, levels = 
                                  c("Morning","Afternoon","Evening","Night"))
finalData$severity <- factor(finalData$severity, levels = c("Slight","Serious",
                                                            "Fatal"))


#---------------------SHINY DASHBOARD-------------------------------------------

ui <- page_sidebar(
  title = ("UK Traffic Collision Data 2021"),
  theme = bs_theme(preset = "flatly"),
  sidebar = sidebar(

    checkboxGroupInput('month',"Filter by Month:", 
                   choices = c(levels(finalData$Month)), 
                   selected = levels(finalData$Month)),
    checkboxGroupInput('day',"Filter by Day of the Week:",
                       choices = c(levels(finalData$day_of_week)),
                       selected = levels(finalData$day_of_week)),
    checkboxGroupInput('time',"Filter by Time of Day:",
                   choices = c(levels(finalData$time_of_day)),
                   selected = levels(finalData$time_of_day)),
    h4("Filter Controls:"),
    actionButton("reset_all","Reset All Filters",
                 icon = icon("refresh"),
                 style = "width: 100%; margin-top: 10px;"),
    actionButton("clear_all","Clear all filters",
                 style = "width: 100%; margin-top: 10px;")
  ),
  
  layout_column_wrap(
    width = 1/2,
    card(
      card_header("Severity of Collisions by Road Type"),
      plotOutput("plot1")
    ),
    card(
      card_header("Geographic Distribution of Collisions by Local Area"),
      leafletOutput("plot2")
    ),
    card(
      card_header("Collisions by Driver Demographics"),
      plotOutput("plot3")
    ),
    card(
      card_header("Vehicle Type with the most Collisions"),
      plotOutput("plot4")
    )
  )
)
   
  

#-------------------SERVER------------------------------------------------------

server<- function(input, output,session) {
  
#reset filters button
  observeEvent(input$reset_all, {
    updateCheckboxGroupInput(session, 'month',
                             selected = levels(finalData$Month))
    updateCheckboxGroupInput(session, 'time',
                             selected = levels(finalData$time_of_day))
    updateCheckboxGroupInput(session, 'day',
                             selected = levels(finalData$day_of_week))
    })
  observeEvent(input$clear_all, {
    updateCheckboxGroupInput(session, 'month',
                             selected = character(0))
    updateCheckboxGroupInput(session, 'time',
                             selected = character(0))
    updateCheckboxGroupInput(session, 'day',
                             selected = character(0))
  })

#Applying Filters to dataframe
  
  filtered_data <- reactive({
    req(input$month, input$time, input$day)
    
    data <- finalData %>%
      filter(
        Month %in% input$month,
        time_of_day %in% input$time,
        day_of_week %in% input$day
      )
      
    return(data)
  })
  
 
  
#Plot 1 ---------------------------------------------------
  
  output$plot1 <- renderPlot({
    
    #displaying a message when no filters are selected:
    validate(
      need(input$month, "Please select at least one Month"),
      need(input$day, "Please select at least one day of the week"),
      need(input$time, "Please select at lease one Time of Day")
    )
    
    
    #Plotting the chart
    ggplot(filtered_data(), aes(x = severity, fill = severity)) +
      geom_bar(position = position_dodge(width = 0.9)) +
      geom_text(
        aes(y= after_stat(count),label = after_stat(count)),
        stat = "count",
        position = position_dodge(width = 0.9),
        vjust = -0.5,
        size = 4
      ) +
      facet_wrap(~ road_type, nrow = 1)+
      
      labs(
        x = "", 
        y = "Number of Collisions",
        fill = "Collision Severity"
      ) +
      scale_fill_brewer(palette = "YlOrBr") + 
      theme_minimal()+
      theme(
        axis.title = element_text(size = 15),
        axis.text.x = element_blank(),
        panel.background = element_rect(fill ="azure3"),
        legend.position = "bottom",
        legend.background = element_rect(fill = "azure2"),
        legend.text = element_text(size = 11),
        strip.text = element_text(size = 12),
        strip.background = element_rect(fill = "azure2")
      )
  })
  

  
#Plot 2-------------------------------------------
  output$plot2 <- renderLeaflet({
    
    #displaying a message when no filters are selected:
    validate(
      need(input$month, "Please select at least one Month"),
      need(input$day, "Please select at least one day of the week"),
      need(input$time, "Please select at lease one Time of Day")
    )
    
    #using the filtered dataframe as basis for plot
    current_data <- filtered_data()
    
    #aggregating collision counts and joining to sf
    collisionbyArea <- current_data %>%
      group_by(local_authority) %>%
      summarise(
        total_collisions = n()
      )%>%
      ungroup()
    
    geoCollisionData <- uk_LA_boundaries %>%
      left_join(collisionbyArea,by = c("LAD25CD" = "local_authority")) %>%
      sf::st_as_sf() #ensuring that is still a sf
    
    #Creating colour bins 
    mybins <- c(0,25,50,100,250,500,1000,2500,Inf)
    pallette <- colorBin(
      palette = "YlOrBr", domain = geoCollisionData$total_collisions,
      na.color = "transparent", bins = mybins
    )
    
    # text pop ups 
    textpopup <- paste0(
      "<b>Area: </b>", geoCollisionData$LAD25NM, "<br/>",
      "<b>Collisions: </b>", ifelse(is.na(geoCollisionData$total_collisions), 
                                    0, geoCollisionData$total_collisions)
    )%>%
      lapply(htmltools::HTML)
    
    #Generating the map plot
    leaflet(geoCollisionData, options = leafletOptions(
      minZoom = 5,
      maxZoom = 15
    )) %>%
      addTiles() %>%
      setMaxBounds(lng1 = -10, lat1 = 49, #limiting the map to just UK
                   lng2 = 2, lat2 = 61) %>%
      #setView(lat = 54, lng = -2, zoom = 6) %>% #initialises map zoomed 
      addPolygons(
        fillColor = ~pallette(total_collisions),
        stroke = TRUE,
        fillOpacity = 0.9,
        color = "white",
        weight = 0.3,
        label = textpopup
      ) %>%
      addLegend(
        pal = pallette, values = ~total_collisions, opacity = 0.9,
        title = "No. of Collisions", position = "bottomleft"
      )
  })
  
#Plot 3--------------------------
  output$plot3 <- renderPlot({
    
    #displaying a message when no filters are selected:
    validate(
      need(input$month, "Please select at least one Month"),
      need(input$day, "Please select at least one day of the week"),
      need(input$time, "Please select at lease one Time of Day")
    )
    
    #creating summary dataframe with collisions
    #grouped by age / sex
    plot_data <- filtered_data() %>%
      group_by(ageBand,sex) %>%
      summarise(total_collisions = n(), .groups = 'drop') 
     
    
    #plotting chart
    ggplot(plot_data, aes(y = ageBand, x = total_collisions, fill = sex))+
      geom_bar(stat = "identity", position = "dodge")+
      theme_minimal() +
      scale_fill_brewer(palette = "Set2") +
      labs (
        y = "Age Band",
        x = "Number of Collisions",
        fill = "Driver Sex"
      )+
      theme(
        panel.background = element_rect(fill ="azure3"),
        legend.position = "bottom",
        legend.background = element_rect(fill = "azure2"),
        legend.text = element_text(size = 11),
        axis.title = element_text(size = 15),
        axis.text.y = element_text(size = 11)
      )
  })
  
#Plot 4-------------------------------------
  output$plot4 <- renderPlot({
    
    #displaying a message when no filters are selected:
    validate(
      need(input$month, "Please select at least one Month"),
      need(input$day, "Please select at least one day of the week"),
      need(input$time, "Please select at lease one Time of Day")
    )
    
    #summary dataframe
    #grouped by vehicle type
    vehicleplot_data <- filtered_data() %>%
      group_by(vehicle_type) %>%
      summarise(total_collisions = n(), .groups = 'drop')%>%
      filter(!is.na(vehicle_type)) %>%
      slice_max(total_collisions, n = 10) #select top 10 vehicles
    
    #plotting chart
    ggplot(vehicleplot_data, aes(x = total_collisions,
                                 y = reorder(vehicle_type, total_collisions),
                                 fill = total_collisions))+
      geom_col()+
      geom_text(aes(label = total_collisions), hjust = -0.1, size = 4)+
      scale_fill_gradient(low = "#66c2a5", high = "#fc8d62")+
      theme_minimal()+
      labs(
        x = "Number of Collisions",
        y = ""
      )+
      theme(
        legend.position = "none",
        axis.text.y = element_text(size = 11),
        axis.title = element_text(size = 15),
        panel.background = element_rect(fill ="azure3")
      )
  })
}

shinyApp(ui, server)
