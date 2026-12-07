% OCNMS_QC_Raw 
% Process raw OCNMS data files and add QC flags to be saved with time series
% using QC methods based on QARTOD (gross range and climatology)

% Read pre-matlab files year by year, perform QC checks, generate flags,
% and save as long time series

% QARTOD flags
% 1 = Good
% 2 = Not available
% 3 = Questionable/suspect/interesting
% 4 = Bad
% 9 = Missing data
%%% Instrument Gross Ranges according to manufacturer %%%
% HOBO Tidbit temperature logger ("T","T2") [-20 to 70°C]
% Sea-Bird 39 Temperature Recorder ("T39") [-5 to 35°C]
% Sea-Bird 37-SM MicroCAT ("CT") [-5 to 45°C / 0 to 7 S/m]
% Sea-Bird 16+ or 19+ SEACAT with pumped Sea-Bird 43 oxygen ("CTPO")
% [-5 to 35°C / 0 to 9 S/m / 120% of surface saturation in all natural waters]
% Sea-Bird 37 SMP-IDO MicroCAT with oxygen ("CTO") 
% [-5 to 35°C / 0 to 7 S/m / 120% of surface saturation in all natural waters]
% Sea-Bird 16+ or 19+ SEACAT ("CTP") [-5 to 35°C / 0 to 9 S/m]
% Falmouth Scientific 2D-ACM ("VT") 
% [Vel: 0 to 600 cm/s / Dir: 0 to 360° / Tilt: 0 to 45° / Temp: -2 to 35°C]

% Created by Brandy Cervantes

clear; close all; 
addpath('~/Desktop/NHLine','~/Desktop/NHLine/ADCP_OOI')
years = 2000:2025; 
maxGap = 1.5;
conf = 0.95;
mean_window = 11;
include_vel = 'y';
if include_vel == 'y'
    correct_mag_dec = 'y';
end
apply_medfilt_outliers = 'y';   % switch to turn on or off the moving median filter outlier detection
if apply_medfilt_outliers == 'y'
    temp_outliers = 'n';
    sal_outliers = 'y';
    oxy_outliers = 'y';
    pressure_outliers = 'y';
end
plot_data = 'n';  % Turn on to check each deployment of each instrument type
if plot_data == 'y'
    vars_to_check =  'CTP'; 
else
    vars_to_check = [{'T'} {'T2'} {'CT'} {'CTO'} {'CTP'} {'CTPO'} {'VT'}];
end
create_L2_vars = 'n';   % 'y' if need to generate L2 variables from L0 and L1

site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065'; 'CA100'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};
          
post_check = 'y'; 
if post_check == 'y'
    sites_to_check = site_names;      % either one site name or site_names to do all sites
    plot_post_check = 'y';
    plot_check_clims = 'n';
end

full_sites = {'Makah Bay, 15 meters';'Makah Bay, 42 meters'; ...
              'Cape Alava, 15 meters';'Cape Alava, 42 meters';'Cape Alava, 65 meters';'Cape Alava, 100 meters'; ...
              'Teahwhit Head, 15 meters';'Teahwhit Head, 42 meters';'Teahwhit Head, 65 meters'; ...
              'Kalaloch, 15 meters';'Kalaloch, 27 meters';'Kalaloch, 50 meters'; ...
              'Cape Elizabeth, 15 meters';'Cape Elizabeth, 42 meters';'Cape Elizabeth, 65 meters';};

latitude = [48.325; 48.324; 48.166; 48.166; 48.165; 48.165; 47.876; 47.876; ...
            47.877; 47.601; 47.595; 47.593; 47.357; 47.353; 47.355];

longitude = [-124.68; -124.74; -124.76; -124.82; -124.89; -124.93; -124.62; -124.73; ...
            -124.8; -124.43; -124.5; -124.61; -124.35; -124.49; -124.57];
          
