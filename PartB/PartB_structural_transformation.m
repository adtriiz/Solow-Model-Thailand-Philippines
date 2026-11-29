%% Growth assignment, Part B: Philippines and Thailand
% Open this file in MATLAB and press Run. No additional toolboxes needed.
% The two original Excel workbooks are in the adjacent data folder.
% Read README_PartB.md for definitions, interpretation and data references.
clear; clc;

% Keep plots readable even when MATLAB uses a dark desktop theme.
set(groot, 'defaultFigureColor','w', 'defaultAxesColor','w', ...
    'defaultAxesXColor',[0.15 0.15 0.15], ...
    'defaultAxesYColor',[0.15 0.15 0.15], ...
    'defaultAxesZColor',[0.15 0.15 0.15], ...
    'defaultAxesGridColor',[0.15 0.15 0.15], ...
    'defaultAxesMinorGridColor',[0.15 0.15 0.15], ...
    'defaultTextColor',[0.15 0.15 0.15], ...
    'defaultLegendColor','w', 'defaultLegendTextColor',[0.15 0.15 0.15], ...
    'defaultColorbarColor',[0.15 0.15 0.15]);
% Standard light-background line colours (explicit plot colours still apply).
set(groot, 'defaultAxesColorOrder', ...
    [0 0.4470 0.7410; 0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250; ...
     0.4940 0.1840 0.5560; 0.4660 0.6740 0.1880; ...
     0.3010 0.7450 0.9330; 0.6350 0.0780 0.1840]);

%% 1. Settings: these are the main things to change
countries = ["PHL", "THA"];
firstYear = 1970;          % Set to 1950 to use all available earlier years.
lastYear = 2012;           % Actual end dates depend on data availability.
makeAllCountries = false; % true: same figures for all GGDC countries + comparison.
saveFigures = true;       % PNG figures and CSV tables go in outputs/.
showFigures = true;       % false is useful when making all-country figures.

root = fileparts(mfilename('fullpath'));
dataDir = fullfile(root, 'data');
outDir = fullfile(root, 'outputs');
if ~isfolder(outDir), mkdir(outDir); end
ggdcFile = fullfile(dataDir, '10sd_jan15_2014.xlsx');
pwtFile = fullfile(dataDir, 'pwt1001.xlsx');
assert(isfile(ggdcFile) && isfile(pwtFile), ...
    'Put the two original workbooks in PartB/data; see README_PartB.md.');
sectorNames = ["Agriculture", "Manufacturing (broad)", "Services"];
colours = [0.22 0.55 0.30; 0.18 0.40 0.72; 0.85 0.40 0.15];
visibility = 'on';
if ~showFigures, visibility = 'off'; end

%% 2. Import GGDC and PWT (different data from the Part A extract)
% GGDC rows are country-variable-year; columns are the ten sectors.
% Read cells to preserve 'incl in gov. services' instead of losing the note.
raw = readcell(ggdcFile, 'Sheet', 'dataset');
headers = strtrim(string(raw(1,:)));
expected = ["Country", "Region code", "Region", "Variable", "Year", ...
    "Agriculture", "Mining", "Manufacturing", "Utilities", "Construction", ...
    "Trade, restaurants and hotels", "Transport, storage and communication", ...
    "Finance, insurance, real estate and business services", ...
    "Government services", "Community, social and personal services", ...
    "Summation of sector GDP"];
assert(isequal(headers, expected), 'Unexpected GGDC columns: inspect the workbook.');
raw = raw(2:end,:);
ggdcCountry = strtrim(string(raw(:,1)));
ggdcVariable = strtrim(string(raw(:,4)));
ggdcYear = numericCells(raw(:,5));
tenSectors = numericCells(raw(:,6:15));
reportedTotal = numericCells(raw(:,16));

% Only the explicitly combined service category becomes zero. A genuinely
% missing sector remains NaN, so sum() cannot silently form a partial total.
for r = 1:size(raw,1)
    note = raw{r,15};
    if (ischar(note) || isstring(note)) && ...
            strcmpi(strtrim(string(note)), "incl in gov. services")
        assert(isfinite(tenSectors(r,9)), 'Combined services need government data.');
        tenSectors(r,10) = 0;
    end
