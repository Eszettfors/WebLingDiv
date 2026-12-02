library(tidyverse)
library(shiny)
library(leaflet)
library(tidyverse)
library(rnaturalearth)
library(rnaturalearthdata)
library(sf)
library(ggrepel)
library(treemapify)
library(colorspace)
library(plotly)

# set theme
theme_set(theme_bw())

# this is a shiny app which allows us to visualize the cglu diversity data

# read data ######
country_lang_words = read_csv("data/processed/country_language_n_words.csv")
country_data = read_csv("data/processed/country_data.csv")
language_data = read_csv("data/processed/language_data.csv")
df_diversity = read_csv("data/processed/diversity_measures.csv")
df_geo = ne_countries(scale = "medium")

# join data
country_data = country_data %>%
  mutate(country_code = case_when(is.na(country_code) ~ "NA",
                                  TRUE ~ country_code))

country_lang_words = country_lang_words %>%
  mutate(country_code = case_when(is.na(country_code) ~ "NA",
                                  TRUE ~ country_code))

df_diversity = df_diversity %>%
  mutate(country_code = case_when(is.na(country_code) ~ "NA",
                                  TRUE ~ country_code))

df_cglu = country_lang_words %>%
  left_join(country_data) %>%
  left_join(language_data)


df_diversity = df_diversity %>%
  left_join(country_data)

# set up geo
df_geo = df_geo %>%
  select(iso_a2_eh,
         geometry) %>%
  group_by(iso_a2_eh) %>%
  summarize(geometry = first(geometry))


