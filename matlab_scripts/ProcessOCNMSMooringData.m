% This script loads the indivual annual matlab files from the OCNMS website
% and those provided by NOAA personnel and saves the data in 
% sequential time cell arrays to be analyzed and plotted.  All file/data
% types except fluorescence (F,FN,FTN) are loaded.

%%% t_ Temp throughout water column, from 1m above bottom to 1m below surface
%%% t39_ Temp 1m above the bottom starting in 2019, every 2 or 10 mins
%%% ctpo_ Temp, Conductivity, pressure, DO 1m above bottom (optical DO starting in 2019)
%%% ctp_ Temp, Conductivity, pressure 1m above bottom
%%% cto_ Temp, Conductivity, DO 1m above bottom starting in 2012
%%% ct_ Temp and Conductivity 1m above bottom or 4m below MLLW
% [ct_ and cto_ do not have pressure sensors, and all computed parameters 
% (conductivity, salinity, density) are calculated assuming a pressure of 
% (MLLW depth at site) – (altitude). This is usually less than the actual pressure, 
% but resulting errors are small.]
%%% vt_ Horizontal velocity and temp 4m below MLLW 
% [Directional accuracy is likely much less than stated, 
% as the compasses must be calibrated on-site whenever the batteries are  
% changed, and we have no way to check the accuracy.]
%%% f_, ftn_ fn_ Fluorescence, Temp, Nephelometry 4m below MLLW
% [Temperature was not processed prior to 2010. All fluorescence
% measurements must be calibrated with local samples to be accurate, 
% which OCNMS does not do.]

% ALL DATES AND TIMES PRIOR TO 2014 ARE PDT (UTC-7)!!!!! 
% STARTING IN 2014, DATES AND TIMES ARE UTC.

% Recent names are of the format: PPP_TTDDD_YYMMDD_AAA 
% PPP (1 to 4 characters) describes the parameters measured
% TT is the transect location 
% DDD is the nominal MLLW depth at the mooring 
% YYMMDD is the day (PDT or UTC) that particular instrument was deployed 
% AAA is the altitude above bottom for the instrument.

% “lpdata” for 2010 and on contains all the variables in “data”, 
% except for “time”, as low-pass filtered versions. 

% Created by Brandy Cervantes

clear; close all
addpath('~/Desktop/OCNMS','/Users/kuebelb/Desktop/NHLine','/Users/kuebelb/Desktop/NHLine/ADCP_OOI','/Users/kuebelb/Desktop/NHLine/Bottom_Pressure')
addpath('~/Documents/MATLAB/gsw_matlab_v3_06_15','~/Documents/MATLAB/gsw_matlab_v3_06_15/library')
filepath = ('~/Desktop/OCNMS/OCNMS_Moorings');
files = dir(filepath);  

load_data = 'y';                    % 'y' to load all original data files, 
                                    % 'n' to load my concatenated .mat
                                    % file for adding a new year of data to dataset
years = string(2000:1:2025);        % Begins in 2000
plot_temp_annually = 'n';
plot_koehlinger = 'n';
plot_by_site = 'n';
save_simone = 'n';

% Create structures for each site with the following format:
% site.inst.variable(time x altitude)
% site.inst.altitude
% site.inst.time

switch load_data
    case 'y'
count = 1;
for i = 1:length(files)
    chk = startsWith(files(i).name,years);
    if chk == 1
        load(files(i).name)
        C = who('-file',files(i).name);
        for j = 1:length(C)
            if ~strcmp(char(C(j,:)),'ans')
            site{count} = char(extractBetween(C(j,:),'_','_'));
            full_name{count} = char(C(j,:));
            eval(['data{count} = ',char(C(j,:)),'.data;'])
            count = count+1;
            end
        end
    end
end
clear chk count

% Isolate files with the instruments we're interested in 
inst_types = {'CT','CTO','CTP','CTPO','T','VT','T39'};
ind_sites_of_interest = find(startsWith(full_name,inst_types));
full_sites_of_interest = full_name(ind_sites_of_interest);
data = data(ind_sites_of_interest);
sites_of_interest1 = cell(1,length(full_sites_of_interest));
start_dates = ones(1,length(full_sites_of_interest));
for i = 1:length(full_sites_of_interest)
    sites_of_interest1{i} = erase(char(full_sites_of_interest{i}),digitsPattern(6));
    dum = char(extract(char(full_sites_of_interest{i}),digitsPattern(6)));
    start_dates(i) = datenum(str2num(['20',dum(1:2)]),str2num(dum(3:4)),str2num(dum(5:6)));
end
[sites_of_interest,IA,IC] = unique(sites_of_interest1); ll = length(sites_of_interest);
deploy_dates = cell(1,length(IA));
for i = 1:length(IA)
    ind = find(matches(sites_of_interest1, sites_of_interest1{IA(i)}));
    deploy_dates{i} = start_dates(ind);
end

