# Statistical Analysis of Prices of Premix Fuel at the Pumps in Ghana

Undergraduate dissertation, BSc (Arts) Statistics and Actuarial Science, University of Ghana, November 2022.

Premix fuel is a subsidised gasoline blend sold to Ghana's artisanal canoe fishing sector. Its
pump price is set by policy rather than by the market, so it sits flat for years and then jumps.
This study models twelve years of that behaviour, forecasts it forward to 2026, and identifies
which cost components drive a price change when one happens.

---

## At a glance

| | |
| --- | --- |
| **Period** | January 2010 to December 2021, monthly (144 observations) |
| **Source** | National Petroleum Authority of Ghana |
| **Models** | ARIMA(1,1,1) for the price path; binary logistic regression for change events |
| **Software** | R, Excel |
| **Headline result** | Ex-refinery price is the strongest driver of a monthly price change (p < 0.0001) |
| **Forecast** | 157 pesewas per litre, flat, January 2022 to December 2026 |
| **Forecast accuracy** | Exact for January to May 2022, then wrong by 72 pesewas in June 2022 |

Full dissertation: [`STATISTICAL ANALYSIS OF PRICES OF PREMIX FUEL AT THE PUMPS IN GHANA`](STATISTICAL ANALYSIS OF PRICES OF PREMIX FUEL AT THE PUMPS IN GHANA/)

---

## What the data looks like

The pump price series is a step function, not a wandering one. Premix held slightly above
50 pesewas per litre from January 2010 until June 2013, climbed through late 2013 and the
first half of 2014, then locked at 157 pesewas per litre and stayed there until December 2021.

| Statistic | Pesewas per litre |
| --- | --- |
| Minimum | 53.49 |
| 1st quartile | 54.27 |
| Median | 156.74 |
| Mean | 122.71 |
| 3rd quartile | 156.74 |
| Maximum | 157.00 |

The median equals the third quartile, so more than half the series sits at the ceiling. Of the
144 months, the price changed in 47 (33%) and held steady in 97 (67%).

---

## Objectives

1. Trace the trend in monthly premix pump prices, 2010 to 2021.
2. Forecast monthly prices to December 2026 using the best-fitting ARIMA model.
3. Identify which factors are associated with a month-on-month price change.

---

## Methods

**Stationarity.** The Augmented Dickey-Fuller test returned a statistic of -1.2323 at lag order 5
with p = 0.8961, so the level series is non-stationary. The ACF decays slowly across 24 lags
while the PACF cuts off after lag 1, which points to first differencing.

**Model selection.** `auto.arima` selected ARIMA(1,1,1) on the lowest AIC and BIC.

| Parameter | Coefficient | Std. error |
| --- | --- | --- |
| AR(1) | 0.9178 | 0.0617 |
| MA(1) | -0.8029 | 0.0911 |

σ² = 15.54, log-likelihood = -398.15, AIC = 802.29, AICc = 802.47, BIC = 811.18.

**Diagnostics.** The Ljung-Box test gave χ² = 1.4539 on 4 degrees of freedom, p = 0.8348.
At the 5% level this fails to reject the null of no serial correlation, so the residuals pass as
white noise. Inverse AR and MA roots fall inside the unit circle, so the model is stationary
and invertible.

**Change model.** Price change is binary: 1 if the pump price moved that month, 0 otherwise.
Two logistic specifications were fitted and compared on AIC.

---

## Results

### Forecast

The model projects a flat 157 pesewas per litre from January 2022 through December 2026,
with intervals that widen as the horizon extends.

| Month | Forecast | Actual | Residual | 95% lower | 95% upper |
| --- | --- | --- | --- | --- | --- |
| Jan 2022 | 157 | 157 | 0 | 149 | 165 |
| Feb 2022 | 157 | 157 | 0 | 145 | 168 |
| Mar 2022 | 157 | 157 | 0 | 142 | 172 |
| Apr 2022 | 157 | 157 | 0 | 139 | 175 |
| May 2022 | 157 | 157 | 0 | 136 | 179 |
| Jun 2022 | 157 | 229 | 72 | 133 | 181 |

