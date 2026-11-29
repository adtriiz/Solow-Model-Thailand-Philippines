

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

%DATA = readmatrix('usa_pwt.csv');

DATA = readmatrix(fullfile(fileparts(mfilename('fullpath')),'data','data_pwt_csv.csv'));

%==========================================================================
% PICK YOUR COUNTRY

% US code = 205
% ANOTHER EXAMPLE: CHINA code = 38

I = find(DATA(:,2) == 205);

DATA_US = DATA(I,:);

%==========================================================================
% CONSTRUCT VARIABLES

year      = DATA_US(:,1);
rgdpna    = DATA_US(:,3);
emp       = DATA_US(:,4);
hc        = DATA_US(:,5);
rnna      = DATA_US(:,6);
v_gfcf    = DATA_US(:,7);
v_gdp     = DATA_US(:,8);


y     = rgdpna./emp;
h     = hc;
irate = v_gfcf./v_gdp;
L     = emp;


%==========================================================================
% ELIMINATE ROWS WITH NO DATA ON ALL VARIABLES


%NOTE: MAKE SURE YOU ONLY KEEP ROWS WITH ALL VARIABLES
% FOR EXAMPLE, IN THE CASE OF CHINA, YOU WILL HAVE TO KEEP ONLY THE
%YEARS 1970-2019

%==========================================================================
% CALCULATE NUMBER OF YEARS WITH SAMPLE DATA

T_SAMPLE = size(year,1);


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

g_y = zeros(T_SAMPLE,1);
g_h = zeros(T_SAMPLE,1);
g_L = zeros(T_SAMPLE,1);
g_A = zeros(T_SAMPLE,1);

for t=2:T_SAMPLE  
    g_y(t) = y(t)/y(t-1) - 1;
    g_h(t) = h(t)/h(t-1) - 1;
    g_L(t) = L(t)/L(t-1) - 1;  
end