% Read sequential files for each site/instrument and concatenate
dum_time = cell(1,ll); dum_temp = cell(1,ll); dum_sal = cell(1,ll);
dum_pres = cell(1,ll); dum_oxy = cell(1,ll); dum_depth = cell(1,ll);
dum_vn = cell(1,ll); dum_ve = cell(1,ll); dum_spd = cell(1,ll); dum_dir = cell(1,ll);
for i = 1:ll
    str = erase(full_sites_of_interest,digitsPattern(6));
    pat1 = char(extractBefore(sites_of_interest{i},'__'));
    pat2 = char(extractAfter(sites_of_interest{i},'__'));
    ind = find(startsWith(str,pat1) & endsWith(str,pat2));
    for j = 1:length(ind)
        time_temp = data{ind(j)}.time;
        % Adjust time stamp from PDT to GMT prior to 2014 cruises
        % Note I was incorrectly using PST and adding 8 hours before Kathy
        % reminded me time is in PDT, not PST
        if time_temp(1) < datenum(2014,1,1)
            time_temp = time_temp + 7/24;
        end
        dum_time{i} = [dum_time{i}; time_temp];
            switch extractBefore(sites_of_interest{i},'_')
                case {'T';'T39'}
                    dum_temp{i} = [dum_temp{i}; data{ind(j)}.temp];
                case {'CT'}
                    dum_temp{i} = [dum_temp{i}; data{ind(j)}.temp];
                    dum_sal{i} = [dum_sal{i}; data{ind(j)}.sal];
                case {'CTP'}
                    dum_temp{i} = [dum_temp{i}; data{ind(j)}.temp];
                    dum_sal{i} = [dum_sal{i}; data{ind(j)}.sal];
                    dum_pres{i} = [dum_pres{i}; data{ind(j)}.pres];
                case {'CTO'}
                    dum_temp{i} = [dum_temp{i}; data{ind(j)}.temp];
                    dum_sal{i} = [dum_sal{i}; data{ind(j)}.sal];
                    dum_oxy{i} = [dum_oxy{i}; data{ind(j)}.oxy_mg];
                    dum_pres{i} = [dum_pres{i}; data{ind(j)}.pres];
                case {'CTPO'}
                    dum_temp{i} = [dum_temp{i}; data{ind(j)}.temp];
                    dum_sal{i} = [dum_sal{i}; data{ind(j)}.sal];
                    dum_oxy{i} = [dum_oxy{i}; data{ind(j)}.oxy_mg];
                    dum_depth{i} = [dum_depth{i}; data{ind(j)}.depth];
                case 'VT'
                    if isfield(data{ind(j)},'STEMP')
                        dum_temp{i} = [dum_temp{i}; data{ind(j)}.STEMP];
                    else
                        dum_temp{i} = [dum_temp{i}; NaN(length(data{ind(j)}.time),1)];
                    end
                    dum_vn{i} = [dum_vn{i}; data{ind(j)}.VN];
                    dum_ve{i} = [dum_ve{i}; data{ind(j)}.VE];
                    if isfield(data{ind(j)},'ASPD')
                        dum_spd{i} = [dum_spd{i}; data{ind(j)}.ASPD];
                    else
                        dum_spd{i} = [dum_spd{i}; data{ind(j)}.AVSPD];
                    end
                    dum_dir{i} = [dum_dir{i}; data{ind(j)}.AVDIR];
            end
    end
end
clear str pat1 pat2

% Fill structures named after sites with corresponding data types for each
% instrument with dimensions of altitude and time 
site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065';'CA100'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};
lat_sites = [48.3254; 48.324; ...
             48.1663; 48.166; 48.1659; 48.165; ...
             47.8762; 47.8755; 47.8748; ...
             47.6008; 47.5946; 47.5933; ...
             47.3542; 47.3531; 47.3528];