end

% Some countries leave the included service column BLANK, without a note.
% Count it as already included only when it is the sole missing sector and
% the other nine sectors reconcile to the reported total. Otherwise keep NaN.
combinedBlankCount = 0;
for r = 1:size(tenSectors,1)
    missing = find(~isfinite(tenSectors(r,:)));
    if isscalar(missing) && ismember(missing,[9 10]) && ...
            isfinite(reportedTotal(r))
        known = tenSectors(r,isfinite(tenSectors(r,:)));
        gap = abs(sum(known)-reportedTotal(r));
        if gap <= 1e-8 * max(abs(reportedTotal(r)),1)
            tenSectors(r,missing) = 0;
            combinedBlankCount = combinedBlankCount + 1;
        end
    end
end
fprintf('Reconciled %d blank, already-included service cells.\n',combinedBlankCount);

% Aggregate LEVELS first. Never average the ten sector deflators or shares.
% a = agriculture; m = mining + manufacturing + utilities + construction;
% s = trade + transport + finance/business + government + community services.
threeSectors = [tenSectors(:,1), sum(tenSectors(:,2:5),2), ...
    sum(tenSectors(:,6:10),2)];
complete = all(isfinite(tenSectors),2) & isfinite(reportedTotal);
relativeError = abs(sum(tenSectors(complete,:),2)-reportedTotal(complete)) ...
    ./ max(abs(reportedTotal(complete)),1);
assert(all(relativeError < 1e-4), 'Sector sums differ from GGDC totals: inspect data.');

pwt = readtable(pwtFile, 'Sheet', 'Data', 'TextType', 'string');
assert(all(ismember({'countrycode','year','rgdpe','pop'}, ...
    pwt.Properties.VariableNames)), 'PWT must contain rgdpe and pop.');
% Millions of 2017 PPP dollars / millions of people = dollars per person.
% Do NOT substitute rgdpna/emp, which was the Part A measure.
pwt.income_pc = pwt.rgdpe ./ pwt.pop;

%% 3. Build each country's annual series and match income by YEAR
if makeAllCountries
    countries = unique(ggdcCountry, 'stable')';
