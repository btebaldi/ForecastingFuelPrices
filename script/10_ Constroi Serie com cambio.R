#' Author: Bruno Tebaldi Barbosa
#'
#' 2021-11-09
#'
#' Script acrescenta informacao de cambio ao banco de dados.
#' 
#' 
# Setup -------------------------------------------------------------------

rm(list = ls())

library(readr)
library(dplyr)
library(tidyr)
library(dlm)
library(readxl)

# User defined Functions --------------------------------------------------


# Data Load ---------------------------------------------------------------
tbl <- readRDS(file = "./database/db_oil_forForecast.rds")

# Processo desligado. Passei a puxar cambio da Bloomberg
# cambio <- read_excel("database/Cambio.xlsx",
#                      col_types = c("text",  "numeric", "numeric")
#                      )
# cambio$Data2 <- as.Date(cambio$Data, format = "%d/%m/%Y")
# 
# tb.cambio <- cambio %>%
#   group_by(Grupo) %>% 
#   summarise(DATA_INICIAL = min(Data2),
#             DATA_FINAL = max(Data2),
#             Cambio = mean(Cambio, na.rm=TRUE))


cambio <- read_excel("database/WTI Brent Cambio.xlsx", 
                    range = cell_limits(ul = c(7,1), lr = c(NA, 3)),
                    col_types = c("date", "numeric", "numeric"),
                    na = "#N/A N/A",
                    sheet = "Cambio")

cambio$Data2 <- as.Date(cambio$Date)

# tbl.dates <- tbl %>% select(DATA_INICIAL, DATA_FINAL)

# tb.cambio <- cambio %>%
#   mutate(Grupo=isoweek(Data2)) |> 
#   group_by(Grupo) %>% 
#   summarise(DATA_INICIAL = min(Data2),
#             DATA_FINAL = max(Data2),
#             Cambio = mean(PX_LAST, na.rm=TRUE))
# tbl <- tbl %>%
#   left_join(tb.cambio, by = c("DATA_INICIAL", "DATA_FINAL")) %>% 
#   mutate(lnCambio = log(Cambio))

tbl$Cambio <- as.numeric(NA)

for(i in seq_len(nrow(tbl))){
  
  mu <- cambio |> 
    dplyr::filter(Data2>=tbl$DATA_INICIAL[i], Data2<=tbl$DATA_FINAL[i]) |> 
    pull(PX_LAST) |> mean(na.rm = TRUE)
  tbl$Cambio[i] <- mu
}

tbl$Cambio |> summary()
tbl$lnCambio = log(tbl$Cambio)

saveRDS(object = tbl, file = "./database/db_oil_forForecast2.rds")
readr::write_csv(x = tbl, file = "./database/db_oil_forForecast2.csv")

saveRDS(object = tbl, file = "./database/db_oil_withDummies2.rds")
readr::write_csv(x = tbl, file = "./database/db_oil_withDummies2.csv")



