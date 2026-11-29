# Growth assignment: Part B starter

Open `PartB_structural_transformation.m` in MATLAB and press **Run**. The script locates its data relative to its own location, so there is no need to change your current folder. Requires a modern MATLAB version with `readcell`, `tiledlayout` and `exportgraphics` (R2020a or later); no extra toolboxes.

The original data workbooks are already included in `data/`. Your existing Part A scripts are untouched. This starter implements the calculations and plots; you still need to choose the most useful figures, relate them to the countries' histories, and develop your interpretation.

## What to change first

The settings at the top of the script control the country codes, date range, and whether figures are saved or displayed.

- Default countries: `PHL` (Philippines) and `THA` (Thailand).
- Default requested range: 1970-2012. With complete data, this gives **1971-2012 for the Philippines** and **1970-2011 for Thailand**.
- For a comparison over identical years, set `firstYear = 1971; lastYear = 2011;`.
- To include Thailand's earlier observations, set `firstYear = 1950;`. Its complete sectoral data start in 1960; the Philippines still starts in 1971.
- Set `makeAllCountries = true` for question B(d). This makes the same figures country by country and an additional comparison plot. Consider `showFigures = false` to avoid opening many windows.

## What the script produces when run

| Filename per country | Assignment purpose |
|---|---|
| `PHL_B1_shares_time.png` / `THA_B1_shares_time.png` | B(a): employment and current-price value-added shares over time |
| `*_B2_Kuznets.png` | B(b): both types of shares against income per capita on a logarithmic axis |
| `*_B3_price_effects.png` | B(c): log relative shares versus log relative prices, for services/manufacturing and agriculture/manufacturing, using both employment and value added |
| `*_B4_prices_income.png` | Question B(c): relative prices versus income, with points coloured by year |
| `*_series.csv` | Annual calculated shares, relative prices and income |
| `coverage.csv` | Actual years available and number of income matches for each country |
| `all_series.csv` | Combined annual results for all countries processed |
| `B5_all_country_comparison.png` (optional) | Question B(d): all available country-year Kuznets observations, highlighting Philippines and Thailand |

These files are written to `outputs/`, which is included in Git so teammates can download results without running MATLAB. Rerunning overwrites files of the same name. The MATLAB workspace also retains `results.PHL` and `results.THA`. Shares in CSV files are fractions (0.25 = 25%); plots show percentages.

## The economic calculations

The columns of each three-sector matrix are agriculture, broad manufacturing, and services, in that order.

| Aggregate | GGDC industries included |
|---|---|
| Agriculture (`a`) | Agriculture |
| Manufacturing, broad (`m`) | Mining + manufacturing + utilities + construction |
| Services (`s`) | Trade/restaurants/hotels + transport/storage/communication + finance/insurance/real estate/business services + government + community/social/personal services |

"Manufacturing" therefore means the assignment's broad industrial aggregate, not just factories. Be explicit about this on your slides, particularly when discussing industrialisation or deindustrialisation.

For each year, the key MATLAB calculations are:

```matlab
employmentShare = EMP ./ sum(EMP,2);
vaShare         = VA ./ sum(VA,2);
price           = VA ./ VAreal;
income_pc       = rgdpe ./ pop;
```

`sum(...,2)` adds across sectors within a year. `./` divides element by element. GGDC employment is in thousands of persons and value added in millions of local currency; these units cancel in shares and deflator ratios. PWT GDP and population are both in millions, so `rgdpe/pop` is 2017 PPP dollars per person.

Use **current-price VA** for the required value-added shares. These measure each sector's current economic value, incorporating prices and quantities. Constant-price shares would answer a different question about the composition of real output at a fixed set of prices. Aggregate nominal and real levels first, then divide to obtain aggregate deflators; do not average the original sector price indexes.

The relative-price indexes equal one in the common base year (2005 for the two selected countries). They track price movements relative to that base; they do not say that a physical unit of services costs the same as a physical unit of manufacturing. Their levels are not internationally comparable price levels.