# add most dominant language and its percent as a diversity variable that can be visualized on the map
# select the most dominant language of each country
df_dominant = df_cglu %>%
  group_by(country_code) %>%
  mutate(percent = n_words / sum(n_words) * 100) %>%
  slice_max(order_by = percent, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  rename("dominant_language" = language_name,
         "dominant_language_percent" = percent) %>%
  select(country_code, dominant_language, dominant_language_percent)


df_diversity = df_dominant %>%
  right_join(df_diversity, join_by(country_code))


# set up language data
df_lang = df_cglu %>%
  group_by(country_code) %>%
  mutate(percent = n_words / sum(n_words) * 100) %>%
  select(country_code, country_name, language_name, n_words, percent)


# add geodata
df_diversity = df_diversity %>%
  right_join(df_geo, join_by("country_code" == "iso_a2_eh")) %>%
  st_as_sf()

df_lang = df_lang %>%
  right_join(df_geo, join_by("country_code" == "iso_a2_eh")) %>%
  st_as_sf()

mst_spkn_langs = df_dominant %>%
  distinct(dominant_language) %>% pull(dominant_language)

# colors for languages
custom_palette = c(
  "French" = "#1f78b4",  # blue
  "English"  = "#e31a1c",  # red
  "Arabic" = "#33a02c",  # green
  "Chinese"  = "#ff7f00",   # orange
  "Spanish" = "#ffDA03", # yellow
  "Russian" = "#6a3d9a", # purple
  "German" = "#606060" # Grey
)

rest_palette = qualitative_hcl(40, "Dark 3")

missing_langs = setdiff(mst_spkn_langs, names(custom_palette))
rest_palette = setNames(rest_palette[seq_along(missing_langs)], missing_langs)
full_palette = c(custom_palette, rest_palette)

# add continetns to df diversity
df_diversity = df_diversity %>%
  left_join(df_cglu %>%
              distinct(country_code, country_name, continent))


###### functions
get_languages = function(data = df_cglu, country){
  langs = data %>%
    filter(country_name == country) %>%
    mutate(words_perc = round(n_words / sum(n_words) * 100, 2)) %>%
    select(language_name, family, n_words, words_perc) %>%
    arrange(desc(words_perc)) %>%
    rename("Language" = "language_name",
           "Family" = "family",
           "words (%)" = "words_perc",
           "words" = "n_words")
  return(langs)
}

get_languages_global = function(data = df_cglu) {
  # summarizes languages on a global level according to words
  langs = data %>%  
    group_by(language_name) %>%
    summarise(
      family = unique(family),
      n_words = sum(n_words, na.rm = TRUE)) %>%
    mutate(percent = round(100 * n_words / sum(n_words), 2)) %>%
    rename("Language" = "language_name",
           "Family" = "family",
           "words (%)" = "percent",
           "words" = "n_words") %>%
    arrange(desc(words))
  return(langs)
}
get_languages_global()

get_languages_by_continent = function(data = df_cglu, continents) {
  # summarizes languages on a continent according to speakers
  langs = data %>%
    filter(continent %in% continents) %>%
    group_by(language_name) %>%
    summarise(
      family = unique(family),
      n_words = sum(n_words, na.rm = TRUE)) %>%
    mutate(percent = round(100 * n_words / sum(n_words), 2)) %>%
    rename("Language" = "language_name",
           "Family" = "family",
           "words (%)" = "percent",
           "words" = "n_words") %>%
    arrange(desc(words))
  return(langs)
}

get_treemap = function(data = df_cglu, country = c("Austria")) {
  
  #filter and get percent
  data = data %>%
    filter(country_name %in% country) %>%
    mutate(percent = n_words / sum(n_words) * 100)
  
  p = ggplot(data, aes(
    area = percent,
    fill = family,
    label = paste0(language_name, "\n", round(percent,2), "%")
  )) +
    geom_treemap(color = "black") +
    geom_treemap_text(
      colour = "white",
      place = "centre",
      grow = TRUE,
      reflow = TRUE
    ) + 
    labs(title = paste0("Language distribution in ", country)) +
    theme(legend.position = "none")
    
  return(p)
  
} 

# add percentage and most spoken language
# adjust naming of variables
df_diversity = df_diversity %>% 
  rename("Richness" = "richness",
         "Exponent Shannon" = "exp_shannon",
         "Inverse Simpson" = "inv_simpson",
         "Lexical Diversity (q=0)" = "lex_div_q_0",
         "Lexical Diversity (q=1)" = "lex_div_q_1",
         "Lexical Diversity (q=2)" = "lex_div_q_2",
         "Number of words" = "tot_words",
         "Dominant Language" = "dominant_language")

# define continent choices
continent_choices = sort(unique(df_cglu$continent))

ui = fluidPage(
  titlePanel("Global Digital Linguistic Diversity (CGLU v5.2 - Words in Common Crawl (2014 - 2019))"),
  tabsetPanel(
    id = "main_tabs",
    
    # --- Tab 1: Diversity Dashboard ---
    tabPanel("Diversity",
             sidebarLayout(
               sidebarPanel(
                 selectInput(
                   inputId = "selected_measure",
                   label = "Select a measure to visualize:",
                   choices = c(
                     "Richness", "Exponent Shannon", "Inverse Simpson",
                     "Lexical Diversity (q=0)", "Lexical Diversity (q=1)",
                     "Lexical Diversity (q=2)", "Number of words", "Dominant Language"
                   ),
                   selected = "Dominant Language"
                 ),
                 radioButtons(
                   inputId = "selected_vis",
                   label = "Select Visualization:",
                   choices = c("Time Series" = "ts", "Language Treemap" = "treemap"),
                   selected = "treemap",
                   inline = TRUE
                 ),
                 
                 checkboxGroupInput(
                   inputId = "selected_continents",
                   label = "Select continent(s):",
                   choices = continent_choices,
                   selected = continent_choices
                 ),
                 actionButton("select_all", "Select All"),
                 actionButton("deselect_all", "Deselect All"),
                 br(), br(),
                 hr(),
                 h4("Most Common Languages"),
                 radioButtons(
                   "table_view_mode", 
                   "Select Table View:", 
                   choices = c("Country" = "country", "Continent" = "continent", "Global" = "global"),
                   selected = "country",
                   inline = TRUE
                 ),
                 DT::dataTableOutput("language_table")
               ),
               mainPanel(
                 leafletOutput("map", height = "700px"),
                 conditionalPanel(
                   condition = "input.selected_vis == 'treemap'",
                   plotOutput("language_treemap", height = "450px")
                 )
               )
             )
    ),
    tabPanel("About",
              h3("About this dashboard"),
              p("This dashboard was created to visualize the linguistic diveristy of the web. The underlying data is derived from CGLU 5.2 (Dunn, 2020; Dunn, 2024), a corpus of geolocated web content based on top-level domain. We accessed the total number words per language in each country and derived measures of linguistic diversity according to the Leinster-Cobbold diversity framework (Leinster & Cobbold, 2012; Essfors, 2025).
               The data was processed by Hannes Essfors who maintains the dashboard. Linguistic Diversity was calculated according to the Leinster-cobbold framework (2012)."),
              p("1. Dunn, J. Mapping languages: the Corpus of Global Language Use. Lang Resources & Evaluation 54, 999–1018 (2020). https://doi.org/10.1007/s10579-020-09489-2"),
              p("2. Jonathan Dunn. 2024. Validating and Exploring Large Geographic Corpora. In Proceedings of the 2024 Joint International Conference on Computational Linguistics, Language Resources and Evaluation (LREC-COLING 2024), pages 17348–17358, Torino, Italia. ELRA and ICCL."),
              p("3. Essfors, H. (2025). Global linguistic diversity – Adapting the Leinster-Cobbold framework from ecology for humanities research. In T. Arnold, M. Fantoli, & R. Ros (Eds.), Anthology of Computers and the Humanities (Vol. 3, pp. 653–669). Association for Computers and the Humanities. https://doi.org/10.63744/srhQaCwGo5mj"),

    )
    ))


# Server
server = function(input, output, session) {
  # --- Diversity data ---
  color_data = reactive({
    req(input$selected_measure, input$selected_continents)
    df_diversity %>%
      filter(continent %in% input$selected_continents) %>%
      mutate(selected_value = .data[[input$selected_measure]])
  })
  
  # for numeric color values
  measures_pal = reactive({
    req(input$selected_measure)
    
    if (input$selected_measure != "Dominant Language") {
      colorNumeric(
        palette = "YlGnBu",
        domain = color_data()$selected_value,
        na.color = "grey"
      )
    } else {
      NULL
    }
  })
  
  # for categoric language colors
  language_colors = colorFactor(
    palette = full_palette, 
    domain = mst_spkn_langs, 
    na.color = "grey"
  )
  
  # Diversity map
  output$map = renderLeaflet({
    leaflet(df_diversity) %>%
      addTiles() %>%
      setView(lng = 0, lat = 20, zoom = 2)
  })
  
  # langauge map
  output$lang_map = renderLeaflet({
    leaflet(df_lang) %>%
      addTiles() %>%
      setView(lng = 0, lat = 20, zoom = 2)
  })
  
  # observe for diversity map
  observe({
    data = color_data()
    # maps
    # case if dominant is selected
    if (input$selected_measure == "Dominant Language") {
      leafletProxy("map", data = data) %>%
        clearShapes() %>%
        clearControls() %>%
        addPolygons(
          layerId = ~country_name,
          fillColor = ~language_colors(`Dominant Language`),
          fillOpacity = ~dominant_language_percent/100,   
          color = "#BDBDC3",
          weight = 1,
          highlight = highlightOptions(weight = 2, color = "#666", bringToFront = TRUE),
          label = ~paste0(country_name, ": ", `Dominant Language`, " (", round(dominant_language_percent, 2), "%)")
        ) %>%
        addLegend(
          pal = language_colors,
          values = data$`Dominant Language`,
          opacity = 1,
          title = "Dominant Language",
          position = "bottomright"
        )
    
    
    # creates the map for numeric measures
    } else {
      pal_func = measures_pal()
      
      leafletProxy("map", data = data) %>%
        clearShapes() %>%
        clearControls() %>%
        addPolygons(
          layerId = ~country_name, 
          fillColor = ~pal_func(selected_value),
          fillOpacity = 0.7,
          color = "#BDBDC3",
          weight = 1,
          highlight = highlightOptions(weight = 2, color = "#666", fillOpacity = 0.9, bringToFront = TRUE),
          label = ~paste0(country_name, ": ", round(selected_value, 2))
        ) %>%
        addLegend(
          pal = pal_func,
          values = data$selected_value,
          opacity = 0.7,
          title = input$selected_measure,
          position = "bottomright",
          labFormat = labelFormat(digits = 3)
        )
    }
  })

  #treemap
  output$language_treemap = renderPlot({
    req(clicked_country())
    get_treemap(country = clicked_country())
   
  })
  
  # Continent select/deselect
  observeEvent(input$select_all, {
    updateCheckboxGroupInput(session, "selected_continents", selected = continent_choices)
  })
  observeEvent(input$deselect_all, {
    updateCheckboxGroupInput(session, "selected_continents", selected = character(0))
  })
  
  clicked_country = reactiveVal(NULL)
  observeEvent(input$map_shape_click, {
    clicked_country(input$map_shape_click$id)
    # Reset table mode back to "country" when user clicks a map
    updateRadioButtons(session, "table_view_mode", selected = "country")
  })
  
  # Use radioButtons input directly
  table_view_mode = reactive({ input$table_view_mode })
  
  # Language table
  output$language_table = DT::renderDataTable({
    mode = table_view_mode()
    
    if (mode == "global") {
      lang_data = get_languages_global() 
      
    } else if (mode == "continent") {
      if (!is.null(input$selected_continents)) {
        lang_data = get_languages_by_continent(
          continents = input$selected_continents
        )
      } else {
        lang_data = data.frame()
      }
      
    } else if (mode == "country" && !is.null(clicked_country())) {
      lang_data = get_languages(country = clicked_country())
      
    } else {
      lang_data = data.frame()
    }
    
    DT::datatable(lang_data, options = list(pageLength = 10), rownames = FALSE)
  })
}

# Run the application 
shinyApp(ui = ui, server = server)
