# krakow-air-quality-analysis

## Opis projektu
Projekt ten to dogłębna analiza statystyczna oraz badanie szeregów czasowych dotyczących zanieczyszczenia powietrza w Krakowie. Obejmuje dane z dwóch stacji pomiarowych: **Osiedle Piastów** oraz **Kurdwanów**. Głównym celem projektu jest przetwarzanie braków danych, testowanie normalności rozkładów poszczególnych gazów/pyłów oraz prognozowanie zanieczyszczeń z wykorzystaniem modeli szeregów czasowych, ewaluowanych za pomocą błędu **MAPE**.

## Zbiory danych
Analiza opiera się na historycznych danych jakości powietrza (od 1 stycznia 2020 roku) pobranych ze stacji pomiarowych w Małopolsce.
Badane zanieczyszczenia to: **PM2.5, PM10, O3 (Ozon), NO2 (Dwutlenek azotu), SO2 (Dwutlenek siarki) oraz CO (Tlenek węgla)**.

Struktura plików projektu:
* `kraków,-os. piastów, małopolska-air-quality.csv` – surowe dane dla stacji Os. Piastów.
* `kurdwanów,-kraków, małopolska-air-quality.csv` – surowe dane dla stacji Kurdwanów.
* `normality_results_piastow.csv` / `normality_results_kurdwanow.csv` – wyeksportowane wyniki testów normalności rozkładu dla obu stacji.

## Etapy analizy i metodologia
1. **Czyszczenie i transformacja danych**:
   - Standaryzacja nazw kolumn i konwersja dat.
   - Filtrowanie analizowanego okresu (od 2020 roku).
2. **Imputacja braków danych**:
   - Wykorzystanie interpolacji liniowej (`na.approx` z pakietu `zoo`) do płynnego uzupełnienia brakujących pomiarów, co jest kluczowe dla ciągłości szeregów czasowych.
3. **Analiza Statystyczna**:
   - Przeprowadzenie testów normalności dla poszczególnych zanieczyszczeń (pakiet `nortest`). Wyniki zapisano do plików `.csv`.
4. **Prognozowanie i Ewaluacja**:
   - Ocena skuteczności modeli prognostycznych za pomocą metryki **MAPE**.
   - Generowanie gotowych tabel w formacie **LaTeX**.
5. **Wizualizacja (EDA)**:
   - Wykresy pudełkowe (Boxplots) i histogramy błędów MAPE dla różnych gazów z wykorzystaniem pakietu `ggplot2`.

## Technologie i Biblioteki
Projekt został w całości napisany w języku **R**. Główne pakiety:
* `dplyr` – do manipulacji i przekształcania danych.
* `ggplot2` i `gridExtra` – do tworzenia zaawansowanych wizualizacji.
* `zoo` – do obsługi szeregów czasowych i interpolacji braków danych.
* `forecast` – do modelowania i analizy szeregów czasowych.
* `nortest` – do zaawansowanych testów statystycznych (testy normalności).
* `xtable` – do automatycznego generowania tabel w formacie LaTeX.

## Jak uruchomić projekt
1. Sklonuj repozytorium na swój dysk lokalny.
2. Zainstaluj wymagane pakiety R uruchamiając komendę: 
   `install.packages(c("ggplot2", "dplyr", "zoo", "gridExtra", "forecast", "xtable", "nortest"))`
3. Zaktualizuj ścieżki do plików CSV w skryptach `ms_kurdwanow.R` oraz `ms_piastow.R`. 
4. Uruchom skrypty w środowisku np. RStudio.
