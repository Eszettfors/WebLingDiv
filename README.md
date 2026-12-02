# WebLingDiv

## Description
This repository holds the code for constructing the dataset WebLingDiv. WebLingDiv is derived from the Corpus of Global Language Use (CGLU) created by Jonathan Dunn (2020). CGLU is a georeferenced webcorpus distilled from Web data in the common crawl, thus representing the visible internet. The corpus utilizes top-level country-domains, e.g., .de to infer that the web content was produced in Germany, and covers the years 2014 to 2019. As a result, this corpus provides a particularly useful representation of language use on the internet. Based on this data, we derive formal measures of digital linguistic diversity on the country level according to the Leinster-Cobbold framework, which we present as the WebLingDiv. 

The measures are based on word count distributions from CGLU 5.2 (Dunn 2024).
To enhance interoperability, we replace macrolanguage ISO-codes with suitable proxies to add language metadata from Glottolog 5.2.1 (Hammarström et al., 2025). We add country metadata from Natural Earth to facilitate geographical analysis.

For each country, we derive language probability distributions based on which we calculate six measures of linguistic diversity according to the Leinster-Cobbold framework (Leinster & Cobbold, 2013; Essfors, 2025). Three naive measures: Richness (q = 0), Exponent Shannon (q = 1), Inverse Simpson (q = 2), and three similarity aware measures: Lexical diversity (q = 0, 1 and 2). The lexical diversity measures are sensitive to similarity between languages which is based on wordlists of basic vocabulary from the Automated Similarity Judgement Program (ASJP) (Wichmann et al., 2025).

Furthermore, we implement an interactive shiny dashboard which can be run locally using app.R

## Structure
Data is kept in the two data folders /raw/ and /processed/. The processing scripts in `/processing/` takes the raw data, modifies it and exports it to processed. 

To reconstruct the dataset from word count distributions, first restore the virtual environment with `renv::restore()`.
Then, run the scripts in `/processing/database_processing` to fetch and process ASJP and Glottolog. After this, run `/processing/structure_and_add_meta_data` to add the country and language data and restructure the CGLU data. This generates `country_language_n_words.csv`, `country_data.csv` and `language_data.csv`, representing the language distributions across countries. These are then processed by the scripts in `/processing/diversity_measures/`. Run `generate_similarities.R` to get a lexical similarity matrix between all languages in the data. Then run `generate_diversity_measures.R` to produce `diversity_measures.csv` which contains all countrywise diversity indices. 

## Data
The resulting dataset is found in `data/processed/` and is made available at [https://doi.org/10.5281/zenodo.24197527](https://doi.org/10.5281/zenodo.24197527).

A data dictionary can be found in `documentation`.

## Licensing
The data and code is published under a GNU General Public License v3.0, adhering to the license under which the source data is published. 

## Notes
The CGLU excludes some countries due to the top-level domain being used for non-geographic purposes (e.g. .tv), i.e., "domain hacks".
Looking at the language distributions, we have collected some further countries where domain hacks are suspectected to severely influence the language distributions:
We are not excluding these, because to a certain extent, this is what the landscape looks like and it represents the digital divide. 

- .cd = Democratic Republic of the Congo (referring to compact disc, CD)
- .bz = Belize (short for business, BIZ)
- .so = Somalia (used by tech companies)
- .tl = Timor-leste
- .ma = Morocco (common ending in e.g., Hungarian)
- .ga = Gabon (common ending in Russian)
- .gb = Guinea-Bissau (35% of words in Russian)
- .co = Colombia (generic domain similar to .com)
- .md = Moldova (md referring to "medical doctor")
- .cm = Cameroon (malware utilizing misspelling of .com)
- .tm = Turkmenistan (tm = trademark)
- .ec = Ecuador (59% of words in Russian)


## References
- Dunn, J. Mapping languages: the Corpus of Global Language Use. Lang Resources & Evaluation 54, 999–1018 (2020). https://doi.org/10.1007/s10579-020-09489-2

- Jonathan Dunn. 2024. Validating and Exploring Large Geographic Corpora. In Proceedings of the 2024 Joint International Conference on Computational Linguistics, Language Resources and Evaluation (LREC-COLING 2024), pages 17348–17358, Torino, Italia. ELRA and ICCL. Supplementary data: https://doi.org/10.17605/OSF.IO/A26RH

- Harald Hammarström, Robert Forkel, Martin Haspelmath, & Sebastian Bank. (2025). glottolog/glottolog: Glottolog database 5.2.1 (Version v5.2.1) [Dataset]. Zenodo. https://doi.org/10.5281/zenodo.15640155

- Wichmann, Søren, Eric W. Holman, Cecil H. Brown, Matthew S. Dryer, and Qibin Ran (eds.). 2025. The ASJP Database (version 21).

- Leinster, T., & Cobbold, C. A. (2012). Measuring diversity: The importance of species similarity. Ecology, 93(3), 477–489. https://doi.org/10.1890/10-2402.1

- Essfors, H. (2025). Global Linguistic Diversity—Adapting the Leinster-Cobbold Framework from Ecology for Humanities Research. Anthology of Computers and the Humanities, 3, 653–669. https://doi.org/10.63744/srhQaCwGo5mj

## Citation
If you use the dataset, please cite both WebLingDiv and the underlying CGLU corpus. 

- Essfors, H. (2026). WebLingDiv [Dataset]. Zenodo. [https://doi.org/10.5281/zenodo.24197527](https://doi.org/10.5281/zenodo.24197527)
- Dunn, J. (2020). Mapping languages: the Corpus of Global Language Use. Language Resources and Evaluation, 54, 999–1018. https://doi.org/10.1007/s10579-020-09489-2
- Dunn, J. (2024). Validating and Exploring Large Geographic Corpora. In Proceedings of LREC-COLING 2024, pp. 17348–17358.

