% Part A: Philippines and Thailand, merged from the existing Solow files.
% Original equations, section order, parameters and sub-periods retained.
% Philippines_Solow.m is a saved workspace dump, so recompute its series
% from the same CSV using country ID 152 instead of loading a missing MAT file.
% Run this script; both countries are retained in RESULTS.


clc
clear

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

%+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
%       THIS CODE SOLVES THE SOLOW MODEL IN TRANSITIONAL DYNAMICS
%+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
   
%==========================================================================
% TO DO GRAPHS WITH LATEX CODE
        
            set(groot, 'defaultAxesTickLabelInterpreter','latex')
            set(groot, 'defaultLegendInterpreter','latex')
            set(groot, 'defaultTextInterpreter','latex')

%==========================================================================
% DATA ON... sample of 50 periods

script_folder = fileparts(mfilename('fullpath'));
data_folder = fullfile(script_folder,'data');
output_folder = fullfile(script_folder,'outputs');
if ~isfolder(output_folder), mkdir(output_folder); end
DATA = readmatrix(fullfile(data_folder,'data_pwt_csv.csv'));
% Save figures and tables for teammates who do not run MATLAB.
save_outputs = true;

country_ids = [152, 191];
country_names = ["Philippines", "Thailand"];
country_codes = ["PHL", "THA"];
RESULTS = struct();

for country_index = 1:numel(country_ids)
country_name = country_names(country_index);
country_code = country_codes(country_index);
fprintf('\n===== %s =====\n',char(country_name));

%==========================================================================
% PICK YOUR COUNTRY

% Philippines = 152; Thailand = 191 (PWT country IDs).
I = find(DATA(:,2) == country_ids(country_index));
DATA_COUNTRY = sortrows(DATA(I,:),1);

% Select actual calendar years, not positions in the original CSV.
keep = DATA_COUNTRY(:,1) >= 1970 & DATA_COUNTRY(:,1) <= 2019 ...
    & all(isfinite(DATA_COUNTRY),2);