%==========================================================================
% MAKE ASSUMPTIONS ON GROWTH RATES OF EMPLOYMENT (WON'T BE USED IN SCENARIOS)

g_L_star = 0.01;
g_L(T_SAMPLE+1:WORLD_END) = g_L_star;

%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo
%xxoxoxoxoxoxxoxoxoxoxo GROWTH ACCOUNTING xxoxoxoxoxoxxoxoxoxoxo%
%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo


%==========================================================================
% PERPETUAL INVENTORY METHOD + OBTAIN SERIES OF TFP


% INITIAL CONDITION

k_0        = rnna(1)/emp(1);       % USE THE K REPORTED BY PWT 10.1
                         % THEY FOLLOW A SIMILAR APPROACH BUT A BIT MORE
                         % SOPHISTICATED (DIFFERENT TYPES OF CAPITAL, DELTAS, etc.                       

% "IN SAMPLE" TRANSITION

A       = zeros(WORLD_END,1);
KK      = zeros(WORLD_END,1);
KK_1    = zeros(WORLD_END,1);
KK_2    = zeros(WORLD_END,1);
KK(1) = k_0 ;


for t=1:T_SAMPLE
    
    A(t)    = y(t)*( (KK(t)/y(t)).^(alpha/(1-alpha)).*h(t) ).^(-1);
    KK(t+1) = ( irate(t)* KK(t)^(alpha)*(A(t)*h(t))^(1-alpha) + (1-delta)*KK(t) )* (1+g_L(t+1))^(-1);


end


%==========================================================================
% RESULTING TFP GROWTH IN SAMPLE

for t=2:T_SAMPLE
g_A(t) = A(t)/A(t-1) - 1;
end

%==========================================================================
% PLOT yt AND ITS COMPONENTS "IN SAMPLE"

% normalize all series to 1

norm_y  = y./y(11);
ky      = KK(1:T_SAMPLE)./y;


norm_ky = ky/ky(11);
norm_A  = A./A(11);
norm_h  = h./h(11);

% plot

figure()
plot(year(11:T_SAMPLE),norm_y(11:T_SAMPLE), year(11:T_SAMPLE),norm_ky(11:T_SAMPLE), year(11:T_SAMPLE),norm_A(11:T_SAMPLE),year(11:T_SAMPLE),norm_h(11:T_SAMPLE),'LineWidth',4)
legend('$y_t$','$k_t/y_t$','$A_t$','$h_t$')
set(gca,'FontSize',18) 
grid('on')


%==========================================================================
% GROWTH DECOMPOSITION

%COMPUTE CHANGES IN THE THREE COMPONENTS

d_y_term     = zeros(T_SAMPLE,1);
d_ky_term    = zeros(T_SAMPLE,1);
d_h_term     = zeros(T_SAMPLE,1);
d_A_term     = zeros(T_SAMPLE,1);

for t=2:T_SAMPLE
    d_y_term(t)   = log(y(t)) - log(y(t-1)) ;
	
	d_ky_term(t)   = (alpha/(1-alpha))*(log(ky(t)) - log(ky(t-1)));
	
    d_h_term(t)   = log(h(t)) - log(h(t-1)) ;
	
    d_A_term(t)   = log(A(t)) - log(A(t-1)) ;
end

%COMPUTE MEANS (period 1960-2019)

%NOTE: THE PARTICULAR PERIODS ARE SPECIFIC OF THE COUNTRY. READ ABOUT
% THE COUNTRY YOU CHOOSE AND SEE IF IT MAKES SENSE TO BREAK DOWN BY
% SUB-PERIODS. BY DEFAULT, YOU CAN SIMPLY TRY BY DECADES


d_y_term_mean = mean(d_y_term(11:T_SAMPLE));

d_ky_term_mean = mean(d_ky_term(11:T_SAMPLE));

d_h_term_mean = mean(d_h_term(11:T_SAMPLE));

d_A_term_mean = mean(d_A_term(11:T_SAMPLE));


%COMPUTE MEANS (period 1960-1970)

d_y_term_mean_60_70  = mean(d_y_term(11:21));

d_ky_term_mean_60_70 = mean(d_ky_term(11:21));

d_h_term_mean_60_70  = mean(d_h_term(11:21));

d_A_term_mean_60_70  = mean(d_A_term(11:21));

%COMPUTE MEANS (period 1970-1995)

d_y_term_mean_70_95 = mean(d_y_term(21:46));

d_ky_term_mean_70_95 = mean(d_ky_term(21:46));

d_h_term_mean_70_95 = mean(d_h_term(21:46));

d_A_term_mean_70_95 = mean(d_A_term(21:46));


%COMPUTE MEANS (period 1995-2005)

d_y_term_mean_95_05 = mean(d_y_term(46:56));

d_ky_term_mean_95_05 = mean(d_ky_term(46:56));

d_h_term_mean_95_05 = mean(d_h_term(46:56));

d_A_term_mean_95_05 = mean(d_A_term(46:56));

%COMPUTE MEANS (period 2005-2019)

d_y_term_mean_05_19 = mean(d_y_term(56:T_SAMPLE));

d_ky_term_mean_05_19 = mean(d_ky_term(56:T_SAMPLE));

d_h_term_mean_05_19 = mean(d_h_term(56:T_SAMPLE));

d_A_term_mean_05_19 = mean(d_A_term(56:T_SAMPLE));

% SUMMARY

Period          = ["1960-2019"     ;"1960-1970"          ;"1970-1995"          ;"1995-2005"          ;"2005-2019"];
GDP             = [d_y_term_mean   ;d_y_term_mean_60_70  ;d_y_term_mean_70_95  ;d_y_term_mean_95_05  ;d_y_term_mean_05_19];
Capital         = [d_ky_term_mean  ;d_ky_term_mean_60_70 ;d_ky_term_mean_70_95 ;d_ky_term_mean_95_05 ;d_ky_term_mean_05_19];
HumanCap        = [d_h_term_mean   ;d_h_term_mean_60_70  ;d_h_term_mean_70_95  ;d_h_term_mean_95_05  ;d_h_term_mean_05_19];
TFP             = [d_A_term_mean   ;d_A_term_mean_60_70  ;d_A_term_mean_70_95  ;d_A_term_mean_95_05  ;d_A_term_mean_05_19];


GROWTH_ACCOUNTING = table(Period,GDP,Capital,HumanCap,TFP)



%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo
%xxoxoxoxoxoxxoxoxoxoxo GROWTH SCENARIOS xxoxoxoxoxoxxoxoxoxoxo%
%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo%xxoxoxoxoxoxxoxoxoxoxo



%==========================================================================
% ASSUMPTIONS FOR GROWTH RATES AND INVESTMENT RATE IN BALANCED GROWTH PATH

% BUSINESS AS USUAL (USE AVERAGES)

irate_star_1 = mean(irate(1:T_SAMPLE));
g_h_star_1   = mean(g_h(1:T_SAMPLE));
g_A_star_1   = mean(g_A(1:T_SAMPLE));


% OPTIMISTIC

irate_star_2 = mean(irate(1:T_SAMPLE)) + 0.25*mean(irate(1:T_SAMPLE));
g_h_star_2   = mean(g_h(1:T_SAMPLE))   + 0.25*mean(g_h(1:T_SAMPLE));
g_A_star_2   = mean(g_A(1:T_SAMPLE))   + 0.25*mean(g_A(1:T_SAMPLE));


% PESIMISTIC

irate_star_3 = mean(irate(1:T_SAMPLE)) - 0.25*mean(irate(1:T_SAMPLE));
g_h_star_3   = mean(g_h(1:T_SAMPLE))   - 0.25*mean(g_h(1:T_SAMPLE));
g_A_star_3   = mean(g_A(1:T_SAMPLE))   - 0.25*mean(g_A(1:T_SAMPLE));


%==========================================================================
% IMPUTE GROWTH RATES AND INVESTMENT RATE IN BGP

% BUSINESS AS USUAL
irate_1(1:T_SAMPLE)         = irate(1:T_SAMPLE);
irate_1(71:WORLD_END) = irate_star_1;

g_h_1(1:T_SAMPLE)           = g_h(1:T_SAMPLE) ;
g_h_1(71:WORLD_END)   = g_h_star_1;

g_A_1(1:T_SAMPLE)           = g_A(1:T_SAMPLE) ;
g_A_1(71:WORLD_END)   = g_A_star_1;

%OPTIMISITC
irate_2(1:T_SAMPLE)         = irate(1:T_SAMPLE);
irate_2(71:WORLD_END) = irate_star_2;

g_h_2(1:T_SAMPLE)           = g_h(1:T_SAMPLE) ;
g_h_2(71:WORLD_END)   = g_h_star_2;

g_A_2(1:T_SAMPLE)           = g_A(1:T_SAMPLE) ;
g_A_2(71:WORLD_END)   = g_A_star_2;

%PESIMISTIC
irate_3(1:T_SAMPLE)         = irate(1:T_SAMPLE);
irate_3(71:WORLD_END) = irate_star_3;

g_h_3(1:T_SAMPLE)           = g_h(1:T_SAMPLE) ;
g_h_3(71:WORLD_END)   = g_h_star_3;

g_A_3(1:T_SAMPLE)           = g_A(1:T_SAMPLE) ;
g_A_3(71:WORLD_END)   = g_A_star_3;

%==========================================================================
% PLOTS OF THE DIFFERENT SCENARIOS' ASSUMPTIONS

%INVESTMENT
figure()
plot(year(11:100),irate_2(11:100),'b', year(11:100),irate_3(11:100),'r',year(11:100),irate_1(11:100),'k','LineWidth',4)
legend('inv rate (optimisitc)','inv rate (pesimistic)','inv rate (business as usual)')
set(gca,'FontSize',18) 
grid('on')

%TFP GROWTH
figure()
plot(year(11:100),g_A_2(11:100),'b',year(11:100),g_A_3(11:100),'r',year(11:100),g_A_1(11:100),'k','LineWidth',4)
legend('$g_A$ (optimisitc)','$g_A$ (pesimistic)','$g_A$ (business as usual)')
set(gca,'FontSize',18) 
grid('on')


%==========================================================================
% RECOVER SERIES (IN LEVELS) FOR h, A, AND L OUT OF SAMPLE


% BUSINESS AS USUAL

A_1(1:70) = A(1:T_SAMPLE);
h_1(1:70) = h(1:T_SAMPLE);


for t=71:WORLD_END
   
    A_1(t) = A_1(t-1)*(1+g_A_1(t));
    h_1(t) = h_1(t-1)*(1+g_h_1(t));
     
end


%OPTIMISTIC

A_2(1:T_SAMPLE) = A(1:T_SAMPLE);
h_2(1:T_SAMPLE) = h(1:T_SAMPLE);

for t=71:WORLD_END
   
    A_2(t) = A_2(t-1)*(1+g_A_2(t));
    h_2(t) = h_2(t-1)*(1+g_h_2(t));
    
end

%PESIMISTIC

A_3(1:T_SAMPLE) = A(1:T_SAMPLE);
h_3(1:T_SAMPLE) = h(1:T_SAMPLE);

for t=71:WORLD_END
   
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


for t=T_SAMPLE:WORLD_END
    KK_1(t+1) = ( irate_star_1* KK_1(t)^(alpha)*(A_1(t)*h_1(t))^(1-alpha) + (1-delta)*KK_1(t) )* (1+g_L_star)^(-1);
    KK_2(t+1) = ( irate_star_2* KK_2(t)^(alpha)*(A_2(t)*h_2(t))^(1-alpha) + (1-delta)*KK_2(t) )* (1+g_L_star)^(-1);
    KK_3(t+1) = ( irate_star_3* KK_3(t)^(alpha)*(A_3(t)*h_3(t))^(1-alpha) + (1-delta)*KK_3(t) )* (1+g_L_star)^(-1);
    YY_1(t+1) = KK_1(t)^(alpha)*(A_1(t)*h_1(t))^(1-alpha);
    YY_2(t+1) = KK_2(t)^(alpha)*(A_2(t)*h_2(t))^(1-alpha);
    YY_3(t+1) = KK_3(t)^(alpha)*(A_3(t)*h_3(t))^(1-alpha);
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
figure()
plot(year,khat_1,year,khat_2,year,khat_3, 'LineWidth',2)
yline(k_hat_star_1);
yline(k_hat_star_2);
yline(k_hat_star_3);

%OUTPUT PER WORKER
log_y1 = log(YY_1);
log_y2 = log(YY_2);
log_y3 = log(YY_3);

figure()
plot(year(1:90),log_y2(1:90),'b',year(1:90),log_y3(1:90),'r',year(1:90),log_y1(1:90),'k','LineWidth',4)
grid('on')
legend('GDP per worker (optimisitc)','GDP per worker (pesimistic)','GDP per worker  (business as usual)')
set(gca,'FontSize',18) 

%AVERAGE GROWTH
d_YY_1 = zeros(WORLD_END,1);
d_YY_2 = zeros(WORLD_END,1);
d_YY_3 = zeros(WORLD_END,1);

for t=71:WORLD_END
    d_YY_1(t)   = log(YY_1(t)) - log(YY_1(t-1)) ;
    d_YY_2(t)   = log(YY_2(t)) - log(YY_2(t-1)) ;
    d_YY_3(t)   = log(YY_3(t)) - log(YY_3(t-1)) ;
end

%AVERAGE GROWTH RATES IN 20 YEARS
mean_dy_1_20years = mean(d_YY_1(T_SAMPLE+1:91));
mean_dy_2_20years = mean(d_YY_2(T_SAMPLE+1:91));
mean_dy_3_20years = mean(d_YY_3(T_SAMPLE+1:91));

%AVERAGE INVESTMENT RATES IN 20 YEARS

mean_irate_1_20years = mean(irate_1(T_SAMPLE+1:91));
mean_irate_2_20years = mean(irate_2(T_SAMPLE+1:91));
mean_irate_3_20years = mean(irate_3(T_SAMPLE+1:91));

%AVERAGE TFP GROWTH RATES IN 20 YEARS

mean_g_A_1_20years = mean(g_A_1(T_SAMPLE+1:91));
mean_g_A_2_20years = mean(g_A_2(T_SAMPLE+1:91));
mean_g_A_3_20years = mean(g_A_3(T_SAMPLE+1:91));

%TABLE SUMMARY

Period          = ["Business as usual"      ;"Optimistic"          ;"Pesimistic"         ];
GDP_GROWTH      = [mean_dy_1_20years        ;mean_dy_2_20years     ;mean_dy_3_20years  ];
TFP_GROWTH      = [mean_g_A_1_20years       ;mean_g_A_2_20years    ;mean_g_A_3_20years];
I_RATE          = [mean_irate_1_20years     ;mean_irate_2_20years    ;mean_irate_3_20years];


GROWTH_ACCOUNTING_SCE = table(Period,GDP_GROWTH,TFP_GROWTH,I_RATE)