if create_L2_vars == 'y'          
% T2 files
if any(matches(vars_to_check,'T2')) 
load '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_T2.mat'
T = whos('T2_L0_C*','T2_L0_K*','T2_L0_M*','T2_L0_T*'); ll = length(T);
TL1 = whos('T2_L1*');
for i = 1:ll
    Ti = T(i).name; Ti
    TL1i = TL1(i).name; 
    TL2i = replace(TL1i,'L1','L2');
    eval([TL2i,' = struct;'])
    eval(['timeL1 = ',char(TL1i),'(:,1);'])
    eval(['tempL1 = ',char(TL1i),'(:,2);'])
    eval(['dum = ',char(Ti),';'])
    if ~isempty(dum)
        eval(['time = ',char(Ti),'(:,1);'])
        eval(['temp = ',char(Ti),'(:,2);'])
        eval(['temp_flag = ',char(Ti),'(:,3);'])
    else
        time = timeL1;
        temp = NaN(length(time),1);
        temp_flag = ones(length(time),1)*9;
    end
    % Bad points as previously identified by Kathy Hough are flagged in
    % Combine_OCNMS_Files
    % (1) Create sequential timebase and fill periods of no data with NaNs
    dt = 10/1440;
    timeOut = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
    tempL1 = FillData3(timeL1,tempL1,maxGap,timeOut);
    timeL1 = timeOut;
    % (2) Hourly average data
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    tempDum = accumarray(subs, tempL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    tempAvg = interp1(timeDum,tempDum,timeAvg);
    tempFlagAvg = ones(size(tempAvg)); 
    tempFlagAvg(isnan(tempAvg)) = 9;
    % Plot each year of data with various processing levels and flags
    switch plot_data
        case 'y'
        figure(1);clf; set(gcf,'position',[1 400 1920 570])
        plot(time,temp,'b.','markersize',12); hold on; 
        plot(timeL1,tempL1,'g.','markersize',8)
        plot(timeAvg,tempAvg,'k','linewidth',1.2)
        b = find(temp_flag == 4);
        plot(time(b),temp(b),'r.')
        set(gca,'ylim',[5 20])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        legend('Raw','Processed','Hourly-averaged','Fail','Location','NorthWest','Box','off')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        tt = ['~/Desktop/OCNMS/Raw_Data/',Ti,'.png']; 
        saveas(gcf,tt)
    end
    % (3) Save raw data, corrected data and flags to new structures
    eval([char(TL2i),'.time = timeL1;'])
    eval([char(TL2i),'.temp = tempL1;'])
    eval([char(TL2i),'.timeAvg = timeAvg;'])
    eval([char(TL2i),'.tempAvg = tempAvg;'])
    eval([char(TL2i),'.tempFlagAvg = tempFlagAvg;'])
    eval([char(TL2i),'.timeRaw = time;'])
    eval([char(TL2i),'.tempRaw = temp;'])
    eval([char(TL2i),'.tempFlag = temp_flag;'])
clear Ti TL1i TL2i C IA temp time timeAvg tempAvg timeL1 tempL1 fail C IA
end
clear T TL1 T_L0* T_L1* ll tempDum timeDum timeOut dt dv temp_flag subs
end

% T files
if any(matches(vars_to_check,'T'))
load '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_T.mat'
T = whos('T_L0_C*','T_L0_K*','T_L0_M*','T_L0_T*'); ll = length(T);
TL1 = whos('T_L1*');
for i = 1:ll
    Ti = T(i).name; Ti
    TL1i = TL1(i).name; 
    TL2i = replace(TL1i,'L1','L2');
    eval([TL2i,' = struct;'])
    eval(['timeL1 = ',char(TL1i),'(:,1);'])
    eval(['tempL1 = ',char(TL1i),'(:,2);'])
    eval(['dum = ',char(Ti),';'])
    if ~isempty(dum)
        eval(['time = ',char(Ti),'(:,1);'])
        eval(['temp = ',char(Ti),'(:,2);'])
        eval(['temp_flag = ',char(Ti),'(:,3);'])
    else
        time = timeL1;
        temp = NaN(length(time),1);
        temp_flag = ones(length(time),1)*9;
    end
    % Bad points as previously identified by Kathy Hough are flagged in
    % Combine_OCNMS_Files
    % (1) Create sequential timebase and fill periods of no data with NaNs
    dt = 10/1440;
    timeOut = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
    tempL1 = FillData3(timeL1,tempL1,maxGap,timeOut);
    timeL1 = timeOut;
    % Fix stepped appearance of some deployments with stuck value test
    % using a threshold of 5 points for stuck value
    stuck_thresh = 10;
    stuck = find(movvar(temp,stuck_thresh,'omitnan') == 0);
    flag_in_place = temp_flag(stuck) == 4;
    temp_flag(stuck(~flag_in_place)) = 3;
        
    % Initial manual removal of stuck value periods
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    tempFlagAvg = ones(size(timeAvg)); 
    if contains(Ti,'CA042') | contains(Ti,'CE042')
        ind = find(time >= datenum(2023,9,25,8,0,0) & time < datenum(2024,1,1)); 
        temp_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2023,9,25,8,0,0) & timeL1 <= datenum(2024,1,1));
        tempL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2023,9,25,8,0,0) & timeAvg <= datenum(2024,1,1));
        tempFlagAvg(ind) = 4;
    end
    if contains(Ti,'CA065') | contains(Ti,'CE065')
        ind = find(time >= datenum(2011,9,23,6,0,0) & time < datenum(2012,1,1)); 
        temp_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2011,9,23,6,0,0) & timeL1 <= datenum(2012,1,1));
        tempL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2011,9,23,6,0,0) & timeAvg <= datenum(2012,1,1));
        tempFlagAvg(ind) = 4;
    end
    if contains(Ti,'CE042')
        ind = find(time >= datenum(2011,9,25,8,0,0) & time < datenum(2012,1,1)); 
        temp_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2011,9,25,8,0,0) & timeL1 <= datenum(2012,1,1));
        tempL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2011,9,25,8,0,0) & timeAvg <= datenum(2012,1,1));
        tempFlagAvg(ind) = 4;
    end
    if contains(Ti,'KL015_015')
        ind = find(time >= datenum(2011,10,6,12,0,0) & time < datenum(2012,1,1)); 
        temp_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2011,10,6,12,0,0) & timeL1 <= datenum(2012,1,1));
        tempL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2011,10,6,12,0,0) & timeAvg <= datenum(2012,1,1));
        tempFlagAvg(ind) = 4;
    end
    if contains(Ti,'TH015_015')
        ind = find(time >= datenum(2011,10,5,20,0,0) & time < datenum(2012,1,1)); 
        temp_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2011,10,5,20,0,0) & timeL1 <= datenum(2012,1,1));
        tempL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2011,10,5,20,0,0) & timeAvg <= datenum(2012,1,1));
        tempFlagAvg(ind) = 4;
    end
    if contains(Ti,'TH042_035')
        ind = find(time >= datenum(2019,8,29,0,0,0) & time < datenum(2019,8,31,0,0,0)); 
        temp_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2019,8,29,0,0,0) & timeL1 <= datenum(2019,8,31,0,0,0));
        tempL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2019,8,29,0,0,0) & timeAvg <= datenum(2019,8,31,0,0,0));
        tempFlagAvg(ind) = 4;
    end

    % (2) Hourly average data
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    tempDum = accumarray(subs, tempL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    tempAvg = interp1(timeDum,tempDum,timeAvg);
    tempFlagAvg(isnan(tempAvg) & tempFlagAvg ~= 4) = 9;
    % Plot each year of data with various processing levels and flags
    switch plot_data
        case 'y'
        figure(1);clf; set(gcf,'position',[1 400 1920 570])
        plot(time,temp,'b.','markersize',12); hold on; 
        plot(timeL1,tempL1,'g.','markersize',8)
        plot(timeAvg,tempAvg,'k','linewidth',1.2)
        b = find(temp_flag == 3);
        plot(time(b),temp(b),'y.')
        c = find(temp_flag == 4);
        plot(time(c),temp(c),'r.')
        set(gca,'ylim',[5 20])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        if ~isempty(b)
            legend('Raw','Processed','Hourly-averaged','Suspect','Fail','Location','NorthWest','Box','off')
        else
            legend('Raw','Processed','Hourly-averaged','Fail','Location','NorthWest','Box','off')
        end
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        tt = ['~/Desktop/OCNMS/Raw_Data/',Ti,'.png']; 
        saveas(gcf,tt)
    end
    % (3) Save raw data, corrected data and flags to new structures
    eval([char(TL2i),'.time = timeL1;'])
    eval([char(TL2i),'.temp = tempL1;'])
    eval([char(TL2i),'.timeAvg = timeAvg;'])
    eval([char(TL2i),'.tempAvg = tempAvg;'])
    eval([char(TL2i),'.tempFlagAvg = tempFlagAvg;'])
    eval([char(TL2i),'.timeRaw = time;'])
    eval([char(TL2i),'.tempRaw = temp;'])
    eval([char(TL2i),'.tempFlag = temp_flag;'])
clear Ti TL1i TL2i C IA temp time timeAvg tempAvg tempFlagAvg timeL1 tempL1 fail C IA
end
clear T TL1 T_L0* T_L1* ll tempDum timeDum timeOut dt dv temp_flag subs
end

% CT files
if any(matches(vars_to_check,'CT'))
load '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CT.mat'
T = whos('CT_L0_C*','CT_L0_K*','CT_L0_M*','CT_L0_T*'); ll = length(T);
TL1 = whos('CT_L1*');
for i = 1:ll
    Ti = T(i).name; Ti
    TL1i = TL1(i).name; 
    TL2i = replace(TL1i,'L1','L2');
    eval([TL2i,' = struct;'])
    eval(['timeL1 = ',char(TL1i),'(:,1);'])
    eval(['tempL1 = ',char(TL1i),'(:,2);'])
    eval(['salL1 = ',char(TL1i),'(:,4);'])
    eval(['dum = ',char(Ti),';'])
    if ~isempty(dum)
        eval(['time = ',char(Ti),'(:,1);'])
        eval(['temp = ',char(Ti),'(:,2);'])
        eval(['sal = ',char(Ti),'(:,4);'])
        eval(['temp_flag = ',char(Ti),'(:,5);'])
        pre2010 = find(timeL1 < time(1)); 
        if ~isempty(pre2010)
            timeO = time; clear time
            time = cat(1,timeL1(pre2010),timeO); 
            temp = cat(1,tempL1(pre2010),temp); 
            sal = cat(1,salL1(pre2010),sal);        
            temp_flag = cat(1,ones(length(pre2010),1),temp_flag);
        end
    else        % if isempty(dum), there are no data after 2010
        time = timeL1;
        temp = tempL1;
        sal = salL1;
        temp_flag = ones(length(time),1);
    end
    % Bad temperature points as previously identified by Kathy Hough 
    % are flagged in Combine_OCNMS_Files.m, but salinity, oxygen
    % and pressure points are flagged here
    temp_int = interp1(timeL1,tempL1,time);
    fail = find(isnan(temp_int) & ~isnan(temp));
    temp_flag(find(isnan(temp))) = 9;                  
    temp_flag(fail) = 4; 
    
    sal_flag = ones(length(time),1);
    sal_int = interp1(timeL1,salL1,time);
    fail = find(isnan(sal_int) & ~isnan(sal));
    sal_flag(find(isnan(sal))) = 9;
    sal_flag(find(temp_flag == 4)) = 4;
    sal_flag(fail) = 4; 

    % (1) Apply a moving median outlier detection with window
    % length WL and detection threshold factor xMAD (default is 3)
    if apply_medfilt_outliers == 'y'
    yy = 2001:2009;
    for j = 1:length(yy)
        jj = find(time >= datenum(yy(j),1,1) & time <= datenum(yy(j)+1,1,1));
        if ~isempty(jj)
        dt = nanmean(diff(time(jj)));   % time increment in days
        WL = 1.5/dt;                    % 36 hour window length 
        xMAD = 5;                       % detection threshold factor (multiples of MAD)
        if temp_outliers == 'y'
            TF = isoutlier(temp(jj),'movmedian',WL,'threshold',5); bad = find(TF == 1);
            OL = find(TF == 1);
            temp_flag(jj(OL)) = 4; tempL1(jj(OL)) = NaN;
        end
        if sal_outliers == 'y'
            TF = isoutlier(sal(jj),'movmedian',WL,'threshold',5); bad = find(TF == 1);
            OL = find(TF == 1);
            sal_flag(jj(OL)) = 4; salL1(jj(OL)) = NaN;
        end
        end
    end
    end

    % (2) Create sequential timebase and fill periods of no data with NaNs
    dt = 10/1440;
    timeOut = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
    tempL1 = FillData3(timeL1,tempL1,maxGap,timeOut);
    salL1 = FillData3(timeL1,salL1,maxGap,timeOut);
    timeL1 = timeOut;

    % (3) Hourly average data
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    tempDum = accumarray(subs, tempL1, [], @nanmean);
    salDum = accumarray(subs, salL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    tempAvg = interp1(timeDum,tempDum,timeAvg);
    salAvg = interp1(timeDum,salDum,timeAvg);
    tempFlagAvg = ones(size(timeAvg)); 
    salFlagAvg = ones(size(timeAvg)); 
    tempFlagAvg(isnan(tempAvg)) = 9;
    salFlagAvg(isnan(salAvg)) = 9;
    % Plot each year of data with various processing levels and flags
    switch plot_data
        case 'y'
        figure(1);clf; set(gcf,'position',[1 400 1920 900])
        subplot(2,1,1)
        plot(time,temp,'b.','markersize',12); hold on; 
        plot(timeL1,tempL1,'g.','markersize',8)
        plot(timeAvg,tempAvg,'k','linewidth',1.2)
        b = find(temp_flag == 4);
        plot(time(b),temp(b),'r.')
        set(gca,'ylim',[min([temp' tempL1])-1 max([temp' tempL1])+1])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Temperature (\circC)')
        legend('Raw','Processed','Hourly-averaged','Fail','Location','NorthWest','Box','off')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        subplot(2,1,2)
        plot(time,sal,'b.','markersize',12); hold on; 
        plot(timeL1,salL1,'g.','markersize',8)
        plot(timeAvg,salAvg,'k','linewidth',1.2)
        set(gca,'ylim',[min([sal' salL1])-1 max([sal' salL1])+1])
        b = find(sal_flag == 4);
        plot(time(b),sal(b),'r.')
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Salinity (psu)')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        pause
        tt = ['~/Desktop/OCNMS/Raw_Data/',Ti,'_TS.png']; 
        saveas(gcf,tt)
    end
    % (3) Save raw data, corrected data and flags to new structures
    eval([char(TL2i),'.time = timeL1;'])
    eval([char(TL2i),'.temp = tempL1;'])
    eval([char(TL2i),'.sal = salL1;'])
    eval([char(TL2i),'.timeAvg = timeAvg;'])
    eval([char(TL2i),'.tempAvg = tempAvg;'])
    eval([char(TL2i),'.tempFlagAvg = tempFlagAvg;'])
    eval([char(TL2i),'.salAvg = salAvg;'])
    eval([char(TL2i),'.salFlagAvg = salFlagAvg;'])
    eval([char(TL2i),'.timeRaw = time;'])
    eval([char(TL2i),'.tempRaw = temp;'])
    eval([char(TL2i),'.salRaw = sal;'])
    eval([char(TL2i),'.tempFlag = temp_flag;'])
    eval([char(TL2i),'.salFlag = sal_flag;'])
clear Ti TL1i TL2i C IA temp cond sal time timeAvg tempAvg tempFlagAvg condAvg salAvg salFlagAvg timeL1 tempL1 condL1 salL1 fail C IA
end
clear T TL1 T_L0* T_L1* ll tempDum condDum salDum timeDum timeOut dt dv flag subs
end

% CTO files
if any(matches(vars_to_check,'CTO'))
load '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CTO.mat'
T = whos('CTO_L0_C*','CTO_L0_K*','CTO_L0_M*','CTO_L0_T*'); ll = length(T);
TL1 = whos('CTO_L1*');
for i = 1:ll
    Ti = T(i).name; Ti
    TL1i = TL1(i).name; 
    TL2i = replace(TL1i,'L1','L2');
    eval([TL2i,' = struct;'])
    eval(['timeL1 = ',char(TL1i),'(:,1);'])
    eval(['tempL1 = ',char(TL1i),'(:,2);'])
    eval(['salL1 = ',char(TL1i),'(:,3);'])
    eval(['oxyL1 = ',char(TL1i),'(:,4);'])
    eval(['dum = ',char(Ti),';'])
    if ~isempty(dum)
        eval(['time = ',char(Ti),'(:,1);'])
        eval(['temp = ',char(Ti),'(:,2);'])
        eval(['sal = ',char(Ti),'(:,3);'])
        eval(['oxy = ',char(Ti),'(:,4);'])
        eval(['temp_flag = ',char(Ti),'(:,5);'])
    else
        time = timeL1;
        temp = NaN(length(time),1);
        sal = NaN(length(time),1);
        oxy = NaN(length(time),1);
        temp_flag = ones(length(time),1)*9;
    end
    % Bad temperature points as previously identified by Kathy Hough 
    % are flagged in Combine_OCNMS_Files.m, but salinity, oxygen
    % and pressure points are flagged here
    temp_int = interp1(timeL1,tempL1,time);
    fail = find(isnan(temp_int) & ~isnan(temp));
    temp_flag(fail) = 4; 
    
    sal_int = interp1(timeL1,salL1,time);
    fail = find(isnan(sal_int) & ~isnan(sal));
    sal_flag = ones(length(time),1);
    sal_flag(find(isnan(sal))) = 9;
    sal_flag(find(temp_flag == 4)) = 4;
    sal_flag(fail) = 4; 
    oxy_int = interp1(timeL1,oxyL1,time);
    fail = find(isnan(oxy_int) & ~isnan(oxy));
    oxy_flag = ones(length(time),1);
    oxy_flag(find(isnan(oxy))) = 9;
    oxy_flag(find(temp_flag == 4)) = 4;
    % Propagate bad salinity points to oxygen - suggested by Chris Wingard,
    % but may not be needed for OCNMS data, and oxygen does not appear to
    % be impacted by bad salinity points, so commented this out
    % oxy_flag(find(sal_flag == 4)) = 4;
    oxy_flag(fail) = 4;   
    % (1) Create sequential timebase and fill periods of no data with NaNs
    dt = 10/1440;
    timeOut = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
    tempL1 = FillData3(timeL1,tempL1,maxGap,timeOut);
    salL1 = FillData3(timeL1,salL1,maxGap,timeOut);
    oxyL1 = FillData3(timeL1,oxyL1,maxGap,timeOut);
    timeL1 = timeOut;
    % (2) Hourly average data
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    tempDum = accumarray(subs, tempL1, [], @nanmean);
    salDum = accumarray(subs, salL1, [], @nanmean);
    oxyDum = accumarray(subs, oxyL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    tempAvg = interp1(timeDum,tempDum,timeAvg);
    salAvg = interp1(timeDum,salDum,timeAvg);
    oxyAvg = interp1(timeDum,oxyDum,timeAvg);
    tempFlagAvg = ones(size(timeAvg));
    salFlagAvg = ones(size(timeAvg));
    oxyFlagAvg = ones(size(timeAvg));
    tempFlagAvg(isnan(tempAvg)) = 9;
    salFlagAvg(isnan(salAvg)) = 9;
    oxyFlagAvg(isnan(oxyAvg)) = 9;
    % Plot each year of data with various processing levels and flags
    switch plot_data
        case 'y'
        figure(1);clf; set(gcf,'position',[1 400 1920 900])
        subplot(3,1,1)
        plot(time,temp,'b.','markersize',12); hold on; 
        plot(timeL1,tempL1,'g.','markersize',8)
        plot(timeAvg,tempAvg,'k','linewidth',1.2)
        b = find(temp_flag == 4);
        plot(time(b),temp(b),'r.')
        set(gca,'ylim',[5 20])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Temperature (\circC)')
        legend('Raw','Processed','Hourly-averaged','Fail','Location','NorthWest','Box','off')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        subplot(3,1,2)
        plot(time,sal,'b.','markersize',12); hold on; 
        plot(timeL1,salL1,'g.','markersize',8)
        plot(timeAvg,salAvg,'k','linewidth',1.2)
        set(gca,'ylim',[20 35])
        b = find(sal_flag == 4);
        plot(time(b),sal(b),'r.')
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Salinity (psu)')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        subplot(3,1,3)
        plot(time,oxy,'b.','markersize',12); hold on; 
        plot(timeL1,oxyL1,'g.','markersize',8)
        plot(timeAvg,oxyAvg,'k','linewidth',1.2)
        set(gca,'ylim',[0 15])
        b = find(oxy_flag == 4);
        plot(time(b),oxy(b),'r.')
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Dissolved Oxygen')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        pause
        tt = ['~/Desktop/OCNMS/Raw_Data/',Ti,'_TSO.png']; 
        saveas(gcf,tt)
    end
    % (3) Save raw data, corrected data and flags to new structures
    eval([char(TL2i),'.time = timeL1;'])
    eval([char(TL2i),'.temp = tempL1;'])
    eval([char(TL2i),'.sal = salL1;'])
    eval([char(TL2i),'.oxy = oxyL1;'])
    eval([char(TL2i),'.timeAvg = timeAvg;'])
    eval([char(TL2i),'.tempAvg = tempAvg;'])
    eval([char(TL2i),'.salAvg = salAvg;'])
    eval([char(TL2i),'.oxyAvg = oxyAvg;'])
    eval([char(TL2i),'.tempFlagAvg = tempFlagAvg;'])
    eval([char(TL2i),'.salFlagAvg = salFlagAvg;'])
    eval([char(TL2i),'.oxyFlagAvg = oxyFlagAvg;'])
    eval([char(TL2i),'.timeRaw = time;'])
    eval([char(TL2i),'.tempRaw = temp;'])
    eval([char(TL2i),'.salRaw = sal;'])
    eval([char(TL2i),'.oxyRaw = oxy;'])
    eval([char(TL2i),'.tempFlag = temp_flag;'])
    eval([char(TL2i),'.salFlag = sal_flag;'])
    eval([char(TL2i),'.oxyFlag = oxy_flag;'])
clear Ti TL1i TL2i C IA temp cond sal oxy time timeAvg tempAvg tempFlagAvg salFlagAvg oxyFlagAvg condAvg salAvg oxyAvg timeL1 tempL1 condL1 salL1 oxyL1 fail C IA
end
clear T TL1 T_L0* T_L1* ll tempDum condDum salDum oxyDum timeDum timeOut dt dv flag subs
end

% CTP files
if any(matches(vars_to_check,'CTP'))
load '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CTP.mat'
T = whos('CTP_L0_C*','CTP_L0_T*'); ll = length(T);
TL1 = whos('CTP_L1*');
for i = 1:ll
    Ti = T(i).name; Ti
    TL1i = TL1(i).name; 
    TL2i = replace(TL1i,'L1','L2');
    eval([TL2i,' = struct;'])
    eval(['timeL1 = ',char(TL1i),'(:,1);'])
    eval(['tempL1 = ',char(TL1i),'(:,2);'])
    eval(['salL1 = ',char(TL1i),'(:,3);'])
    eval(['pressureL1 = ',char(TL1i),'(:,4);'])
    eval(['dum = ',char(Ti),';'])
    if ~isempty(dum)
        eval(['time = ',char(Ti),'(:,1);'])
        eval(['temp = ',char(Ti),'(:,2);'])
        eval(['sal = ',char(Ti),'(:,3);'])
        eval(['pressure = ',char(Ti),'(:,4);'])
        eval(['temp_flag = ',char(Ti),'(:,5);'])
    else
        time = timeL1;
        temp = NaN(length(time),1);
        sal = NaN(length(time),1);
        pressure = NaN(length(time),1);
        temp_flag = ones(length(time),1)*9;
    end
    % Bad temperature points as previously identified by Kathy Hough 
    % are flagged in Combine_OCNMS_Files.m, but salinity, oxygen
    % and pressure points are flagged here
    temp_int = interp1(timeL1,tempL1,time);
    fail = find(isnan(temp_int) & ~isnan(temp));
    temp_flag(fail) = 4; 
    
    sal_int = interp1(timeL1,salL1,time);
    fail = find(isnan(sal_int) & ~isnan(sal));
    sal_flag = ones(length(time),1);
    sal_flag(find(isnan(sal))) = 9;
    sal_flag(find(temp_flag == 4)) = 4;
    sal_flag(fail) = 4; 
    pressure_int = interp1(timeL1,pressureL1,time);
    fail = find(isnan(pressure_int) & ~isnan(pressure));
    pressure_flag = ones(length(time),1);
    pressure_flag(find(isnan(pressure))) = 9;
    pressure_flag(find(temp_flag == 4)) = 4;
    pressure_flag(fail) = 4;   
    % (1) Create sequential timebase and fill periods of no data with NaNs
    dt = 10/1440;
    timeOut = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
    tempL1 = FillData3(timeL1,tempL1,maxGap,timeOut);
    salL1 = FillData3(timeL1,salL1,maxGap,timeOut);
    pressureL1 = FillData3(timeL1,pressureL1,maxGap,timeOut);
    timeL1 = timeOut;
    % (2) Hourly average data
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    tempDum = accumarray(subs, tempL1, [], @nanmean);
    salDum = accumarray(subs, salL1, [], @nanmean);
    pressureDum = accumarray(subs, pressureL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    tempAvg = interp1(timeDum,tempDum,timeAvg);
    salAvg = interp1(timeDum,salDum,timeAvg);
    pressureAvg = interp1(timeDum,pressureDum,timeAvg);
    tempFlagAvg = ones(size(timeAvg));
    salFlagAvg = ones(size(timeAvg));
    pressureFlagAvg = ones(size(timeAvg));
    tempFlagAvg(isnan(tempAvg)) = 9;
    salFlagAvg(isnan(salAvg)) = 9;
    pressureFlagAvg(isnan(pressureAvg)) = 9;
    % Plot each year of data with various processing levels and flags
    switch plot_data
        case 'y'
        figure(1);clf; set(gcf,'position',[1 400 1920 900])
        subplot(3,1,1)
        plot(time,temp,'b.','markersize',12); hold on; 
        plot(timeL1,tempL1,'g.','markersize',8)
        plot(timeAvg,tempAvg,'k','linewidth',1.2)
        b = find(temp_flag == 4);
        plot(time(b),temp(b),'r.')
        set(gca,'ylim',[min([temp' tempL1])-1 max([temp' tempL1])+1])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Temperature (\circC)')
        legend('Raw','Processed','Hourly-averaged','Fail','Location','NorthWest','Box','off')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        subplot(3,1,2)
        plot(time,sal,'b.','markersize',12); hold on; 
        plot(timeL1,salL1,'g.','markersize',8)
        plot(timeAvg,salAvg,'k','linewidth',1.2)
        set(gca,'ylim',[min([sal' salL1])-1 max([sal' salL1])+1])
        b = find(sal_flag == 4);
        plot(time(b),sal(b),'r.')
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Salinity (psu)')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        subplot(3,1,3)
        plot(time,pressure,'b.','markersize',12); hold on; 
        plot(timeL1,pressureL1,'g.','markersize',8)
        plot(timeAvg,pressureAvg,'k','linewidth',1.2)
        set(gca,'ylim',[min([pressure' pressureL1])-1 max([pressure' pressureL1])+1])
        b = find(pressure_flag == 4);
        plot(time(b),pressure(b),'r.')
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Pressure')
        set(gca,'fontsize',14)
        set(gcf,'color','white')
        pause
        tt = ['~/Desktop/OCNMS/Raw_Data/',Ti,'_TSP.png']; 
        saveas(gcf,tt)
    end
    % (3) Save raw data, corrected data and flags to new structures
    eval([char(TL2i),'.time = timeL1;'])
    eval([char(TL2i),'.temp = tempL1;'])
    eval([char(TL2i),'.sal = salL1;'])
    eval([char(TL2i),'.pressure = pressureL1;'])
    eval([char(TL2i),'.timeAvg = timeAvg;'])
    eval([char(TL2i),'.tempAvg = tempAvg;'])
    eval([char(TL2i),'.salAvg = salAvg;'])
    eval([char(TL2i),'.pressureAvg = pressureAvg;'])
    eval([char(TL2i),'.tempFlagAvg = tempFlagAvg;'])
    eval([char(TL2i),'.salFlagAvg = salFlagAvg;'])
    eval([char(TL2i),'.pressureFlagAvg = pressureFlagAvg;'])
    eval([char(TL2i),'.timeRaw = time;'])
    eval([char(TL2i),'.tempRaw = temp;'])
    eval([char(TL2i),'.salRaw = sal;'])
    eval([char(TL2i),'.pressureRaw = pressure;'])
    eval([char(TL2i),'.tempFlag = temp_flag;'])
    eval([char(TL2i),'.salFlag = sal_flag;'])
    eval([char(TL2i),'.pressureFlag = pressure_flag;'])
clear Ti TL1i TL2i C IA temp cond sal pressure time timeAvg tempFlagAvg salFlagAvg pressureFlagAvg tempAvg condAvg salAvg pressureAvg timeL1 tempL1 condL1 salL1 pressureL1 fail C IA
end
clear T TL1 T_L0* T_L1* ll tempDum condDum salDum pressureDum timeDum timeOut dt dv flag subs
end

% CTPO files
if any(matches(vars_to_check,'CTPO'))
load '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CTPO.mat'
T = whos('CTPO_L0_C*','CTPO_L0_K*','CTPO_L0_M*','CTPO_L0_T*'); ll = length(T);
TL1 = whos('CTPO_L1*');
for i = 1:ll
    Ti = T(i).name; Ti
    alt = str2num(Ti(end-2:end));
    TL1i = TL1(i).name; 
    TL2i = replace(TL1i,'L1','L2');
    eval([TL2i,' = struct;'])
    eval(['timeL1 = ',char(TL1i),'(:,1);'])
    eval(['tempL1 = ',char(TL1i),'(:,2);'])
    eval(['salL1 = ',char(TL1i),'(:,3);'])
    eval(['oxyL1 = ',char(TL1i),'(:,4);'])
    eval(['pressureL1 = ',char(TL1i),'(:,5);'])
    eval(['dum = ',char(Ti),';'])
    if ~isempty(dum)
        eval(['time = ',char(Ti),'(:,1);'])
        eval(['temp = ',char(Ti),'(:,2);'])
        eval(['sal = ',char(Ti),'(:,3);'])
        eval(['oxy = ',char(Ti),'(:,4);'])
        eval(['pressure = ',char(Ti),'(:,5);'])
        eval(['temp_flag = ',char(Ti),'(:,6);'])
        pre2010 = find(timeL1 < time(1)); 
        if ~isempty(pre2010)
            timeO = time; clear time
            time = cat(1,timeL1(pre2010),timeO); 
            temp = cat(1,tempL1(pre2010),temp); 
            sal = cat(1,salL1(pre2010),sal);  
            oxy = cat(1,oxyL1(pre2010),oxy);
            pressure = cat(1,pressureL1(pre2010),pressure);
            temp_flag = cat(1,ones(length(pre2010),1),temp_flag);
        end
    else
        time = timeL1;
        temp = tempL1;
        sal = salL1;
        oxy = oxyL1;
        pressure = pressureL1;
        temp_flag = ones(length(time),1);
    end
    % Bad temperature points as previously identified by Kathy Hough 
    % are flagged in Combine_OCNMS_Files.m, but salinity, oxygen
    % and pressure points are flagged here
    temp_int = interp1(timeL1,tempL1,time);
    fail = find(isnan(temp_int) & ~isnan(temp));
    temp_flag(fail) = 4;     
    sal_int = interp1(timeL1,salL1,time);
    fail = find(isnan(sal_int) & ~isnan(sal));
    sal_flag = ones(length(time),1);
    sal_flag(find(isnan(sal))) = 9;
    sal_flag(find(temp_flag == 4)) = 4;
    sal_flag(fail) = 4; 
    oxy_int = interp1(timeL1,oxyL1,time);
    fail = find(isnan(oxy_int) & ~isnan(oxy));
    oxy_flag = ones(length(time),1);
    oxy_flag(find(isnan(oxy))) = 9;
    oxy_flag(find(temp_flag == 4)) = 4;
    % Propagate bad salinity points to oxygen - suggested by Chris Wingard,
    % but may not be needed for OCNMS data, and oxygen does not appear to
    % be impacted by bad salinity points, so commented this out
    %oxy_flag(find(sal_flag == 4)) = 4;
    oxy_flag(fail) = 4;   
    bad = find(oxy < 0); oxy_flag(bad) = 4; 
    bad = find(oxyL1 < 0); oxyL1(bad) = NaN; 
    pressure_int = interp1(timeL1,pressureL1,time);
    fail = find(isnan(pressure_int) & ~isnan(pressure));
    pressure_flag = ones(length(time),1);
    pressure_flag(find(isnan(pressure))) = 9;
    pressure_flag(find(temp_flag == 4)) = 4;
    pressure_flag(fail) = 4;  
    bad = find(pressure < 0 & time < datenum(2010,1,1)); 
    pressure_flag(bad) = 4; pressureL1(bad) = NaN; 
    
    % (1) Apply a moving median outlier detection with window
    % length WL and detection threshold factor xMAD (default is 3)
    if apply_medfilt_outliers == 'y'
    yy = 2001:2009;
    for j = 1:length(yy)
        jj = find(time >= datenum(yy(j),1,1) & time <= datenum(yy(j)+1,1,1));
        if ~isempty(jj)
        dt = nanmean(diff(time(jj)));   % time increment in days
        WL = 1.5/dt;                    % 36 hour window length 
        xMAD = 5;                       % detection threshold factor (multiples of MAD)
        if temp_outliers == 'y'
            TF = isoutlier(temp(jj),'movmedian',WL,'threshold',5); bad = find(TF == 1);
            OL = find(TF == 1);
            temp_flag(jj(OL)) = 4; tempL1(jj(OL)) = NaN;
        end
        if sal_outliers == 'y'
            TF = isoutlier(sal(jj),'movmedian',WL,'threshold',5); bad = find(TF == 1);
            OL = find(TF == 1);
            sal_flag(jj(OL)) = 4; salL1(jj(OL)) = NaN;
            oxy_flag(jj(OL)) = 4; oxyL1(jj(OL)) = NaN;
        end
        if oxy_outliers == 'y'
            TF = isoutlier(oxy(jj),'movmedian',WL,'threshold',5); bad = find(TF == 1);
            OL = find(TF == 1);
            oxy_flag(jj(OL)) = 4; oxyL1(jj(OL)) = NaN;
        end
        if pressure_outliers == 'y'
            TF = isoutlier(pressure(jj),'movmedian',WL,'threshold',5); bad = find(TF == 1);
            OL = find(TF == 1);
            pressure_flag(jj(OL)) = 4; pressureL1(jj(OL)) = NaN;
        end
        end
    end
    end
    
    % Flag/remove bad points as specified by Simone Alin in email from 2/6/2024
    % CA42 on 4/30/2009 at 2:40, there was an implausibly low O2 value, preceded by a high likely also bad value
    % same issue at CA42 for 6/11/2006 5:50 (references hourly values - 2009 value is removed by oxy_outliers)
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    oxyDum = accumarray(subs, oxyL1, [], @nanmean);
    salDum = accumarray(subs, salL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    oxyAvg = interp1(timeDum,oxyDum,timeAvg);
    salAvg = interp1(timeDum,salDum,timeAvg);
    oxyFlagAvg = ones(size(timeAvg));
    tempFlagAvg = ones(size(timeAvg));
    salFlagAvg = ones(size(timeAvg));
    pressureFlagAvg = ones(size(timeAvg));
    if contains(Ti,'CA042')
        ind = find(time >= datenum(2006,6,9) & time <= datenum(2006,6,15));
        bad = find(oxy(ind) < 2 | oxy(ind) > 6);
        oxy_flag(ind(bad)) = 4; oxyL1(ind(bad)) = NaN;
        ind = find(timeAvg >= datenum(2006,6,9) & timeAvg <= datenum(2006,6,15));
        bad = find(oxyAvg(ind) < 2 | oxyAvg(ind) > 6);
        oxyFlagAvg(ind(bad)) = 9; 
    end
    if contains(Ti,'MB042')
        ind = find(time >= datenum(2021,9,28,8,20,0) & time <= datenum(2021,10,3,18,0,0)); 
        oxy_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2021,9,28,8,20,0) & timeL1 <= datenum(2021,10,3,18,0,0));
        oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2021,9,28,8,20,0) & timeAvg <= datenum(2021,10,3,18,0,0));
        oxyFlagAvg(ind) = 9; 
    end
    % Flag/remove noisy points in 2001-2009 as Kathy did in later years
    if contains(Ti,'CE015')
        ind = find(time >= datenum(2006,8,9) & time <= datenum(2006,8,12,12,0,0));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2006,8,9) & timeAvg <= datenum(2006,8,12,12,0,0));
        oxyFlagAvg(ind) = 9; 
        ind = find(time >= datenum(2006,9,10) & time <= datenum(2006,9,13));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2006,9,10) & timeAvg <= datenum(2006,9,13));
        oxyFlagAvg(ind) = 9; 
        ind = find(time >= datenum(2006,9,17) & time <= datenum(2006,9,18));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2006,9,17) & timeAvg <= datenum(2006,9,18));
        oxyFlagAvg(ind) = 9; 
        ind = find(time >= datenum(2006,9,23) & time <= datenum(2006,9,24));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2006,9,23) & timeAvg <= datenum(2006,9,24));
        oxyFlagAvg(ind) = 9; 
        ind = find(time >= datenum(2006,9,27,23,0,0) & time < datenum(2006,9,28,4,0,0));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2006,9,27,23,0,0) & timeAvg <= datenum(2006,9,28,4,0,0));
        oxyFlagAvg(ind) = 9; 
        ind = find(time >= datenum(2009,9,27,12,0,0) & time < datenum(2010,1,1));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2009,9,27,12,0,0) & timeAvg <= datenum(2010,1,1));
        oxyFlagAvg(ind) = 9; 
        ind = find(time >= datenum(2024,1,1));
        sal_flag(ind) = 4; 
        ind = find(time >= datenum(2024,8,13,14,0,0));
        oxy_flag(ind) = 4;
    end
    if contains(Ti,'CE042')
        ind = find(time >= datenum(2007,9,19) & time <= datenum(2008,1,1));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2007,9,19) & timeAvg <= datenum(2008,1,1));
        oxyFlagAvg(ind) = 9; 
        ind = find(time >= datenum(2007,9,30) & time <= datenum(2008,1,1));
        temp_flag(ind) = 4; tempL1(ind) = NaN;
        sal_flag(ind) = 4; salL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2007,9,30) & timeAvg <= datenum(2008,1,1));
        tempFlagAvg(ind) = 9; salFlagAvg(ind) = 9;
        ind = find(time >= datenum(2007,9,11) & time <= datenum(2008,1,1));
        pressure_flag(ind) = 4; pressureL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2007,9,11) & timeAvg <= datenum(2008,1,1));
        pressureFlagAvg(ind) = 4;
        ind = find(time >= datenum(2009,7,6,12,0,0) & time <= datenum(2009,7,8));
        oxy_flag(ind) = 4; oxyL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2009,7,6,12,0,0) & timeAvg <= datenum(2009,7,8));
        oxyFlagAvg(ind) = 4;
        % For years with several periods with noisy oxygen data as Kathy removed manually, 
        % isolate using breaks in the flags for below zero points since noisy periods have
        % many points below zero
        ind = find(time >= datenum(2008,1,1) & time < datenum(2009,1,1));
        below_zero = find(oxy(ind) < 0); 
        breaks = find(ind(below_zero(2:end)) - ind(below_zero(1:end-1)) > 100);
        st = breaks(2:end)+1; en = [breaks(3:end); length(below_zero)];
        for oxy_loop = 1:length(st)
            indind = ind(below_zero(st(oxy_loop)):1:below_zero(en(oxy_loop)));
            oxy_flag(indind) = 4; oxyL1(indind) = NaN;
        end
    end 
    if contains(Ti,'CE065')
        ind = find(time >= datenum(2007,1,1) & time < datenum(2008,1,1));
        below_zero = find(oxy(ind) < 0); 
        breaks = find(ind(below_zero(2:end)) - ind(below_zero(1:end-1)) > 100);
        st = breaks(2:end)+1; en = [breaks(3:end); length(below_zero)];
        for oxy_loop = 1:length(st)
            indind = ind(below_zero(st(oxy_loop)):1:below_zero(en(oxy_loop)));
            oxy_flag(indind) = 4; oxyL1(indind) = NaN;
        end
    end
    if contains(Ti,'KL027')
        ind = find(time >= datenum(2012,8,30,23,0,0) & time <= datenum(2012,8,31,8,0,0));
        oxy_flag(ind) = 4; 
        ind = find(timeAvg >= datenum(2012,8,30,23,0,0) & timeAvg <= datenum(2012,8,31,8,0,0));
        oxyFlagAvg(ind) = 4; 
        ind = find(time >= datenum(2019,5,28,12,0,0) & time <= datenum(2019,5,29,15,0,0));
        oxy_flag(ind) = 4;
        ind = find(timeAvg >= datenum(2019,5,28,12,0,0) & timeAvg <= datenum(2019,5,29,15,0,0));
        oxyFlagAvg(ind) = 4;
    end
    if contains(Ti,'TH042')
        ind = find(time >= datenum(2013,10,18,21,0,0) & time <= datenum(2013,10,19,21,0,0));
        oxy_flag(ind) = 4; 
        ind = find(timeL1 >= datenum(2013,10,18,21,0,0) & timeL1 <= datenum(2013,10,19,21,0,0));
        oxyL1(ind) = NaN; 
        ind = find(timeAvg >= datenum(2013,10,18,21,0,0) & timeAvg <= datenum(2013,10,19,21,0,0));
        oxyFlagAvg(ind) = 4; 
        ind = find(time >= datenum(2013,10,14) & time <= datenum(2014,1,1));
        pressure_flag(ind) = 4;
        ind = find(timeL1 >= datenum(2013,10,14) & timeL1 <= datenum(2014,1,1));
        pressureL1(ind) = NaN;
        ind = find(timeAvg >= datenum(2013,10,14) & timeAvg <= datenum(2014,1,1));
        pressureFlagAvg(ind) = 4;
        ind = find(time > datenum(2012,1,1) & time < datenum(2013,1,1) & sal < 30);
        sal_flag(ind) = 4; 
        ind = find(timeL1 > datenum(2012,1,1) & timeL1 < datenum(2013,1,1) & salL1 < 30);
        salL1(ind) = NaN;
        ind = find(timeAvg > datenum(2012,1,1) & timeAvg < datenum(2013,1,1) & salAvg < 30);
        salFlagAvg(ind) = 4; 
    end
    
    % (2) Create sequential timebase and fill periods of no data with NaNs
    dt = 10/1440;
    timeOut = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
    dum = FillData3(timeL1,tempL1,maxGap,timeOut); tempL1 = dum;
    dum = FillData3(timeL1,salL1,maxGap,timeOut); salL1 = dum;
    dum = FillData3(timeL1,oxyL1,maxGap,timeOut); oxyL1 = dum;
    dum = FillData3(timeL1,pressureL1,maxGap,timeOut); pressureL1 = dum;
    timeL1 = timeOut;
    clear dum timeOut
    
    % (2) Hourly average data
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    tempDum = accumarray(subs, tempL1, [], @nanmean);
    salDum = accumarray(subs, salL1, [], @nanmean);
    oxyDum = accumarray(subs, oxyL1, [], @nanmean);
    pressureDum = accumarray(subs, pressureL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    tempAvg = interp1(timeDum,tempDum,timeAvg);
    salAvg = interp1(timeDum,salDum,timeAvg);
    oxyAvg = interp1(timeDum,oxyDum,timeAvg);
    pressureAvg = interp1(timeDum,pressureDum,timeAvg);
    tempFlagAvg(isnan(tempAvg) & tempFlagAvg ~= 4) = 9;
    salFlagAvg(isnan(salAvg) & salFlagAvg ~= 4) = 9;
    oxyFlagAvg(isnan(oxyAvg) & oxyFlagAvg ~= 4) = 9;
    pressureFlagAvg(isnan(pressureAvg) & pressureFlagAvg ~= 4) = 9;
    
    % Plot each year of data with various processing levels and flags
    switch plot_data
        case 'y'
        figure(1);clf; set(gcf,'position',[1 400 1920 900])
        subplot(4,1,1)
        plot(time,temp,'b.','markersize',12); hold on; 
        plot(timeL1,tempL1,'g.','markersize',8)
        plot(timeAvg,tempAvg,'k','linewidth',1.2)
        b = find(temp_flag == 4);
        plot(time(b),temp(b),'r.')
        %set(gca,'ylim',[min([temp' tempL1])-1 max([temp' tempL1])+1])
        set(gca,'ylim',[5 20])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Temperature (\circC)')
        legend('Raw','Processed','Hourly-averaged','Fail','Location','NorthWest','Box','off')
        set(gca,'fontsize',14)
        subplot(4,1,2)
        plot(time,sal,'b.','markersize',12); hold on; 
        plot(timeL1,salL1,'g.','markersize',8)
        plot(timeAvg,salAvg,'k','linewidth',1.2)
        b = find(sal_flag == 4);
        plot(time(b),sal(b),'r.')
        %set(gca,'ylim',[min([sal' salL1])-1 max([sal' salL1])+1])
        set(gca,'ylim',[25 35])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Salinity (psu)')
        set(gca,'fontsize',14)
        subplot(4,1,3)
        plot(time,oxy,'b.','markersize',12); hold on; 
        plot(timeL1,oxyL1,'g.','markersize',8)
        plot(timeAvg,oxyAvg,'k','linewidth',1.2)
        b = find(oxy_flag == 4);
        plot(time(b),oxy(b),'r.')
        %set(gca,'ylim',[min([oxy' oxyL1])-1 max([oxy' oxyL1])+1])
        set(gca,'ylim',[0 15])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Dissolved Oxygen')
        set(gca,'fontsize',14)
        subplot(4,1,4)
        plot(time,pressure,'b.','markersize',12); hold on; 
        plot(timeL1,pressureL1,'g.','markersize',8)
        plot(timeAvg,pressureAvg,'k','linewidth',1.2)
        b = find(pressure_flag == 4);
        plot(time(b),pressure(b),'r.')
        %set(gca,'ylim',[min([pressure' pressureL1])-1 max([pressure' pressureL1])+1])
        set(gca,'ylim',[alt-5 alt+5])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Pressure')
        set(gcf,'color','white'); set(gca,'fontsize',14)
        tt = ['~/Desktop/OCNMS/Raw_Data/',Ti,'_TSOP.png']; 
        saveas(gcf,tt)
    end
    % (3) Save raw data, corrected data and flags to new structures
    eval([char(TL2i),'.time = timeL1;'])
    eval([char(TL2i),'.temp = tempL1;'])
    eval([char(TL2i),'.sal = salL1;'])
    eval([char(TL2i),'.oxy = oxyL1;'])
    eval([char(TL2i),'.pressure = pressureL1;'])
    eval([char(TL2i),'.timeAvg = timeAvg;'])
    eval([char(TL2i),'.tempAvg = tempAvg;'])
    eval([char(TL2i),'.salAvg = salAvg;'])
    eval([char(TL2i),'.oxyAvg = oxyAvg;'])
    eval([char(TL2i),'.pressureAvg = pressureAvg;'])
    eval([char(TL2i),'.tempFlagAvg = tempFlagAvg;'])
    eval([char(TL2i),'.salFlagAvg = salFlagAvg;'])
    eval([char(TL2i),'.oxyFlagAvg = oxyFlagAvg;'])
    eval([char(TL2i),'.pressureFlagAvg = pressureFlagAvg;'])
    eval([char(TL2i),'.timeRaw = time;'])
    eval([char(TL2i),'.tempRaw = temp;'])
    eval([char(TL2i),'.salRaw = sal;'])
    eval([char(TL2i),'.oxyRaw = oxy;'])
    eval([char(TL2i),'.pressureRaw = pressure;'])
    eval([char(TL2i),'.tempFlag = temp_flag;'])
    eval([char(TL2i),'.salFlag = sal_flag;'])
    eval([char(TL2i),'.oxyFlag = oxy_flag;'])
    eval([char(TL2i),'.pressureFlag = pressure_flag;'])
clear Ti TL1i TL2i C IA temp cond sal oxy pressure time tempFlagAvg salFlagAvg oxyFlagAvg pressureFlagAvg timeAvg tempAvg condAvg salAvg oxyAvg pressureAvg timeL1 tempL1 condL1 salL1 oxyL1 pressureL1 fail C IA
end
clear T TL1 T_L0* T_L1* ll tempDum condDum salDum oxyDum pressureDum timeDum timeOut dt dv flag subs
end

% VT files - nvel, evel are the averaged velocities (AVN, AVE)
% nveli, eveli are the instantaneous velocities (VN, VE)
if any(matches(vars_to_check,'VT'))
if include_vel == 'y'
load '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_VT.mat'
T = whos('VT_L0_C*','VT_L0_K*','VT_L0_M*','VT_L0_T*'); ll = length(T);
TL1 = whos('VT_L1*');
for i = 1:ll
    Ti = T(i).name; Ti
    TL1i = TL1(i).name; 
    TL2i = replace(TL1i,'L1','L2');
    eval([TL2i,' = struct;'])
    eval(['timeL1 = ',char(TL1i),'(:,1);'])
    eval(['nvelL1 = ',char(TL1i),'(:,2);'])
    eval(['evelL1 = ',char(TL1i),'(:,3);'])
    eval(['spdL1 = ',char(TL1i),'(:,4);'])
    eval(['dirL1 = ',char(TL1i),'(:,5);'])
    eval(['nveliL1 = ',char(TL1i),'(:,6);'])
    eval(['eveliL1 = ',char(TL1i),'(:,7);'])
    eval(['dum = ',char(Ti),';'])
    if ~isempty(dum)
        eval(['time = ',char(Ti),'(:,1);'])
        eval(['nvel = ',char(Ti),'(:,2);'])
        eval(['evel = ',char(Ti),'(:,3);'])
        eval(['spd = ',char(Ti),'(:,4);'])
        eval(['dir = ',char(Ti),'(:,5);'])
        eval(['nveli = ',char(Ti),'(:,6);'])
        eval(['eveli = ',char(Ti),'(:,7);'])
        eval(['vel_flag = ',char(Ti),'(:,8);'])
    else
        time = timeL1;
        nvel = NaN(length(time),1);
        evel = NaN(length(time),1);
        spd = NaN(length(time),1);
        dir = NaN(length(time),1);
        nveli = NaN(length(time),1);
        eveli = NaN(length(time),1);
        vel_flag = ones(length(time),1)*9;
    end
    % Bad velocity points as previously identified by Kathy Hough 
    % are flagged in Combine_OCNMS_Files.m, but other variables are flagged here
    evel_int = interp1(timeL1,evelL1,time);
    fail = find(isnan(evel_int) & ~isnan(evel));
    evel_flag = ones(length(time),1);
    evel_flag(find(isnan(evel))) = 9;
    evel_flag(find(vel_flag == 4)) = 4;
    evel_flag(fail) = 4;   
    nvel_int = interp1(timeL1,nvelL1,time);
    fail = find(isnan(nvel_int) & ~isnan(nvel));
    nvel_flag = ones(length(time),1);
    nvel_flag(find(isnan(nvel))) = 9;
    nvel_flag(find(vel_flag == 4)) = 4;
    nvel_flag(fail) = 4;   
    spd_int = interp1(timeL1,spdL1,time);
    fail = find(isnan(spd_int) & ~isnan(spd));
    spd_flag = ones(length(time),1);
    spd_flag(find(isnan(spd))) = 9;
    spd_flag(find(vel_flag == 4)) = 4;
    spd_flag(fail) = 4;   
    dir_int = interp1(timeL1,dirL1,time);
    fail = find(isnan(dir_int) & ~isnan(dir));
    dir_flag = ones(length(time),1);
    dir_flag(find(isnan(dir))) = 9;
    dir_flag(find(vel_flag == 4)) = 4;
    dir_flag(fail) = 4;   
    % (1) Create sequential timebase and fill periods of no data with NaNs
    dt = 10/1440;
    timeOut = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
    nvelL1 = FillData3(timeL1,nvelL1,maxGap,timeOut);
    evelL1 = FillData3(timeL1,evelL1,maxGap,timeOut);
    spdL1 = FillData3(timeL1,spdL1,maxGap,timeOut);
    dirL1 = FillData3(timeL1,dirL1,maxGap,timeOut);
    nveliL1 = FillData3(timeL1,nveliL1,maxGap,timeOut);
    eveliL1 = FillData3(timeL1,eveliL1,maxGap,timeOut);
    timeL1 = timeOut;
    % (1b) Magnetic declination correction is applied in TrimCM for a central
    % location at all the mooring locations, when the variation between the
    % sites is 0.25 degrees (from CE042 to MB042) or less
    if correct_mag_dec == 'y'
        % First remove the stock value used for all mooring sites
        %compass_corr = -15.88; % Value used in 2021
        compass_corr = -magnetic_declination('OCNMS_midway','igrf',timeL1);
        good = find(~isnan(compass_corr));
        dirL1(good) = dirL1(good) + compass_corr(good);
        dirL1(good) = mod(dirL1(good),360);
        % Now apply the corrected value for each mooring site
        compass_corr = magnetic_declination(Ti(7:11),'igrf',timeL1);
        good = find(~isnan(compass_corr));
        dirL1(good) = dirL1(good) + compass_corr(good);
        dirL1(good) = mod(dirL1(good),360);
        evelL1(good) = spdL1(good).* sin(dirL1(good) * pi/180);
        nvelL1(good) = spdL1(good).* cos(dirL1(good) * pi/180);
    end
    % (2) Hourly average data
    dv = datevec(timeL1);
    [~, ~, subs] = unique(dv(:,1:4),'rows');
    nvelDum = accumarray(subs, nvelL1, [], @nanmean);
    evelDum = accumarray(subs, evelL1, [], @nanmean);
    spdDum = accumarray(subs, spdL1, [], @nanmean);
    dirDum = accumarray(subs, dirL1, [], @nanmean);
    nveliDum = accumarray(subs, nveliL1, [], @nanmean);
    eveliDum = accumarray(subs, eveliL1, [], @nanmean);
    timeDum = accumarray(subs, timeL1, [], @nanmean);    
    timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
    nvelAvg = interp1(timeDum,nvelDum,timeAvg);
    evelAvg = interp1(timeDum,evelDum,timeAvg);
    spdAvg = interp1(timeDum,spdDum,timeAvg);
    dirAvg = interp1(timeDum,dirDum,timeAvg);
    nveliAvg = interp1(timeDum,nveliDum,timeAvg);
    eveliAvg = interp1(timeDum,eveliDum,timeAvg);
    nvelFlagAvg = ones(size(timeAvg)); 
    evelFlagAvg = ones(size(timeAvg)); 
    nvelFlagAvg(isnan(nvelAvg)) = 9;
    evelFlagAvg(isnan(evelAvg)) = 9;
    % Plot each year of data with various processing levels and flags
    switch plot_data
        case 'y'
        figure(i);clf; set(gcf,'position',[1 400 1920 900])
        subplot(4,1,1)
        plot(time,nvel,'b.','markersize',12); hold on; 
        plot(timeL1,nvelL1,'g.','markersize',8)
        plot(timeAvg,nvelAvg,'k','linewidth',1.2)
        b = find(nvel_flag == 4);
        plot(time(b),nvel(b),'r.')
        set(gca,'ylim',[-200 200])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Northward Velocity (cm/s)')
        legend('Raw','Processed','Hourly-averaged','Fail','Location','NorthWest','Box','off')
        set(gca,'fontsize',14)
        subplot(4,1,2)
        plot(time,evel,'b.','markersize',12); hold on; 
        plot(timeL1,evelL1,'g.','markersize',8)
        plot(timeAvg,evelAvg,'k','linewidth',1.2)
        b = find(evel_flag == 4);
        plot(time(b),evel(b),'r.')
        set(gca,'ylim',[-200 200])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Eastward Velocity (cm/s)')
        set(gca,'fontsize',14)
        subplot(4,1,3)
        plot(time,spd,'b.','markersize',12); hold on; 
        plot(timeL1,spdL1,'g.','markersize',8)
        plot(timeAvg,spdAvg,'k','linewidth',1.2)
        b = find(spd_flag == 4);
        plot(time(b),spd(b),'r.')
        set(gca,'ylim',[0 200])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Speed (cm/s)')
        set(gca,'fontsize',14)
        subplot(4,1,4)
        plot(time,dir,'b.','markersize',12); hold on; 
        plot(timeL1,dirL1,'g.','markersize',8)
        plot(timeAvg,dirAvg,'k','linewidth',1.2)
        b = find(dir_flag == 4);
        plot(time(b),dir(b),'r.')
        set(gca,'ylim',[0 360])
        set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
        datetick('x','yyyy','keeplimits'); 
        title(Ti,'fontsize',14,'Interpreter','None')
        ylabel('Direction')
        set(gcf,'color','white'); set(gca,'fontsize',14)
        tt = ['~/Desktop/OCNMS/Raw_Data/',Ti,'_VT.png']; 
        saveas(gcf,tt)
    end
    % (3) Save raw data, corrected data and flags to new structures
    eval([char(TL2i),'.time = timeL1;'])
    eval([char(TL2i),'.nVel = nvelL1;'])
    eval([char(TL2i),'.eVel = evelL1;'])
    eval([char(TL2i),'.spd = spdL1;'])
    eval([char(TL2i),'.dir = dirL1;'])
    eval([char(TL2i),'.timeAvg = timeAvg;'])
    eval([char(TL2i),'.nVelAvg = nvelAvg;'])
    eval([char(TL2i),'.eVelAvg = evelAvg;'])
    eval([char(TL2i),'.nVelFlagAvg = nvelFlagAvg;'])
    eval([char(TL2i),'.eVelFlagAvg = evelFlagAvg;'])
    eval([char(TL2i),'.spdAvg = spdAvg;'])
    eval([char(TL2i),'.dirAvg = dirAvg;'])
    eval([char(TL2i),'.timeRaw = time;'])
    eval([char(TL2i),'.nVelRaw = nvel;'])
    eval([char(TL2i),'.eVelRaw = evel;'])
    eval([char(TL2i),'.spdRaw = spd;'])
    eval([char(TL2i),'.dirRaw = dir;'])
    eval([char(TL2i),'.nVelFlag = nvel_flag;'])
    eval([char(TL2i),'.eVelFlag = evel_flag;'])
    eval([char(TL2i),'.spdFlag = spd_flag;'])
    eval([char(TL2i),'.dirFlag = dir_flag;'])
clear Ti TL1i TL2i C IA nvel evel spd dir time timeAvg nvelFlagAvg evelFlagAvg nvelAvg evelAvg spdAvg dirAvg timeL1 nvelL1 evelL1 spdL1 dirL1 fail C IA
end
clear T TL1 T_L0* T_L1* ll nvelDum evelDum spdDum dirDum timeDum timeOut dt dv flag subs
end
end
clear temp_flag temp_int TF timeO WL xMAD flag_in_place i j jj OL oxy_flag oxy_int pre2010
clear pressure_flag pressure_int sal_flag sal_int stuck stuck_thresh bad alt

save('OCNMS_L2_ALL.mat','*L2*')

else

load('OCNMS_L2_ALL.mat')    
    
end

% After all quality checks are performed and new L2 structures are saved
% for each instrument at each site, loop through sites to prioritize data
% from SBE instruments

if post_check == 'y'
var_names = who;
% Common timebase for all variables that matches the one used above
dt = 10/1440;
time = datenum(years(1),1,1):dt:datenum(years(end)+1,1,1);
timeAvg = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
for ii = 1:length(sites_to_check)
    i = find(contains(site_names,sites_to_check(ii)));
        if contains(site_names{i},'015')
            alt = ['001';'005';'010';'015']; 
        elseif contains(site_names{i},'042')
            alt = ['001';'010';'020';'030';'035';'038';'042']; 
        elseif contains(site_names{i},'027')
            alt = ['001';'010';'015';'020';'023';'027']; 
        elseif contains(site_names{i},'050')
            alt = ['001';'010';'020';'030';'040';'050']; 
        elseif contains(site_names{i},'065')
            alt = ['001';'010';'020';'030';'040';'050';'060';'065'];
        elseif contains(site_names{i},'100')
            alt = ['001';'010';'020';'030';'040';'050';'060';'070';'080';'090';'100'];
        end
    colors = cmocean('phase',length(alt)+1); colors = colors(1:end-1,:);
    site_var = find(contains(var_names,site_names{i}));
    var_names(site_var)
    p1 = find(contains(var_names(site_var),'CTPO'));
    if ~isempty(p1)
        eval(['S1 = CTPO_L2_',site_names{i},';'])
    end
    p2 = find(contains(var_names(site_var),'CTO_'));
    if ~isempty(p2)
        eval(['S2 = CTO_L2_',site_names{i},';'])
    end
    p3 = find(contains(var_names(site_var),'CTP_'));
    if ~isempty(p3)
        eval(['S3 = CTP_L2_',site_names{i},';'])
    end
    p4 = find(contains(var_names(site_var),'CT_'));
    if ~isempty(p4)
        if contains(site_names{i},'042')
            eval(['S4_1 = CT_L2_',site_names{i},'_001;'])
            eval(['S4_2 = CT_L2_',site_names{i},'_038;'])
        elseif contains(site_names{i},'027')
            eval(['S4_1 = CT_L2_',site_names{i},'_001;'])
            eval(['S4_2 = CT_L2_',site_names{i},'_023;'])
        elseif contains(site_names{i},'CE015')
            eval(['S4_2 = CT_L2_',site_names{i},'_011;'])
        elseif contains(site_names{i},'KL015')
            eval(['S4_1 = CT_L2_',site_names{i},'_001;'])
            eval(['S4_2 = CT_L2_',site_names{i},'_011;'])
        end
    end
    p5 = find(contains(var_names(site_var),'T2_'));
    if ~isempty(p5)
        eval(['S5 = T2_L2_',site_names{i},';'])
    end
    p6 = find(contains(var_names(site_var),'T_'));
    if ~isempty(p6)
        if contains(site_names{i},'042')
        for j = 1:length(alt)-1
            if j == 6
                eval(['S6_',num2str(j),' = T_L2_',site_names{i},'_',alt(j+1,:),';'])
            else
                eval(['S6_',num2str(j),' = T_L2_',site_names{i},'_',alt(j,:),';'])
            end
        end
        elseif contains(site_names{i},'027')
        for j = 1:length(alt)-1
            if j == 5
                eval(['S6_',num2str(j),' = T_L2_',site_names{i},'_',alt(j+1,:),';'])
            else
                eval(['S6_',num2str(j),' = T_L2_',site_names{i},'_',alt(j,:),';'])
            end
        end
        else
        for j = 1:length(alt)
                eval(['S6_',num2str(j),' = T_L2_',site_names{i},'_',alt(j,:),';'])
        end
        end
    end
    p7 = find(contains(var_names(site_var),'VT_'));
    if ~isempty(p7)
        if (contains(site_names{i},'MB042') | contains(site_names{i},'TH042') | contains(site_names{i},'CE042'))
            for j = 1:length(alt)
                if j == 1 | j == 6
                    eval(['S7_',num2str(j),' = VT_L2_',site_names{i},'_',alt(j,:),';'])
                end
            end
        else
            eval(['S7 = VT_L2_',site_names{i},'_038;'])
        end
    end
    switch site_names{i}
        case 'MB015'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            MB015.tempDepth = ll(end:-1:1);
            MB015.pressureDepth = ll(1);
            MB015.time = time;
            MB015.temp = NaN(length(alt),length(time));
            MB015.temp(4,:) = combine_ts(S5.temp,S6_1.temp);
            MB015.temp(3,:) = S6_2.temp;
            MB015.temp(2,:) = S6_3.temp;
            MB015.temp(1,:) = S6_4.temp;
            MB015.pressure = NaN(1,length(time));
            MB015.pressure = S1.pressure;

            MB015.timeAvg = timeAvg;
            MB015.tempAvg = NaN(length(alt),length(timeAvg));
            MB015.tempAvg(4,:) = combine_ts(S5.tempAvg,S6_1.tempAvg);
            MB015.tempAvg(3,:) = S6_2.tempAvg;
            MB015.tempAvg(2,:) = S6_3.tempAvg;
            MB015.tempAvg(1,:) = S6_4.tempAvg;
            MB015.tempFlagAvg = NaN(length(alt),length(timeAvg));
            MB015.tempFlagAvg(4,:) = combine_ts(S5.tempFlagAvg,S6_1.tempFlagAvg);
            MB015.tempFlagAvg(3,:) = S6_2.tempFlagAvg;
            MB015.tempFlagAvg(2,:) = S6_3.tempFlagAvg;
            MB015.tempFlagAvg(1,:) = S6_4.tempFlagAvg;
            MB015.pressureAvg = NaN(1,length(timeAvg));
            MB015.pressureAvg = S1.pressureAvg;
            MB015.pressureFlagAvg = NaN(1,length(timeAvg));
            MB015.pressureFlagAvg = S1.pressureFlagAvg;

            [MB015.tempRaw{4},MB015.tempTimeRaw{4}] = combine_ts(S5.tempRaw,S6_1.tempRaw,...
                S5.timeRaw,S6_1.timeRaw);
            MB015.tempTimeRaw{3} = S6_2.timeRaw; MB015.tempRaw{3} = S6_2.tempRaw;
            MB015.tempTimeRaw{2} = S6_3.timeRaw; MB015.tempRaw{2} = S6_3.tempRaw;
            MB015.tempTimeRaw{1} = S6_4.timeRaw; MB015.tempRaw{1} = S6_4.tempRaw;
            MB015.pressureTimeRaw = S1.timeRaw; MB015.pressureRaw = S1.pressureRaw;
            MB015.tempFlag{4} = combine_ts(S5.tempFlag,S6_1.tempFlag,...
                S5.timeRaw,S6_1.timeRaw);
            MB015.tempFlag{3} = S6_2.tempFlag;
            MB015.tempFlag{2} = S6_3.tempFlag;
            MB015.tempFlag{1} = S6_4.tempFlag;
            MB015.pressureFlag = S1.pressureFlag;
        case 'MB042'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            MB042.tempDepth = ll(end:-1:1);
            MB042.salDepth = [ll(end-1); ll(1)];
            MB042.oxyDepth = ll(1);
            MB042.pressureDepth = [ll(end-1); ll(1)];
            MB042.velDepth = [ll(end-1); ll(1)];
            MB042.time = time;
            MB042.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S4_1.temp);
            MB042.temp(7,:) = combine_ts(tempT,S6_1.temp);
            MB042.temp(6,:) = S6_2.temp;
            MB042.temp(5,:) = S6_3.temp;
            MB042.temp(4,:) = S6_4.temp;
            MB042.temp(3,:) = S6_5.temp;
            MB042.temp(2,:) = S4_2.temp;
            MB042.temp(1,:) = S6_6.temp;
            MB042.sal = NaN(2,length(time));
            MB042.sal(2,:) = combine_ts(S1.sal,S4_1.sal);
            MB042.sal(1,:) = S4_2.sal;
            MB042.oxy = NaN(1,length(time));
            MB042.oxy = S1.oxy;
            MB042.pressure = NaN(2,length(time));
            MB042.pressure(2,:) = S1.pressure;
            MB042.velNorth = NaN(2,length(time));
            MB042.velNorth(2,:) = S7_1.nVel;
            MB042.velNorth(1,:) = S7_6.nVel;
            MB042.velEast = NaN(2,length(time));
            MB042.velEast(2,:) = S7_1.eVel;
            MB042.velEast(1,:) = S7_6.eVel;

            MB042.timeAvg = timeAvg;
            MB042.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S4_1.tempAvg);
            MB042.tempAvg(7,:) = combine_ts(tempT,S6_1.tempAvg);
            MB042.tempAvg(6,:) = S6_2.tempAvg;
            MB042.tempAvg(5,:) = S6_3.tempAvg;
            MB042.tempAvg(4,:) = S6_4.tempAvg;
            MB042.tempAvg(3,:) = S6_5.tempAvg;
            MB042.tempAvg(2,:) = S4_2.tempAvg;
            MB042.tempAvg(1,:) = S6_6.tempAvg;
            MB042.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S4_1.tempFlagAvg);
            MB042.tempFlagAvg(7,:) = combine_ts(tempT,S6_1.tempFlagAvg);
            MB042.tempFlagAvg(6,:) = S6_2.tempFlagAvg;
            MB042.tempFlagAvg(5,:) = S6_3.tempFlagAvg;
            MB042.tempFlagAvg(4,:) = S6_4.tempFlagAvg;
            MB042.tempFlagAvg(3,:) = S6_5.tempFlagAvg;
            MB042.tempFlagAvg(2,:) = S4_2.tempFlagAvg;
            MB042.tempFlagAvg(1,:) = S6_6.tempFlagAvg;
            MB042.salAvg = NaN(2,length(timeAvg));
            MB042.salAvg(2,:) = combine_ts(S1.salAvg,S4_1.salAvg);
            MB042.salAvg(1,:) = S4_2.salAvg;
            MB042.salFlagAvg = NaN(2,length(timeAvg));
            MB042.salFlagAvg(2,:) = combine_ts(S1.salFlagAvg,S4_1.salFlagAvg);
            MB042.salFlagAvg(1,:) = S4_2.salFlagAvg;
            MB042.oxyAvg = NaN(1,length(timeAvg));
            MB042.oxyAvg = S1.oxyAvg;
            MB042.oxyFlagAvg = NaN(1,length(timeAvg));
            MB042.oxyFlagAvg = S1.oxyFlagAvg;
            MB042.pressureAvg = NaN(2,length(timeAvg));
            MB042.pressureAvg(2,:) = S1.pressureAvg;
            MB042.pressureFlagAvg = NaN(2,length(timeAvg));
            MB042.pressureFlagAvg(2,:) = S1.pressureFlagAvg;
            MB042.velNorthAvg = NaN(2,length(timeAvg));
            MB042.velNorthAvg(2,:) = S7_1.nVelAvg;
            MB042.velNorthAvg(1,:) = S7_6.nVelAvg;
            MB042.velNorthFlagAvg = NaN(2,length(timeAvg));
            MB042.velNorthFlagAvg(2,:) = S7_1.nVelFlagAvg;
            MB042.velNorthFlagAvg(1,:) = S7_6.nVelFlagAvg;
            MB042.velEastAvg = NaN(2,length(timeAvg));
            MB042.velEastAvg(2,:) = S7_1.eVelAvg;
            MB042.velEastAvg(1,:) = S7_6.eVelAvg;
            MB042.velEastFlagAvg = NaN(2,length(timeAvg));
            MB042.velEastFlagAvg(2,:) = S7_1.eVelFlagAvg;
            MB042.velEastFlagAvg(1,:) = S7_6.eVelFlagAvg;

            [tempT,tempTi] = combine_ts(S1.tempRaw,S4_1.tempRaw,...
                S1.timeRaw,S4_1.timeRaw);
            [MB042.tempRaw{7},MB042.tempTimeRaw{7}] = combine_ts(tempT,S6_1.tempRaw,...
                tempTi,S6_1.timeRaw);
            MB042.tempTimeRaw{6} = S6_2.timeRaw; MB042.tempRaw{6} = S6_2.tempRaw;
            MB042.tempTimeRaw{5} = S6_3.timeRaw; MB042.tempRaw{5} = S6_3.tempRaw;
            MB042.tempTimeRaw{4} = S6_4.timeRaw; MB042.tempRaw{4} = S6_4.tempRaw;
            MB042.tempTimeRaw{3} = S6_5.timeRaw; MB042.tempRaw{3} = S6_5.tempRaw;
            MB042.tempTimeRaw{2} = S4_2.timeRaw; MB042.tempRaw{2} = S4_2.tempRaw;
            MB042.tempTimeRaw{1} = S6_6.timeRaw; MB042.tempRaw{1} = S6_6.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S4_1.tempFlag,...
                S1.timeRaw,S4_1.timeRaw);
            MB042.tempFlag{7} = combine_ts(tempT,S6_1.tempFlag,...
                tempTi,S6_1.timeRaw);
            MB042.tempFlag{6} = S6_2.tempFlag;
            MB042.tempFlag{5} = S6_3.tempFlag;
            MB042.tempFlag{4} = S6_4.tempFlag;
            MB042.tempFlag{3} = S6_5.tempFlag;
            MB042.tempFlag{2} = S4_2.tempFlag;
            MB042.tempFlag{1} = S6_6.tempFlag;
            [MB042.salRaw{2},MB042.salTimeRaw{2}] = combine_ts(S1.salRaw,S4_1.salRaw,...
                S1.timeRaw,S4_1.timeRaw);
            MB042.salTimeRaw{1} = S4_2.timeRaw; MB042.salRaw{1} = S4_2.salRaw;
            MB042.salFlag{2} = combine_ts(S1.salFlag,S4_1.salFlag,S1.timeRaw,S4_1.timeRaw);
            MB042.salFlag{1} = S4_2.salFlag;
            MB042.oxyTimeRaw = S1.timeRaw; MB042.oxyRaw = S1.oxyRaw;          
            MB042.oxyFlag = S1.oxyFlag;
            MB042.pressureTimeRaw{2} = S1.timeRaw; MB042.pressureRaw{2} = S1.pressureRaw;          
            MB042.pressureFlag{2} = S1.pressureFlag;
            MB042.velTimeRaw{2} = S7_1.timeRaw; 
            MB042.velTimeRaw{1} = S7_6.timeRaw; 
            MB042.velNorthRaw{2} = S7_1.nVelRaw; 
            MB042.velNorthRaw{1} = S7_6.nVelRaw; 
            MB042.velEastRaw{2} = S7_1.eVelRaw;
            MB042.velEastRaw{1} = S7_6.eVelRaw;
            MB042.velNorthFlag{2} = S7_1.nVelFlag; 
            MB042.velNorthFlag{1} = S7_6.nVelFlag; 
            MB042.velEastFlag{2} = S7_1.eVelFlag;
            MB042.velEastFlag{1} = S7_6.eVelFlag;
       case 'CA015'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            CA015.tempDepth = ll(end:-1:1);
            CA015.salDepth = ll(1);
            CA015.oxyDepth = ll(1);
            CA015.pressureDepth = ll(1);
            CA015.time = time;
            CA015.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S5.temp);
            CA015.temp(4,:) = combine_ts(tempT,S6_1.temp);
            CA015.temp(3,:) = S6_2.temp;
            CA015.temp(2,:) = S6_3.temp;
            CA015.temp(1,:) = S6_4.temp;
            CA015.sal = NaN(1,length(time));
            CA015.sal = S1.sal;
            CA015.oxy = NaN(1,length(time));
            CA015.oxy = S1.oxy;
            CA015.pressure = NaN(1,length(time));
            CA015.pressure = S1.pressure;

            CA015.timeAvg = timeAvg;
            CA015.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S5.tempAvg);
            CA015.tempAvg(4,:) = combine_ts(tempT,S6_1.tempAvg);
            CA015.tempAvg(3,:) = S6_2.tempAvg;
            CA015.tempAvg(2,:) = S6_3.tempAvg;
            CA015.tempAvg(1,:) = S6_4.tempAvg;
            CA015.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S5.tempFlagAvg);
            CA015.tempFlagAvg(4,:) = combine_ts(tempT,S6_1.tempFlagAvg);
            CA015.tempFlagAvg(3,:) = S6_2.tempFlagAvg;
            CA015.tempFlagAvg(2,:) = S6_3.tempFlagAvg;
            CA015.tempFlagAvg(1,:) = S6_4.tempFlagAvg;
            CA015.salAvg = NaN(1,length(timeAvg));
            CA015.salAvg = S1.salAvg;
            CA015.salFlagAvg = NaN(1,length(timeAvg));
            CA015.salFlagAvg = S1.salFlagAvg;
            CA015.oxyAvg = NaN(1,length(timeAvg));
            CA015.oxyAvg = S1.oxyAvg;
            CA015.oxyFlagAvg = NaN(1,length(timeAvg));
            CA015.oxyFlagAvg = S1.oxyFlagAvg;
            CA015.pressureAvg = NaN(1,length(timeAvg));
            CA015.pressureAvg = S1.pressureAvg;
            CA015.pressureFlagAvg = NaN(1,length(timeAvg));
            CA015.pressureFlagAvg = S1.pressureFlagAvg;

            [tempT,tempTi] = combine_ts(S1.tempRaw,S5.tempRaw,...
                S1.timeRaw,S5.timeRaw);
            [CA015.tempRaw{4},CA015.tempTimeRaw{4}] = combine_ts(tempT,S6_1.tempRaw,...
                tempTi,S6_1.timeRaw);
            CA015.tempTimeRaw{3} = S6_2.timeRaw; CA015.tempRaw{3} = S6_2.tempRaw;
            CA015.tempTimeRaw{2} = S6_3.timeRaw; CA015.tempRaw{2} = S6_3.tempRaw;
            CA015.tempTimeRaw{1} = S6_4.timeRaw; CA015.tempRaw{1} = S6_4.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S5.tempFlag,...
                S1.timeRaw,S5.timeRaw);
            CA015.tempFlag{4} = combine_ts(tempT,S6_1.tempFlag,...
                tempTi,S6_1.timeRaw);
            CA015.tempFlag{3} = S6_2.tempFlag;
            CA015.tempFlag{2} = S6_3.tempFlag;
            CA015.tempFlag{1} = S6_4.tempFlag;
            CA015.salTimeRaw = S1.timeRaw; CA015.salRaw = S1.salRaw;
            CA015.salFlag = S1.salFlag;
            CA015.oxyTimeRaw = S1.timeRaw; CA015.oxyRaw = S1.oxyRaw;
            CA015.oxyFlag = S1.oxyFlag;
            CA015.pressureTimeRaw = S1.timeRaw; CA015.pressureRaw = S1.pressureRaw;
            CA015.pressureFlag = S1.pressureFlag;
        case 'CA042'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            CA042.tempDepth = ll(end:-1:1);
            CA042.salDepth = [ll(end-1); ll(1)];
            CA042.oxyDepth = ll(1);
            CA042.pressureDepth = ll(1);
            CA042.velDepth = 4;
            CA042.time = time;
            CA042.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S4_1.temp);
            CA042.temp(7,:) = combine_ts(tempT,S6_1.temp);
            CA042.temp(6,:) = S6_2.temp;
            CA042.temp(5,:) = S6_3.temp;
            CA042.temp(4,:) = S6_4.temp;
            CA042.temp(3,:) = S6_5.temp;
            CA042.temp(2,:) = S4_2.temp;
            CA042.temp(1,:) = S6_6.temp;
            CA042.sal = NaN(2,length(time));
            CA042.sal(2,:) = combine_ts(S1.sal,S4_1.sal);
            CA042.sal(1,:) = S4_2.sal;
            CA042.oxy = NaN(1,length(time));
            CA042.oxy = S1.oxy;
            CA042.pressure = NaN(1,length(time));
            CA042.pressure = S1.pressure;
            CA042.velNorth = NaN(1,length(time));
            CA042.velNorth = S7.nVel;
            CA042.velEast = NaN(1,length(time));
            CA042.velEast = S7.eVel;

            CA042.timeAvg = timeAvg;
            CA042.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S4_1.tempAvg);
            CA042.tempAvg(7,:) = combine_ts(tempT,S6_1.tempAvg);
            CA042.tempAvg(6,:) = S6_2.tempAvg;
            CA042.tempAvg(5,:) = S6_3.tempAvg;
            CA042.tempAvg(4,:) = S6_4.tempAvg;
            CA042.tempAvg(3,:) = S6_5.tempAvg;
            CA042.tempAvg(2,:) = S4_2.tempAvg;
            CA042.tempAvg(1,:) = S6_6.tempAvg;
            CA042.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S4_1.tempFlagAvg);
            CA042.tempFlagAvg(7,:) = combine_ts(tempT,S6_1.tempFlagAvg);
            CA042.tempFlagAvg(6,:) = S6_2.tempFlagAvg;
            CA042.tempFlagAvg(5,:) = S6_3.tempFlagAvg;
            CA042.tempFlagAvg(4,:) = S6_4.tempFlagAvg;
            CA042.tempFlagAvg(3,:) = S6_5.tempFlagAvg;
            CA042.tempFlagAvg(2,:) = S4_2.tempFlagAvg;
            CA042.tempFlagAvg(1,:) = S6_6.tempFlagAvg;
            CA042.salAvg = NaN(2,length(timeAvg));
            CA042.salAvg(2,:) = combine_ts(S1.salAvg,S4_1.salAvg);
            CA042.salAvg(1,:) = S4_2.salAvg;
            CA042.salFlagAvg = NaN(2,length(timeAvg));
            CA042.salFlagAvg(2,:) = combine_ts(S1.salFlagAvg,S4_1.salFlagAvg);
            CA042.salFlagAvg(1,:) = S4_2.salFlagAvg;
            CA042.oxyAvg = NaN(1,length(timeAvg));
            CA042.oxyAvg = S1.oxyAvg;
            CA042.oxyFlagAvg = NaN(1,length(timeAvg));
            CA042.oxyFlagAvg = S1.oxyFlagAvg;
            CA042.pressureAvg = NaN(1,length(timeAvg));
            CA042.pressureAvg = S1.pressureAvg;
            CA042.pressureFlagAvg = NaN(1,length(timeAvg));
            CA042.pressureFlagAvg = S1.pressureFlagAvg;
            CA042.velNorthAvg = NaN(1,length(timeAvg));
            CA042.velNorthAvg = S7.nVelAvg;
            CA042.velNorthFlagAvg = NaN(1,length(timeAvg));
            CA042.velNorthFlagAvg = S7.nVelFlagAvg;
            CA042.velEastAvg = NaN(1,length(timeAvg));
            CA042.velEastAvg = S7.eVelAvg;
            CA042.velEastFlagAvg = NaN(1,length(timeAvg));
            CA042.velEastFlagAvg = S7.eVelFlagAvg;

            [tempT,tempTi] = combine_ts(S1.tempRaw,S4_1.tempRaw,...
                S1.timeRaw,S4_1.timeRaw);
            [CA042.tempRaw{7},CA042.tempTimeRaw{7}] = combine_ts(tempT,S6_1.tempRaw,...
                tempTi,S6_1.timeRaw);
            CA042.tempTimeRaw{6} = S6_2.timeRaw; CA042.tempRaw{6} = S6_2.tempRaw;
            CA042.tempTimeRaw{5} = S6_3.timeRaw; CA042.tempRaw{5} = S6_3.tempRaw;
            CA042.tempTimeRaw{4} = S6_4.timeRaw; CA042.tempRaw{4} = S6_4.tempRaw;
            CA042.tempTimeRaw{3} = S6_5.timeRaw; CA042.tempRaw{3} = S6_5.tempRaw;
            CA042.tempTimeRaw{2} = S4_2.timeRaw; CA042.tempRaw{2} = S4_2.tempRaw;
            CA042.tempTimeRaw{1} = S6_6.timeRaw; CA042.tempRaw{1} = S6_6.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S4_1.tempFlag,...
                S1.timeRaw,S4_1.timeRaw);
            CA042.tempFlag{7} = combine_ts(tempT,S6_1.tempFlag,...
                tempTi,S6_1.timeRaw);
            CA042.tempFlag{6} = S6_2.tempFlag;
            CA042.tempFlag{5} = S6_3.tempFlag;
            CA042.tempFlag{4} = S6_4.tempFlag;
            CA042.tempFlag{3} = S6_5.tempFlag;
            CA042.tempFlag{2} = S4_2.tempFlag;
            CA042.tempFlag{1} = S6_6.tempFlag;
            [CA042.salRaw{2},CA042.salTimeRaw{2}] = combine_ts(S1.salRaw,S4_1.salRaw,...
                S1.timeRaw,S4_1.timeRaw);
            CA042.salTimeRaw{1} = S4_2.timeRaw; CA042.salRaw{1} = S4_2.salRaw;
            CA042.salFlag{2} = combine_ts(S1.salFlag,S4_1.salFlag,S1.timeRaw,S4_1.timeRaw);
            CA042.salFlag{1} = S4_2.salFlag;
            CA042.oxyTimeRaw = S1.timeRaw; CA042.oxyRaw = S1.oxyRaw;           
            CA042.oxyFlag = S1.oxyFlag;
            CA042.pressureTimeRaw = S1.timeRaw; CA042.pressureRaw = S1.pressureRaw;           
            CA042.pressureFlag = S1.pressureFlag;
            CA042.velTimeRaw = S7.timeRaw; 
            CA042.velNorthRaw = S7.nVelRaw; CA042.velEastRaw = S7.eVelRaw;
            CA042.velNorthFlag = S7.nVelFlag; CA042.velEastFlag = S7.eVelFlag;
        case 'CA065'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            CA065.tempDepth = ll(end:-1:1);
            CA065.salDepth = ll(1);
            CA065.oxyDepth = ll(1);
            CA065.pressureDepth = ll(1);
            CA065.time = time;
            CA065.temp = NaN(length(alt),length(time));
            CA065.temp(8,:) = combine_ts(S1.temp,S6_1.temp);
            CA065.temp(7,:) = S6_2.temp;
            CA065.temp(6,:) = S6_3.temp;
            CA065.temp(5,:) = S6_4.temp;
            CA065.temp(4,:) = S6_5.temp;
            CA065.temp(3,:) = S6_6.temp;
            CA065.temp(2,:) = S6_7.temp;
            CA065.temp(1,:) = S6_8.temp;
            CA065.sal = NaN(1,length(time));
            CA065.sal = S1.sal;
            CA065.oxy = NaN(1,length(time));
            CA065.oxy = S1.oxy;
            CA065.pressure = NaN(1,length(time));
            CA065.pressure = S1.pressure;
            
            CA065.timeAvg = timeAvg;
            CA065.tempAvg = NaN(length(alt),length(timeAvg));
            CA065.tempAvg(8,:) = combine_ts(S1.tempAvg,S6_1.tempAvg);
            CA065.tempAvg(7,:) = S6_2.tempAvg;
            CA065.tempAvg(6,:) = S6_3.tempAvg;
            CA065.tempAvg(5,:) = S6_4.tempAvg;
            CA065.tempAvg(4,:) = S6_5.tempAvg;
            CA065.tempAvg(3,:) = S6_6.tempAvg;
            CA065.tempAvg(2,:) = S6_7.tempAvg;
            CA065.tempAvg(1,:) = S6_8.tempAvg;
            CA065.tempFlagAvg = NaN(length(alt),length(timeAvg));
            CA065.tempFlagAvg(8,:) = combine_ts(S1.tempFlagAvg,S6_1.tempFlagAvg);
            CA065.tempFlagAvg(7,:) = S6_2.tempFlagAvg;
            CA065.tempFlagAvg(6,:) = S6_3.tempFlagAvg;
            CA065.tempFlagAvg(5,:) = S6_4.tempFlagAvg;
            CA065.tempFlagAvg(4,:) = S6_5.tempFlagAvg;
            CA065.tempFlagAvg(3,:) = S6_6.tempFlagAvg;
            CA065.tempFlagAvg(2,:) = S6_7.tempFlagAvg;
            CA065.tempFlagAvg(1,:) = S6_8.tempFlagAvg;
            CA065.salAvg = NaN(1,length(timeAvg));
            CA065.salAvg = S1.salAvg;
            CA065.salFlagAvg = NaN(1,length(timeAvg));
            CA065.salFlagAvg = S1.salFlagAvg;
            CA065.oxyAvg = NaN(1,length(timeAvg));
            CA065.oxyAvg = S1.oxyAvg;
            CA065.oxyFlagAvg = NaN(1,length(timeAvg));
            CA065.oxyFlagAvg = S1.oxyFlagAvg;
            CA065.pressureAvg = NaN(1,length(timeAvg));
            CA065.pressureAvg = S1.pressureAvg;
            CA065.pressureFlagAvg = NaN(1,length(timeAvg));
            CA065.pressureFlagAvg = S1.pressureFlagAvg;
            
            [CA065.tempRaw{8},CA065.tempTimeRaw{8}] = combine_ts(S1.tempRaw,S6_1.tempRaw,...
                S1.timeRaw,S6_1.timeRaw);
            CA065.tempTimeRaw{7} = S6_2.timeRaw; CA065.tempRaw{7} = S6_2.tempRaw;
            CA065.tempTimeRaw{6} = S6_3.timeRaw; CA065.tempRaw{6} = S6_3.tempRaw;
            CA065.tempTimeRaw{5} = S6_4.timeRaw; CA065.tempRaw{5} = S6_4.tempRaw;
            CA065.tempTimeRaw{4} = S6_5.timeRaw; CA065.tempRaw{4} = S6_5.tempRaw;
            CA065.tempTimeRaw{3} = S6_6.timeRaw; CA065.tempRaw{3} = S6_6.tempRaw;
            CA065.tempTimeRaw{2} = S6_7.timeRaw; CA065.tempRaw{2} = S6_7.tempRaw;
            CA065.tempTimeRaw{1} = S6_8.timeRaw; CA065.tempRaw{1} = S6_8.tempRaw;
            CA065.tempFlag{8} = combine_ts(S1.tempFlag,S6_1.tempFlag,...
                S1.timeRaw,S6_1.timeRaw);
            CA065.tempFlag{7} = S6_2.tempFlag;
            CA065.tempFlag{6} = S6_3.tempFlag;
            CA065.tempFlag{5} = S6_4.tempFlag;
            CA065.tempFlag{4} = S6_5.tempFlag;
            CA065.tempFlag{3} = S6_6.tempFlag;
            CA065.tempFlag{2} = S6_7.tempFlag;
            CA065.tempFlag{1} = S6_8.tempFlag;
            CA065.salTimeRaw = S1.timeRaw; CA065.salRaw = S1.salRaw;
            CA065.salFlag = S1.salFlag;
            CA065.oxyTimeRaw = S1.timeRaw; CA065.oxyRaw = S1.oxyRaw;            
            CA065.oxyFlag = S1.oxyFlag;           
            CA065.pressureTimeRaw = S1.timeRaw; CA065.pressureRaw = S1.pressureRaw;            
            CA065.pressureFlag = S1.pressureFlag;           
        case 'CA100'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            CA100.tempDepth = ll(end:-1:1);
            CA100.salDepth = ll(1);
            CA100.oxyDepth = ll(1);
            CA100.pressureDepth = ll(1);
            CA100.time = time;
            CA100.temp = NaN(length(alt),length(time));
            CA100.temp(11,:) = combine_ts(S1.temp,S6_1.temp);
            CA100.temp(10,:) = S6_2.temp;
            CA100.temp(9,:) = S6_3.temp;
            CA100.temp(8,:) = S6_4.temp;
            CA100.temp(7,:) = S6_5.temp;
            CA100.temp(6,:) = S6_6.temp;
            CA100.temp(5,:) = S6_7.temp;
            CA100.temp(4,:) = S6_8.temp;
            CA100.temp(3,:) = S6_9.temp;
            CA100.temp(2,:) = S6_10.temp;
            CA100.temp(1,:) = S6_11.temp;
            CA100.sal = NaN(1,length(time));
            CA100.sal = S1.sal;
            CA100.oxy = NaN(1,length(time));
            CA100.oxy = S1.oxy;
            CA100.pressure = NaN(1,length(time));
            CA100.pressure = S1.pressure;
            
            CA100.timeAvg = timeAvg;
            CA100.tempAvg = NaN(length(alt),length(timeAvg));
            CA100.tempAvg(11,:) = combine_ts(S1.tempAvg,S6_1.tempAvg);
            CA100.tempAvg(10,:) = S6_2.tempAvg;
            CA100.tempAvg(9,:) = S6_3.tempAvg;
            CA100.tempAvg(8,:) = S6_4.tempAvg;
            CA100.tempAvg(7,:) = S6_5.tempAvg;
            CA100.tempAvg(6,:) = S6_6.tempAvg;
            CA100.tempAvg(5,:) = S6_7.tempAvg;
            CA100.tempAvg(4,:) = S6_8.tempAvg;
            CA100.tempAvg(3,:) = S6_9.tempAvg;
            CA100.tempAvg(2,:) = S6_10.tempAvg;
            CA100.tempAvg(1,:) = S6_11.tempAvg;
            CA100.tempFlagAvg = NaN(length(alt),length(timeAvg));
            CA100.tempFlagAvg(11,:) = combine_ts(S1.tempFlagAvg,S6_1.tempFlagAvg);
            CA100.tempFlagAvg(10,:) = S6_2.tempFlagAvg;
            CA100.tempFlagAvg(9,:) = S6_3.tempFlagAvg;
            CA100.tempFlagAvg(8,:) = S6_4.tempFlagAvg;
            CA100.tempFlagAvg(7,:) = S6_5.tempFlagAvg;
            CA100.tempFlagAvg(6,:) = S6_6.tempFlagAvg;
            CA100.tempFlagAvg(5,:) = S6_7.tempFlagAvg;
            CA100.tempFlagAvg(4,:) = S6_8.tempFlagAvg;
            CA100.tempFlagAvg(3,:) = S6_9.tempFlagAvg;
            CA100.tempFlagAvg(2,:) = S6_10.tempFlagAvg;
            CA100.tempFlagAvg(1,:) = S6_11.tempFlagAvg;
            CA100.salAvg = NaN(1,length(timeAvg));
            CA100.salAvg = S1.salAvg;
            CA100.salFlagAvg = NaN(1,length(timeAvg));
            CA100.salFlagAvg = S1.salFlagAvg;
            CA100.oxyAvg = NaN(1,length(timeAvg));
            CA100.oxyAvg = S1.oxyAvg;
            CA100.oxyFlagAvg = NaN(1,length(timeAvg));
            CA100.oxyFlagAvg = S1.oxyFlagAvg;
            CA100.pressureAvg = NaN(1,length(timeAvg));
            CA100.pressureAvg = S1.pressureAvg;
            CA100.pressureFlagAvg = NaN(1,length(timeAvg));
            CA100.pressureFlagAvg = S1.pressureFlagAvg;
            
            CA100.tempTimeRaw = S1.timeRaw; CA100.tempRaw = S1.tempRaw;
            CA100.tempFlag = S1.tempFlag;
            CA100.salTimeRaw = S1.timeRaw; CA100.salRaw = S1.salRaw;
            CA100.salFlag = S1.salFlag;
            CA100.oxyTimeRaw = S1.timeRaw; CA100.oxyRaw = S1.oxyRaw;            
            CA100.oxyFlag = S1.oxyFlag;           
            CA100.pressureTimeRaw = S1.timeRaw; CA100.pressureRaw = S1.pressureRaw;            
            CA100.pressureFlag = S1.pressureFlag;           
        case 'TH015'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            TH015.tempDepth = ll(end:-1:1);
            TH015.salDepth = ll(1);
            TH015.oxyDepth = ll(1);
            TH015.pressureDepth = ll(1);
            TH015.time = time;
            TH015.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S3.temp);
            tempT2 = combine_ts(tempT,S5.temp);
            TH015.temp(4,:) = combine_ts(tempT2,S6_1.temp);
            TH015.temp(3,:) = S6_2.temp;
            TH015.temp(2,:) = S6_3.temp;
            TH015.temp(1,:) = S6_4.temp;
            TH015.sal = NaN(1,length(time));
            TH015.sal = combine_ts(S1.sal,S3.sal);
            TH015.oxy = NaN(1,length(time));
            TH015.oxy = S1.oxy;
            TH015.pressure = NaN(1,length(time));
            TH015.pressure = S1.pressure;
            
            TH015.timeAvg = timeAvg;
            TH015.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S3.tempAvg);
            tempT2 = combine_ts(tempT,S5.tempAvg);
            TH015.tempAvg(4,:) = combine_ts(tempT2,S6_1.tempAvg);
            TH015.tempAvg(3,:) = S6_2.tempAvg;
            TH015.tempAvg(2,:) = S6_3.tempAvg;
            TH015.tempAvg(1,:) = S6_4.tempAvg;
            TH015.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S3.tempFlagAvg);
            tempT2 = combine_ts(tempT,S5.tempFlagAvg);
            TH015.tempFlagAvg(4,:) = combine_ts(tempT2,S6_1.tempFlagAvg);
            TH015.tempFlagAvg(3,:) = S6_2.tempFlagAvg;
            TH015.tempFlagAvg(2,:) = S6_3.tempFlagAvg;
            TH015.tempFlagAvg(1,:) = S6_4.tempFlagAvg;
            TH015.salAvg = NaN(1,length(timeAvg));
            TH015.salAvg = combine_ts(S1.salAvg,S3.salAvg);
            TH015.salFlagAvg = NaN(1,length(timeAvg));
            TH015.salFlagAvg = combine_ts(S1.salFlagAvg,S3.salFlagAvg);
            TH015.oxyAvg = NaN(1,length(timeAvg));
            TH015.oxyAvg = S1.oxyAvg;
            TH015.oxyFlagAvg = NaN(1,length(timeAvg));
            TH015.oxyFlagAvg = S1.oxyFlagAvg;
            TH015.pressureAvg = NaN(1,length(timeAvg));
            TH015.pressureAvg = S1.pressureAvg;
            TH015.pressureFlagAvg = NaN(1,length(timeAvg));
            TH015.pressureFlagAvg = S1.pressureFlagAvg;

            [tempT,tempTi] = combine_ts(S1.tempRaw,S3.tempRaw,S1.timeRaw,S3.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S5.tempRaw,tempTi,S5.timeRaw);
            [TH015.tempRaw{4},TH015.tempTimeRaw{4}] = combine_ts(tempT2,S6_1.tempRaw,...
                tempTi2,S6_1.timeRaw);
            TH015.tempTimeRaw{3} = S6_2.timeRaw; TH015.tempRaw{3} = S6_2.tempRaw;
            TH015.tempTimeRaw{2} = S6_3.timeRaw; TH015.tempRaw{2} = S6_3.tempRaw;
            TH015.tempTimeRaw{1} = S6_4.timeRaw; TH015.tempRaw{1} = S6_4.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S3.tempFlag,...
                S1.timeRaw,S3.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S5.tempFlag,...
                tempTi,S5.timeRaw);
            TH015.tempFlag{4} = combine_ts(tempT2,S6_1.tempFlag,...
                tempTi2,S6_1.timeRaw);
            TH015.tempFlag{3} = S6_2.tempFlag;
            TH015.tempFlag{2} = S6_3.tempFlag;
            TH015.tempFlag{1} = S6_4.tempFlag;
            TH015.salTimeRaw = S1.timeRaw; TH015.salRaw = S1.salRaw;
            TH015.salFlag = S1.salFlag;
            TH015.oxyTimeRaw = S1.timeRaw; TH015.oxyRaw = S1.oxyRaw;
            TH015.oxyFlag = S1.oxyFlag;
            TH015.pressureTimeRaw = S1.timeRaw; TH015.pressureRaw = S1.pressureRaw;
            TH015.pressureFlag = S1.pressureFlag;
       case 'TH042'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            TH042.tempDepth = ll(end:-1:1);
            TH042.salDepth = [ll(end-1); ll(1)];
            TH042.oxyDepth = ll(1);
            TH042.pressureDepth = [ll(end-1); ll(1)];
            TH042.velDepth = [ll(end-1); ll(1)];
            TH042.time = time;
            TH042.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S3.temp);
            tempT2 = combine_ts(tempT,S4_1.temp);
            TH042.temp(7,:) = combine_ts(tempT2,S6_1.temp);
            TH042.temp(6,:) = S6_2.temp;
            TH042.temp(5,:) = S6_3.temp;
            TH042.temp(4,:) = S6_4.temp;
            TH042.temp(3,:) = S6_5.temp;
            TH042.temp(2,:) = S4_2.temp;
            TH042.temp(1,:) = S6_6.temp;
            TH042.sal = NaN(2,length(time));
            TH042.sal(2,:) = combine_ts(S1.sal,S4_1.sal);
            TH042.sal(1,:) = S4_2.sal;
            TH042.oxy = NaN(1,length(time));
            TH042.oxy = S1.oxy;
            TH042.pressure = NaN(2,length(time));
            TH042.pressure(2,:) = S1.pressure;
            TH042.velNorth = NaN(2,length(time));
            TH042.velNorth(2,:) = S7_1.nVel;
            TH042.velNorth(1,:) = S7_6.nVel;
            TH042.velEast = NaN(2,length(time));
            TH042.velEast(2,:) = S7_1.eVel;
            TH042.velEast(1,:) = S7_6.eVel;
            
            TH042.timeAvg = timeAvg;
            TH042.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S3.tempAvg);
            tempT2 = combine_ts(tempT,S4_1.tempAvg);
            TH042.tempAvg(7,:) = combine_ts(tempT2,S6_1.tempAvg);
            TH042.tempAvg(6,:) = S6_2.tempAvg;
            TH042.tempAvg(5,:) = S6_3.tempAvg;
            TH042.tempAvg(4,:) = S6_4.tempAvg;
            TH042.tempAvg(3,:) = S6_5.tempAvg;
            TH042.tempAvg(2,:) = S4_2.tempAvg;
            TH042.tempAvg(1,:) = S6_6.tempAvg;
            TH042.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S3.tempFlagAvg);
            tempT2 = combine_ts(tempT,S4_1.tempFlagAvg);
            TH042.tempFlagAvg(7,:) = combine_ts(tempT2,S6_1.tempFlagAvg);
            TH042.tempFlagAvg(6,:) = S6_2.tempFlagAvg;
            TH042.tempFlagAvg(5,:) = S6_3.tempFlagAvg;
            TH042.tempFlagAvg(4,:) = S6_4.tempFlagAvg;
            TH042.tempFlagAvg(3,:) = S6_5.tempFlagAvg;
            TH042.tempFlagAvg(2,:) = S4_2.tempFlagAvg;
            TH042.tempFlagAvg(1,:) = S6_6.tempFlagAvg;
            TH042.salAvg = NaN(2,length(timeAvg));
            TH042.salAvg(2,:) = combine_ts(S1.salAvg,S4_1.salAvg);
            TH042.salAvg(1,:) = S4_2.salAvg;
            TH042.salFlagAvg = NaN(2,length(timeAvg));
            TH042.salFlagAvg(2,:) = combine_ts(S1.salFlagAvg,S4_1.salFlagAvg);
            TH042.salFlagAvg(1,:) = S4_2.salFlagAvg;
            TH042.oxyAvg = NaN(1,length(timeAvg));
            TH042.oxyAvg = S1.oxyAvg;
            TH042.oxyFlagAvg = NaN(1,length(timeAvg));
            TH042.oxyFlagAvg = S1.oxyFlagAvg;
            TH042.pressureAvg = NaN(2,length(timeAvg));
            TH042.pressureAvg(2,:) = S1.pressureAvg;
            TH042.pressureFlagAvg = NaN(2,length(timeAvg));
            TH042.pressureFlagAvg(2,:) = S1.pressureFlagAvg;
            TH042.velNorthAvg = NaN(2,length(timeAvg));
            TH042.velNorthAvg(2,:) = S7_1.nVelAvg;
            TH042.velNorthAvg(1,:) = S7_6.nVelAvg;
            TH042.velNorthFlagAvg = NaN(2,length(timeAvg));
            TH042.velNorthFlagAvg(2,:) = S7_1.nVelFlagAvg;
            TH042.velNorthFlagAvg(1,:) = S7_6.nVelFlagAvg;
            TH042.velEastAvg = NaN(2,length(timeAvg));
            TH042.velEastAvg(2,:) = S7_1.eVelAvg;
            TH042.velEastAvg(1,:) = S7_6.eVelAvg;
            TH042.velEastFlagAvg = NaN(2,length(timeAvg));
            TH042.velEastFlagAvg(2,:) = S7_1.eVelFlagAvg;
            TH042.velEastFlagAvg(1,:) = S7_6.eVelFlagAvg;
                        
            [tempT,tempTi] = combine_ts(S1.tempRaw,S3.tempRaw,...
                S1.timeRaw,S3.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S4_1.tempRaw,...
                tempTi,S4_1.timeRaw);
            [TH042.tempRaw{7},TH042.tempTimeRaw{7}] = combine_ts(tempT2,S6_1.tempRaw,...
                tempTi2,S6_1.timeRaw);
            TH042.tempTimeRaw{6} = S6_2.timeRaw; TH042.tempRaw{6} = S6_2.tempRaw;
            TH042.tempTimeRaw{5} = S6_3.timeRaw; TH042.tempRaw{5} = S6_3.tempRaw;
            TH042.tempTimeRaw{4} = S6_4.timeRaw; TH042.tempRaw{4} = S6_4.tempRaw;
            TH042.tempTimeRaw{3} = S6_5.timeRaw; TH042.tempRaw{3} = S6_5.tempRaw;
            TH042.tempTimeRaw{2} = S4_2.timeRaw; TH042.tempRaw{2} = S4_2.tempRaw;
            TH042.tempTimeRaw{1} = S6_6.timeRaw; TH042.tempRaw{1} = S6_6.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S3.tempFlag,...
                S1.timeRaw,S3.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S4_1.tempFlag,...
                tempTi,S4_1.timeRaw);
            TH042.tempFlag{7} = combine_ts(tempT2,S6_1.tempFlag,...
                tempTi2,S6_1.timeRaw);
            TH042.tempFlag{6} = S6_2.tempFlag;
            TH042.tempFlag{5} = S6_3.tempFlag;
            TH042.tempFlag{4} = S6_4.tempFlag;
            TH042.tempFlag{3} = S6_5.tempFlag;
            TH042.tempFlag{2} = S4_2.tempFlag;
            TH042.tempFlag{1} = S6_6.tempFlag;
            [TH042.salRaw{2},TH042.salTimeRaw{2}] = combine_ts(S1.salRaw,S4_1.salRaw,...
                S1.timeRaw,S4_1.timeRaw);
            TH042.salTimeRaw{1} = S4_2.timeRaw; TH042.salRaw{1} = S4_2.salRaw;
            TH042.salFlag{2} = combine_ts(S1.salFlag,S4_1.salFlag,S1.timeRaw,S4_1.timeRaw);
            TH042.salFlag{1} = S4_2.salFlag;
            TH042.oxyTimeRaw = S1.timeRaw; TH042.oxyRaw = S1.oxyRaw;
            TH042.oxyFlag = S1.oxyFlag;        
            TH042.pressureTimeRaw{2} = S1.timeRaw; TH042.pressureRaw{2} = S1.pressureRaw;          
            TH042.pressureFlag{2} = S1.pressureFlag;
            TH042.velTimeRaw{2} = S7_1.timeRaw; 
            TH042.velTimeRaw{1} = S7_6.timeRaw; 
            TH042.velNorthRaw{2} = S7_1.nVelRaw; 
            TH042.velNorthRaw{1} = S7_6.nVelRaw; 
            TH042.velEastRaw{2} = S7_1.eVelRaw;
            TH042.velEastRaw{1} = S7_6.eVelRaw;
            TH042.velNorthFlag{2} = S7_1.nVelFlag; 
            TH042.velNorthFlag{1} = S7_6.nVelFlag; 
            TH042.velEastFlag{2} = S7_1.eVelFlag;
            TH042.velEastFlag{1} = S7_6.eVelFlag;
        case 'TH065'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            TH065.tempDepth = ll(end:-1:1);
            TH065.salDepth = ll(1);
            TH065.oxyDepth = ll(1);
            TH065.pressureDepth = ll(1);
            TH065.time = time;
            TH065.temp = NaN(length(alt),length(time));
            TH065.temp(8,:) = combine_ts(S1.temp,S6_1.temp);
            TH065.temp(7,:) = S6_2.temp;
            TH065.temp(6,:) = S6_3.temp;
            TH065.temp(5,:) = S6_4.temp;
            TH065.temp(4,:) = S6_5.temp;
            TH065.temp(3,:) = S6_6.temp;
            TH065.temp(2,:) = S6_7.temp;
            TH065.temp(1,:) = S6_8.temp;
            TH065.sal = NaN(1,length(time));
            TH065.sal = S1.sal;
            TH065.oxy = NaN(1,length(time));
            TH065.oxy = S1.oxy;
            TH065.pressure = NaN(1,length(time));
            TH065.pressure = S1.pressure;
            
            TH065.timeAvg = timeAvg;
            TH065.tempAvg = NaN(length(alt),length(timeAvg));
            TH065.tempAvg(8,:) = combine_ts(S1.tempAvg,S6_1.tempAvg);
            TH065.tempAvg(7,:) = S6_2.tempAvg;
            TH065.tempAvg(6,:) = S6_3.tempAvg;
            TH065.tempAvg(5,:) = S6_4.tempAvg;
            TH065.tempAvg(4,:) = S6_5.tempAvg;
            TH065.tempAvg(3,:) = S6_6.tempAvg;
            TH065.tempAvg(2,:) = S6_7.tempAvg;
            TH065.tempAvg(1,:) = S6_8.tempAvg;
            TH065.tempFlagAvg = NaN(length(alt),length(timeAvg));
            TH065.tempFlagAvg(8,:) = combine_ts(S1.tempFlagAvg,S6_1.tempFlagAvg);
            TH065.tempFlagAvg(7,:) = S6_2.tempFlagAvg;
            TH065.tempFlagAvg(6,:) = S6_3.tempFlagAvg;
            TH065.tempFlagAvg(5,:) = S6_4.tempFlagAvg;
            TH065.tempFlagAvg(4,:) = S6_5.tempFlagAvg;
            TH065.tempFlagAvg(3,:) = S6_6.tempFlagAvg;
            TH065.tempFlagAvg(2,:) = S6_7.tempFlagAvg;
            TH065.tempFlagAvg(1,:) = S6_8.tempFlagAvg;
            TH065.salAvg = NaN(1,length(timeAvg));
            TH065.salAvg = S1.salAvg;
            TH065.salFlagAvg = NaN(1,length(timeAvg));
            TH065.salFlagAvg = S1.salFlagAvg;
            TH065.oxyAvg = NaN(1,length(timeAvg));
            TH065.oxyAvg = S1.oxyAvg;
            TH065.oxyFlagAvg = NaN(1,length(timeAvg));
            TH065.oxyFlagAvg = S1.oxyFlagAvg;
            TH065.pressureAvg = NaN(1,length(timeAvg));
            TH065.pressureAvg = S1.pressureAvg;
            TH065.pressureFlagAvg = NaN(1,length(timeAvg));
            TH065.pressureFlagAvg = S1.pressureFlagAvg;
            
            TH065.tempTimeRaw{8} = S1.timeRaw;   TH065.tempRaw{8} = S1.tempRaw;
            TH065.tempTimeRaw{7} = S6_2.timeRaw; TH065.tempRaw{7} = S6_2.tempRaw;
            TH065.tempTimeRaw{6} = S6_3.timeRaw; TH065.tempRaw{6} = S6_3.tempRaw;
            TH065.tempTimeRaw{5} = S6_4.timeRaw; TH065.tempRaw{5} = S6_4.tempRaw;
            TH065.tempTimeRaw{4} = S6_5.timeRaw; TH065.tempRaw{4} = S6_5.tempRaw;
            TH065.tempTimeRaw{3} = S6_6.timeRaw; TH065.tempRaw{3} = S6_6.tempRaw;
            TH065.tempTimeRaw{2} = S6_7.timeRaw; TH065.tempRaw{2} = S6_7.tempRaw;
            TH065.tempTimeRaw{1} = S6_8.timeRaw; TH065.tempRaw{1} = S6_8.tempRaw;
            TH065.tempFlag{8} = S1.tempFlag;
            TH065.tempFlag{7} = S6_2.tempFlag;
            TH065.tempFlag{6} = S6_3.tempFlag;
            TH065.tempFlag{5} = S6_4.tempFlag;
            TH065.tempFlag{4} = S6_5.tempFlag;
            TH065.tempFlag{3} = S6_6.tempFlag;
            TH065.tempFlag{2} = S6_7.tempFlag;
            TH065.tempFlag{1} = S6_8.tempFlag;
            TH065.salTimeRaw = S1.timeRaw; TH065.salRaw = S1.salRaw;
            TH065.salFlag = S1.salFlag;
            TH065.oxyTimeRaw = S1.timeRaw; TH065.oxyRaw = S1.oxyRaw;            
            TH065.oxyFlag = S1.oxyFlag;           
            TH065.pressureTimeRaw = S1.timeRaw; TH065.pressureRaw = S1.pressureRaw;            
            TH065.pressureFlag = S1.pressureFlag;           
        case 'KL015'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            KL015.tempDepth = ll(end:-1:1);
            KL015.salDepth = [ll(end-1); ll(1)];
            KL015.oxyDepth = ll(1);
            KL015.pressureDepth = ll(1);
            KL015.time = time;
            KL015.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S4_1.temp);
            tempT2 = combine_ts(tempT,S5.temp);
            KL015.temp(4,:) = combine_ts(tempT2,S6_1.temp);
            KL015.temp(3,:) = S6_2.temp;
            KL015.temp(2,:) = combine_ts(S4_2.temp,S6_3.temp);
            KL015.temp(1,:) = S6_4.temp;
            KL015.sal = NaN(2,length(time));
            KL015.sal(2,:) = combine_ts(S1.sal,S4_1.sal);
            KL015.sal(1,:) = S4_2.sal;
            KL015.oxy = NaN(1,length(time));
            KL015.oxy = S1.oxy;
            KL015.pressure = NaN(1,length(time));
            KL015.pressure = S1.pressure;

            KL015.timeAvg = timeAvg;
            KL015.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S4_1.tempAvg);
            tempT2 = combine_ts(tempT,S5.tempAvg);
            KL015.tempAvg(4,:) = combine_ts(tempT2,S6_1.tempAvg);
            KL015.tempAvg(3,:) = S6_2.tempAvg;
            KL015.tempAvg(2,:) = combine_ts(S4_2.tempAvg,S6_3.tempAvg);
            KL015.tempAvg(1,:) = S6_4.tempAvg;
            KL015.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S4_1.tempFlagAvg);
            tempT2 = combine_ts(tempT,S5.tempFlagAvg);
            KL015.tempFlagAvg(4,:) = combine_ts(tempT2,S6_1.tempFlagAvg);
            KL015.tempFlagAvg(3,:) = S6_2.tempFlagAvg;
            KL015.tempFlagAvg(2,:) = combine_ts(S4_2.tempFlagAvg,S6_3.tempFlagAvg);
            KL015.tempFlagAvg(1,:) = S6_4.tempFlagAvg;
            KL015.salAvg = NaN(2,length(timeAvg));
            KL015.salAvg(2,:) = combine_ts(S1.salAvg,S4_1.salAvg);
            KL015.salAvg(1,:) = S4_2.salAvg;
            KL015.salFlagAvg = NaN(2,length(timeAvg));
            KL015.salFlagAvg(2,:) = combine_ts(S1.salFlagAvg,S4_1.salFlagAvg);
            KL015.salFlagAvg(1,:) = S4_2.salFlagAvg;
            KL015.oxyAvg = NaN(1,length(timeAvg));
            KL015.oxyAvg = S1.oxyAvg;
            KL015.oxyFlagAvg = NaN(1,length(timeAvg));
            KL015.oxyFlagAvg = S1.oxyFlagAvg;
            KL015.pressureAvg = NaN(1,length(timeAvg));
            KL015.pressureAvg = S1.pressureAvg;
            KL015.pressureFlagAvg = NaN(1,length(timeAvg));
            KL015.pressureFlagAvg = S1.pressureFlagAvg;

            [tempT,tempTi] = combine_ts(S1.tempRaw,S4_1.tempRaw,...
                S1.timeRaw,S4_1.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S5.tempRaw,...
                tempTi,S5.timeRaw);
            [KL015.tempRaw{4},KL015.tempTimeRaw{4}] = combine_ts(tempT2,S6_1.tempRaw,...
                tempTi2,S6_1.timeRaw);
            KL015.tempTimeRaw{3} = S6_2.timeRaw; KL015.tempRaw{3} = S6_2.tempRaw;
            [KL015.tempRaw{2},KL015.tempTimeRaw{2}] = combine_ts(S4_2.tempRaw,S6_3.tempRaw,...
                S4_2.timeRaw,S6_3.timeRaw);
            KL015.tempTimeRaw{1} = S6_4.timeRaw; KL015.tempRaw{1} = S6_4.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S4_1.tempFlag,...
                S1.timeRaw,S4_1.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S5.tempFlag,...
                tempTi,S5.timeRaw);
            KL015.tempFlag{4} = combine_ts(tempT2,S6_1.tempFlag,...
                tempTi2,S6_1.timeRaw);
            KL015.tempFlag{3} = S6_2.tempFlag;
            KL015.tempFlag{2} = combine_ts(S4_2.tempFlag,S6_3.tempFlag,...
                S4_2.timeRaw,S6_3.timeRaw);
            KL015.tempFlag{1} = S6_4.tempFlag;
            [KL015.salRaw{2},KL015.salTimeRaw{2}] = combine_ts(S1.salRaw,S4_1.salRaw,...
                S1.timeRaw,S4_1.timeRaw);
            KL015.salTimeRaw{1} = S4_2.timeRaw; KL015.salRaw{1} = S4_2.salRaw;
            KL015.salFlag{2} = combine_ts(S1.salFlag,S4_1.salFlag,S1.timeRaw,S4_1.timeRaw);
            KL015.salFlag{1} = S4_2.salFlag;
            KL015.oxyTimeRaw = S1.timeRaw; KL015.oxyRaw = S1.oxyRaw;
            KL015.oxyFlag = S1.oxyFlag;        
            KL015.pressureTimeRaw = S1.timeRaw; KL015.pressureRaw = S1.pressureRaw;
            KL015.pressureFlag = S1.pressureFlag;        
        case 'KL027'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            KL027.tempDepth = ll(end:-1:1);
            KL027.salDepth = [ll(end-1); ll(1)];
            KL027.oxyDepth = ll(1);
            KL027.pressureDepth = ll(1);
            KL027.velDepth = 4;
            KL027.time = time;
            KL027.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S4_1.temp);
            KL027.temp(6,:) = combine_ts(tempT,S6_1.temp);
            KL027.temp(5,:) = S6_2.temp;
            KL027.temp(4,:) = S6_3.temp;
            KL027.temp(3,:) = S6_4.temp;
            KL027.temp(2,:) = S4_2.temp;
            KL027.temp(1,:) = S6_5.temp;
            KL027.sal = NaN(2,length(time));
            KL027.sal(2,:) = combine_ts(S1.sal,S4_1.sal);
            KL027.sal(1,:) = S4_2.sal;
            KL027.oxy = NaN(1,length(time));
            KL027.oxy = S1.oxy;
            KL027.pressure = NaN(1,length(time));
            KL027.pressure = S1.pressure;
            KL027.velNorth = NaN(1,length(time));
            KL027.velNorth = S7.nVel;
            KL027.velEast = NaN(1,length(time));
            KL027.velEast = S7.eVel;
 
            KL027.timeAvg = timeAvg;
            KL027.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S4_1.tempAvg);
            KL027.tempAvg(6,:) = combine_ts(tempT,S6_1.tempAvg);
            KL027.tempAvg(5,:) = S6_2.tempAvg;
            KL027.tempAvg(4,:) = S6_3.tempAvg;
            KL027.tempAvg(3,:) = S6_4.tempAvg;
            KL027.tempAvg(2,:) = S4_2.tempAvg;
            KL027.tempAvg(1,:) = S6_5.tempAvg;
            KL027.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S4_1.tempFlagAvg);
            KL027.tempFlagAvg(6,:) = combine_ts(tempT,S6_1.tempFlagAvg);
            KL027.tempFlagAvg(5,:) = S6_2.tempFlagAvg;
            KL027.tempFlagAvg(4,:) = S6_3.tempFlagAvg;
            KL027.tempFlagAvg(3,:) = S6_4.tempFlagAvg;
            KL027.tempFlagAvg(2,:) = S4_2.tempFlagAvg;
            KL027.tempFlagAvg(1,:) = S6_5.tempFlagAvg;
            KL027.salAvg = NaN(2,length(timeAvg));
            KL027.salAvg(2,:) = combine_ts(S1.salAvg,S4_1.salAvg);
            KL027.salAvg(1,:) = S4_2.salAvg;
            KL027.salFlagAvg = NaN(2,length(timeAvg));
            KL027.salFlagAvg(2,:) = combine_ts(S1.salFlagAvg,S4_1.salFlagAvg);
            KL027.salFlagAvg(1,:) = S4_2.salFlagAvg;
            KL027.oxyAvg = NaN(1,length(timeAvg));
            KL027.oxyAvg = S1.oxyAvg;            
            KL027.oxyFlagAvg = NaN(1,length(timeAvg));
            KL027.oxyFlagAvg = S1.oxyFlagAvg;            
            KL027.pressureAvg = NaN(1,length(timeAvg));
            KL027.pressureAvg = S1.pressureAvg;            
            KL027.pressureFlagAvg = NaN(1,length(timeAvg));
            KL027.pressureFlagAvg = S1.pressureFlagAvg;            
            KL027.velNorthAvg = NaN(1,length(timeAvg));
            KL027.velNorthAvg = S7.nVelAvg;
            KL027.velNorthFlagAvg = NaN(1,length(timeAvg));
            KL027.velNorthFlagAvg = S7.nVelFlagAvg;
            KL027.velEastAvg = NaN(1,length(timeAvg));
            KL027.velEastAvg = S7.eVelAvg;
            KL027.velEastFlagAvg = NaN(1,length(timeAvg));
            KL027.velEastFlagAvg = S7.eVelFlagAvg;
            
            [tempT,tempTi] = combine_ts(S1.tempRaw,S4_1.tempRaw,...
                S1.timeRaw,S4_1.timeRaw);
            [KL027.tempRaw{6},KL027.tempTimeRaw{6}] = combine_ts(tempT,S6_1.tempRaw,...
                tempTi,S6_1.timeRaw);
            KL027.tempTimeRaw{5} = S6_2.timeRaw; KL027.tempRaw{5} = S6_2.tempRaw;
            KL027.tempTimeRaw{4} = S6_3.timeRaw; KL027.tempRaw{4} = S6_3.tempRaw;
            KL027.tempTimeRaw{3} = S6_4.timeRaw; KL027.tempRaw{3} = S6_4.tempRaw;
            KL027.tempTimeRaw{2} = S4_2.timeRaw; KL027.tempRaw{2} = S4_2.tempRaw;
            KL027.tempTimeRaw{1} = S6_5.timeRaw; KL027.tempRaw{1} = S6_5.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S4_1.tempFlag,...
                S1.timeRaw,S4_1.timeRaw);
            KL027.tempFlag{6} = combine_ts(tempT,S6_1.tempFlag,...
                tempTi,S6_1.timeRaw);
            KL027.tempFlag{5} = S6_2.tempFlag;
            KL027.tempFlag{4} = S6_3.tempFlag;
            KL027.tempFlag{3} = S6_4.tempFlag;
            KL027.tempFlag{2} = S4_2.tempFlag;
            KL027.tempFlag{1} = S6_5.tempFlag;
            [KL027.salRaw{2},KL027.salTimeRaw{2}] = combine_ts(S1.salRaw,S4_1.salRaw,...
                S1.timeRaw,S4_1.timeRaw);
            KL027.salTimeRaw{1} = S4_2.timeRaw; KL027.salRaw{1} = S4_2.salRaw;
            KL027.salFlag{2} = combine_ts(S1.salFlag,S4_1.salFlag,S1.timeRaw,S4_1.timeRaw);
            KL027.salFlag{1} = S4_2.salFlag;
            KL027.oxyTimeRaw = S1.timeRaw; KL027.oxyRaw = S1.oxyRaw;           
            KL027.oxyFlag = S1.oxyFlag;
            KL027.pressureTimeRaw = S1.timeRaw; KL027.pressureRaw = S1.pressureRaw;           
            KL027.pressureFlag = S1.pressureFlag;
            KL027.velTimeRaw = S7.timeRaw; 
            KL027.velNorthRaw = S7.nVelRaw; KL027.velEastRaw = S7.eVelRaw;
            KL027.velNorthFlag = S7.nVelFlag; KL027.velEastFlag = S7.eVelFlag;
        case 'KL050'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            KL050.tempDepth = ll(end:-1:1);
            KL050.salDepth = ll(1);
            KL050.oxyDepth = ll(1);
            KL050.pressureDepth = ll(1);
            KL050.time = time;
            KL050.temp = NaN(length(alt),length(time));
            KL050.temp(6,:) = combine_ts(S1.temp,S6_1.temp);
            KL050.temp(5,:) = S6_2.temp;
            KL050.temp(4,:) = S6_3.temp;
            KL050.temp(3,:) = S6_4.temp;
            KL050.temp(2,:) = S6_5.temp;
            KL050.temp(1,:) = S6_6.temp;
            KL050.sal = NaN(1,length(time));
            KL050.sal = S1.sal;
            KL050.oxy = NaN(1,length(time));
            KL050.oxy = S1.oxy;
            KL050.pressure = NaN(1,length(time));
            KL050.pressure = S1.pressure;
            
            KL050.timeAvg = timeAvg;
            KL050.tempAvg = NaN(length(alt),length(timeAvg));
            KL050.tempAvg(6,:) = combine_ts(S1.tempAvg,S6_1.tempAvg);
            KL050.tempAvg(5,:) = S6_2.tempAvg;
            KL050.tempAvg(4,:) = S6_3.tempAvg;
            KL050.tempAvg(3,:) = S6_4.tempAvg;
            KL050.tempAvg(2,:) = S6_5.tempAvg;
            KL050.tempAvg(1,:) = S6_6.tempAvg;
            KL050.tempFlagAvg = NaN(length(alt),length(timeAvg));
            KL050.tempFlagAvg(6,:) = combine_ts(S1.tempFlagAvg,S6_1.tempFlagAvg);
            KL050.tempFlagAvg(5,:) = S6_2.tempFlagAvg;
            KL050.tempFlagAvg(4,:) = S6_3.tempFlagAvg;
            KL050.tempFlagAvg(3,:) = S6_4.tempFlagAvg;
            KL050.tempFlagAvg(2,:) = S6_5.tempFlagAvg;
            KL050.tempFlagAvg(1,:) = S6_6.tempFlagAvg;
            KL050.salAvg = NaN(1,length(timeAvg));
            KL050.salAvg = S1.salAvg;
            KL050.salFlagAvg = NaN(1,length(timeAvg));
            KL050.salFlagAvg = S1.salFlagAvg;
            KL050.oxyAvg = NaN(1,length(timeAvg));
            KL050.oxyAvg = S1.oxyAvg;
            KL050.oxyFlagAvg = NaN(1,length(timeAvg));
            KL050.oxyFlagAvg = S1.oxyFlagAvg;
            KL050.pressureAvg = NaN(1,length(timeAvg));
            KL050.pressureAvg = S1.pressureAvg;
            KL050.pressureFlagAvg = NaN(1,length(timeAvg));
            KL050.pressureFlagAvg = S1.pressureFlagAvg;
            
            KL050.tempTimeRaw{6} = S1.timeRaw;   KL050.tempRaw{6} = S1.tempRaw;
            KL050.tempTimeRaw{5} = S6_2.timeRaw; KL050.tempRaw{5} = S6_2.tempRaw;
            KL050.tempTimeRaw{4} = S6_3.timeRaw; KL050.tempRaw{4} = S6_3.tempRaw;
            KL050.tempTimeRaw{3} = S6_4.timeRaw; KL050.tempRaw{3} = S6_4.tempRaw;
            KL050.tempTimeRaw{2} = S6_5.timeRaw; KL050.tempRaw{2} = S6_5.tempRaw;
            KL050.tempTimeRaw{1} = S6_6.timeRaw; KL050.tempRaw{1} = S6_6.tempRaw;
            KL050.tempFlag{6} = S1.tempFlag;
            KL050.tempFlag{5} = S6_2.tempFlag;
            KL050.tempFlag{4} = S6_3.tempFlag;
            KL050.tempFlag{3} = S6_4.tempFlag;
            KL050.tempFlag{2} = S6_5.tempFlag;
            KL050.tempFlag{1} = S6_6.tempFlag;
            KL050.salTimeRaw = S1.timeRaw; KL050.salRaw = S1.salRaw;
            KL050.salFlag = S1.salFlag;
            KL050.oxyTimeRaw = S1.timeRaw; KL050.oxyRaw = S1.oxyRaw;            
            KL050.oxyFlag = S1.oxyFlag;           
            KL050.pressureTimeRaw = S1.timeRaw; KL050.pressureRaw = S1.pressureRaw;            
            KL050.pressureFlag = S1.pressureFlag;           
        case 'CE015'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            CE015.tempDepth = ll(end:-1:1);
            CE015.salDepth = [ll(end-1); ll(1)];
            CE015.oxyDepth = ll(1);
            CE015.pressureDepth = ll(1);
            CE015.time = time;
            CE015.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S2.temp);
            CE015.temp(4,:) = combine_ts(tempT,S6_1.temp);
            CE015.temp(3,:) = S6_2.temp;
            CE015.temp(2,:) = combine_ts(S4_2.temp,S6_3.temp);
            CE015.temp(1,:) = S6_4.temp;
            CE015.sal = NaN(2,length(time));
            CE015.sal(2,:) = combine_ts(S1.sal,S2.sal);
            CE015.sal(1,:) = S4_2.sal;
            CE015.oxy = NaN(1,length(time));
            CE015.oxy = combine_ts(S1.oxy,S2.oxy);
            CE015.pressure = NaN(1,length(time));
            CE015.pressure = S1.pressure;
            
            CE015.timeAvg = timeAvg;
            CE015.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S2.tempAvg);
            CE015.tempAvg(4,:) = combine_ts(tempT,S6_1.tempAvg);
            CE015.tempAvg(3,:) = S6_2.tempAvg;
            CE015.tempAvg(2,:) = combine_ts(S4_2.tempAvg,S6_3.tempAvg);
            CE015.tempAvg(1,:) = S6_4.tempAvg;
            CE015.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S2.tempFlagAvg);
            CE015.tempFlagAvg(4,:) = combine_ts(tempT,S6_1.tempFlagAvg);
            CE015.tempFlagAvg(3,:) = S6_2.tempFlagAvg;
            CE015.tempFlagAvg(2,:) = combine_ts(S4_2.tempFlagAvg,S6_3.tempFlagAvg);
            CE015.tempFlagAvg(1,:) = S6_4.tempFlagAvg;
            CE015.salAvg = NaN(2,length(timeAvg));
            CE015.salAvg(2,:) = combine_ts(S1.salAvg,S2.salAvg);
            CE015.salAvg(1,:) = S4_2.salAvg;
            CE015.salFlagAvg = NaN(2,length(timeAvg));
            CE015.salFlagAvg(2,:) = combine_ts(S1.salFlagAvg,S2.salFlagAvg);
            CE015.salFlagAvg(1,:) = S4_2.salFlagAvg;
            CE015.oxyAvg = NaN(1,length(timeAvg));
            CE015.oxyAvg = combine_ts(S1.oxyAvg,S2.oxyAvg);
            CE015.oxyFlagAvg = NaN(1,length(timeAvg));
            CE015.oxyFlagAvg = combine_ts(S1.oxyFlagAvg,S2.oxyFlagAvg);
            CE015.pressureAvg = NaN(1,length(timeAvg));
            CE015.pressureAvg = S1.pressureAvg;
            CE015.pressureFlagAvg = NaN(1,length(timeAvg));
            CE015.pressureFlagAvg = S1.pressureFlagAvg;
            
            [tempT,tempTi] = combine_ts(S1.tempRaw,S2.tempRaw,...
                S1.timeRaw,S2.timeRaw);
            [CE015.tempRaw{4},CE015.tempTimeRaw{4}] = combine_ts(tempT,S6_1.tempRaw,...
                tempTi,S6_1.timeRaw);
            CE015.tempTimeRaw{3} = S6_2.timeRaw; CE015.tempRaw{3} = S6_2.tempRaw;
            [CE015.tempRaw{2},CE015.tempTimeRaw{2}] = combine_ts(S4_2.tempRaw,S6_3.tempRaw,...
                S4_2.timeRaw,S6_3.timeRaw);
            CE015.tempTimeRaw{1} = S6_4.timeRaw; CE015.tempRaw{1} = S6_4.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S2.tempFlag,...
                S1.timeRaw,S2.timeRaw);
            CE015.tempFlag{4} = combine_ts(tempT,S6_1.tempFlag,...
                tempTi,S6_1.timeRaw);
            CE015.tempFlag{3} = S6_2.tempFlag;
            CE015.tempFlag{2} = combine_ts(S4_2.tempFlag,S6_3.tempFlag,...
                S4_2.timeRaw,S6_3.timeRaw);
            CE015.tempFlag{1} = S6_4.tempFlag;
            [CE015.salRaw{2},CE015.salTimeRaw{2}] = combine_ts(S1.salRaw,S2.salRaw,...
                S1.timeRaw,S2.timeRaw);
            CE015.salTimeRaw{1} = S4_2.timeRaw; CE015.salRaw{1} = S4_2.salRaw;
            CE015.salFlag{2} = combine_ts(S1.salFlag,S2.salFlag,S1.timeRaw,S2.timeRaw);
            CE015.salFlag{1} = S4_2.salFlag;
            [CE015.oxyRaw,CE015.oxyTimeRaw] = combine_ts(S1.oxyRaw,S2.oxyRaw,...
                S1.timeRaw,S2.timeRaw);
            CE015.oxyFlag = combine_ts(S1.oxyFlag,S2.oxyFlag,S1.timeRaw,S2.timeRaw);
            CE015.pressureTimeRaw = S1.timeRaw; CE015.pressureRaw = S1.pressureRaw;            
            CE015.pressureFlag = S1.pressureFlag;           
        case 'CE042'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            CE042.tempDepth = ll(end:-1:1);
            CE042.salDepth = [ll(end-1); ll(1)];
            CE042.oxyDepth = ll(1);
            CE042.pressureDepth = [ll(end-1); ll(1)];
            CE042.velDepth = [ll(end-1); ll(1)];
            CE042.time = time;
            CE042.temp = NaN(length(alt),length(time));
            tempT = combine_ts(S1.temp,S3.temp);
            tempT2 = combine_ts(tempT,S4_1.temp);
            CE042.temp(7,:) = combine_ts(tempT2,S6_1.temp);
            CE042.temp(6,:) = S6_2.temp;
            CE042.temp(5,:) = S6_3.temp;
            CE042.temp(4,:) = S6_4.temp;
            CE042.temp(3,:) = S6_5.temp;
            CE042.temp(2,:) = S4_2.temp;
            CE042.temp(1,:) = S6_6.temp;
            CE042.sal = NaN(2,length(time));
            tempS = combine_ts(S1.sal,S3.sal);
            CE042.sal(2,:) = combine_ts(tempS,S4_1.sal);
            CE042.sal(1,:) = S4_2.sal;
            CE042.oxy = NaN(1,length(time));
            CE042.oxy = S1.oxy;
            CE042.pressure = NaN(2,length(time));
            CE042.pressure(2,:) = S1.pressure;
            CE042.velNorth = NaN(2,length(time));
            CE042.velNorth(2,:) = S7_1.nVel;
            CE042.velNorth(1,:) = S7_6.nVel;
            CE042.velEast = NaN(2,length(time));
            CE042.velEast(2,:) = S7_1.eVel;
            CE042.velEast(1,:) = S7_6.eVel;

            CE042.timeAvg = timeAvg;
            CE042.tempAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempAvg,S3.tempAvg);
            tempT2 = combine_ts(tempT,S4_1.tempAvg);
            CE042.tempAvg(7,:) = combine_ts(tempT2,S6_1.tempAvg);
            CE042.tempAvg(6,:) = S6_2.tempAvg;
            CE042.tempAvg(5,:) = S6_3.tempAvg;
            CE042.tempAvg(4,:) = S6_4.tempAvg;
            CE042.tempAvg(3,:) = S6_5.tempAvg;
            CE042.tempAvg(2,:) = S4_2.tempAvg;
            CE042.tempAvg(1,:) = S6_6.tempAvg;
            CE042.tempFlagAvg = NaN(length(alt),length(timeAvg));
            tempT = combine_ts(S1.tempFlagAvg,S3.tempFlagAvg);
            tempT2 = combine_ts(tempT,S4_1.tempFlagAvg);
            CE042.tempFlagAvg(7,:) = combine_ts(tempT2,S6_1.tempFlagAvg);
            CE042.tempFlagAvg(6,:) = S6_2.tempFlagAvg;
            CE042.tempFlagAvg(5,:) = S6_3.tempFlagAvg;
            CE042.tempFlagAvg(4,:) = S6_4.tempFlagAvg;
            CE042.tempFlagAvg(3,:) = S6_5.tempFlagAvg;
            CE042.tempFlagAvg(2,:) = S4_2.tempFlagAvg;
            CE042.tempFlagAvg(1,:) = S6_6.tempFlagAvg;
            CE042.salAvg = NaN(2,length(timeAvg));
            tempS = combine_ts(S1.salAvg,S3.salAvg);
            CE042.salAvg(2,:) = combine_ts(tempS,S4_1.salAvg);
            CE042.salAvg(1,:) = S4_2.salAvg;
            CE042.salFlagAvg = NaN(2,length(timeAvg));
            tempS = combine_ts(S1.salFlagAvg,S3.salFlagAvg);
            CE042.salFlagAvg(2,:) = combine_ts(tempS,S4_1.salFlagAvg);
            CE042.salFlagAvg(1,:) = S4_2.salFlagAvg;
            CE042.oxyAvg = NaN(1,length(timeAvg));
            CE042.oxyAvg = S1.oxyAvg;
            CE042.oxyFlagAvg = NaN(1,length(timeAvg));
            CE042.oxyFlagAvg = S1.oxyFlagAvg;
            CE042.pressureAvg = NaN(2,length(timeAvg));
            CE042.pressureAvg(2,:) = S1.pressureAvg;
            CE042.pressureFlagAvg = NaN(2,length(timeAvg));
            CE042.pressureFlagAvg(2,:) = S1.pressureFlagAvg;
            CE042.velNorthAvg = NaN(2,length(timeAvg));
            CE042.velNorthAvg(2,:) = S7_1.nVelAvg;
            CE042.velNorthAvg(1,:) = S7_6.nVelAvg;
            CE042.velNorthFlagAvg = NaN(2,length(timeAvg));
            CE042.velNorthFlagAvg(2,:) = S7_1.nVelFlagAvg;
            CE042.velNorthFlagAvg(1,:) = S7_6.nVelFlagAvg;
            CE042.velEastAvg = NaN(2,length(timeAvg));
            CE042.velEastAvg(2,:) = S7_1.eVelAvg;
            CE042.velEastAvg(1,:) = S7_6.eVelAvg;
            CE042.velEastFlagAvg = NaN(2,length(timeAvg));
            CE042.velEastFlagAvg(2,:) = S7_1.eVelFlagAvg;
            CE042.velEastFlagAvg(1,:) = S7_6.eVelFlagAvg;
            
            [tempT,tempTi] = combine_ts(S1.tempRaw,S3.tempRaw,S1.timeRaw,S3.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S4_1.tempRaw,tempTi,S4_1.timeRaw);
            [CE042.tempRaw{7},CE042.tempTimeRaw{7}] = combine_ts(tempT2,S6_1.tempRaw,...
                tempTi2,S6_1.timeRaw);
            CE042.tempTimeRaw{6} = S6_2.timeRaw; CE042.tempRaw{6} = S6_2.tempRaw;
            CE042.tempTimeRaw{5} = S6_3.timeRaw; CE042.tempRaw{5} = S6_3.tempRaw;
            CE042.tempTimeRaw{4} = S6_4.timeRaw; CE042.tempRaw{4} = S6_4.tempRaw;
            CE042.tempTimeRaw{3} = S6_5.timeRaw; CE042.tempRaw{3} = S6_5.tempRaw;
            CE042.tempTimeRaw{2} = S4_2.timeRaw; CE042.tempRaw{2} = S4_2.tempRaw;
            CE042.tempTimeRaw{1} = S6_6.timeRaw; CE042.tempRaw{1} = S6_6.tempRaw;
            [tempT,tempTi] = combine_ts(S1.tempFlag,S3.tempFlag,S1.timeRaw,S3.timeRaw);
            [tempT2,tempTi2] = combine_ts(tempT,S4_1.tempFlag,tempTi,S4_1.timeRaw);
            CE042.tempFlag{7} = combine_ts(tempT2,S6_1.tempFlag,tempTi2,S6_1.timeRaw);
            CE042.tempFlag{6} = S6_2.tempFlag;
            CE042.tempFlag{5} = S6_3.tempFlag;
            CE042.tempFlag{4} = S6_4.tempFlag;
            CE042.tempFlag{3} = S6_5.tempFlag;
            CE042.tempFlag{2} = S4_2.tempFlag;
            CE042.tempFlag{1} = S6_6.tempFlag;
            [tempS,tempSi] = combine_ts(S1.salRaw,S3.salRaw,S1.timeRaw,S3.timeRaw);
            [CE042.salRaw{2},CE042.salTimeRaw{2}] = combine_ts(tempS,S4_1.salRaw,...
                tempSi,S4_1.timeRaw);
            CE042.salTimeRaw{1} = S4_2.timeRaw; CE042.salRaw{1} = S4_2.salRaw;
            [tempS,tempSi] = combine_ts(S1.salFlag,S3.salFlag,S1.timeRaw,S3.timeRaw);
            CE042.salFlag{2} = combine_ts(tempS,S4_1.salFlag,tempSi,S4_1.timeRaw);
            CE042.salFlag{1} = S4_2.salFlag;
            CE042.oxyTimeRaw = S1.timeRaw; CE042.oxyRaw = S1.oxyRaw;            
            CE042.oxyFlag = S1.oxyFlag;
            CE042.pressureTimeRaw{2} = S1.timeRaw; CE042.pressureRaw{2} = S1.pressureRaw;          
            CE042.pressureFlag{2} = S1.pressureFlag;
            CE042.velTimeRaw{2} = S7_1.timeRaw; 
            CE042.velTimeRaw{1} = S7_6.timeRaw; 
            CE042.velNorthRaw{2} = S7_1.nVelRaw; 
            CE042.velNorthRaw{1} = S7_6.nVelRaw; 
            CE042.velEastRaw{2} = S7_1.eVelRaw;
            CE042.velEastRaw{1} = S7_6.eVelRaw;
            CE042.velNorthFlag{2} = S7_1.nVelFlag; 
            CE042.velNorthFlag{1} = S7_6.nVelFlag; 
            CE042.velEastFlag{2} = S7_1.eVelFlag;
            CE042.velEastFlag{1} = S7_6.eVelFlag;
        case 'CE065'
            ll = str2num(site_names{i}(end-2:end))-(str2num(alt)); ll(end) = 1;
            CE065.tempDepth = ll(end:-1:1);
            CE065.salDepth = ll(1);
            CE065.oxyDepth = ll(1);
            CE065.pressureDepth = ll(1);
            CE065.time = time;
            CE065.temp = NaN(length(alt),length(time));
            CE065.temp(8,:) = combine_ts(S1.temp,S6_1.temp);
            CE065.temp(7,:) = S6_2.temp;
            CE065.temp(6,:) = S6_3.temp;
            CE065.temp(5,:) = S6_4.temp;
            CE065.temp(4,:) = S6_5.temp;
            CE065.temp(3,:) = S6_6.temp;
            CE065.temp(2,:) = S6_7.temp;
            CE065.temp(1,:) = S6_8.temp;
            CE065.sal = NaN(1,length(time));
            CE065.sal = S1.sal;
            CE065.oxy = NaN(1,length(time));
            CE065.oxy = S1.oxy;
            CE065.pressure = NaN(1,length(time));
            CE065.pressure = S1.pressure;
            
            CE065.timeAvg = timeAvg;
            CE065.tempAvg = NaN(length(alt),length(timeAvg));
            CE065.tempAvg(8,:) = combine_ts(S1.tempAvg,S6_1.tempAvg);
            CE065.tempAvg(7,:) = S6_2.tempAvg;
            CE065.tempAvg(6,:) = S6_3.tempAvg;
            CE065.tempAvg(5,:) = S6_4.tempAvg;
            CE065.tempAvg(4,:) = S6_5.tempAvg;
            CE065.tempAvg(3,:) = S6_6.tempAvg;
            CE065.tempAvg(2,:) = S6_7.tempAvg;
            CE065.tempAvg(1,:) = S6_8.tempAvg;
            CE065.tempFlagAvg = NaN(length(alt),length(timeAvg));
            CE065.tempFlagAvg(8,:) = combine_ts(S1.tempFlagAvg,S6_1.tempFlagAvg);
            CE065.tempFlagAvg(7,:) = S6_2.tempFlagAvg;
            CE065.tempFlagAvg(6,:) = S6_3.tempFlagAvg;
            CE065.tempFlagAvg(5,:) = S6_4.tempFlagAvg;
            CE065.tempFlagAvg(4,:) = S6_5.tempFlagAvg;
            CE065.tempFlagAvg(3,:) = S6_6.tempFlagAvg;
            CE065.tempFlagAvg(2,:) = S6_7.tempFlagAvg;
            CE065.tempFlagAvg(1,:) = S6_8.tempFlagAvg;
            CE065.salAvg = NaN(1,length(timeAvg));
            CE065.salAvg = S1.salAvg;
            CE065.salFlagAvg = NaN(1,length(timeAvg));
            CE065.salFlagAvg = S1.salFlagAvg;
            CE065.oxyAvg = NaN(1,length(timeAvg));
            CE065.oxyAvg = S1.oxyAvg;
            CE065.oxyFlagAvg = NaN(1,length(timeAvg));
            CE065.oxyFlagAvg = S1.oxyFlagAvg;
            CE065.pressureAvg = NaN(1,length(timeAvg));
            CE065.pressureAvg = S1.pressureAvg;
            CE065.pressureFlagAvg = NaN(1,length(timeAvg));
            CE065.pressureFlagAvg = S1.pressureFlagAvg;
            
            CE065.tempTimeRaw{8} = S1.timeRaw;   CE065.tempRaw{8} = S1.tempRaw;
            CE065.tempTimeRaw{7} = S6_2.timeRaw; CE065.tempRaw{7} = S6_2.tempRaw;
            CE065.tempTimeRaw{6} = S6_3.timeRaw; CE065.tempRaw{6} = S6_3.tempRaw;
            CE065.tempTimeRaw{5} = S6_4.timeRaw; CE065.tempRaw{5} = S6_4.tempRaw;
            CE065.tempTimeRaw{4} = S6_5.timeRaw; CE065.tempRaw{4} = S6_5.tempRaw;
            CE065.tempTimeRaw{3} = S6_6.timeRaw; CE065.tempRaw{3} = S6_6.tempRaw;
            CE065.tempTimeRaw{2} = S6_7.timeRaw; CE065.tempRaw{2} = S6_7.tempRaw;
            CE065.tempTimeRaw{1} = S6_8.timeRaw; CE065.tempRaw{1} = S6_8.tempRaw;
            CE065.tempFlag{8} = S1.tempFlag;
            CE065.tempFlag{7} = S6_2.tempFlag;
            CE065.tempFlag{6} = S6_3.tempFlag;
            CE065.tempFlag{5} = S6_4.tempFlag;
            CE065.tempFlag{4} = S6_5.tempFlag;
            CE065.tempFlag{3} = S6_6.tempFlag;
            CE065.tempFlag{2} = S6_7.tempFlag;
            CE065.tempFlag{1} = S6_8.tempFlag;
            CE065.salTimeRaw = S1.timeRaw; CE065.salRaw = S1.salRaw;
            CE065.salFlag = S1.salFlag;
            CE065.oxyTimeRaw = S1.timeRaw; CE065.oxyRaw = S1.oxyRaw;           
            CE065.oxyFlag = S1.oxyFlag;           
            CE065.pressureTimeRaw = S1.timeRaw; CE065.pressureRaw = S1.pressureRaw;           
            CE065.pressureFlag = S1.pressureFlag;           
    end
    eval(site_names{i})
    if plot_post_check == 'y'
        figure(1);clf; set(gcf,'position',[1 400 1920 1000])
        sb = subplot(4,1,1); sbpos = get(sb,'position');
        for j = 1:length(eval([site_names{i},'.tempDepth']))
            eval(['timeDum = ',site_names{i},'.time;'])
            eval(['varDum = ',site_names{i},'.temp(j,:);'])
            [timeDaily,xDaily] = daily_average(timeDum,varDum); 
            plot(timeDaily,xDaily,'color',colors(j,:),'linewidth',1.2); hold on; box on
            hold on
        end
        set(gca,'ylim',[6 18]);ylabel('Temperature (\circC)')
        if matches(site_names{i},'TH042')
            set(gca,'xlim',[datenum(2005,1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(2005,1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2005:2:2026)
            text(datenum(2005,2,1),17,'a','fontsize',30)
        else
            set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(years(1),1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2000:2:2026)
            text(datenum(2000,2,1),17,'a','fontsize',30)
        end
        legend(string(eval(site_names{i}).tempDepth),'box','off','location','EastOutside');
        set(sb,'position',sbpos)
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        if isfield(eval(site_names{i}),'sal')
        ind = find(ismember(eval([site_names{i},'.tempDepth']),eval([site_names{i},'.salDepth'])));
        colors2 = colors(ind,:);
        subplot(4,1,2)
        for j = 1:length(eval([site_names{i},'.salDepth']))
            eval(['timeDum = ',site_names{i},'.time;'])
            eval(['varDum = ',site_names{i},'.sal(j,:);'])
            [timeDaily,xDaily] = daily_average(timeDum,varDum); 
            plot(timeDaily,xDaily,'color',colors2(j,:),'linewidth',1.2); hold on; box on
            hold on
        end
        set(gca,'ylim',[25 35]);ylabel('Salinity (psu)')
        if matches(site_names{i},'TH042')
            set(gca,'xlim',[datenum(2005,1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(2005,1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2005:2:2026)
            text(datenum(2005,2,1),34,'b','fontsize',30)
        else
            set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(years(1),1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2000:2:2026)
            text(datenum(2000,2,1),34,'b','fontsize',30)
        end
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        end
        if isfield(eval(site_names{i}),'oxy')
        subplot(4,1,3)
        eval(['timeDum = ',site_names{i},'.time;'])
        eval(['varDum = ',site_names{i},'.oxy;'])
        [timeDaily,xDaily] = daily_average(timeDum,varDum); 
        plot(timeDaily,xDaily,'color',colors2(end,:),'linewidth',1.2); hold on; box on
        set(gca,'ylim',[0 10]);ylabel('Oxygen (mg/L)')
        if matches(site_names{i},'TH042')
            set(gca,'xlim',[datenum(2005,1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(2005,1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2005:2:2026)
            text(datenum(2005,2,1),9,'c','fontsize',30)
        else
            set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(years(1),1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2000:2:2026)
            text(datenum(2000,2,1),9,'c','fontsize',30)
        end
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        end
        if isfield(eval(site_names{i}),'velNorth')
        ind = find(ismember(eval([site_names{i},'.tempDepth']),eval([site_names{i},'.velDepth'])));
        colors3 = colors(ind,:);
        sb = subplot(4,1,4); sbpos = get(sb,'position');
        for j = 1:length(eval([site_names{i},'.velDepth']))
            eval(['timeDum = ',site_names{i},'.time;'])
            eval(['varDum = ',site_names{i},'.velNorth(j,:);'])
            [timeDaily,vDaily] = daily_average(timeDum,varDum); 
            eval(['varDum = ',site_names{i},'.velEast(j,:);'])
            [timeDaily,uDaily] = daily_average(timeDum,varDum); 
            plot(timeDaily,zeros(1,length(timeDaily)),'k','linewidth',1,'HandleVisibility','off'); hold on
            quiver(timeDaily,zeros(1,length(timeDaily)),uDaily,vDaily,0,'.','color',colors2(j,:))
            hold on
        end
        set(gca,'ylim',[-50 50]);ylabel('Velocity (cm/s)')
        if matches(site_names{i},'TH042')
            set(gca,'xlim',[datenum(2005,1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(2005,1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2005:2:2026)
            text(datenum(2005,2,1),40,'d','fontsize',30)
        else
            set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)],...
                'xtick',datenum(years(1),1,1):730.5:datenum(years(end)+1,1,1),...
                'xticklabel',2000:2:2026)
            text(datenum(2000,2,1),40,'d','fontsize',30)
        end
        set(sb,'position',sbpos)
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        end
        tt = ['~/Desktop/OCNMS/Raw_Data/',site_names{i},'_FinalQC.png']; 
        saveas(gcf,tt)
    end
    clear S1 S2 S3 S4* S5 S6*
    
% Calculate smoothed daily climatologies
    window_start = 1; window_end = 365;
    ttime = eval([site_names{i},'.time']);
    ttemp = eval([site_names{i},'.temp']);
    for j = 1:length(eval([site_names{i},'.tempDepth']))
        [N,daily_mean,stddev,ci] = daily_clim(conf,ttemp(j,:),ttime,mean_window,window_start,window_end);
        N_temp(j,:) = N'; daily_mean_temp(j,:) = daily_mean';
        stddev_temp(j,:) = stddev'; ci_temp(j,:,:) = ci';
        ind1 = min(find(~isnan(daily_mean_temp(j,:))));
        ind2 = max(find(~isnan(daily_mean_temp(j,:))));
        daily_mean_temp(j,1:ind1+mean_window-1) = NaN; daily_mean_temp(j,ind2-mean_window+1:end) = NaN;
        stddev_temp(j,1:ind1+mean_window-1) = NaN; stddev_temp(j,ind2-mean_window+1:end) = NaN;
    end
    eval([site_names{i},'.tempClim =  daily_mean_temp;'])
    eval([site_names{i},'.tempStd =  stddev_temp;'])
    if isfield(eval(site_names{i}),'sal')
    stemp = eval([site_names{i},'.sal']);
    for j = 1:length(eval([site_names{i},'.salDepth']))
        [N,daily_mean,stddev,ci] = daily_clim(conf,stemp(j,:),ttime,mean_window,window_start,window_end);
        N_sal(j,:) = N'; daily_mean_sal(j,:) = daily_mean';
        stddev_sal(j,:) = stddev'; ci_sal(j,:,:) = ci';
        ind1 = min(find(~isnan(daily_mean_sal(j,:))));
        ind2 = max(find(~isnan(daily_mean_sal(j,:))));
        daily_mean_sal(j,1:ind1+mean_window-1) = NaN; daily_mean_sal(j,ind2-mean_window+1:end) = NaN;
        stddev_sal(j,1:ind1+mean_window-1) = NaN; stddev_sal(j,ind2-mean_window+1:end) = NaN;
    end
    eval([site_names{i},'.salClim =  daily_mean_sal;'])
    eval([site_names{i},'.salStd =  stddev_sal;'])
    end
    if isfield(eval(site_names{i}),'oxy')
    otemp = eval([site_names{i},'.oxy']);
    [N,daily_mean,stddev,ci] = daily_clim(conf,otemp,ttime,mean_window,window_start,window_end);
    N_oxy = N'; daily_mean_oxy = daily_mean';
    stddev_oxy = stddev'; ci_oxy = ci';
    ind1 = min(find(~isnan(daily_mean_oxy)));
    ind2 = max(find(~isnan(daily_mean_oxy)));
    daily_mean_oxy(1:ind1+mean_window-1) = NaN; daily_mean_oxy(ind2-mean_window+1:end) = NaN;
    stddev_oxy(1:ind1+mean_window-1) = NaN; stddev_oxy(ind2-mean_window+1:end) = NaN;
    eval([site_names{i},'.oxyClim =  daily_mean_oxy;'])
    eval([site_names{i},'.oxyStd =  stddev_oxy;'])
    end
    if isfield(eval(site_names{i}),'pressure')
    ptemp = eval([site_names{i},'.pressure']);
    for j = 1:length(eval([site_names{i},'.pressureDepth']))
        [N,daily_mean,stddev,ci] = daily_clim(conf,ptemp(j,:),ttime,mean_window,window_start,window_end);
        N_pressure(j,:) = N'; daily_mean_pressure(j,:) = daily_mean';
        stddev_pressure(j,:) = stddev'; ci_pressure(j,:,:) = ci';
        ind1 = min(find(~isnan(daily_mean_pressure(j,:))));
        ind2 = max(find(~isnan(daily_mean_pressure(j,:))));
        daily_mean_pressure(j,1:ind1+mean_window-1) = NaN; daily_mean_pressure(j,ind2-mean_window+1:end) = NaN;
        stddev_pressure(j,1:ind1+mean_window-1) = NaN; stddev_pressure(j,ind2-mean_window+1:end) = NaN;
    end
    eval([site_names{i},'.pressureClim =  daily_mean_pressure;'])
    eval([site_names{i},'.pressureStd =  stddev_pressure;'])
    end
    if isfield(eval(site_names{i}),'velNorth')
    vntemp = eval([site_names{i},'.velNorth']);
    vetemp = eval([site_names{i},'.velEast']);
    for j = 1:length(eval([site_names{i},'.velDepth']))
        [N,daily_mean,stddev,ci] = daily_clim(conf,vntemp(j,:),ttime,mean_window,window_start,window_end);
        N_nVel(j,:) = N'; daily_mean_nVel(j,:) = daily_mean';
        stddev_nVel(j,:) = stddev'; ci_nVel(j,:,:) = ci';
        ind1 = min(find(~isnan(daily_mean_nVel(j,:))));
        ind2 = max(find(~isnan(daily_mean_nVel(j,:))));
        daily_mean_nVel(j,1:ind1+mean_window-1) = NaN; daily_mean_nVel(j,ind2-mean_window+1:end) = NaN;
        stddev_nVel(j,1:ind1+mean_window-1) = NaN; stddev_nVel(j,ind2-mean_window+1:end) = NaN;
        [N,daily_mean,stddev,ci] = daily_clim(conf,vetemp(j,:),ttime,mean_window,window_start,window_end);
        N_eVel(j,:) = N'; daily_mean_eVel(j,:) = daily_mean';
        stddev_eVel(j,:) = stddev'; ci_eVel(j,:,:) = ci';
        ind1 = min(find(~isnan(daily_mean_eVel(j,:))));
        ind2 = max(find(~isnan(daily_mean_eVel(j,:))));
        daily_mean_eVel(j,1:ind1+mean_window-1) = NaN; daily_mean_eVel(j,ind2-mean_window+1:end) = NaN;
        stddev_eVel(j,1:ind1+mean_window-1) = NaN; stddev_eVel(j,ind2-mean_window+1:end) = NaN;
    end
    eval([site_names{i},'.velNorthClim =  daily_mean_nVel;'])
    eval([site_names{i},'.velNorthStd =  stddev_nVel;'])
    eval([site_names{i},'.velEastClim =  daily_mean_eVel;'])
    eval([site_names{i},'.velEastStd =  stddev_eVel;'])
    end
        
    if plot_post_check == 'y'
        dt = [0 31 59 90 120 151 181 212 243 273 304 334 365];
        dticks = (dt(1:end-1)+dt(2:end))/2;
        dticksLabs = ['Jan';'Feb';'Mar';'Apr';'May';'Jun';'Jul';'Aug';'Sep';'Oct';'Nov';'Dec']; 
        close all; figure(2);clf; set(gcf,'position',[1 400 1920 1000])
        sb = subplot(4,1,1); sbpos = get(sb,'position');
        for j = 1:length(eval([site_names{i},'.tempDepth']))
            eval(['plot(window_start:window_end,',site_names{i},'.tempClim(j,:),''color'',colors(j,:),''linewidth'',1.2);'])
            hold on; box on
        end
        set(gca,'ylim',[7 14]); ylabel('Temperature (\circC)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        legend(string(eval(site_names{i}).tempDepth),'box','off','location','eastoutside');
        set(sb,'position',sbpos)
        text(2,13,'a','fontsize',30)
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        if isfield(eval(site_names{i}),'sal')
        subplot(4,1,2)
        for j = 1:length(eval([site_names{i},'.salDepth']))
            eval(['plot(window_start:window_end,',site_names{i},'.salClim(j,:),''color'',colors2(j,:),''linewidth'',1.2);'])
            hold on; box on
        end
        set(gca,'ylim',[30 35]); ylabel('Salinity (psu)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        text(2,34.5,'b','fontsize',30)
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        end
        if isfield(eval(site_names{i}),'oxy')
        subplot(4,1,3)
        eval(['plot(window_start:window_end,',site_names{i},'.oxyClim,''color'',colors2(end,:),''linewidth'',1.2);'])
        box on
        set(gca,'ylim',[0 6]); ylabel('Oxygen (mg/L)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        text(2,5.5,'c','fontsize',30)
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        end
        if isfield(eval(site_names{i}),'velNorth')
        sb = subplot(4,1,4); sbpos = get(sb,'position');
        plot(window_start:window_end,zeros(1,length(window_start:window_end)),'k','linewidth',1,'HandleVisibility','off'); hold on
        eval(['vvarDum = ',site_names{i},'.velNorthClim;'])
        eval(['uvarDum = ',site_names{i},'.velEastClim;'])
        for j = 1:1
            quiver(window_start:window_end,zeros(1,length(window_start:window_end)),uvarDum(j,:),vvarDum(j,:),0,'.','color',colors2(j,:))
        end
        box on
        set(gca,'ylim',[-20 20]); ylabel('Velocity (cm/s)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        set(sb,'position',sbpos)
        text(2,15,'d','fontsize',30)
        set(gca,'fontsize',22,'linewidth',1); set(gcf,'color','white')
        end
        tt = ['~/Desktop/OCNMS/Raw_Data/',site_names{i},'_Clim.png']; 
        saveas(gcf,tt)
        
        if plot_check_clims == 'y'
        colors_test = cmocean('matter',length(years));
        dt = [0 31 59 90 120 151 181 212 243 273 304 334 365];
        dticks = (dt(1:end-1)+dt(2:end))/2;
        dticksLabs = ['Jan';'Feb';'Mar';'Apr';'May';'Jun';'Jul';'Aug';'Sep';'Oct';'Nov';'Dec']; 
        close all; figure(3);clf; set(gcf,'position',[1 400 1920 1000])
        timeDum = eval([site_names{i},'.time']);
        varDum = eval([site_names{i},'.temp(end,:)']);
        sb = subplot(4,1,1); sbpos = get(sb,'position');
        ind1 = min(find(~isnan(daily_mean_temp(end,:))));
        ind2 = max(find(~isnan(daily_mean_temp(end,:))));
        plot(window_start:window_end,daily_mean_temp(end,:),'color',[.75 .75 .75],'linewidth',2.5); hold on
        plot(ind1+mean_window:ind2-mean_window,daily_mean_temp(end,ind1+mean_window:ind2-mean_window),'k','linewidth',2.5)
        hold on; box on
        plot(window_start:window_end,squeeze(ci_temp(end,1,:)),'k','linewidth',1.2)
        plot(window_start:window_end,squeeze(ci_temp(end,2,:)),'k','linewidth',1.2)
        for j = 1:length(years)
            ind = find(timeDum >= datenum(years(j),1,1) & timeDum < datenum(years(j)+1,1,1));
            plot(timeDum(ind)-timeDum(ind(1)),varDum(ind),'color',colors_test(j,:)); hold on
        end
        set(gca,'ylim',[5 15]); ylabel('Temperature (\circC)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        set(gca,'fontsize',18,'linewidth',1); set(gcf,'color','white')
        if isfield(eval(site_names{i}),'sal')
        varDum = eval([site_names{i},'.sal(2,:)']);
        sb = subplot(4,1,2); sbpos = get(sb,'position');
        ind1 = min(find(~isnan(daily_mean_sal(2,:))));
        ind2 = max(find(~isnan(daily_mean_sal(2,:))));
        plot(window_start:window_end,daily_mean_sal(2,:),'color',[.75 .75 .75],'linewidth',2.5); hold on
        plot(ind1+mean_window:ind2-mean_window,daily_mean_sal(2,ind1+mean_window:ind2-mean_window),'k','linewidth',2.5)
        hold on; box on
        plot(window_start:window_end,squeeze(ci_sal(2,1,:)),'k','linewidth',1.2)
        plot(window_start:window_end,squeeze(ci_sal(2,2,:)),'k','linewidth',1.2)
        for j = 1:length(years)
            ind = find(timeDum >= datenum(years(j),1,1) & timeDum < datenum(years(j)+1,1,1));
            plot(timeDum(ind)-timeDum(ind(1)),varDum(ind),'color',colors_test(j,:)); hold on
        end
        set(gca,'ylim',[30 35]); ylabel('Salinity (psu)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        set(gca,'fontsize',18,'linewidth',1); set(gcf,'color','white')
        end
        if isfield(eval(site_names{i}),'oxy')
        varDum = eval([site_names{i},'.oxy']);
        sb = subplot(4,1,3); sbpos = get(sb,'position');
        ind1 = min(find(~isnan(daily_mean_oxy)));
        ind2 = max(find(~isnan(daily_mean_oxy)));
        plot(window_start:window_end,daily_mean_oxy,'color',[.75 .75 .75],'linewidth',2.5); hold on
        plot(ind1+mean_window:ind2-mean_window,daily_mean_oxy(ind1+mean_window:ind2-mean_window),'k','linewidth',2.5)
        hold on; box on
        plot(window_start:window_end,ci_oxy(1,:),'k','linewidth',1.2)
        plot(window_start:window_end,ci_oxy(2,:),'k','linewidth',1.2)
        for j = 1:length(years)
            ind = find(timeDum >= datenum(years(j),1,1) & timeDum < datenum(years(j)+1,1,1));
            plot(timeDum(ind)-timeDum(ind(1)),varDum(ind),'color',colors_test(j,:)); hold on
        end
        set(gca,'ylim',[0 8]); ylabel('Oxygen (mg/L)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        set(gca,'fontsize',18,'linewidth',1); set(gcf,'color','white')
        end
        if isfield(eval(site_names{i}),'velNorth')
        varDum = eval([site_names{i},'.velNorth']);
        sb = subplot(4,1,4); sbpos = get(sb,'position');
        ind1 = min(find(~isnan(daily_mean_nVel)));
        ind2 = max(find(~isnan(daily_mean_nVel)));
        plot(window_start:window_end,daily_mean_nVel,'color',[.75 .75 .75],'linewidth',2.5); hold on
        plot(ind1+mean_window:ind2-mean_window,daily_mean_nVel(ind1+mean_window:ind2-mean_window),'k','linewidth',2.5)
        hold on; box on
        plot(window_start:window_end,ci_nVel(1,:),'k','linewidth',1.2)
        plot(window_start:window_end,ci_nVel(2,:),'k','linewidth',1.2)
        for j = 1:length(years)
            ind = find(timeDum >= datenum(years(j),1,1) & timeDum < datenum(years(j)+1,1,1));
            plot(timeDum(ind)-timeDum(ind(1)),varDum(ind),'color',colors_test(j,:)); hold on
        end
        set(gca,'ylim',[-50 50]); ylabel('Velocity (cm/s)')
        set(gca, 'XTick', dt, 'XLim', [0 365],'XTickLabel', dticksLabs)
        set(gca,'fontsize',18,'linewidth',1); set(gcf,'color','white')
        end
        end
    end
    clear N_temp daily_mean_temp stddev_temp ci_temp N_sal daily_mean_sal stddev_sal ci_sal
    clear N_oxy daily_mean_oxy stddev_oxy ci_oxy N daily_mean stddev ci ttemp stemp otemp ttime
    clear N_nvel N_evel daily_mean_nVel daily_mean_eVel stddev_Nvel stddev_eVel ci_nVel ci_eVel vtemp
end

% save full mooring structure to matlab files for easy loading/plotting
tt = ['OCNMS_Moorings_Fully_Processed_Structures_',num2str(years(1)),'_',num2str(years(end)),'_V3.mat'];
save(tt,'CA015','CA042','CA065','CA100','CE015','CE042','CE065','KL015','KL027','KL050','MB015','MB042','TH015','TH042','TH065')

end


