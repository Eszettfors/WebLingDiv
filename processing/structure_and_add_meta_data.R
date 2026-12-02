library(tidyverse)
library(rnaturalearth)
library(rnaturalearthdata)

df_cglu = read_csv("data/raw/1.Corpus_Census_By_Country_and_Language.csv")
df_glotto = read_csv("data/processed/glottolog.csv")
df_countries = ne_countries("large")

# select relevant columns (words in cglu5.2)
df_cglu = df_cglu %>%
  select(Country, Language, CGLU_v5.2) %>%
  rename("country_name" = "Country",
         "ISO6393" = "Language")

# reformat country names
df_cglu = df_cglu %>%
  mutate(country_name = str_replace_all(country_name, "_", " "))


# filter cases with NA
df_cglu = df_cglu %>%
  filter(!is.na(CGLU_v5.2))

# Where are mismatches?
df_cglu %>%
  distinct(country_name) %>%
  filter(!country_name %in% df_countries$name)

# adjust names
df_cglu = df_cglu %>%
  mutate(country_name = case_when(country_name == "Eswatini" ~ "eSwatini",
                                  country_name == "Northern Mariana Islands" ~ "N. Mariana Is.",
                                  country_name == "Dominican Republic" ~ "Dominican Rep.",
                                  country_name == "Saint Kitts and Nevis" ~ "St. Kitts and Nevis",
                                  country_name == "Saint Kitts Nevis" ~ "St. Kitts and Nevis",
                                  country_name == "Virgin Islands" ~ "U.S. Virgin Is.",
                                  country_name == "Trinidad Tobago" ~ "Trinidad and Tobago",
                                  country_name == "Cayman Islands" ~ "Cayman Is.",
                                  country_name == "Caicos Islands" ~ "Turks and Caicos Is.",
                                  country_name == "Guadeloupe" ~ "France",
                                  country_name == "Martinique" ~ "France",
                                  country_name == "Saint Vincent" ~ "St. Vin. and Gren.",
                                  country_name == "United States" ~ "United States of America",
                                  country_name == "Central African Republic" ~ "Central African Rep.",
                                  country_name == "Mayotte" ~ "France",
                                  country_name == "Réunion" ~ "France",
                                  country_name == "Democratic Republic Congo" ~ "Dem. Rep. Congo",
                                  country_name == "Sao Tome" ~ "São Tomé and Principe",
                                  country_name == "Sao Tome and Principe" ~ "São Tomé and Principe",
                                  country_name == "Republic of Congo" ~ "Congo",
                                  country_name == "French Guiana" ~ "France",
                                  country_name == "The Vatican" ~ "Vatican",
                                  country_name == "Faroe Islands" ~ "Faeroe Is.",
                                  country_name == "French Polynesia" ~ "Fr. Polynesia",
                                  country_name == "Viet Nam" ~ "Vietnam",
                                  country_name == "Cook Islands" ~ "Cook Is.",
                                  country_name == "Christmas Island" ~ "Australia",
                                  country_name == "Wallis Futuna" ~ "Wallis and Futuna Is.",
                                  country_name == "Solomon Islands" ~ "Solomon Is.",
                                  country_name == "Bosnia and Herzegovina" ~ "Bosnia and Herz.",
                                  country_name == "Marshall Islands" ~ "Marshall Is.",
                                  country_name == "Equatorial Guinea" ~ "Eq. Guinea",
                                  country_name == "Türkiye" ~ "Turkey",
                                  country_name == "Brunei Darussalam" ~ "Brunei",
                                  country_name == "Lao" ~ "Laos",
                                  TRUE ~ country_name))



df_cglu %>%
  distinct(country_name) %>%
  filter(!country_name %in% df_countries$name) # fixed


# add country_codes
df_cglu = df_cglu %>%
  left_join(df_countries %>%
              select(iso_a2_eh, iso_a3_eh, name), join_by("country_name" == "name")) %>%
  as_tibble() %>%
  select(!geometry)


# adjust naming
df_cglu = df_cglu %>%
  rename("n_words" = "CGLU_v5.2", 
         "country_code" = "iso_a2_eh",
         "country_code_a3" = "iso_a3_eh")


# put country codes aside
df_country_codes = df_cglu %>%
  distinct(country_code, country_code_a3, country_name)

df_country_codes %>%
  group_by(country_name) %>%
  summarize(n = n_distinct(country_code_a3)) %>%
  filter(n > 1)


# summarize words across country_code
df_cglu = df_cglu %>%
  group_by(country_code, ISO6393) %>%
  summarize(n_words = sum(n_words)) %>%
  ungroup()


# get percentages
df_cglu = df_cglu %>%
  group_by(country_code) %>%
  mutate(prop_words = n_words / sum(n_words)) %>%
  ungroup()

# is everything in it?
df_cglu %>%
  summarize(n_words = sum(n_words)) #213646273332 = 213B words; publication states 213B words.

words_per_lang = df_cglu %>%
  group_by(ISO6393) %>%
  summarize(n_words = sum(n_words)) %>%
  mutate(perc = n_words / sum(n_words) * 100) %>%
  arrange(-n_words)

#### languages? ####
df_cglu %>%
  distinct(ISO6393) # 146 languages

#### countries? ####
df_cglu %>%
  distinct(country_code) # 184 countries


# add country data
df_countries = df_countries %>%
  as_tibble() %>%
  select(name, continent, region_wb, income_grp) %>%
  rename("country_name" = name)
  

df_cglu = df_cglu %>%
  left_join(df_country_codes) %>%
  left_join(df_countries, join_by(country_name))

# check for NAs
colSums(is.na(df_cglu))

df_cglu %>%
  distinct(country_code) # 184

df_cglu %>%
  distinct(country_code_a3) # 184

