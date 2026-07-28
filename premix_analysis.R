##############################################################################
# Statistical Analysis of Prices of Premix Fuel at the Pumps in Ghana
# BSc (Arts) Statistics and Actuarial Science, University of Ghana, 2022
#
# Reproduces every statistic quoted in Chapter 4 of the dissertation.
#
# Run from the repository root:
#   source("analysis/premix_analysis.R")
##############################################################################

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(ggplot2)
  library(forecast)
  library(tseries)
})

DATA_PATH <- "data/premix_monthly_2010_2021.csv"
FIG_DIR   <- "figures"

if (!dir.exists(FIG_DIR)) dir.create(FIG_DIR, recursive = TRUE)

rule <- function(title) {
  cat("\n", strrep("=", 74), "\n", title, "\n", strrep("=", 74), "\n", sep = "")
}

save_plot <- function(plot, file, w = 8, h = 5) {
  ggsave(file.path(FIG_DIR, file), plot, width = w, height = h, dpi = 300)
}

##############################################################################
# 1. LOAD
##############################################################################

rule("1. Data")

premix <- read_csv(DATA_PATH, show_col_types = FALSE) %>%
  mutate(date = as.Date(date)) %>%
  arrange(date)

stopifnot(nrow(premix) == 144)

# Rebuild the change indicator rather than trusting the stored column.
premix <- premix %>%
  mutate(change = as.integer(ex_pump != lag(ex_pump)),
         change = ifelse(is.na(change), 0L, change))

cat("Rows:", nrow(premix),
    "| From:", format(min(premix$date), "%b %Y"),
    "| To:", format(max(premix$date), "%b %Y"), "\n")

price_ts <- ts(premix$ex_pump, start = c(2010, 1), frequency = 12)

##############################################################################
# 2. DESCRIPTIVE STATISTICS   (Tables 4.1 to 4.3)
##############################################################################

rule("2. Descriptive statistics")

cat("\nTable 4.1 - ex-pump price, pesewas per litre\n")
print(summary(premix$ex_pump))

cat("\nTable 4.2 - predictors\n")
print(summary(select(premix, exchange_rate, ex_refinery, margins, quantity)))

cat("\nPrice change frequency\n")
change_tbl <- table(premix$change)
print(change_tbl)
cat(sprintf("Changed: %d months (%.0f%%) | Held: %d months (%.0f%%)\n",
            change_tbl[["1"]], 100 * change_tbl[["1"]] / nrow(premix),
            change_tbl[["0"]], 100 * change_tbl[["0"]] / nrow(premix)))

cat("\nTable 4.3 - correlation matrix\n")
corr_vars <- select(premix, exchange_rate, ex_refinery, margins, ex_pump, quantity)
print(round(cor(corr_vars, use = "complete.obs"), 4))

# Figure 4.1
p_series <- ggplot(premix, aes(date, ex_pump)) +
  geom_step(linewidth = 0.6) +
  labs(title = "Premix ex-pump price, 2010 to 2021",
       x = "Date", y = "Pesewas per litre") +
  theme_minimal(base_size = 12)
save_plot(p_series, "fig-4-1-price-series.png")

##############################################################################
# 3. STATIONARITY   (Figures 4.3, 4.4 and Table 4.4)
##############################################################################

rule("3. Stationarity")

cat("\nTable 4.4 - Augmented Dickey-Fuller, level series\n")
print(adf.test(price_ts))
cat("Dissertation reports: DF = -1.2323, lag order 5, p = 0.8961 (non-stationary)\n")

cat("\nADF on the first difference\n")
print(adf.test(diff(price_ts)))

png(file.path(FIG_DIR, "fig-4-3-acf.png"), width = 1800, height = 1100, res = 220)
acf(price_ts, main = "ACF, premix ex-pump price")
invisible(dev.off())

png(file.path(FIG_DIR, "fig-4-4-pacf.png"), width = 1800, height = 1100, res = 220)
pacf(price_ts, main = "PACF, premix ex-pump price")
invisible(dev.off())

##############################################################################
# 4. ARIMA   (Tables 4.5, 4.6 and Figures 4.5, 4.6)
##############################################################################

rule("4. ARIMA")

fit_auto <- auto.arima(price_ts, seasonal = FALSE,
                       stepwise = FALSE, approximation = FALSE)

