# Data

## `premix_monthly_2010_2021.csv`

One row per month, January 2010 to December 2021. 144 rows.

| Column | Type | Unit | Description |
| --- | --- | --- | --- |
| `date` | date | `YYYY-MM-01` | First day of the observation month |
| `ex_pump` | numeric | pesewas per litre | Price paid by fishers at the landing beach pump. The response variable |
| `ex_refinery` | numeric | pesewas per litre | Price of the refined product before margins and taxes |
| `margins` | numeric | pesewas per litre | Combined distribution, marketing and regulatory margins |
| `exchange_rate` | numeric | pesewas per US dollar | Interbank cedi rate. 142 means GH¢1.42 to the dollar |
| `quantity` | numeric | litres | Volume of premix sold nationally that month |
| `change` | integer | 0 or 1 | 1 if `ex_pump` differs from the previous month, 0 otherwise |

## Observed ranges

| Variable | Min | 1st Qu. | Mean | 3rd Qu. | Max |
| --- | --- | --- | --- | --- | --- |
| `exchange_rate` | 142.0 | 189.0 | 376.4 | 518.0 | 651.8 |
| `ex_refinery` | 28.89 | 41.73 | 79.44 | 95.04 | 125.50 |
| `margins` | 12.54 | 18.71 | 43.11 | 65.46 | 76.46 |
| `quantity` | 2,497 | 3,969,000 | 5,174,855 | 6,982,875 | 11,218,500 |

The median for `quantity` printed in the dissertation (872,500) falls below its first quartile
and is a typographical error. Recompute it from the CSV rather than quoting the table.

The `quantity` minimum of 2,497 litres against a mean above 5 million is a four-order-of-magnitude
gap. Treat that month as a probable reporting artefact and check it against the NPA source before
using it.

## Provenance

Compiled from National Petroleum Authority indicative price publications and petroleum
statistics, <http://www.npa.gov.gh>. The NPA regulates Ghana's downstream petroleum sector under
the NPA Act 2005 (Act 691).

Premix pricing is administered rather than market-clearing. The pump price reflects a government
subsidy that averaged 62.6% of the ex-pump price across 2011 to 2014, so `ex_pump` should not be
read as a market price.

## Cleaning applied

Missing months checked and none found. Outliers reviewed against source publications.
Prices held in pesewas throughout to avoid mixing units with the cedi-denominated exchange rate.

## Adding the file

The CSV is not committed. Export your working sheet with the column names above and place it at
`data/premix_monthly_2010_2021.csv`, or edit the path at the top of
`analysis/premix_analysis.R`.
