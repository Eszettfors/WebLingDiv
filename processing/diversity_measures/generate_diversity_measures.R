library(tidyverse)
source("processing/diversity_measures/asjp_get_similarity.R")

# this script takes the CGLU data and generates diversity measures for each country and year

#read twitter data
df_cglu = read_csv("data/processed/country_language_n_words.csv")

# fix namibia
df_cglu = df_cglu %>%
  mutate(country_code = case_when(is.na(country_code) ~ "NA",
                             TRUE ~ country_code))


# generate similarity measures ----------------
# pull langs from data
langs = df_cglu %>%
  distinct(ISO6393) %>%
  pull()

# read similarity matrix
sim_m = read_rds("data/processed/lexical_similarity_matrix.rds")

# generate diversity
# for each year, generate q = 0, q = 1 and q = 2 for each country both naive and similarity aware
test_vec = df_cglu %>%
  filter(country_code == "CH") %>%
  pull(n_words)

get_prop_vec = function(n_words){
  #takes a vector with n_words and turns it into a proportion vector
  prop_vec = n_words / sum(n_words)
  return(prop_vec)
}

sum(get_prop_vec(test_vec))


get_richness = function(n_words){
  # takes a vector with n_words per language and calculates the richness
  n_words = n_words[n_words != 0]
  richness = length(n_words)
  return(richness)
}

get_richness(test_vec)


get_exp_shannon = function(n_words){
  # takes a vector of proportions and calculates the exponent shannon entropy
  
  prop_vec = get_prop_vec(n_words)
  prop_vec = prop_vec[prop_vec != 0]
  log_vec = log(prop_vec)
  entropy = -sum(prop_vec*log_vec)
  return(exp(entropy))
}

get_exp_shannon(test_vec)


get_inv_simp = function(prop_vec){
  # takes a vector of proportions and calculates the inverse simpson
  
  prop_vec = get_prop_vec(prop_vec)
  prop_vec = prop_vec[prop_vec != 0]
  squared_prop = prop_vec*prop_vec
  inv_simp = 1/sum(squared_prop)
  
  return(inv_simp)
}

get_inv_simp(test_vec)


test_iso = df_cglu %>%
  filter(country_code == "CH") %>%
  pull(ISO6393)

subset_and_reorder = function(matrix, labels){
  # this function takes a matrix and labels and input and subsets the matrix to match the values in the label.
  
  matrix = matrix[labels, labels]
  
  return(matrix)
}

subset_langs = function(sim_m, langs, n_words){
  
  # subset to langs found in the similarity matrix
  sim_langs = rownames(sim_m)
  
  # save the indices of the langs that exist in the similarity matrix
  valid_idx = langs %in% sim_langs
  
  # Subset langs and n_words according to the indices
  langs = langs[valid_idx]
  n_words = n_words[valid_idx]
  return(list(langs, n_words))
  
}


get_shannon_diversity = function(langs, n_words, sim_m){
  # calculates diversity for q = 1 ergo shannon given a vector with proportions
  
  # subset the languages and their n_words to match that of the sim vector in case not all languages are covered 
  langs_and_n_words = subset_langs(sim_m, langs, n_words)
  langs = langs_and_n_words[[1]]
  n_words = langs_and_n_words[[2]]
  
  
  
  # subset sim matrix to the languages
  sim_m = subset_and_reorder(sim_m, langs)
  
  
  prop_vec = get_prop_vec(n_words)
  
  # for each proportion, get the expected similarity to all other proportions
  expected = log(sim_m %*% prop_vec)
  
  # for each proportion, multiply by expected similarity to all other proportions
  # and derive entropy
  E = -1 * sum(prop_vec * expected)
  
  # exponentiate entropy to get diversity
  D = exp(E)
  
  return(D)
}
langs2 = c("kor", "jpn", "deu", "hun")
test_vec2 = c(5, 5, 5, 5)

I = matrix(data = 0, nrow = length(test_vec2),
           ncol = length(test_vec2))

diag(I) = 1
colnames(I) = langs2
rownames(I) = langs2
get_shannon_diversity(langs2, test_vec2, sim_m)
get_shannon_diversity(langs2, test_vec2, I)

get_shannon_diversity(test_iso, test_vec, sim_m)

get_diversity_q = function(langs, n_words, sim_m, q = 0){
  # a general function to implement diversity for any q
  
  # to avoid division with zero, implement shannon diversity as a special case
  if (q == 1){
    return(get_shannon_diversity(langs, n_words, sim_m))
  }
  
  # subset the languages and their n_words to match that of the sim vector in case not all languages are covered 
  langs_and_n_words = subset_langs(sim_m, langs, n_words)
  langs = langs_and_n_words[[1]]
  n_words = langs_and_n_words[[2]]
  
  # subset sim matrix to the languages
  sim_m = subset_and_reorder(sim_m, langs)
  
  # proportion vector
  prop_vec = get_prop_vec(n_words)
  
  
  # get expected similarity to all other prop for each proportion
  expected = sim_m %*% prop_vec
  
  # raise the expected similarity to the power of q-1
  expected_order = expected^(q-1)
  
  # multiply the expected similarity with each proportion and take the reciprocal
  D = (sum(prop_vec * expected_order))^(1/(1-q))
  
  return(D)
}

get_diversity_q(test_iso, test_vec, sim_m, q = 0)
get_diversity_q(test_iso, test_vec, sim_m, q = 1)
get_diversity_q(test_iso, test_vec, sim_m, q = 2)


get_naive_diversity_q = function(langs, n_words, q = 0){
  # a general function to implement naive diversity for any q
  
  prop_vec = get_prop_vec(n_words)
  
  I = diag(length(prop_vec))
  colnames(I) = langs
  rownames(I) = langs
  
  # get diversity
  D = get_diversity_q(langs, prop_vec, I, q)
  
  return(D)
}

get_diversity_q(test_iso, test_vec, sim_m, q = 0)
get_naive_diversity_q(test_iso, test_vec, q = 0)


div_measures = df_cglu %>%
  group_by(country_code) %>%
  summarize(tot_words = sum(n_words),
            richness = get_richness(n_words),
            exp_shannon = get_exp_shannon(n_words),
            inv_simpson = get_inv_simp(n_words),
            lex_div_q_0 = get_diversity_q(ISO6393, n_words, sim_m = sim_m, q = 0),
            lex_div_q_1 = get_diversity_q(ISO6393, n_words, sim_m = sim_m, q = 1),
            lex_div_q_2 = get_diversity_q(ISO6393, n_words, sim_m = sim_m, q = 2))

View(div_measures)

# export
write_csv(div_measures, file = "data/processed/diversity_measures.csv")