cat("\nauto.arima selection\n")
print(fit_auto)

# The dissertation reports ARIMA(1,1,1). Fit it explicitly so the numbers below
# match the submitted document even if auto.arima lands elsewhere on your data.
fit <- Arima(price_ts, order = c(1, 1, 1))

cat("\nTable 4.5 - ARIMA(1,1,1)\n")
print(summary(fit))
cat("\nDissertation reports:\n")
cat("  AR(1)  0.9178 (se 0.0617)\n")
cat("  MA(1) -0.8029 (se 0.0911)\n")
cat("  sigma^2 15.54 | loglik -398.15 | AIC 802.29 | AICc 802.47 | BIC 811.18\n")

cat("\nTable 4.6 - Ljung-Box on residuals\n")
print(Box.test(residuals(fit), lag = 6, type = "Ljung-Box", fitdf = 2))
cat("Dissertation reports: X-squared 1.4539, df 4, p 0.8348\n")
cat("p > 0.05, so the null of no serial correlation stands and the model is adequate.\n")

png(file.path(FIG_DIR, "fig-4-5-inverse-roots.png"), width = 1800, height = 1000, res = 220)
autoplot(fit)
invisible(dev.off())

png(file.path(FIG_DIR, "fig-4-6-residuals.png"), width = 1800, height = 1300, res = 220)
checkresiduals(fit)
invisible(dev.off())

##############################################################################
# 5. FORECAST   (Table 4.8a)
##############################################################################

rule("5. Forecast to December 2026")

fc <- forecast(fit, h = 60, level = c(80, 95))

cat("\nFirst twelve months\n")
print(head(as.data.frame(fc), 12))

p_fc <- autoplot(fc) +
  labs(title = "Premix ex-pump price, forecast to 2026",
       x = "Year", y = "Pesewas per litre") +
  theme_minimal(base_size = 12)
save_plot(p_fc, "fig-4-5-forecast.png")

# Out-of-sample check against the actuals recorded in the dissertation.
actual_2022 <- c(157, 157, 157, 157, 157, 229)
compare <- data.frame(
  month    = c("Jan", "Feb", "Mar", "Apr", "May", "Jun"),
  forecast = round(as.numeric(fc$mean[1:6])),
  actual   = actual_2022,
  lower95  = round(as.numeric(fc$lower[1:6, "95%"])),
  upper95  = round(as.numeric(fc$upper[1:6, "95%"]))
)
compare$residual <- compare$actual - compare$forecast
compare$in_band  <- with(compare, actual >= lower95 & actual <= upper95)

cat("\nOut-of-sample, January to June 2022\n")
print(compare)
cat("\nFive exact hits, then June 2022 lands outside the 95% band.\n")
cat("The training window ends December 2021 and holds one long plateau, so it\n")
cat("carries no signal about the 2022 cedi depreciation or the crude price spike.\n")

##############################################################################
# 6. LOGISTIC REGRESSION   (Table 4.8b)
##############################################################################

rule("6. Logistic regression on the change indicator")

model1 <- glm(change ~ quantity + ex_refinery + margins,
              data = premix, family = binomial(link = "logit"))

model2 <- glm(change ~ quantity + ex_refinery + exchange_rate,
              data = premix, family = binomial(link = "logit"))

cat("\nModel 1: quantity + ex_refinery + margins\n")
print(summary(model1))

cat("\nModel 2: quantity + ex_refinery + exchange_rate\n")
print(summary(model2))

cat("\nAIC comparison\n")
print(data.frame(model = c("Model 1", "Model 2"),
                 AIC   = c(AIC(model1), AIC(model2))))
cat("Dissertation reports: Model 1 = 145.69, Model 2 = 144.74. Model 2 preferred.\n")

cat("\nOdds ratios, Model 2\n")
print(round(exp(cbind(OR = coef(model2), confint.default(model2))), 6))

cat("\nMulticollinearity check\n")
cat(sprintf("cor(exchange_rate, margins) = %.4f\n",
            cor(premix$exchange_rate, premix$margins)))
cat("Near 0.98, which is why the two never enter the same specification.\n")

##############################################################################

rule("Done")
cat("Figures written to", normalizePath(FIG_DIR), "\n\n")