The Kuznets figures put income levels on a logarithmic axis (`semilogx`); the price-effect figures explicitly take natural logs of each ratio. No regression or estimation is performed.

## Data handling choices

- Use the intersection of years with complete, positive EMP, VA and real VA in all three aggregates. This keeps the country figures on a consistent sectoral sample. Missing data are not interpolated.
- Match PWT by country code **and year**, rather than assuming rows line up.
- Treat the explicit `incl in gov. services` note as already counted in government, avoiding double counting. Some countries instead leave one of the two service columns blank: count that blank as already included only when it is the sole missing sector and the other nine sectors reconcile to the reported total (relative tolerance 1e-8). The script prints the number of these reconciliations. Other missing entries remain missing.
- Check the sum of the original sectors against the supplied GGDC total and verify that shares sum to one.
- For all-country runs, translate GGDC `MOR` to PWT `MAR` (Morocco).
- West Germany (`DEW`) uses constant 1991 prices. Keep its time/price plots, but omit income plots because there is no corresponding West Germany series in PWT 10.01; do not substitute unified Germany.
- `NGA(alt)` has no employment series, so the common-sample approach skips it and records this in the coverage table. It also has a different real-VA base (2010).
- Other countries retain their own complete sample within your requested date range. The all-country plot is a descriptive, unbalanced country-year comparison: countries with longer series contribute more points. It is not a common-year cross-section or an average development path.

## Interpreting the figures

1. **Start with B1.** How much did agriculture's employment share fall, over how many years? Did broad manufacturing or services absorb most of the shift? Compare employment and value-added shares.
2. **Then B2.** Look for declining agriculture, rising services, and a possible hump in manufacturing as income rises. A short sample need not show an entire hump. These plots show associations with development, not an identified income effect: productivity, relative prices, trade and institutions also change.
3. **Then B3 and B4.** Under a simple homothetic CES benchmark, holding other determinants fixed, the elasticity of a relative nominal expenditure share with respect to its relative price is `1 - sigma`. A positive relationship is consistent with gross complements (`sigma < 1`), and a negative one with gross substitutes (`sigma > 1`). Your observed time-series scatter does not estimate sigma: non-homothetic demand, trade and changing production conditions also move the points. Value-added shares are production shares, not household expenditure shares; employment shares need additional production and wage assumptions to share the same interpretation. Connect this carefully to Lecture 6 and the assumptions of your Problem Set 2 model.
4. **Build a comparison.** Use a common period when quoting changes between the two countries. Add historical explanations and use the optional all-country figures for context.

## Validation status

The downloaded workbook headers and service-combination notes were inspected. MATLAB's standalone Code Analyzer reported no syntax errors (only unreachable-branch notices for configuration switches set to constants). An independent Python calculation checked the actual data: sector totals reconcile to numerical precision, shares add to one, the selected relative prices are positive, and income matches every selected year (42 observations per country at the default settings).

A full MATLAB execution remains unverified: launching MATLAB in this execution environment failed before the script ran. Therefore the figure rendering and MATLAB import/runtime path still need a first run in your normal MATLAB session.

## Sources

Downloaded 26 November 2026 from the official release pages:

- [GGDC 10-Sector Database, January 2015 workbook](https://www.rug.nl/ggdc/structuralchange/previous-sector-database/10-sector-2014): `10sd_jan15_2014.xlsx`, sheet `dataset`. [Sources and methods](https://www.rug.nl/ggdc/docs/10sector_sm_jan2015.pdf).
- [Penn World Table 10.01](https://www.rug.nl/ggdc/productivity/pwt/pwt-releases/pwt1001): `pwt1001.xlsx`, sheet `Data`. Use this release, as instructed, rather than the newer PWT release.

Suggested slide references: Timmer, M. P., de Vries, G. J., and de Vries, K. (2015), "Patterns of Structural Change in Developing Countries," in *Routledge Handbook of Industry and Development*, pp. 65-83. Feenstra, R. C., Inklaar, R., and Timmer, M. P. (2015), "The Next Generation of the Penn World Table," *American Economic Review*, 105(10), 3150-3182.