DATA_COUNTRY = DATA_COUNTRY(keep,:);
assert(isequal(DATA_COUNTRY(:,1),(1970:2019)'), ...
    'Expected complete annual data for 1970-2019; check the CSV.');
assert(all(all(DATA_COUNTRY(:,3:8) > 0)), ...
    'GDP, employment, human capital, capital and investment must be positive.');

%==========================================================================
% CONSTRUCT VARIABLES

year      = DATA_COUNTRY(:,1);
rgdpna    = DATA_COUNTRY(:,3);
emp       = DATA_COUNTRY(:,4);
hc        = DATA_COUNTRY(:,5);
rnna      = DATA_COUNTRY(:,6);
v_gfcf    = DATA_COUNTRY(:,7);
v_gdp     = DATA_COUNTRY(:,8);


y     = rgdpna./emp;
h     = hc;
irate = v_gfcf./v_gdp;
L     = emp;


%==========================================================================
% Complete observations were selected above, before constructing variables.

%==========================================================================
% CALCULATE NUMBER OF YEARS WITH SAMPLE DATA

T_SAMPLE = size(year,1);
year_sample = year; % Keep observed dates separate from the forecast dates.
FORECAST_YEARS = 20;
FORECAST_INDEX = T_SAMPLE + (1:FORECAST_YEARS);
PLOT_END = T_SAMPLE + FORECAST_YEARS;


%==========================================================================
% RELEVANT PARAMETERS CONSTANT OVER TIME

delta = 0.04;       % DEPRECIATION RATE

alpha = 1/3;        % CAPITAL SHARE

WORLD_END = 300;    % WHEN WORLD ENDS

% ADD YEARS TO THE YEARS VECTOR

for t=T_SAMPLE+1:WORLD_END
    year(t) =  year(t-1)+1;
end

%==========================================================================
% COMPUTE GROWTH RATES IN SAMPLE

g_y = nan(T_SAMPLE,1);
g_h = nan(T_SAMPLE,1);
g_L = nan(T_SAMPLE,1);
g_A = nan(T_SAMPLE,1);

for t=2:T_SAMPLE  
    g_y(t) = y(t)/y(t-1) - 1;
    g_h(t) = h(t)/h(t-1) - 1;
    g_L(t) = L(t)/L(t-1) - 1;  
end


%==========================================================================
% MAKE ASSUMPTIONS ON GROWTH RATES OF EMPLOYMENT IN SCENARIOS

g_L_star = 0.01;
g_L(T_SAMPLE+1:WORLD_END) = g_L_star;

%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo
%xxoxoxoxoxoxxoxoxoxoxo GROWTH ACCOUNTING xxoxoxoxoxoxxoxoxoxoxo%
%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo


%==========================================================================
% PERPETUAL INVENTORY METHOD + OBTAIN SERIES OF TFP


% INITIAL CONDITION

k_0        = rnna(1)/emp(1);       % USE THE K REPORTED BY PWT 10.01
                         % THEY FOLLOW A SIMILAR APPROACH BUT A BIT MORE
                         % SOPHISTICATED (DIFFERENT TYPES OF CAPITAL, DELTAS, etc.                       

% "IN SAMPLE" TRANSITION

A       = zeros(WORLD_END,1);
KK      = zeros(WORLD_END,1);
KK(1) = k_0 ;


for t=1:T_SAMPLE
    
    A(t)    = y(t)*( (KK(t)/y(t)).^(alpha/(1-alpha)).*h(t) ).^(-1);
    if t < T_SAMPLE
        KK(t+1) = ( irate(t)* KK(t)^(alpha)*(A(t)*h(t))^(1-alpha) + (1-delta)*KK(t) )* (1+g_L(t+1))^(-1);
    end


end 


%==========================================================================
% RESULTING TFP GROWTH IN SAMPLE

for t=2:T_SAMPLE
g_A(t) = A(t)/A(t-1) - 1;
end

%==========================================================================
% PLOT yt AND ITS COMPONENTS "IN SAMPLE"

% normalize all series to 1

norm_y  = y./y(1);
ky      = KK(1:T_SAMPLE)./y;


norm_ky = ky/ky(1);
norm_A  = A./A(1);
norm_h  = h./h(1);

% plot

figure('Name',char(country_name + " - Historical growth accounting (1970 = 1)"))
title(country_name + " - Historical growth accounting (1970 = 1)"); hold on
plot(year(1:T_SAMPLE),norm_y(1:T_SAMPLE), year(1:T_SAMPLE),norm_ky(1:T_SAMPLE), year(1:T_SAMPLE),norm_A(1:T_SAMPLE),year(1:T_SAMPLE),norm_h(1:T_SAMPLE),'LineWidth',4)
legend('$y_t$','$k_t/y_t$','$A_t$','$h_t$')
set(gca,'FontSize',18) 
grid('on')
if save_outputs
    exportgraphics(gcf,fullfile(output_folder,country_code + "_A1_growth_accounting.png"),'Resolution',180,'BackgroundColor','white');
end


%==========================================================================
% GROWTH DECOMPOSITION

%COMPUTE CHANGES IN THE THREE COMPONENTS

d_y_term     = nan(T_SAMPLE,1);
d_ky_term    = nan(T_SAMPLE,1);
d_h_term     = nan(T_SAMPLE,1);
d_A_term     = nan(T_SAMPLE,1);

for t=2:T_SAMPLE
    d_y_term(t)   = log(y(t)) - log(y(t-1)) ;
	
	d_ky_term(t)   = (alpha/(1-alpha))*(log(ky(t)) - log(ky(t-1)));
	
    d_h_term(t)   = log(h(t)) - log(h(t-1)) ;
	
    d_A_term(t)   = log(A(t)) - log(A(t-1)) ;
end

%COMPUTE MEANS (period 1970-2019)
% The change labelled t is growth from t-1 to t. Thus 1970-1980 uses
% changes labelled 1971,...,1980 (10 changes), not 1970,...,1980.
idx_all   = year_sample > 1970 & year_sample <= 2019;
idx_70_80 = year_sample > 1970 & year_sample <= 1980;
idx_80_95 = year_sample > 1980 & year_sample <= 1995;
idx_95_05 = year_sample > 1995 & year_sample <= 2005;
idx_05_19 = year_sample > 2005 & year_sample <= 2019;

%NOTE: THE PARTICULAR PERIODS ARE SPECIFIC OF THE COUNTRY. READ ABOUT
% THE COUNTRY YOU CHOOSE AND SEE IF IT MAKES SENSE TO BREAK DOWN BY
% SUB-PERIODS. BY DEFAULT, YOU CAN SIMPLY TRY BY DECADES


d_y_term_mean = mean(d_y_term(idx_all));

d_ky_term_mean = mean(d_ky_term(idx_all));

d_h_term_mean = mean(d_h_term(idx_all));

d_A_term_mean = mean(d_A_term(idx_all));


%COMPUTE MEANS (period 1970-1980)

d_y_term_mean_70_80  = mean(d_y_term(idx_70_80));

d_ky_term_mean_70_80 = mean(d_ky_term(idx_70_80));

d_h_term_mean_70_80  = mean(d_h_term(idx_70_80));

d_A_term_mean_70_80  = mean(d_A_term(idx_70_80));

%COMPUTE MEANS (period 1980-1995)

d_y_term_mean_80_95 = mean(d_y_term(idx_80_95));

d_ky_term_mean_80_95 = mean(d_ky_term(idx_80_95));

d_h_term_mean_80_95 = mean(d_h_term(idx_80_95));

d_A_term_mean_80_95 = mean(d_A_term(idx_80_95));


%COMPUTE MEANS (period 1995-2005)

d_y_term_mean_95_05 = mean(d_y_term(idx_95_05));

d_ky_term_mean_95_05 = mean(d_ky_term(idx_95_05));

d_h_term_mean_95_05 = mean(d_h_term(idx_95_05));

d_A_term_mean_95_05 = mean(d_A_term(idx_95_05));

%COMPUTE MEANS (period 2005-2019)

d_y_term_mean_05_19 = mean(d_y_term(idx_05_19));

d_ky_term_mean_05_19 = mean(d_ky_term(idx_05_19));

d_h_term_mean_05_19 = mean(d_h_term(idx_05_19));

d_A_term_mean_05_19 = mean(d_A_term(idx_05_19));

% SUMMARY

Period          = ["1970-2019"     ;"1970-1980"          ;"1980-1995"          ;"1995-2005"          ;"2005-2019"];
GDP             = [d_y_term_mean   ;d_y_term_mean_70_80  ;d_y_term_mean_80_95  ;d_y_term_mean_95_05  ;d_y_term_mean_05_19];
Capital         = [d_ky_term_mean  ;d_ky_term_mean_70_80 ;d_ky_term_mean_80_95 ;d_ky_term_mean_95_05 ;d_ky_term_mean_05_19];
HumanCap        = [d_h_term_mean   ;d_h_term_mean_70_80  ;d_h_term_mean_80_95  ;d_h_term_mean_95_05  ;d_h_term_mean_05_19];
TFP             = [d_A_term_mean   ;d_A_term_mean_70_80  ;d_A_term_mean_80_95  ;d_A_term_mean_95_05  ;d_A_term_mean_05_19];


% Annual log changes in decimals (0.02 is about 2% per year).
GROWTH_ACCOUNTING = table(Period,GDP,Capital,HumanCap,TFP)
assert(max(abs(GDP-Capital-HumanCap-TFP)) < 1e-10, ...
    'Growth-accounting components must sum to GDP growth.');



%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo
%xxoxoxoxoxoxxoxoxoxoxo GROWTH SCENARIOS xxoxoxoxoxoxxoxoxoxoxo%
%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo



%==========================================================================
% ASSUMPTIONS FOR GROWTH RATES AND INVESTMENT RATE IN BALANCED GROWTH PATH

% BUSINESS AS USUAL (USE AVERAGES)

irate_star_1 = mean(irate(1:T_SAMPLE));
g_h_star_1   = mean(g_h(2:T_SAMPLE));
g_A_star_1   = mean(g_A(2:T_SAMPLE));


% OPTIMISTIC

irate_star_2 = mean(irate(1:T_SAMPLE)) + 0.25*mean(irate(1:T_SAMPLE));
g_h_star_2   = mean(g_h(2:T_SAMPLE))   + 0.25*mean(g_h(2:T_SAMPLE));
g_A_star_2   = mean(g_A(2:T_SAMPLE))   + 0.25*mean(g_A(2:T_SAMPLE));


% PESSIMISTIC

irate_star_3 = mean(irate(1:T_SAMPLE)) - 0.25*mean(irate(1:T_SAMPLE));
g_h_star_3   = mean(g_h(2:T_SAMPLE))   - 0.25*mean(g_h(2:T_SAMPLE));
g_A_star_3   = mean(g_A(2:T_SAMPLE))   - 0.25*mean(g_A(2:T_SAMPLE));


%==========================================================================
% IMPUTE GROWTH RATES AND INVESTMENT RATE IN BGP

% Reset all scenario arrays for each country; use column vectors throughout.
irate_1 = zeros(WORLD_END,1); irate_2 = irate_1; irate_3 = irate_1;
g_h_1 = zeros(WORLD_END,1); g_h_2 = g_h_1; g_h_3 = g_h_1;
g_A_1 = zeros(WORLD_END,1); g_A_2 = g_A_1; g_A_3 = g_A_1;
A_1 = zeros(WORLD_END,1); A_2 = A_1; A_3 = A_1;
h_1 = zeros(WORLD_END,1); h_2 = h_1; h_3 = h_1;
KK_1 = zeros(WORLD_END,1); KK_2 = KK_1; KK_3 = KK_1;
YY_1 = zeros(WORLD_END,1); YY_2 = YY_1; YY_3 = YY_1;
khat_1 = zeros(WORLD_END,1); khat_2 = khat_1; khat_3 = khat_1;

% BUSINESS AS USUAL
irate_1(1:T_SAMPLE)         = irate(1:T_SAMPLE);
irate_1(T_SAMPLE+1:WORLD_END) = irate_star_1;

g_h_1(1:T_SAMPLE)           = g_h(1:T_SAMPLE) ;
g_h_1(T_SAMPLE+1:WORLD_END)   = g_h_star_1;

g_A_1(1:T_SAMPLE)           = g_A(1:T_SAMPLE) ;
g_A_1(T_SAMPLE+1:WORLD_END)   = g_A_star_1;

%OPTIMISTIC
irate_2(1:T_SAMPLE)         = irate(1:T_SAMPLE);
irate_2(T_SAMPLE+1:WORLD_END) = irate_star_2;

g_h_2(1:T_SAMPLE)           = g_h(1:T_SAMPLE) ;
g_h_2(T_SAMPLE+1:WORLD_END)   = g_h_star_2;

g_A_2(1:T_SAMPLE)           = g_A(1:T_SAMPLE) ;
g_A_2(T_SAMPLE+1:WORLD_END)   = g_A_star_2;

%PESSIMISTIC
irate_3(1:T_SAMPLE)         = irate(1:T_SAMPLE);
irate_3(T_SAMPLE+1:WORLD_END) = irate_star_3;

g_h_3(1:T_SAMPLE)           = g_h(1:T_SAMPLE) ;
g_h_3(T_SAMPLE+1:WORLD_END)   = g_h_star_3;

g_A_3(1:T_SAMPLE)           = g_A(1:T_SAMPLE) ;
g_A_3(T_SAMPLE+1:WORLD_END)   = g_A_star_3;

%==========================================================================
% PLOTS OF THE DIFFERENT SCENARIOS' ASSUMPTIONS

%INVESTMENT
figure('Name',char(country_name + " - Investment rate scenarios"))
title(country_name + " - Investment rate scenarios"); hold on
plot(year(1:PLOT_END),irate_2(1:PLOT_END),'b', year(1:PLOT_END),irate_3(1:PLOT_END),'r',year(1:PLOT_END),irate_1(1:PLOT_END),'k','LineWidth',4)
legend('inv rate (optimistic)','inv rate (pessimistic)','inv rate (business as usual)')
set(gca,'FontSize',18) 
grid('on')
if save_outputs
    exportgraphics(gcf,fullfile(output_folder,country_code + "_A2_investment_scenarios.png"),'Resolution',180,'BackgroundColor','white');
end

%TFP GROWTH
figure('Name',char(country_name + " - TFP growth scenarios"))
title(country_name + " - TFP growth scenarios"); hold on
plot(year(1:PLOT_END),g_A_2(1:PLOT_END),'b',year(1:PLOT_END),g_A_3(1:PLOT_END),'r',year(1:PLOT_END),g_A_1(1:PLOT_END),'k','LineWidth',4)
legend('$g_A$ (optimistic)','$g_A$ (pessimistic)','$g_A$ (business as usual)')
set(gca,'FontSize',18) 
grid('on')
if save_outputs
    exportgraphics(gcf,fullfile(output_folder,country_code + "_A3_TFP_scenarios.png"),'Resolution',180,'BackgroundColor','white');
end


%==========================================================================
% RECOVER SERIES (IN LEVELS) FOR h, A, AND L OUT OF SAMPLE


% BUSINESS AS USUAL

A_1(1:T_SAMPLE) = A(1:T_SAMPLE);
h_1(1:T_SAMPLE) = h(1:T_SAMPLE);


for t=T_SAMPLE+1:WORLD_END
   
    A_1(t) = A_1(t-1)*(1+g_A_1(t));
    h_1(t) = h_1(t-1)*(1+g_h_1(t));
     
end


%OPTIMISTIC

A_2(1:T_SAMPLE) = A(1:T_SAMPLE);
h_2(1:T_SAMPLE) = h(1:T_SAMPLE);

for t=T_SAMPLE+1:WORLD_END
   
    A_2(t) = A_2(t-1)*(1+g_A_2(t));
    h_2(t) = h_2(t-1)*(1+g_h_2(t));
    
end

%PESSIMISTIC

A_3(1:T_SAMPLE) = A(1:T_SAMPLE);
h_3(1:T_SAMPLE) = h(1:T_SAMPLE);

for t=T_SAMPLE+1:WORLD_END
   
    A_3(t) = A_3(t-1)*(1+g_A_3(t));
    h_3(t) = h_3(t-1)*(1+g_h_3(t));
    
end




%==========================================================================
% SOLVE FOR HAT K IN STEADY STATE


%xoxoxoxoxoxoxoxoxooxoxoxoxoxoxoxoxoxooxoxoxoxoxoxoxox

%ALL SCENARIOS

k_hat_star_1 =  ( (irate_star_1)/( (1+g_h_star_1)*(1+g_L_star)*(1+g_A_star_1) - 1 + delta )  )^(1/(1-alpha)) ;
k_hat_star_2 =  ( (irate_star_2)/( (1+g_h_star_2)*(1+g_L_star)*(1+g_A_star_2) - 1 + delta )  )^(1/(1-alpha)) ;
k_hat_star_3 =  ( (irate_star_3)/( (1+g_h_star_3)*(1+g_L_star)*(1+g_A_star_3) - 1 + delta )  )^(1/(1-alpha)) ;


% "CONVERGENCE TO STEADY STATE"


KK_1(1:T_SAMPLE) = KK(1:T_SAMPLE);
KK_2(1:T_SAMPLE) = KK(1:T_SAMPLE);
KK_3(1:T_SAMPLE) = KK(1:T_SAMPLE);
YY_1(1:T_SAMPLE) = y(1:T_SAMPLE);
YY_2(1:T_SAMPLE) = y(1:T_SAMPLE);
YY_3(1:T_SAMPLE) = y(1:T_SAMPLE);


% Investment in year t builds capital for t+1. The first transition uses
% observed 2019 investment; scenario investment rates start in 2020.
for t=T_SAMPLE:WORLD_END-1
    KK_1(t+1) = ( irate_1(t)* KK_1(t)^(alpha)*(A_1(t)*h_1(t))^(1-alpha) + (1-delta)*KK_1(t) )* (1+g_L_star)^(-1);
    KK_2(t+1) = ( irate_2(t)* KK_2(t)^(alpha)*(A_2(t)*h_2(t))^(1-alpha) + (1-delta)*KK_2(t) )* (1+g_L_star)^(-1);
    KK_3(t+1) = ( irate_3(t)* KK_3(t)^(alpha)*(A_3(t)*h_3(t))^(1-alpha) + (1-delta)*KK_3(t) )* (1+g_L_star)^(-1);
    YY_1(t+1) = KK_1(t+1)^(alpha)*(A_1(t+1)*h_1(t+1))^(1-alpha);
    YY_2(t+1) = KK_2(t+1)^(alpha)*(A_2(t+1)*h_2(t+1))^(1-alpha);
    YY_3(t+1) = KK_3(t+1)^(alpha)*(A_3(t+1)*h_3(t+1))^(1-alpha);
end

% RECOVER UNDERLYING khat

for t=1:WORLD_END
    khat_1(t) = KK_1(t)/(A_1(t)*h_1(t));
    khat_2(t) = KK_2(t)/(A_2(t)*h_2(t));
    khat_3(t) = KK_3(t)/(A_3(t)*h_3(t));
end



%==========================================================================
% PLOT OUTCOMES IN THE DIFFERENT SCENARIOS

%CONVERGENCE TO STEADY STATE
figure('Name',char(country_name + " - Convergence to steady state"))
title(country_name + " - Convergence to steady state"); hold on
plot(year,khat_1,year,khat_2,year,khat_3,'LineWidth',2)
yline(k_hat_star_1);
yline(k_hat_star_2);
yline(k_hat_star_3);
if save_outputs
    exportgraphics(gcf,fullfile(output_folder,country_code + "_A4_convergence.png"),'Resolution',180,'BackgroundColor','white');
end

%OUTPUT PER WORKER
log_y1 = log(YY_1);
log_y2 = log(YY_2);
log_y3 = log(YY_3);

figure('Name',char(country_name + " - GDP per worker scenarios"))
title(country_name + " - GDP per worker scenarios"); hold on
plot(year(1:PLOT_END),log_y2(1:PLOT_END),'b',year(1:PLOT_END),log_y3(1:PLOT_END),'r',year(1:PLOT_END),log_y1(1:PLOT_END),'k','LineWidth',4)
grid('on')
legend('GDP per worker (optimistic)','GDP per worker (pessimistic)','GDP per worker  (business as usual)')
set(gca,'FontSize',18) 
if save_outputs
    exportgraphics(gcf,fullfile(output_folder,country_code + "_A5_output_scenarios.png"),'Resolution',180,'BackgroundColor','white');
end

%AVERAGE GROWTH
d_YY_1 = zeros(WORLD_END,1);
d_YY_2 = zeros(WORLD_END,1);
d_YY_3 = zeros(WORLD_END,1);

for t=T_SAMPLE+1:WORLD_END
    d_YY_1(t)   = log(YY_1(t)) - log(YY_1(t-1)) ;
    d_YY_2(t)   = log(YY_2(t)) - log(YY_2(t-1)) ;
    d_YY_3(t)   = log(YY_3(t)) - log(YY_3(t-1)) ;
end

%AVERAGE GROWTH RATES IN FIRST 20 FORECAST YEARS (2020-2039)
mean_dy_1_20years = mean(d_YY_1(FORECAST_INDEX));
mean_dy_2_20years = mean(d_YY_2(FORECAST_INDEX));
mean_dy_3_20years = mean(d_YY_3(FORECAST_INDEX));

%AVERAGE INVESTMENT RATES IN 20 YEARS

mean_irate_1_20years = mean(irate_1(FORECAST_INDEX));
mean_irate_2_20years = mean(irate_2(FORECAST_INDEX));
mean_irate_3_20years = mean(irate_3(FORECAST_INDEX));

%AVERAGE TFP GROWTH RATES IN 20 YEARS

mean_g_A_1_20years = mean(g_A_1(FORECAST_INDEX));
mean_g_A_2_20years = mean(g_A_2(FORECAST_INDEX));
mean_g_A_3_20years = mean(g_A_3(FORECAST_INDEX));

%TABLE SUMMARY

Period          = ["Business as usual"      ;"Optimistic"          ;"Pessimistic"         ];
GDP_GROWTH      = [mean_dy_1_20years        ;mean_dy_2_20years     ;mean_dy_3_20years  ];
TFP_GROWTH      = [mean_g_A_1_20years       ;mean_g_A_2_20years    ;mean_g_A_3_20years];
I_RATE          = [mean_irate_1_20years     ;mean_irate_2_20years    ;mean_irate_3_20years];


GROWTH_ACCOUNTING_SCE = table(Period,GDP_GROWTH,TFP_GROWTH,I_RATE)

% Keep both countries' results after the loop finishes.
RESULTS.(char(country_name)).GROWTH_ACCOUNTING = GROWTH_ACCOUNTING;
RESULTS.(char(country_name)).GROWTH_ACCOUNTING_SCE = GROWTH_ACCOUNTING_SCE;
RESULTS.(char(country_name)).history = table(year_sample,y,KK(1:T_SAMPLE), ...
    A(1:T_SAMPLE),h,irate,'VariableNames',{'Year','y','k','A','h','InvestmentRate'});
RESULTS.(char(country_name)).year = year;
% Scenario columns: business as usual, optimistic, pessimistic.
RESULTS.(char(country_name)).YY = [YY_1,YY_2,YY_3];
RESULTS.(char(country_name)).KK = [KK_1,KK_2,KK_3];
RESULTS.(char(country_name)).A = [A_1,A_2,A_3];
RESULTS.(char(country_name)).h = [h_1,h_2,h_3];
RESULTS.(char(country_name)).khat = [khat_1,khat_2,khat_3];
RESULTS.(char(country_name)).khat_star = [k_hat_star_1,k_hat_star_2,k_hat_star_3];
RESULTS.(char(country_name)).investment_rate = [irate_1,irate_2,irate_3];
if save_outputs
    writetable(GROWTH_ACCOUNTING,fullfile(output_folder,country_code + "_growth_accounting.csv"));
    writetable(GROWTH_ACCOUNTING_SCE,fullfile(output_folder,country_code + "_scenario_summary.csv"));
    writetable(RESULTS.(char(country_name)).history, ...
        fullfile(output_folder,country_code + "_historical_series.csv"));
    forecast_table = table(year(FORECAST_INDEX),YY_1(FORECAST_INDEX), ...
        YY_2(FORECAST_INDEX),YY_3(FORECAST_INDEX), ...
        'VariableNames',{'Year','GDP_Baseline','GDP_Optimistic','GDP_Pessimistic'});
    writetable(forecast_table,fullfile(output_folder,country_code + "_forecast_series.csv"));
end
end % country loop