end
results = struct();
coverage = table();
allSeries = table();
for c = 1:numel(countries)
    code = countries(c);
    year = (firstYear:lastYear)';
    measures = ["EMP", "VA", "VA_Q05"];
    if code == "DEW", measures(3) = "VA_Q91"; end % West Germany base year.
    if code == "NGA(alt)", measures(3) = "VA_Q10"; end
    cube = nan(numel(year),3,3);
    for v = 1:3
        rows = ggdcCountry == code & ggdcVariable == measures(v);
        sourceYears = ggdcYear(rows);
        assert(numel(unique(sourceYears)) == numel(sourceYears), ...
            'Duplicate country-variable-year rows in GGDC.');
        values = threeSectors(rows,:);
        [found, loc] = ismember(year, sourceYears);
        cube(found,:,v) = values(loc(found),:);
    end

    % Use common complete years for EMP, VA and real VA; no interpolation.
    keep = all(all(isfinite(cube) & cube > 0,2),3);
    year = year(keep);
    if isempty(year)
        warning('PartB:NoData', '%s: no complete sectoral years; skipped.', code);
        row = table(code,NaN,NaN,0,0, ...
            'VariableNames',{'Country','FirstYear','LastYear','SectorYears','IncomeYears'});
        coverage = [coverage; row]; %#ok<AGROW>
        continue
    end
    EMP = cube(keep,:,1);
    VA = cube(keep,:,2);
    VAreal = cube(keep,:,3);

    employmentShare = EMP ./ sum(EMP,2);
    vaShare = VA ./ sum(VA,2);        % CURRENT prices, as requested.
    price = VA ./ VAreal;            % Implicit sectoral deflators.
    relativePrice = price(:,[1 3]) ./ price(:,2); % a/m and s/m.
    assert(all(abs(sum(employmentShare,2)-1) < 1e-10));
    assert(all(abs(sum(vaShare,2)-1) < 1e-10));

    % Match GGDC and PWT codes. Do not attach unified Germany's income to DEW.
    pwtCode = code;
    if code == "MOR", pwtCode = "MAR"; end
    p = pwt(pwt.countrycode == pwtCode,:);
    assert(numel(unique(p.year)) == height(p), 'Duplicate PWT country-years.');
    income = nan(size(year));
    [found, loc] = ismember(year,p.year);
    income(found) = p.income_pc(loc(found));
    goodIncome = isfinite(income) & income > 0;
    countryName = code;
    if ~isempty(p), countryName = p.country(1); end
    if ~all(goodIncome)
        warning('PartB:IncomeMissing', ...
            '%s: %d sectoral years lack income; omitted from income plots only.', ...
            code, sum(~goodIncome));
    end
    fprintf('%s: %d-%d; %d complete sectoral years, %d income matches.\n', ...
        countryName, year(1), year(end), numel(year), sum(goodIncome));
    row = table(code,year(1),year(end),numel(year),sum(goodIncome), ...
        'VariableNames',{'Country','FirstYear','LastYear','SectorYears','IncomeYears'});
    coverage = [coverage; row]; %#ok<AGROW>

    % Keep readable results in the MATLAB workspace and export a tidy CSV.
    S = table(repmat(code,numel(year),1),year,income, ...
        employmentShare(:,1),employmentShare(:,2),employmentShare(:,3), ...
        vaShare(:,1),vaShare(:,2),vaShare(:,3),relativePrice(:,1),relativePrice(:,2), ...
        'VariableNames',{'Country','Year','IncomePC','Emp_a','Emp_m','Emp_s', ...
        'VA_a','VA_m','VA_s','Price_a_m','Price_s_m'});
    key = matlab.lang.makeValidName(char(code));
    results.(key) = S;
    allSeries = [allSeries; S]; %#ok<AGROW>
    writetable(S,fullfile(outDir,key + "_series.csv"));

    %% B(a): Employment and current-price value-added shares over time
    f = figure('Color','w','Visible',visibility,'Position',[100 100 1100 440]);
    tiledlayout(1,2,'TileSpacing','compact');
    for measure = 1:2
        nexttile; colororder(colours);
        if measure == 1, shares = employmentShare; label = 'Employment';
        else, shares = vaShare; label = 'Current-price value added'; end
        plot(year,100*shares,'LineWidth',1.8);
        title(label); xlabel('Year'); ylabel('Share (%)'); ylim([0 100]); grid on;
        legend(sectorNames,'Location','best');
    end
    sgtitle(countryName + ": sectoral shares");
    finishFigure(f,outDir,key + "_B1_shares_time",saveFigures,showFigures);

    %% B(b): Kuznets plots (income on a logarithmic axis, shares in percent)
    if any(goodIncome)
        f = figure('Color','w','Visible',visibility,'Position',[100 100 1100 440]);
        tiledlayout(1,2,'TileSpacing','compact');
        for measure = 1:2
            nexttile; colororder(colours);
            if measure == 1, shares = employmentShare; label = 'Employment';
            else, shares = vaShare; label = 'Current-price value added'; end
            % Points avoid implying that income rises monotonically over time.
            semilogx(income(goodIncome),100*shares(goodIncome,:),'.','MarkerSize',11);
            xlabel('Real GDP per capita (2017 PPP $, log axis)');
            ylabel('Share (%)'); title(label); ylim([0 100]); grid on;
            legend(sectorNames,'Location','best');
        end
        sgtitle(countryName + ": Kuznets patterns");
        finishFigure(f,outDir,key + "_B2_Kuznets",saveFigures,showFigures);
    end

    %% B(c): log(relative share) against log(relative price)
    f = figure('Color','w','Visible',visibility,'Position',[100 100 1100 760]);
    tiledlayout(2,2,'TileSpacing','compact');
    for measure = 1:2
        if measure == 1, shares = vaShare; label = 'Value added';
        else, shares = employmentShare; label = 'Employment'; end
        for pair = 1:2
            sector = [3 1]; j = sector(pair); % services/m, then agriculture/m.
            nexttile;
            scatter(log(price(:,j)./price(:,2)), ...
                log(shares(:,j)./shares(:,2)),28,year,'filled');
            cb = colorbar; cb.Label.String = 'Year'; grid on;
            % Use explicit sector names in the axes.
            if j == 3, ratio = 's/m'; else, ratio = 'a/m'; end
            xlabel(['log(relative price, ' ratio ')']);
            ylabel(['log(relative share, ' ratio ')']);
            title([label ': ' char(sectorNames(j)) ' / manufacturing']);
        end
    end
    sgtitle(countryName + ": shares and relative prices");
    finishFigure(f,outDir,key + "_B3_price_effects",saveFigures,showFigures);

    %% Extra for question B(c): how do relative prices move with income?
    if any(goodIncome)
        f = figure('Color','w','Visible',visibility,'Position',[100 100 1000 430]);
        tiledlayout(1,2,'TileSpacing','compact');
        for pair = 1:2
            nexttile;
            scatter(log(income(goodIncome)),log(relativePrice(goodIncome,pair)), ...
                28,year(goodIncome),'filled');
            cb = colorbar; cb.Label.String = 'Year'; grid on;
            xlabel('log(real GDP per capita)'); ylabel('log(relative price)');
            if pair == 1, title('Agriculture / manufacturing');
            else, title('Services / manufacturing'); end
        end
        sgtitle(countryName + ": relative prices and income");
        finishFigure(f,outDir,key + "_B4_prices_income",saveFigures,showFigures);
    end