Five months exact, then a break. June 2022 came in at 229 pesewas, above the upper 95% bound
of 181. See [Limitations](#limitations) for why that break was structural rather than a
tuning problem.

### Drivers of a price change

Both specifications include quantity sold and ex-refinery price. Model 1 adds the distribution
margin; Model 2 substitutes the cedi-dollar exchange rate. Figures in parentheses are p-values.

| Variable | Model 1 | Model 2 |
| --- | --- | --- |
| Intercept | 0.6570 (0.3618) | 0.4108 (0.5570) |
| Quantity (litres) | 7.227e-8 (0.3014) | 7.882e-8 (0.2717) |
| Ex-refinery price | -0.0633 (0.000110) | -0.0643 (0.0000265) |
| Distribution margin | 0.0608 (0.000473) | — |
| Exchange rate | — | 0.0078 (0.000158) |
| **AIC** | 145.69 | **144.74** |

Model 2 wins on AIC.

Ex-refinery price carries the strongest association in both. The exchange rate matters because
Ghana exports crude and imports the refined product, so cedi depreciation feeds straight into
the landed cost. Quantity sold is not significant in either specification, which fits a
policy-set price: how much fishers buy does not move what they pay.

### Correlations among the predictors

| | Exch. rate | Ex-refinery | Margins | Ex-pump | Quantity |
| --- | --- | --- | --- | --- | --- |
| Exchange rate | 1.0000 | 0.6480 | 0.9773 | 0.8832 | -0.1309 |
| Ex-refinery | 0.6480 | 1.0000 | 0.5804 | 0.9221 | -0.0183 |
| Margins | 0.9773 | 0.5804 | 1.0000 | 0.8503 | -0.1399 |
| Ex-pump | 0.8832 | 0.9221 | 0.8503 | 1.0000 | -0.0783 |
| Quantity | -0.1309 | -0.0183 | -0.1399 | -0.0783 | 1.0000 |

Exchange rate and margins correlate at 0.98, which is why they never enter the same model.

---

## Limitations

Worth stating plainly, because they shape how far the results travel.

**The flat forecast is close to a naive one.** With an MA term of -0.8029 nearly cancelling an
AR term of 0.9178, ARIMA(1,1,1) on this series behaves much like a random walk. Its point
forecast is the last observed value repeated. That is defensible for an administered price, but
the forecast carries little information beyond "prices tend to stay where policy put them."

**June 2022 broke the regime, not the model.** The training window ends in December 2021 and
contains one long plateau. Nothing in it could anticipate the 2022 cedi depreciation or the
global crude spike that followed. A structural-break test, or a model with exchange rate as an
exogenous regressor, would handle this better than univariate ARIMA.

**Logistic regression assumes independent observations.** These are consecutive months with
autocorrelated predictors, so the standard errors are optimistic. A discrete-time duration model
or GEE with an autocorrelated working correlation would suit the design better.

**Predictors are collinear.** At r = 0.98, exchange rate and margins cannot be separated. The
comparison between Models 1 and 2 is a choice between two correlated proxies, not a test of
which one causes a change.

**Nothing here is causal.** The design is observational and the associations are descriptive.

---

## Errata in the submitted document

Recorded for anyone reading the PDF alongside this repository.

- Table 4.2 reports a median quantity of 872,500 litres, below the first quartile of 3,969,000.
  A median cannot fall below Q1, so the printed figure is a typographical error.
- The Ljung-Box paragraph in section 4.3 states the null is rejected, then that it is not.
  With p = 0.8348 the null of no serial correlation is not rejected and the model is adequate.
  The conclusion drawn is correct; the sentence reporting it is not.
- Section 3.6 describes the exchange rate as measured in pesewas per litre. It is pesewas per
  US dollar.
- Two tables are both numbered 4.8, and two figures are both numbered 4.5.
- The abbreviations list gives GNPA as Ghana National Petroleum Authority. The body of the text
  uses NPA for the National Petroleum Authority and GNPC for the Ghana National Petroleum
  Corporation, which are separate bodies.

---

## Repository layout

```
.
├── README.md
├── CITATION.cff
├── .gitignore
├── thesis/
│   └── STATISTICAL_ANALYSIS_OF_PRICES_OF_PREMIX_FUEL_AT_THE_PUMPS_IN_GHANA.pdf
├── data/
│   ├── README.md                        data dictionary and provenance
│   └── premix_monthly_2010_2021.csv     monthly panel, 144 rows
├── analysis/
│   └── premix_analysis.R                end-to-end reproduction
└── figures/                             generated plots
```

## Reproducing the analysis

Requires R 4.0 or later.

```r
install.packages(c("readr", "dplyr", "ggplot2", "forecast", "tseries", "corrplot"))
source("analysis/premix_analysis.R")
```

The script reads `data/premix_monthly_2010_2021.csv`, runs the stationarity tests, fits and
diagnoses the ARIMA model, produces the forecast, fits both logistic specifications, and writes
plots to `figures/`. It prints every statistic quoted above so you can check them against the
dissertation.

## Data

Monthly observations scraped from National Petroleum Authority pricing publications. See
[`data/README.md`](data/README.md) for the column definitions, units and provenance.

## Citation

```bibtex
@mastersthesis{obeng2022premix,
  author      = {Obeng Koranteng, Dominic and Owusu Agyemang, Michael and Ashong, Nunana Afia},
  title       = {Statistical Analysis of Prices of Premix Fuel at the Pumps in Ghana},
  school      = {University of Ghana},
  type        = {BSc (Arts) dissertation},
  address     = {Legon, Accra},
  year        = {2022},
  month       = {11},
  note        = {Department of Statistics and Actuarial Science}
}
```

## Authors

| Name | ID |
| --- | --- |
| Obeng Dominic Koranteng | 10706430 |
| Michael Owusu Agyemang | 10742156 |
| Nunana Afia Ashong | 10722332 |

Supervisor: Dr. Gabriel Kallah-Dagadu, Department of Statistics and Actuarial Science,
University of Ghana.

## Contact

Dominic Obeng Koranteng
[dominicobengkoranteng@gmail.com](mailto:dominicobengkoranteng@gmail.com) ·
[GitHub](https://github.com/ODK-TECH) ·
[LinkedIn](https://www.linkedin.com/in/dominic-obeng-koranteng-565571276/)

## Licence

Code in `analysis/` is released under the MIT Licence. The dissertation text and figures in
`thesis/` remain the authors' work; ask before reusing them. Underlying price data belongs to
the National Petroleum Authority.