df_cglu %>%
  distinct(country_name) # 184

# store country data as separate df
country_data = df_cglu %>%
  distinct(country_code, country_code_a3, country_name, continent, region_wb, income_grp)

##### languages? ####
df_cglu %>%
  distinct(ISO6393) # 146 

df_glotto = df_glotto %>%
  filter(level != "family")

df_cglu %>%
  distinct(ISO6393) %>%
  filter(!ISO6393 %in% df_glotto$ISO6393)

df_cglu %>%
  filter(ISO6393 == "sqi")

df_glotto %>%
  filter(ISO6393 == "swh")

# resolve macrolanguage issues by using one variety as a proxy
df_cglu = df_cglu %>%
  mutate(ISO6393 = case_when(ISO6393 == "ara" ~ "arb", # standard arabic
                              ISO6393 == "aze" ~ "azj", # north azerbaijani
                              ISO6393 == "est" ~ "ekk", # standard estonian
                              ISO6393 == "fas" ~ "pes", # Farsi
                              ISO6393 == "swa" ~ "swh", # swahili
                              ISO6393 == "zho" ~ "cmn", # Mandarin
                              ISO6393 == "que" ~ "quy", # Quechua
                              ISO6393 == "srd" ~ "sro", # Sardinian
                              ISO6393 == "yid" ~ "ydd", # Yiddish
                              ISO6393 == "ori" ~ "ory", # Oriya
                              ISO6393 == "sqi" ~ "als", # Albanian
                              ISO6393 == "kur" ~ "ckb", # Kurdish
                              ISO6393 == "uzb" ~ "uzn", # Uzbek
                              ISO6393 == "pus" ~ "pbu", # Pashto
                              ISO6393 == "mon" ~ "khk", # Mongolian
                              ISO6393 == "nep" ~ "npi", # Nepalese
                              ISO6393 == "mlg" ~ "plt", # malagassy
                              ISO6393 == "lav" ~ "lvs", # latvian
                              TRUE ~ ISO6393))



# recalcualte totals
df_cglu = df_cglu %>%
  group_by(country_code, country_name, ISO6393) %>%
  summarize(n_words = sum(n_words)) %>%
  group_by(country_name) %>%
  mutate(prop_words = n_words / sum(n_words)) %>%
  ungroup()


# join with glottolog
df_glotto = df_glotto %>%
  select(language, macroarea, glottocode, ISO6393, latitude, longitude, aes, classification, family) %>%
  rename("language_name" = language)


df_cglu = df_cglu %>%
  left_join(df_glotto, join_by(ISO6393))

colSums(is.na(df_cglu))

# isolates
df_cglu %>%
  filter(is.na(family)) %>%
  distinct(language_name)

df_cglu = df_cglu %>%
  mutate(family = ifelse(is.na(family), classification, family))


# macroarea
df_cglu %>%
  filter(is.na(macroarea)) %>%
  distinct(language_name)

# check macroareas
df_cglu %>%
  distinct(macroarea)

# check language
df_cglu %>%
  filter(macroarea == "Africa;Eurasia;South America") %>%
  distinct(ISO6393) # english

# resolve macroarea
df_cglu = df_cglu %>%
  mutate(macroarea = case_when(language_name == "Sulka" ~ "Papunesia",
                    language_name == "English" ~ "Eurasia",
                    TRUE ~ macroarea))

# coords
df_cglu %>%
  filter(is.na(latitude)) %>%
  distinct(ISO6393, language_name) # artificial language, place together with esperanto in paris: 49.3      2.81

df_cglu = df_cglu %>%
  mutate(latitude = case_when(ISO6393 %in% c("ido") ~ 49.3,
                              TRUE ~ latitude),
          longitude =  case_when(ISO6393 %in% c("ido") ~ 2.81,
                              TRUE ~ longitude))

# aes
df_cglu %>%
  filter(is.na(aes)) %>%
  distinct(ISO6393, language_name) # Artificial languages --> same as esperanto

df_cglu = df_cglu %>%
  mutate(aes = case_when(ISO6393 %in% c("ido") ~ 1,
                              TRUE ~ aes))

# adjust some know errors with aes
df_cglu = df_cglu %>%
  mutate(aes = case_when(ISO6393 == "ayr" ~ 1,
                         ISO6393 == "crm" ~ 2,
                         ISO6393 == "dip" ~ 1,
                         ISO6393 == "egl" ~ 3,
                         ISO6393 %in% c("bos", "hrv", "pol", "srp", "ckb", "khk", "nno", "als", "zzj", "uzn") ~ 1,
                         ISO6393 == "koi" ~ 2,
                         TRUE ~ aes))


colSums(is.na(df_cglu)) # no NAs left

# store away language data in a separate df
language_data = df_cglu %>%
  distinct(ISO6393, language_name, glottocode, macroarea, latitude, longitude, aes, classification, family)


# check country data
country_data %>%
  distinct(continent)

# remove seven seas
country_data %>%
  distinct(country_name, continent) %>%
  filter(continent == "Seven seas (open ocean)") 

# adjust continent
country_data = country_data %>%
  mutate(continent = case_when(country_name == "Maldives" ~ "Asia",
                               country_name == "Mauritius" ~ "Africa",
                               country_name == "Seychelles" ~ "Africa",
                               TRUE ~ continent))

# check that all data frames can be joined
country_lang_n_words = df_cglu %>%
  select(country_code, ISO6393, n_words)

country_lang_n_words %>%
  left_join(country_data) %>%
  left_join(language_data)

# write all data
write_csv(country_lang_n_words, "data/processed/country_language_n_words.csv")
write_csv(country_data, "data/processed/country_data.csv")
write_csv(language_data, "data/processed/language_data.csv")