end

%% 4. Coverage and optional all-country comparison for question B(d)
writetable(coverage,fullfile(outDir,'coverage.csv'));
writetable(allSeries,fullfile(outDir,'all_series.csv'));
disp(coverage);
if makeAllCountries && ~isempty(allSeries)
    f = figure('Color','w','Visible',visibility,'Position',[100 100 1200 700]);
    tiledlayout(2,3,'TileSpacing','compact');
    vars = ["Emp_a","Emp_m","Emp_s","VA_a","VA_m","VA_s"];
    valid = isfinite(allSeries.IncomePC) & allSeries.IncomePC > 0;
    for j = 1:6
        nexttile; hold on;
        plot(log(allSeries.IncomePC(valid)),100*allSeries.(vars(j))(valid), ...
            '.','Color',[0.75 0.75 0.75]);
        for code = ["PHL","THA"]
            sel = valid & allSeries.Country == code;
            plot(log(allSeries.IncomePC(sel)),100*allSeries.(vars(j))(sel), ...
                '.','MarkerSize',10);
        end
        title(strrep(vars(j),'_',' ')); ylim([0 100]); grid on;
        xlabel('log(real GDP per capita)'); ylabel('Share (%)');
        legend('All sample observations','Philippines','Thailand','Location','best');
    end
    sgtitle('Country-year patterns: descriptive comparison, not a fitted relationship');
    finishFigure(f,outDir,'B5_all_country_comparison',saveFigures,showFigures);
end
fprintf('\nOutputs saved in: %s\n',outDir);

%% Local helpers: you normally do not need to edit these
function values = numericCells(cells)
% Convert numeric cells and numeric text; leave blanks/notes missing.
values = nan(size(cells));
for i = 1:numel(cells)
    v = cells{i};
    if isnumeric(v) && isscalar(v)
        values(i) = v;
    elseif ischar(v) || isstring(v)
        values(i) = str2double(strtrim(string(v)));
    end
end
end

function finishFigure(f,outDir,name,saveFigures,showFigures)
if saveFigures
    exportgraphics(f,fullfile(outDir,name + ".png"),'Resolution',180,'BackgroundColor','white');
end
if ~showFigures, close(f); end
end