timeStep = 10/(24*60);  % Resolution of Oxygen data (data saved for Simone Alin)
% timeStep = 5/(24*60);  % Actual resolution of most of the data (5 minutes)
% timeStep = 1/24;      % Hourly time step 
time = datenum(str2double(years(1)),1,1):timeStep:datenum(str2double(years(end)),12,31,23,0,0);
maxGap = 1.5;
time_temp = (time(1):1:time(end))';
for i = 1:length(site_names)
    eval([site_names{i},' = struct([]);']); site_names{i}
    ind_sites = find(contains(sites_of_interest,site_names{i}));
    inst = cell(1,length(ind_sites)); alt = cell(1,length(ind_sites));
    temp = cell(1,length(ind_sites)); sal = cell(1,length(ind_sites));
    pres = cell(1,length(ind_sites)); oxy = cell(1,length(ind_sites));
    depth = cell(1,length(ind_sites)); vn = cell(1,length(ind_sites));
    ve = cell(1,length(ind_sites)); dd = cell(1,length(ind_sites));
    spd = cell(1,length(ind_sites)); dir = cell(1,length(ind_sites));
    for j = 1:length(ind_sites)
        inst{j} = char(extractBefore(sites_of_interest{ind_sites(j)},'_'));
        alt{j} = char(extractAfter(sites_of_interest{ind_sites(j)},'__'));
        dd{j} = deploy_dates{ind_sites(j)};
        temp{j} = dum_temp{ind_sites(j)};
        sal{j} = dum_sal{ind_sites(j)};
        pres{j} = dum_pres{ind_sites(j)};
        oxy{j} = dum_oxy{ind_sites(j)};
        depth{j} = dum_depth{ind_sites(j)};
        vn{j} = dum_vn{ind_sites(j)};
        ve{j} = dum_ve{ind_sites(j)};
        spd{j} = dum_spd{ind_sites(j)};
        dir{j} = dum_dir{ind_sites(j)};
    end
    inst_unique = unique(inst);
    for j = 1:length(inst_unique)
        ind_altRange = find(matches(inst,inst_unique(j)));
        % Fill time variable
        eval([site_names{i},'(1).',char(inst_unique(j)),'.time = zeros(length(time),1);'])
        eval([site_names{i},'(1).',char(inst_unique(j)),'.time = time;'])
        % Initiate and fill variables
        eval([site_names{i},'(1).',char(inst_unique(j)),'.altitude = zeros(1,length(ind_altRange));'])
        eval([site_names{i},'(1).',char(inst_unique(j)),'.depth = zeros(1,length(ind_altRange));'])
        eval([site_names{i},'(1).',char(inst_unique(j)),'.temp = zeros(length(time),length(ind_altRange));'])
        eval([site_names{i},'(1).',char(inst_unique(j)),'.temp_daily = zeros(length(time_temp),length(ind_altRange));'])
        nom_depth = str2double(site_names{i}(3:5));
        for k = 1:length(ind_altRange)
            eval([site_names{i},'(1).',char(inst_unique(j)),'.altitude(k) = str2double(alt(ind_altRange(k)));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.deploy_dates{k} = dd(ind_altRange(k));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.depth(k) = nom_depth - str2double(alt(ind_altRange(k)));'])
            if k==length(ind_altRange) && strcmp(inst_unique(j),'T')
                eval([site_names{i},'(1).',char(inst_unique(j)),'.depth(k) = 1'])
            end
            orig_time = cell2mat(dum_time(ind_sites(ind_altRange(k))));
            [B,I]= unique_and_sort(orig_time);
            A = cell2mat(temp(ind_altRange(k)));
            if ~isempty(A)
                temp_filled = FillData3(B,A(I),maxGap,time);
            else
                temp_filled = NaN(length(time),1);
            end
            [time_daily,temp_daily] = daily_average(time,temp_filled);
            eval([site_names{i},'(1).',char(inst_unique(j)),'.temp(:,k) = temp_filled;'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.temp_daily(:,k) = temp_daily;'])            
        end
        eval([site_names{i},'(1).',char(inst_unique(j)),'.time_daily = zeros(length(time_daily),1);'])
        eval([site_names{i},'(1).',char(inst_unique(j)),'.time_daily = time_daily;'])            
        inst_loop = char(inst_unique(j));
        if matches(inst_loop,'CT')
            eval([site_names{i},'(1).',char(inst_unique(j)),'.sal = zeros(length(time),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.sal_daily = zeros(length(time_temp),length(ind_altRange));'])
                for k = 1:length(ind_altRange)
                    orig_time = cell2mat(dum_time(ind_sites(ind_altRange(k))));
                    [B,I]= unique_and_sort(orig_time);
                    A = cell2mat(sal(ind_altRange(k)));
                    sal_filled = FillData3(B,A(I),maxGap,time);
                    [~,sal_daily] = daily_average(time,sal_filled);
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.sal(:,k) = sal_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.sal_daily(:,k) = sal_daily;'])
                end
        end
        if contains(inst_loop,'CTP')
            eval([site_names{i},'(1).',char(inst_unique(j)),'.sal = zeros(length(time),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.sal_daily = zeros(length(time_temp),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.pres = zeros(length(time),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.pres_daily = zeros(length(time_temp),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy = zeros(length(time),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy_daily = zeros(length(time_temp),length(ind_altRange));'])
               for k = 1:length(ind_altRange)
                    orig_time = cell2mat(dum_time(ind_sites(ind_altRange(k))));
                    [B,I]= unique_and_sort(orig_time);
                    A = cell2mat(sal(ind_altRange(k)));
                    sal_filled = FillData3(B,A(I),maxGap,time);
                    if matches(inst_loop,'CTPO')
                        A = cell2mat(depth(ind_altRange(k)));
                        depth_filled = FillData3(B,A(I),maxGap,time);
                        good_range = [nanmean(depth_filled) - 3*nanstd(depth_filled) nanmean(depth_filled) + 3*nanstd(depth_filled)];
                        depth_filled(find(depth_filled < good_range(1) | depth_filled > good_range(2))) = NaN;
                        pres_filled = gsw_p_from_z(-depth_filled,lat_sites(i));
                        A = cell2mat(oxy(ind_altRange(k)));
                        oxy_filled = FillData3(B,A(I),maxGap,time);
                        [~,oxy_daily] = daily_average(time,oxy_filled);
                        eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy(:,k) = oxy_filled;'])
                        eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy_daily(:,k) = oxy_daily;'])            
                   else
                        A = cell2mat(pres(ind_altRange(k)));
                        pres_filled = FillData3(B,A(I),maxGap,time);
                    end
                    [~,sal_daily] = daily_average(time,sal_filled);
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.sal(:,k) = sal_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.sal_daily(:,k) = sal_daily;'])            
                    [~,pres_daily] = daily_average(time,pres_filled);
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.pres(:,k) = pres_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.pres_daily(:,k) = pres_daily;'])            
                end
        end
        if contains(inst_loop,'CTO')
            eval([site_names{i},'(1).',char(inst_unique(j)),'.sal = zeros(length(time),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.sal_daily = zeros(length(time_temp),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy = zeros(length(time),length(ind_altRange));'])
            eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy_daily = zeros(length(time_temp),length(ind_altRange));'])
                for k = 1:length(ind_altRange)
                    orig_time = cell2mat(dum_time(ind_sites(ind_altRange(k))));
                    [B,I]= unique_and_sort(orig_time);
                    A = cell2mat(sal(ind_altRange(k)));
                    sal_filled = FillData3(B,A(I),maxGap,time);
                    A = cell2mat(oxy(ind_altRange(k)));
                    oxy_filled = FillData3(B,A(I),maxGap,time);
                    [~,sal_daily] = daily_average(time,sal_filled);
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.sal(:,k) = sal_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.sal_daily(:,k) = sal_daily;'])            
                    [~,oxy_daily] = daily_average(time,oxy_filled);
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy(:,k) = oxy_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.oxy_daily(:,k) = oxy_daily;'])            
                end
        end
        if contains(inst_loop,'VT')
                eval([site_names{i},'(1).',char(inst_unique(j)),'.vn = zeros(length(time),length(ind_altRange));'])
                eval([site_names{i},'(1).',char(inst_unique(j)),'.ve = zeros(length(time),length(ind_altRange));'])
                eval([site_names{i},'(1).',char(inst_unique(j)),'.spd = zeros(length(time),length(ind_altRange));'])
                eval([site_names{i},'(1).',char(inst_unique(j)),'.dir = zeros(length(time),length(ind_altRange));'])
                eval([site_names{i},'(1).',char(inst_unique(j)),'.vn_daily = zeros(length(time_temp),length(ind_altRange));'])
                eval([site_names{i},'(1).',char(inst_unique(j)),'.ve_daily = zeros(length(time_temp),length(ind_altRange));'])
                eval([site_names{i},'(1).',char(inst_unique(j)),'.spd_daily = zeros(length(time_temp),length(ind_altRange));'])
                eval([site_names{i},'(1).',char(inst_unique(j)),'.dir_daily = zeros(length(time_temp),length(ind_altRange));'])
                for k = 1:length(ind_altRange)
                    orig_time = cell2mat(dum_time(ind_sites(ind_altRange(k))));
                    [B,I]= unique_and_sort(orig_time);
                    A = cell2mat(vn(ind_altRange(k)));
                    vn_filled = FillData3(B,A(I),maxGap,time);
                    A = cell2mat(ve(ind_altRange(k)));
                    ve_filled = FillData3(B,A(I),maxGap,time);
                    A = cell2mat(spd(ind_altRange(k)));
                    spd_filled = FillData3(B,A(I),maxGap,time);
                    A = cell2mat(dir(ind_altRange(k)));
                    dir_filled = FillData3(B,A(I),maxGap,time);
                    [~,vn_daily] = daily_average(time,vn_filled);
                    [~,ve_daily] = daily_average(time,ve_filled);
                    [~,spd_daily] = daily_average(time,spd_filled);
                    [~,dir_daily] = daily_average(time,dir_filled);
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.vn(:,k) = vn_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.ve(:,k) = ve_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.spd(:,k) = spd_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.dir(:,k) = dir_filled;'])
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.vn_daily(:,k) = vn_daily;'])            
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.ve_daily(:,k) = ve_daily;'])            
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.spd_daily(:,k) = spd_daily;'])            
                    eval([site_names{i},'(1).',char(inst_unique(j)),'.dir_daily(:,k) = dir_daily;'])            
                end
        end
    end
end

file = '~/Desktop/OCNMS/OCNMS_Moorings/ocnms_moorings_historical.csv';
LOCS = readtable(file);
CA015.Location = LOCS(find(matches(LOCS.StationID,'CA1') | matches(LOCS.StationID,'CA015')),:);
CA042.Location = LOCS(find(matches(LOCS.StationID,'CA2') | matches(LOCS.StationID,'CA042')),:);
CA065.Location = LOCS(find(matches(LOCS.StationID,'CA065')),:);
CA100.Location = LOCS(find(matches(LOCS.StationID,'CA100')),:);
CE015.Location = LOCS(find(matches(LOCS.StationID,'CE1') | matches(LOCS.StationID,'CE015')),:);
CE042.Location = LOCS(find(matches(LOCS.StationID,'CE2') | matches(LOCS.StationID,'CE042')),:);
CE065.Location = LOCS(find(matches(LOCS.StationID,'CE065')),:);
KL015.Location = LOCS(find(matches(LOCS.StationID,'KL1') | matches(LOCS.StationID,'KL015')),:);
KL027.Location = LOCS(find(matches(LOCS.StationID,'KL2') | matches(LOCS.StationID,'KL027')),:);
KL050.Location = LOCS(find(matches(LOCS.StationID,'KL050')),:);
MB015.Location = LOCS(find(matches(LOCS.StationID,'MB1') | matches(LOCS.StationID,'MB015')),:);
MB042.Location = LOCS(find(matches(LOCS.StationID,'MB2') | matches(LOCS.StationID,'MB042')),:);
TH015.Location = LOCS(find(matches(LOCS.StationID,'TH1') | matches(LOCS.StationID,'TH015')),:);
TH042.Location = LOCS(find(matches(LOCS.StationID,'TH2') | matches(LOCS.StationID,'TH042')),:);
TH065.Location = LOCS(find(matches(LOCS.StationID,'TH065')),:);

clear CT_* CTO_* CTPO_* CTP_* F_* FN_* FTN_* T39_* T_* VT_*
clear dum_* ind_* vn ve temp sal oxy pres depth C count chk data time timeStep
clear temp_daily temp_filled sal_daily sal_filled oxy_daily oxy_filled dd deploy_dates
clear pres_daily pres_filled depth depth_filled ve_daily ve_filled vn_daily vn_filled
clear spd_daily spd_filled dir_daily dir_filled
clear min_time max_time orig_time time_daily time_temp good_range files nom_depth

savefile = ['~/Desktop/OCNMS/OCNMS_Moorings/OCNMSMooringDataBySite_',char(years(1)),'_',char(years(end)),'.mat'];
save(savefile,...
    'MB015','MB042','CA015','CA042','CA065','CA100','TH015','TH042','TH065',...
    'KL015','KL027','KL050','CE015','CE042','CE065')

    case 'n'
        
loadfile = ['~/Desktop/OCNMS/OCNMS_Moorings/OCNMSMooringDataBySite_',char(years(1)),'_',char(years(end)),'.mat'];
load(loadfile)
site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065';'CA100'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};
end

% Data are now organized as structures with site.instrument.fields
% Combine all similar datatypes to have one stream for each field at each site
temp_inst = {'CTPO','CTP','CTO','CT','T','VT','T39'};
sal_inst = {'CTPO','CTP','CTO','CT'};
oxy_inst = {'CTPO','CTO'};
pres_inst = {'CTPO','CTP'};
vn_inst = {'VT'};
temp = cell(1,length(site_names)); temp_daily = cell(1,length(site_names)); 
sal = cell(1,length(site_names)); sal_daily = cell(1,length(site_names)); 
oxy = cell(1,length(site_names)); oxy_daily = cell(1,length(site_names)); 
pres = cell(1,length(site_names)); pres_daily = cell(1,length(site_names)); 
vn = cell(1,length(site_names)); vn_daily = cell(1,length(site_names)); 
ve = cell(1,length(site_names)); ve_daily = cell(1,length(site_names)); 
spd = cell(1,length(site_names)); spd_daily = cell(1,length(site_names)); 
dir = cell(1,length(site_names)); dir_daily = cell(1,length(site_names)); 
time = CA015.T.time; time_daily = CA015.T.time_daily;
for i = 1:length(site_names)
    nom_depth(i) = str2double(site_names{i}(3:5));
    eval(['fields = fieldnames(',site_names{i},');'])
    check_alt = []; check_d = [];
    for ii = 1:length(fields)-1
        eval(['ll = length(',site_names{i},'.',fields{ii},'.altitude);'])
        eval(['check_alt = [check_alt ',site_names{i},'.',fields{ii},'.altitude];'])
        eval(['check_d = [check_d ',site_names{i},'.',fields{ii},'.depth];'])
    end
    altitude{i} = unique(check_alt); altitude{i} = fliplr(altitude{i});
    depth{i} = unique(check_d); 
    temp{i} = NaN(length(temp_inst),length(altitude{i}),length(time));
    sal{i} = NaN(length(sal_inst),length(altitude{i}),length(time));
    oxy{i} = NaN(length(oxy_inst),length(altitude{i}),length(time));
    pres{i} = NaN(length(pres_inst),length(altitude{i}),length(time));
    vn{i} = NaN(length(vn_inst),length(altitude{i}),length(time));
    ve{i} = NaN(length(vn_inst),length(altitude{i}),length(time));
    spd{i} = NaN(length(vn_inst),length(altitude{i}),length(time));
    dir{i} = NaN(length(vn_inst),length(altitude{i}),length(time));
    temp_daily{i} = NaN(length(temp_inst),length(altitude{i}),length(time_daily));
    sal_daily{i} = NaN(length(sal_inst),length(altitude{i}),length(time_daily));
    oxy_daily{i} = NaN(length(oxy_inst),length(altitude{i}),length(time_daily));
    pres_daily{i} = NaN(length(pres_inst),length(altitude{i}),length(time_daily));
    vn_daily{i} = NaN(length(vn_inst),length(altitude{i}),length(time_daily));
    ve_daily{i} = NaN(length(vn_inst),length(altitude{i}),length(time_daily));
    spd_daily{i} = NaN(length(vn_inst),length(altitude{i}),length(time_daily));
    dir_daily{i} = NaN(length(vn_inst),length(altitude{i}),length(time_daily));
    for j = 1:length(temp_inst)
        eval(['check = isfield(',site_names{i},',char(temp_inst(j)));']) 
        if check == 1
            for k = 1:length(altitude{i})
                eval(['ind = find(',site_names{i},'.',char(temp_inst(j)),'.altitude == altitude{i}(k));'])
                if ~isempty(ind)
                    eval(['temp{i}(j,k,:) = ',site_names{i},'.',char(temp_inst(j)),'.temp(:,ind);'])
                    eval(['temp_daily{i}(j,k,:) = ',site_names{i},'.',char(temp_inst(j)),'.temp_daily(:,ind);'])
                end
            end
        end
    end
    for j = 1:length(sal_inst)
        eval(['check = isfield(',site_names{i},',char(sal_inst(j)));']) 
        if check == 1
            for k = 1:length(altitude{i})
                eval(['ind = find(',site_names{i},'.',char(temp_inst(j)),'.altitude == altitude{i}(k));'])
                if ~isempty(ind)
                    eval(['sal{i}(j,k,:) = ',site_names{i},'.',char(sal_inst(j)),'.sal(:,ind);'])
                    eval(['sal_daily{i}(j,k,:) = ',site_names{i},'.',char(sal_inst(j)),'.sal_daily(:,ind);'])
                end
            end
        end
    end
    for j = 1:length(oxy_inst)
        eval(['check = isfield(',site_names{i},',char(oxy_inst(j)));']) 
        if check == 1
            for k = 1:length(altitude{i})
                eval(['ind = find(',site_names{i},'.',char(oxy_inst(j)),'.altitude == altitude{i}(k));'])
                if ~isempty(ind)
                    eval(['oxy{i}(j,k,:) = ',site_names{i},'.',char(oxy_inst(j)),'.oxy(:,ind);'])
                    eval(['oxy_daily{i}(j,k,:) = ',site_names{i},'.',char(oxy_inst(j)),'.oxy_daily(:,ind);'])
                end
            end
        end
    end
     for j = 1:length(pres_inst)
        eval(['check = isfield(',site_names{i},',char(pres_inst(j)));']) 
        if check == 1
            for k = 1:length(altitude{i})
                eval(['ind = find(',site_names{i},'.',char(pres_inst(j)),'.altitude == altitude{i}(k));'])
                if ~isempty(ind)
                    eval(['pres{i}(j,k,:) = ',site_names{i},'.',char(pres_inst(j)),'.pres(:,ind);'])
                    eval(['pres_daily{i}(j,k,:) = ',site_names{i},'.',char(pres_inst(j)),'.pres_daily(:,ind);'])
                end
            end
        end
    end
   for j = 1:length(vn_inst)
        eval(['check = isfield(',site_names{i},',char(vn_inst(j)));']) 
        if check == 1
            for k = 1:length(altitude{i})
                eval(['ind = find(',site_names{i},'.',char(vn_inst(j)),'.altitude == altitude{i}(k));'])
                if ~isempty(ind)
                    eval(['vn{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.vn(:,ind);'])
                    eval(['vn_daily{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.vn_daily(:,ind);'])
                    eval(['ve{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.ve(:,ind);'])
                    eval(['ve_daily{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.ve_daily(:,ind);'])
                    eval(['spd{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.spd(:,ind);'])
                    eval(['spd_daily{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.spd_daily(:,ind);'])
                    eval(['dir{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.dir(:,ind);'])
                    eval(['dir_daily{i}(j,k,:) = ',site_names{i},'.',char(vn_inst(j)),'.dir_daily(:,ind);'])
                end
            end
        end
    end
end

% For now, take mean of all instruments - later prioritize SBE instruments 
for i = 1:length(site_names)
    Ctemp{i} = squeeze(nanmean(temp{i},1))';
    Ctemp_daily{i} = squeeze(nanmean(temp_daily{i},1))';
    Csal{i} = squeeze(nanmean(sal{i},1))';
    Csal_daily{i} = squeeze(nanmean(sal_daily{i},1))';
    Coxy{i} = squeeze(nanmean(oxy{i},1))';
    Coxy_daily{i} = squeeze(nanmean(oxy_daily{i},1))';
    Cpres{i} = squeeze(nanmean(pres{i},1))';
    Cpres_daily{i} = squeeze(nanmean(pres_daily{i},1))';
    Cvn{i} = squeeze(nanmean(vn{i},1))';
    Cvn_daily{i} = squeeze(nanmean(vn_daily{i},1))';
    Cve{i} = squeeze(nanmean(ve{i},1))';
    Cve_daily{i} = squeeze(nanmean(ve_daily{i},1))';
    Cspd{i} = squeeze(nanmean(spd{i},1))';
    Cspd_daily{i} = squeeze(nanmean(spd_daily{i},1))';
    Cdir{i} = squeeze(nanmean(dir{i},1))';
    Cdir_daily{i} = squeeze(nanmean(dir_daily{i},1))';
end
temp = Ctemp; temp_daily = Ctemp_daily; 
sal = Csal; sal_daily = Csal_daily; 
oxy = Coxy; oxy_daily = Coxy_daily; 
pres = Cpres; pres_daily = Cpres_daily; 
vn = Cvn; vn_daily = Cvn_daily; 
ve = Cve; ve_daily = Cve_daily; 
spd = Cspd; spd_daily = Cspd_daily; 
dir = Cdir; dir_daily = Cdir_daily; 
clear Ctemp Ctemp_daily Csal Csal_daily Coxy Coxy_daily Cpres Cpres_daily Cvn Cvn_daily Cve Cve_daily Cspd Cspd_daily Cdir Cdir_daily

savefile = ['~/Desktop/OCNMS/OCNMS_Moorings/OCNMSMooringDataWithSites_',char(years(1)),'_',char(years(end)),'.mat'];
save(savefile,...
    'MB015','MB042','CA015','CA042','CA065','CA100','TH015','TH042','TH065',...
    'KL015','KL027','KL050','CE015','CE042','CE065',...
    'site_names','time','temp','sal','oxy','pres','vn','ve','spd','dir','depth',...
    'time_daily','temp_daily','sal_daily','oxy_daily','pres_daily',...
    'vn_daily','ve_daily','spd_daily','dir_daily')

file = '~/Desktop/OCNMS/OCNMS_Moorings/ocnms_moorings_historical.csv';
LOCS = readtable(file);
for i = 1:length(site_names)
    T = LOCS(find(matches(LOCS.StationID,site_names{i})),:);
    latitude(i) = mode(T.Latitude);
    longitude(i) = mode(T.Longitude);
end
clear LOCS T

savefile = ['~/Desktop/OCNMS/OCNMS_Moorings/OCNMSMooringData_',char(years(1)),'_',char(years(end)),'.mat'];
save(savefile,...
    'site_names','time','temp','sal','oxy','pres','vn','ve','spd','dir','depth',...
    'altitude','time_daily','temp_daily','sal_daily','oxy_daily','pres_daily',...
    'vn_daily','ve_daily','spd_daily','dir_daily','latitude','longitude')

switch save_simone
    case 'y'
sites_to_save = ['MB042';'CA015';'CA042';'TH042';'KL027';'CE015';'CE042'];
for i = 1:length(sites_to_save)
    savefile = ['~/Desktop/OCNMS/OCNMS_Moorings/SimoneAlinData/',sites_to_save(i,:),'_',char(years(1)),'_',char(years(end)),'_V2.csv'];
    eval(['dum(1,:) = ',sites_to_save(i,:),'.CTPO.time;'])
    eval(['dum(2,:) = ',sites_to_save(i,:),'.CTPO.pres;'])
    if sites_to_save(i,:) == 'CE015'
        dumfill=NaN(size(dum(1,:)));
        eval(['dumctpo = ',sites_to_save(i,:),'.CTPO.temp;'])
        eval(['dumcto = ',sites_to_save(i,:),'.CTO.temp ;'])
        dumfill(find(~isnan(dumctpo))) = dumctpo(find(~isnan(dumctpo)));
        dumfill(find(~isnan(dumcto))) = dumcto(find(~isnan(dumcto)));
        dum(3,:) = dumfill;
        dumfill=NaN(size(dum(1,:)));
        eval(['dumctpo = ',sites_to_save(i,:),'.CTPO.sal;'])
        eval(['dumcto = ',sites_to_save(i,:),'.CTO.sal ;'])
        dumfill(find(~isnan(dumctpo))) = dumctpo(find(~isnan(dumctpo)));
        dumfill(find(~isnan(dumcto))) = dumcto(find(~isnan(dumcto)));
        dum(4,:) = dumfill;
        dumfill=NaN(size(dum(1,:)));
        eval(['dumctpo = ',sites_to_save(i,:),'.CTPO.oxy ;'])
        eval(['dumcto = ',sites_to_save(i,:),'.CTO.oxy ;'])
        dumfill(find(~isnan(dumctpo))) = dumctpo(find(~isnan(dumctpo)));
        dumfill(find(~isnan(dumcto))) = dumcto(find(~isnan(dumcto)));
        dum(5,:) = dumfill;
    else
        eval(['dum(3,:) = ',sites_to_save(i,:),'.CTPO.temp;'])
        eval(['dum(4,:) = ',sites_to_save(i,:),'.CTPO.sal;'])
        eval(['dum(5,:) = ',sites_to_save(i,:),'.CTPO.oxy;'])
    end
    good = find(~isnan(dum(2,:)) | ~isnan(dum(3,:)) | ~isnan(dum(4,:)) | ~isnan(dum(5,:)));
    fid = fopen(savefile,'w');
    fprintf(fid,'Time (UTC),\t Pressure (db),\t Temperature (Celsius),\t Salinity (psu),\t Oxygen (mg/L)\n'); 
    for j = 1:length(good)
    fprintf(fid,'%s,%13.4f,%13.4f,%13.4f,%13.4f\n', ...
        datestr(dum(1,good(j)),31),dum(2,good(j)),dum(3,good(j)),dum(4,good(j)),dum(5,good(j)));
    end
    fclose(fid);
end
end       

% Add in pressure measurement to T,S,O measurements when available

if plot_by_site == 'y'
% Plot each summer time series on top of eachother for each site (and winter for 
% TH042 and MB015)
yoi = [str2double(years) str2double(years(end))+1];
colors = cmocean('phase',length(yoi)); colors = colors(1:end-1,:);
for var_loop = 1:3
    switch var_loop
        case 1
            var = 'Temperature'; data = temp_daily; yl = [6 18]; loopl = 2;
        case 2
            var = 'Salinity'; data = sal_daily; yl = [28 35]; loopl = 1;
        case 3
            var = 'Oxygen'; data = oxy_daily; yl = [0 15]; loopl = 1;
    end
for isobath_loop = 1:2
    if isobath_loop == 1
        ind = find(contains(site_names,'15')); t2 = '15';
    else
        ind = find(contains(site_names,'42') | contains(site_names,'27')); t2 = '42';
    end
for depth_loop = 1:loopl
figure('position',[depth_loop+100 100 800 1000])
for i = 1:length(ind)
    subplot(length(ind),1,i)
    if depth_loop == 1
        depth_ind = 1; t = 'Bottom';
    else
        depth_ind = length(altitude{ind(i)}); t = 'Surface';
    end
    for j = 1:length(yoi)-1
        ind2 = find(time_daily >= datenum(yoi(j),1,1) & time_daily < datenum(yoi(j+1),1,1));
        p = plot(time_daily(ind2)-time_daily(ind2(1)),data{ind(i)}(ind2,depth_ind),'color',colors(j,:),'linewidth',1); hold on;
        set(gca,'xlim',[120 289]);
        datetick('x','mmm','KeepLimits'); 
        set(gca,'ylim',yl)
        tt = [site_names{ind(i)}, ' ',t,' ',var]; title(tt)
        axP = get(gca,'Position');
    end
end
ll = legend(years,'Location','SouthOutside','Orientation','Horizontal','Box','Off');
ll.NumColumns = 7; set(gca,'Position',axP);
set(gcf,'color','white'); 
tt = ['~/Desktop/OCNMS/',var,'_',t2,'mIsobath_',t,'.png'];
saveas(gcf,tt);
end
end
end
end

if plot_koehlinger == 'y'
% Calculate 2001-2013 climatologies as in Koehlinger et al to compare
% Climatology was determined by first averaging daily values over the 
% baseline period and then smoothing this composite year using a moving 
% seven-day window.
conf = 0.95; slide_window = 7;
ind = find(time_daily < datenum(2014,1,1));
N = NaN(365,length(site_names));
daily_mean = NaN(365,length(site_names));
stddev = NaN(365,length(site_names));
ci = NaN(365,2,length(site_names));
for i = 1:length(site_names)
    [N(:,i),daily_mean(:,i),stddev(:,i),ci(:,:,i)] = ...
        daily_clim(conf,temp_daily{i}(5,1,ind),time_daily(ind),1,365);
    % moving seven-day window
    daily_mean(:,i) = movmean(daily_mean(:,i),slide_window);
end
% Remove winter months with no data
window_start = yearday(datenum(2001,6,1));
window_end = yearday(datenum(2001,10,15));
N = N(window_start(2):window_end(2),:);
daily_mean = daily_mean(window_start(2):window_end(2),:);
stddev = stddev(window_start(2):window_end(2),:);
ci = ci(window_start(2):window_end(2),:,:);

% Plot bottom temp climatologies for MB042,CA042,TH042,CE042
ref_yrday = datenum(2001,01,01):1:datenum(2001,12,31); 
ref_yrday = ref_yrday(window_start(2):window_end(2));
figure
subplot(4,1,1)
ind = find(matches(site_names,'MB042'));
plot(ref_yrday,daily_mean(:,ind),'k','linewidth',1.5); hold on
ind2 = find(time_daily > datenum(2014,6,1) & time_daily < datenum(2014,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k--','linewidth',1.5)
ind2 = find(time_daily > datenum(2015,6,1) & time_daily < datenum(2015,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k-.','linewidth',1.5)
set(gca,'xlim',[ref_yrday(1) ref_yrday(end)],'ylim',[6 14])
set(gca,'fontsize',14); datetick('x','mm/dd','keeplimits'); 
legend('Climatology','2014','2015','Location','Northwest','Box','off','fontsize',14)
title('Makah Bay','fontsize',12)
subplot(4,1,2)
ind = find(matches(site_names,'CA042'));
plot(ref_yrday,daily_mean(:,ind),'k','linewidth',1.5); hold on
ind2 = find(time_daily > datenum(2014,6,1) & time_daily < datenum(2014,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k--','linewidth',1.5)
ind2 = find(time_daily > datenum(2015,6,1) & time_daily < datenum(2015,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k-.','linewidth',1.5)
set(gca,'xlim',[ref_yrday(1) ref_yrday(end)],'ylim',[6 14])
set(gca,'fontsize',14); datetick('x','mm/dd','keeplimits'); 
title('Cape Alava','fontsize',12)
subplot(4,1,3)
ind = find(matches(site_names,'TH042'));
plot(ref_yrday,daily_mean(:,ind),'k','linewidth',1.5); hold on
ind2 = find(time_daily > datenum(2014,6,1) & time_daily < datenum(2014,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k--','linewidth',1.5)
ind2 = find(time_daily > datenum(2015,6,1) & time_daily < datenum(2015,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k-.','linewidth',1.5)
set(gca,'xlim',[ref_yrday(1) ref_yrday(end)],'ylim',[6 14])
set(gca,'fontsize',14); datetick('x','mm/dd','keeplimits'); 
title('Teahwit Head','fontsize',12)
subplot(4,1,4)
ind = find(matches(site_names,'CE042'));
plot(ref_yrday,daily_mean(:,ind),'k','linewidth',1.5); hold on
ind2 = find(time_daily > datenum(2014,6,1) & time_daily < datenum(2014,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k--','linewidth',1.5)
ind2 = find(time_daily > datenum(2015,6,1) & time_daily < datenum(2015,10,16));
plot(ref_yrday,squeeze(temp_daily{ind}(5,1,ind2)),'k-.','linewidth',1.5)
set(gca,'xlim',[ref_yrday(1) ref_yrday(end)],'ylim',[6 14])
set(gca,'fontsize',14); datetick('x','mm/dd','keeplimits')
title('Cape Elizabeth','fontsize',12)
set(gcf,'color','white'); 
tt = '~/Desktop/OCNMS/OCNMS_Moorings/KoehlingerEtAl_TClim.png';
saveas(gcf,tt);
end

if plot_temp_annually == 'y'
colors = cmocean('phase',120); 
for i = 1:length(years)
    figure('position',[10 10 1021 941])
    ind = find(nom_depth==15);
    for k = 1:length(ind)
    subplot(5,1,k)
        indt = find(time_daily >= datenum(str2double(years(i)),1,1) & ...
            time_daily < datenum(str2double(years(i))+1,1,1));
        for l = 1:size(temp_daily{ind(k)},2)
            for m = 1:length(inst_types)
            plot(time_daily(indt),squeeze(temp_daily{ind(k)}(m,l,indt)),'color',colors((l-1)*7+m,:),'linewidth',1); hold on
            set(gca,'xlim',[datenum(str2double(years(i)),5,1) datenum(str2double(years(i)),11,1)])
            datetick('x','mmm','keeplimits'); set(gca,'ylim',[5 15])
            end
        end
        set(gca,'fontsize',14)
        text(datenum(str2double(years(i)),5,5),13,site_names(ind(k)),'fontsize',14)
    end
    xlabel(years(i),'fontsize',18)
    figure('position',[100 10 1021 941])
    ind = find(nom_depth==27 | nom_depth==42);
    for k = 1:length(ind)
    subplot(5,1,k)
        indt = find(time_daily >= datenum(str2double(years(i)),1,1) & ...
            time_daily < datenum(str2double(years(i))+1,1,1));
        for l = 1:size(temp_daily{ind(k)},2)
            for m = 1:length(inst_types)
            plot(time_daily(indt),squeeze(temp_daily{ind(k)}(m,l,indt)),'color',colors((l-1)*7+m,:),'linewidth',1); hold on
            set(gca,'xlim',[datenum(str2double(years(i)),5,1) datenum(str2double(years(i)),11,1)])
            datetick('x','mmm','keeplimits'); set(gca,'ylim',[5 15])
            end
        end
        set(gca,'fontsize',14)
        text(datenum(str2double(years(i)),5,5),13,site_names(ind(k)),'fontsize',14)
    end
    xlabel(years(i),'fontsize',18)
    if str2double(years(i)) < 2012
    figure('position',[200 10 1021 941])
    ind = find(nom_depth==50 | nom_depth==65 | nom_depth==100);
    for k = 1:length(ind)
    subplot(5,1,k)
        indt = find(time_daily >= datenum(str2double(years(i)),1,1) & ...
            time_daily < datenum(str2double(years(i))+1,1,1));
        for l = 1:size(temp_daily{ind(k)},2)
            for m = 1:length(inst_types)
            plot(time_daily(indt),squeeze(temp_daily{ind(k)}(m,l,indt)),'color',colors((l-1)*7+m,:),'linewidth',1); hold on            
            set(gca,'xlim',[datenum(str2double(years(i)),5,1) datenum(str2double(years(i)),11,1)])
            datetick('x','mmm','keeplimits'); set(gca,'ylim',[5 15])
            end
        end
        set(gca,'fontsize',14)
        text(datenum(str2double(years(i)),5,5),13,site_names(ind(k)),'fontsize',14)
    end
    xlabel(years(i),'fontsize',18)
    end
pause
end
end



    

