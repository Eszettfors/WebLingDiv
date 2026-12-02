# Processing Decisions

This document notes the various processing decissions taking when constructing the dataset.

### ISO-code Mapping

Since not all ISO-codes can be perfectly mapped to glottocodes identifiers, notably macrolanguages (varieties encompassing multiple other varieties), we use the ISO-codes of varieties corresponding to a given macrolanguage that do have glottocode identifiers as a proxy.
This ensures that the dataset remains cross-linguistically interoperable while allowing us to compute measures of lexical similarity.

In doing such a mapping we try to prioritize standardized variety. If no such variety exists, we try to use the one with offers the best integration with cross-linguistic databases. If none of this applies, we use the one that either has some official status or seems to be most widely used. This yields the following mappings:

- "ara" -> "arb", # standard arabic
- "aze" -> "azj", # north azerbaijani
- "est" -> "ekk", # standard estonian
- "fas" -> "pes", # Farsi
- "swa" -> "swh", # swahili
- "zho" -> "cmn", # Mandarin
- "que" -> "quy", # Quechua
- "srd" -> "sro", # Sardinian
- "yid" -> "ydd", # Yiddish
- "ori" -> "ory", # Oriya
- "sqi" -> "als", # Albanian
- "kur" -> "ckb", # Kurdish
- "uzb" -> "uzn", # Uzbek
- "pus" -> "pbu", # Pashto
- "mon" -> "khk", # Mongolian
- "nep" -> "npi", # Nepalese
- "mlg" -> "plt", # malagassy
- "lav" -> "lvs", # standard latvian


### Country names

To allow for interoperability with geographical and economic-political datasets, we add ISO 3166-1 alpha-2 and alpha-3 country codes from rnaturalearth. To achieve this, we change some of the countrynames provided in the original dataset according to the following:

- "Eswatini" -> "eSwatini",
- "Northern Mariana Islands" -> "N. Mariana Is.",
- "Dominican Republic" -> "Dominican Rep.",
- "Saint Kitts and Nevis" -> "St. Kitts and Nevis",
- "Saint Kitts Nevis" -> "St. Kitts and Nevis",
- "Virgin Islands" -> "U.S. Virgin Is.",
- "Trinidad Tobago" -> "Trinidad and Tobago",
- "Cayman Islands" -> "Cayman Is.",
- "Caicos Islands" -> "Turks and Caicos Is.",
- "Guadeloupe" -> "France",
- "Martinique" -> "France",
- "Saint Vincent" -> "St. Vin. and Gren.",
- "United States" -> "United States of America",
- "Central African Republic" -> "Central African Rep.",
- "Mayotte" -> "France",
- "Réunion" -> "France",
- "Democratic Republic Congo" -> "Dem. Rep. Congo",
- "Sao Tome" -> "São Tomé and Principe",
- "Sao Tome and Principe" -> "São Tomé and Principe",
- "Republic of Congo" -> "Congo",
- "French Guiana" -> "France",
- "The Vatican" -> "Vatican",
- "Faroe Islands" -> "Faeroe Is.",
- "French Polynesia" -> "France",
- "Viet Nam" -> "Vietnam",
- "Cook Islands" -> "Cook Is.",
- "Christmas Island" -> "Australia",
- "Wallis Futuna" -> "Wallis and Futuna Is.",
- "Solomon Islands" -> "Solomon Is.",
- "Bosnia and Herzegovina" -> "Bosnia and Herz.",
- "Marshall Islands" -> "Marshall Is.",
- "Equatorial Guinea" -> "Eq. Guinea",
- "Türkiye" -> "Turkey",
- "Brunei Darussalam" -> "Brunei",
- "Lao" -> "Laos",


In this process, we are adding french departments that are officially part of france to france, e.g., French Guiana.

### Continents

The naturalearth dataset contains a continent classifications which is not generally accepted, namely "Seven seas (open ocean)". We remove this category and reclassified the affected geographic entities:

- "Maldives" -> "Asia",
- "Mauritius" -> "Africa",
- "Seychelles" -> "Africa",

### Langage metadata adjustments

While glottolog is an exhaustive and reliable collection of linguistic meta data, we have taken the liberty of making some adjustment regarding the AES values (endangerment) that 
appears to be inconsitent and have been criticized as such. We make the following adjustments:

- "ayr" -> 1
- "crm" -> 2
- "dip" -> 1
- "egl" -> 3
- "bos" -> 1
- "hrv" -> 1
- "pol" -> 1
- "srp" -> 1
- "ckb" -> 1
- "khk" -> 1
- "nno" -> 1
- "als" -> 1
- "zzj" -> 1
- "uzn" -> 1
- "koi" -> 2

We also make some adjustments to the macroareas, adding them in cases where they are missing. 

- "Sulka" ~ "Papunesia",
- "English" ~ "Eurasia",

Finally there is the case of Ido where data from glottolog is missing. Here, we simply use the data entry from esperanto since they are so closely related.