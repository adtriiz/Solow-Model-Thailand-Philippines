# Part A: capital accumulation and productivity

Open `PartA_Solow.m` in MATLAB and press **Run**. The script processes the
Philippines and Thailand, using 1970-2019 observations, and retains both countries
in `RESULTS`. Its equations, parameters and sub-periods are unchanged by the
folder reorganisation.

## Files

| Location | Contents |
|---|---|
| `PartA_Solow.m` | Combined analysis for both countries |
| `MAT_solow.m` | Original course template; only its data path was updated |
| `data/data_pwt_csv.csv` | PWT extract used by the analysis |
| `data/data_GSE.xlsx` | Variable definitions, country codes and supplied data |
| `outputs/` | Exported figures and CSV tables, included in Git |

## Choosing periods for each country

Edit `periods.PHL` (Philippines) and `periods.THA` (Thailand) near the top of
`PartA_Solow.m`. Each row contains `[startYear endYear]`. The lists are independent
and can contain different numbers of rows. The existing periods are the defaults;
keep or remove the `1970 2019` row depending on whether you want a full-sample summary.

For example, `1970 1985; 1985 2019` inside one country's brackets creates two
rows for that country. Table labels and CSV exports update automatically when
you rerun the script. Years must be integers within 1970-2019, with the start
strictly before the end. A row `[1970 1980]` averages the ten annual changes
from 1970 to 1980, so adjacent periods do not double-count a year's growth.
These settings affect the historical growth table; forecast assumptions still
use the full observed sample.

## Outputs

Running the script saves the following files for each country. The prefix is
`PHL` for the Philippines and `THA` for Thailand.

| Filename after the country prefix | Contents |
|---|---|
| `_A1_growth_accounting.png` | Historical GDP per worker and its components, normalised to 1970 |
| `_A2_investment_scenarios.png` | Investment-rate assumptions |
| `_A3_TFP_scenarios.png` | Productivity-growth assumptions |
| `_A4_convergence.png` | Capital per effective worker and scenario steady states |
| `_A5_output_scenarios.png` | Log GDP per worker under the three scenarios |
| `_growth_accounting.csv` | Historical growth decomposition by sub-period |
| `_scenario_summary.csv` | Average growth and investment assumptions for 2020-2039 |
| `_historical_series.csv` | Annual GDP per worker, capital per worker, productivity, human capital and investment rate |
| `_forecast_series.csv` | GDP per worker in each scenario for 2020-2039 |

Growth-accounting values are annual log changes in decimals (0.02 is approximately
2% per year). The scenario summary reports GDP growth as an annual log change,
TFP growth as a simple annual growth rate, and investment as a share of GDP.
Forecast series contain GDP-per-worker levels, rather than their logarithms.

Exports are enabled by `save_outputs = true` near the top of the script. Rerunning
overwrites the corresponding output files. Both parts' outputs can be committed
and downloaded directly by teammates; no commit or push is performed by the script.
