# wczytanie bibliotek
library(ggplot2)
library(dplyr)
library(zoo)         
library(gridExtra)  
library(forecast)   
library(xtable)     
library(nortest)     

# wczytanie danych
data <- read.csv("C:/Users/julia/Downloads/kurdwanów,-kraków, małopolska-air-quality.csv", stringsAsFactors = FALSE)

# usuniecie spacji z nazw kolumn
names(data) <- trimws(names(data))

# konwersja daty
data$date <- as.Date(data$date, format = "%Y/%m/%d")

# filtrowanie danych
data <- filter(data, date >= as.Date("2020-01-01") & date <= Sys.Date())

# konwersja kolumn do typow numerycznych
cols_to_numeric <- setdiff(names(data), "date")
data[cols_to_numeric] <- lapply(data[cols_to_numeric], function(x) as.numeric(trimws(x)))

# funkcja imputacji brakow danych za pomocą interpolacji liniowej 
impute_missing <- function(data, cols) {
  for (col in cols) {
    data[[col]] <- na.approx(data[[col]], rule = 2)  
  }
  return(data)
}

# lista kolumn do zimputowania
cols_to_impute <- cols_to_numeric

# imputacja brakow danych
data <- impute_missing(data, cols_to_impute)

# wybor gazow 
selected_gases <- cols_to_numeric[1:6]  

# wizualizacja szeregow czasowych gazow
plot_list <- lapply(selected_gases, function(gas) {
  ggplot(data, aes(x = date, y = .data[[gas]])) +
    geom_line(color = "red") +
    theme_minimal() +
    labs(title = paste("Kurdwanów - ", gas), x = "Data", y = gas)
})

# ukladanie wykresow
grid.arrange(grobs = plot_list, ncol = 2)

# funkcja do podzialu danych na zbior uczacy i testowy
split_data <- function(series, train_ratio = 0.95) {
  n <- length(series)
  k <- floor(train_ratio * n)
  list(train = series[1:k], test = series[(k + 1):n])
}

# funkcja do obliczania MAPE
calc_mape <- function(actual, forecast) {
  actual[actual == 0] <- NA 
  mean(abs((actual - forecast) / actual), na.rm = TRUE) * 100
}

# analiza modeli ARIMA i obliczanie MAPE
df_results <- data.frame()
h_values <- c(1, 3, 5, 7, 14, 21, 30)
p_values <- seq(0.1, 1, by = 0.1)

for (gas in cols_to_numeric) {
  series <- data[[gas]]
  split <- split_data(series)
  train <- split$train
  test <- split$test
  k <- length(train)
  
  for (p in p_values) {
    sub_train <- train[floor((1 - p) * k):k]
    arima_model <- auto.arima(sub_train)
    arima_order <- arimaorder(arima_model)  
    
    for (h in h_values) {
      if ((length(test) - h + 1) > 0) {
        forecasted <- forecast(arima_model, h = h)$mean
        actual <- test[1:h]
        mape <- calc_mape(actual, forecasted)
        
        df_results <- rbind(df_results, data.frame(
          Gas = gas, P = p, H = h,
          MAPE = round(mape, 2),
          ARIMA_Order = paste(arima_order, collapse = ",")
        ))
      }
    }
  }
}

# funkcja do podswietlenia minimalnego MAPE w tabeli
highlight_min_mape <- function(df) {
  df$MAPE <- as.character(df$MAPE)
  df$MAPE[df$MAPE == min(as.numeric(df$MAPE))] <- paste0("\\textcolor{red}{", df$MAPE[df$MAPE == min(as.numeric(df$MAPE))], "}")
  df
}

# generowanie tabel latex
df_results_grouped <- split(df_results, df_results$Gas)
tables_latex <- lapply(df_results_grouped, function(df) {
  df <- highlight_min_mape(df)
  df_table <- xtable(df)
  print(df_table, type = "latex", include.rownames = FALSE, sanitize.text.function = identity)
})

# wizualizacja wynikow
histogram_mape <- ggplot(df_results, aes(x = MAPE, fill = Gas)) +
  geom_histogram(binwidth = 1, position = "dodge", color = "black") +
  theme_minimal() +
  labs(title = "Histogram MAPE - Kurdwanów", x = "MAPE", y = "częstotliwość")

boxplot_mape <- ggplot(df_results, aes(x = Gas, y = MAPE, fill = Gas)) +
  geom_boxplot() +
  theme_minimal() +
  labs(title = "Wykres pudełkowy MAPE - Kurdwanów", x = "gaz", y = "MAPE")

# test normalnosci dla MAPE
normality_tests <- lapply(split(df_results$MAPE, df_results$Gas), function(x) {
  ad.test(na.omit(x))
})

# wyniki testu normalnosci
normality_results <- data.frame(
  Gas = names(normality_tests),
  P_Value = sapply(normality_tests, function(x) x$p.value)
)

# zapis wynikow 
write.csv(normality_results, "normality_results_kurdwanow.csv", row.names = FALSE)

# wyswietlanie wykresow
grid.arrange(histogram_mape, boxplot_mape, ncol = 2)
