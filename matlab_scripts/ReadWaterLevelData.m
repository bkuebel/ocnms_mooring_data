% ReadWaterLevel
% This script identifies blowdown events using raw and processed water level 
% logger data and temperature gradient (and current meter tilt before 2015) 
% and add near surface pressure and bottom pressure to dataset.

%% Created by Brandy Cervantes

clear; close all;  
addpath('~/Documents/MATLAB/gsw_matlab_v3_06_15','~/Documents/MATLAB/gsw_matlab_v3_06_15/library')
addpath('~/Desktop/NHLine','~/Documents/MATLAB/t_tide_v1.5beta')

file = '~/Desktop/OCNMS/Raw_Data/OCNMS_Moorings_Fully_Processed_Structures_2000_2025_V3.mat';
load(file)

load_data = 'y';
rhs_plot = 'temp';      % options are 'temp' or 'vel_vectors'
left_plot = 'dtdz';     % options are 'dtdz' or 'speed'
LPfilt = 'n';           % use low-pass filtered fields for blowdown criterion flagging
detide_depth = 'n';
BDevent_method = 'dtdz'; % delta_h or dtdz
const_dzT = 'n';
plot_ctd_separately = 'n';
check_2026 = 'y';

%years = 2015:2025; 
years = 2026:2026;

root_path = '~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/Processed'; cd(root_path)
files = dir(root_path);  

%site_names = {'MB042';'TH042';'CE042';'CA042';'KL015';'CE015'}; 
%site_names = {'MB042';'TH042';'CE042'}; 
site_names = {'TH015'}; 
ctd_site_names = site_names;
site_text = {'Makah Bay';'Teahwhit Head';'Cape Elizabeth'};
site_text2 = {'Makah';'Bay';'Teahwhit';'Head';'Cape';'Elizabeth'};
site_text3 = {'Makah Bay';'Cape Alava';'Teahwhit Head';'Kalaloch';'Cape Elizabeth'};
lon = [-124.4887; -124.7354; -124.7334; -124.8234; -124.4284; -124.3481];
lat = [47.3531; 48.324; 47.8762; 48.1659; 47.6008; 47.3568];

full_site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065'; 'CA100'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};

switch load_data
    case 'y'
for j = 1:length(site_names)
    processed_data{j} = [];
    for i = 1:length(files)
        if contains(files(i).name,site_names{j})
            load(files(i).name)
            C = who('-file',files(i).name);
            dum = eval([char(C),'.data;']);
            processed_data{j} = [processed_data{j}; dum.time dum.pres dum.temp dum.depth];
        end
    end
end
clear files dum TP*
end

root_path = '~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/Raw'; cd(root_path)
files_st = dir(root_path);  
for j = 1:length(files_st)
    files{j} = files_st(j).name;
end

    for j = 1:length(site_names)
        ind = find(contains(files,site_names{j}) & endsWith(files,'.csv'));
        raw_data{j} = [];
        if ~isempty(ind)
            for k = 1:length(ind)
                file = files{ind(k)}; fid = fopen(file,'r');
                hdr = fgetl(fid); hdr = fgetl(fid);
                if matches(hdr(end-3:end),',,,,')
                    dum = textscan(fid,'%d,%d-%d-%d,%d:%d:%d,%f,%f,%f,,,,,');
                else
                    dum = textscan(fid,'%d,%d-%d-%d,%d:%d:%d,%f,%f,%f,,');
                end
                fclose(fid);
                ll = cellfun(@length,dum); ll = min(ll);
                t = datenum(double(dum{2}(1:ll)),double(dum{3}(1:ll)),...
                    double(dum{4}(1:ll)),double(dum{5}(1:ll)),...
                    double(dum{6}(1:ll)),double(dum{7}(1:ll)));
                pres = double(dum{8}(1:ll));
                temp = double(dum{9}(1:ll));
                depth = double(dum{10}(1:ll));
                raw_data{j} = [raw_data{j}; t pres temp depth];
            end
        end
    end  
    clear t pres temp depth
%%
% Check differences between raw and processed pressure/depth
% Kathy's process removed pre/post deployment time when instrument wasn't in water
% and large upward spikes 
figure('position',[10 10 600 1000])
for j = 1:length(site_names)
    subplot(length(site_names),1,j)
    plot(raw_data{j}(:,1),raw_data{j}(:,2)/10,'r','linewidth',1.2); hold on
    plot(processed_data{j}(:,1),processed_data{j}(:,2)/10,'g','linewidth',0.8);
    set(gca,'ylim',[9 55]); axis ij
    datetick('x','yyyy')
    xlabel(site_names{j},'fontsize',14)
    title('Pressure (db)','fontsize',14)
end
set(gcf,'color','white');
%saveas(gcf,'Raw_Processed_Pressure.png')

% Compare Raw and Processed Water Level Logger pressure data to generate flags
% Raw and processed pressure is in kPa - convert to decibars by dividing by 10
%pressureDepth = 4; 
pressureTime = MB042.time; 
timeAvg = MB042.timeAvg; 
maxGap = 1/24; % maxGap is usually closer to 1.5 days when I run FillData3, 
% but there are many short spikes in pressure that Kathy removed, so this threshold needs to be much smaller
conf = 0.95; mean_window = 11;
window_start = 1; window_end = 365;
dv = datevec(pressureTime);
[~, ~, subs] = unique(dv(:,1:4),'rows');
for j = 1:length(site_names)
    all_bad = [];
    % Processed pressure
    pressure{j} = FillData3(processed_data{j}(:,1),processed_data{j}(:,2)/10,maxGap,pressureTime);
    % Raw time and pressure
    pressureTimeRaw{j} = raw_data{j}(:,1);
    pressureRaw{j} = raw_data{j}(:,2)/10;
    % Remove duplicate data as is done for the other variables in Combine_OCNMS_Files
    bad = find(raw_data{j}(2:end,1) <= raw_data{j}(1:end-1,1));
    bad = [bad; length(pressureTimeRaw{j})];
    ind_bad = 1:length(pressureTimeRaw{j});
    for i = 1:length(bad)-1
        all_bad = [all_bad ind_bad(bad(i)+find(pressureTimeRaw{j}(bad(i)+1:bad(i+1)) <= pressureTimeRaw{j}(bad(i))))];
    end
    pressureTimeRaw{j}(all_bad) = []; pressureRaw{j}(all_bad) = [];
    % Hourly average
    tempDum = accumarray(subs, pressure{j}, [], @nanmean);
    timeDum = accumarray(subs, pressureTime, [], @nanmean);    
    pressureAvg{j} = interp1(timeDum,tempDum,timeAvg);
    % Create and fill flags
    common_raw{j} = FillData3(pressureTimeRaw{j},pressureRaw{j},maxGap,timeAvg); 
    pressureFlagAvg{j} = ones(length(timeAvg),1);
    pressureFlagAvg{j}(find(isnan(pressureAvg{j}))) = 9;
    pressureFlagAvg{j}(find(~isnan(common_raw{j}) & isnan(pressureAvg{j}))) = 4;
    common_processed{j} = FillData3(pressureTime,pressure{j},maxGap,pressureTimeRaw{j});
    pressureFlag{j} = ones(length(pressureTimeRaw{j}),1);
    pressureFlag{j}(find(isnan(pressureRaw{j}))) = 9;
    pressureFlag{j}(find(~isnan(pressureRaw{j}) & isnan(common_processed{j}))) = 4;
    % Remove bad values at end of 2016 deployment at Teahwhit Head
    dumPressure = pressure{j};
    if contains(site_names{j},'TH042')
        weird1 = find(pressureTime >= datenum(2015,9,5) & pressureTime <= datenum(2015,9,30));
        weird2 = find(timeAvg >= datenum(2015,9,5) & timeAvg <= datenum(2015,9,30));
        weird3 = find(pressureTimeRaw{j} >= datenum(2015,9,5) & pressureTimeRaw{j} <= datenum(2015,9,30));
        dumPressure(weird1) = NaN;
        pressureFlagAvg{j}(weird2) = 4;
        pressureFlag{j}(weird3) = 4;
    end
    % Calculate climatologies
    [N_pressure,daily_mean_pressure,stddev_pressure,~] = daily_clim(conf,dumPressure,pressureTime,mean_window,window_start,window_end);
    ind1 = min(find(~isnan(daily_mean_pressure)));
    ind2 = max(find(~isnan(daily_mean_pressure)));
    daily_mean_pressure(1:ind1+mean_window-1) = NaN; daily_mean_pressure(ind2-mean_window+1:end) = NaN;
    stddev_pressure(1:ind1+mean_window-1) = NaN; stddev_pressure(ind2-mean_window+1:end) = NaN;
    % Save fields to structure for corresponding site
    % Updated 3/6/26 after adding bottom pressure to mooring structures
    %eval([site_names{j},'.pressureDepth = 4;'])
    eval([site_names{j},'.pressure(1,:) = pressure{j};'])
    eval([site_names{j},'.pressureAvg(1,:) = pressureAvg{j};'])
    eval([site_names{j},'.pressureFlagAvg(1,:) = pressureFlagAvg{j};'])
    eval([site_names{j},'.pressureTimeRaw{1} = pressureTimeRaw{j};'])
    eval([site_names{j},'.pressureRaw{1} = pressureRaw{j};'])
    eval([site_names{j},'.pressureFlag{1} = pressureFlag{j};'])
    eval([site_names{j},'.pressureClim(1,:) = daily_mean_pressure;'])
    eval([site_names{j},'.pressureStd(1,:) = stddev_pressure;'])
end

% Flag near surface presssure values at CE015 that are unreasonably large and
% don't get flagged by dT/dz criterion due to missing ancillary data, small dT, etc.
        bad = find(CE015.timeAvg > datenum(2009,10,1) & CE015.timeAvg < datenum(2010,1,1));
        CE015.pressureFlagAvg(1,bad) = 4;
        bad = find(CE015.time > datenum(2009,10,1) & CE015.time < datenum(2010,1,1));
        dumPressure = CE015.pressure(1,:);
        dumPressure(bad) = NaN;
        [N_pressure,daily_mean_pressure,stddev_pressure,~] = daily_clim(conf,dumPressure,pressureTime,mean_window,window_start,window_end);
        ind1 = min(find(~isnan(daily_mean_pressure)));
        ind2 = max(find(~isnan(daily_mean_pressure)));
        daily_mean_pressure(1:ind1+mean_window-1) = NaN; daily_mean_pressure(ind2-mean_window+1:end) = NaN;
        stddev_pressure(1:ind1+mean_window-1) = NaN; stddev_pressure(ind2-mean_window+1:end) = NaN;
        CE015.pressureClim(1,:) = daily_mean_pressure;
        CE015.pressureStd(1,:) = stddev_pressure;

figure('position',[10 10 600 1000])
for j = 1:length(site_names)
    subplot(length(site_names),1,j)
    ind = find(pressureFlag{j} == 4);
    plot(pressureTimeRaw{j}(ind),pressureRaw{j}(ind),'m.','markersize',15); hold on
    plot(pressureTimeRaw{j},pressureRaw{j},'b.','markersize',8); 
    ind = find(pressureFlagAvg{j} == 4);
    plot(timeAvg(ind),pressureAvg{j}(ind),'r.','markersize',15); hold on
    plot(timeAvg,pressureAvg{j},'g')
    axis ij; set(gca,'xlim',[datenum(2015,1,1) datenum(2026,1,1)])
    datetick('x','yyyy','keeplimits')
    title(site_names{j},'fontsize',14)
    ylabel('Pressure (db)','fontsize',14)
end
set(gcf,'color','white');
%saveas(gcf,'Raw_Processed_Depth.png')
%%
% depth (h) = (pressure (P) - atmospheric pressure (P0)) / (density (ρ) * gravity (g))
% Atmospheric pressure taken from nearby NDBC buoys (or OOI when NDBC is unavailable)
% Load barometric pressure values from NDBC buoy
time_ndbc = []; airpres_ndbc = [];
stat = '46041';
for i = 1:length(years)
    thredds_url=['https://dods.ndbc.noaa.gov/thredds/dodsC/data/stdmet/',stat,'/',stat,'h',num2str(years(i)),'.nc'];
    time_ndbc = [time_ndbc; (squeeze(double(ncread(thredds_url,'time')))/86400)+datenum(1970,1,1,0,0,0)];
    airpres_ndbc = [airpres_ndbc; squeeze(ncread(thredds_url,'air_pressure'))];
end
% Load barometric pressure values from OOI Shelf Mooring to fill in gaps 
file = '~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/ooi-ce07shsm-sbd11-metbk_FullTime.nc';
time_ooi = ncread(file,'time')/86400+datenum(1970,1,1,0,0,0);
airpres_ooi = ncread(file,'air_pressure'); 
airpres_ooi(find(airpres_ooi < 1000)) = NaN;

maxGap = 1.5; time_int = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1);
p_ndbc = FillData3(time_ndbc,airpres_ndbc,maxGap,time_int);
p_ooi = FillData3(time_ooi,airpres_ooi,maxGap,time_int);
bad = find(isnan(p_ndbc)); p_ndbc(bad) = p_ooi(bad);
p_ndbc = p_ndbc*100; % convert from millibars to pascals

g = 9.81; % accleration due to gravity (m/s^2)
SLP = 10.1325; % sea level pressure removed from measurements (decibars)
maxGap = 1.5; 
time = datenum(years(1),1,1):1/24:datenum(years(end)+1,1,1); 
depth = NaN(length(time),length(site_names));
bottom_depth = NaN(length(time),length(site_names));
depthLP = NaN(length(time),length(site_names));
depth_detide = NaN(length(time),length(site_names));
for j = 1:length(site_names)
    if ~isempty(processed_data{j})
    tt = processed_data{j}(:,1);
    abs_pressure = processed_data{j}(:,2)*1000; % convert from kPa to Pa
    tt_bottom = eval([site_names{j},'.time;']);
    bottom_pressure = eval([site_names{j},'.pressure(2,:);']); % in decibars
    processed_depth = processed_data{j}(:,4);
    if j == 2
        weird = 4751:8327;
        abs_pressure(weird) = NaN;
        processed_depth(weird) = NaN;
    end
    % Calculate sea pressure (db) from Absolute Pressure (Pa) 
    p = gsw_p_from_Abs_Pressure(abs_pressure); 
    dum = eval([site_names{j}]);
    ind = find(dum.tempDepth == 4 | dum.tempDepth == 5);
    t = interp1(dum.time,dum.temp(ind,:),tt);
    % No surface salinity data at KL015 and CE015
    if j == 5
        dum = KL027;
    elseif j == 6
        dum = CE042;
    end
    ind = find(dum.salDepth == 4);
    SP = interp1(dum.time,dum.sal(ind,:),tt);
    [SA, ~] = gsw_SA_from_SP(SP,p,lon(j),lat(j));
    CT = gsw_CT_from_t(SA,t,p);
    rho = gsw_rho(SA,CT,p);
    p_int = interp1(time_int,p_ndbc,tt);
    % Pressure units need to be in pascals (N/m^2) for depth calculation. 
    % Add reference value of 101.325 kPa that was subtracted from the raw value
    % by the HOBO software, then subtract observed pressure for more
    % accurate hydrostatic depth calculation
    d = ((p + SLP)*1e4 - p_int)./(rho*g); % convert p from db to Pa
    depth(:,j) = FillData3(tt,d,maxGap,time);
    if contains(site_names{j},'MB042')
        ind = find(time>datenum(2024,8,13) & time < datenum(2024,9,19));
        depth_int = interp1(tt,processed_depth,time);
        depth(ind,j) = depth_int(ind);
    end
    if j == 2
        ind = find(time >= datenum(2015,9,5) & time <= datenum(2015,9,30));
        ind2 = 8335:9520;
        depth(ind,j) = interp1(tt(ind2),processed_depth(ind2),time(ind));
    end
    % Repeat for bottom pressure
    p = interp1(dum.time,bottom_pressure,tt);
    ind = find(dum.tempDepth == max(dum.tempDepth));
    t = interp1(dum.time,dum.temp(ind,:),tt);
    ind = find(dum.salDepth == max(dum.salDepth));
    SP = interp1(dum.time,dum.sal(ind,:),tt);
    [SA, ~] = gsw_SA_from_SP(SP,p,lon(j),lat(j));
    CT = gsw_CT_from_t(SA,t,p);
    rho = gsw_rho(SA,CT,p);
    p_int = interp1(time_int,p_ndbc,tt);
    % Pressure units need to be in pascals (N/m^2) for depth calculation. 
    % Add reference value of 101.325 kPa that was subtracted from the raw value
    % by the HOBO software, then subtract observed pressure for more
    % accurate hydrostatic depth calculation
    d = ((p + SLP)*1e4 - p_int)./(rho*g); % convert p from db to Pa
    bottom_depth(:,j) = FillData3(tt,d,maxGap,time);
    % Run t-tide to filter out tidal variability of depth from tidal constituents 
    [constit,freq,tidestruc,predic]=t_tide(depth(:,j),1,time(1),lat(j));
    depth_detide(:,j) = depth(:,j) - predic;
    % Try running w/o filter since event durations are less than filter window
    if LPfilt == 'y'
        depthLP(:,j) = pl66tn(depth_detide(:,j),1,36);
    else
        depthLP(:,j) = depth_detide(:,j);
    end
end
clear p d t p_int rho CT SP SA abs_pressure p_ndb airpres_ndbc airpres_ooi
clear time_ndbc time_ooi
% BTC Updated 3/6/26 to remove de-tiding for change in blowdown criteria
% discussed 2/26/26 with Melanie
if detide_depth == 'y'
    depth = depth_detide;
end

figure('position',[10 10 600 1000])
for j = 1:length(site_names)
    subplot(length(site_names),1,j)
    plot(processed_data{j}(:,1),processed_data{j}(:,4),'r','linewidth',0.8);hold on
    plot(time,depth(:,j),'g','linewidth',0.8);
    set(gca,'ylim',[-1 45]); axis ij
    datetick('x','yyyy')
    title(site_names{j},'fontsize',14)
    ylabel('Depth (m)','fontsize',14)
end
set(gcf,'color','white');
%saveas(gcf,'Processed_Corrected_Depth.png')

figure('position',[10 10 600 1000])
for j = 1:length(site_names)
    subplot(length(site_names),1,j)
    plot(eval([site_names{j},'.time;']),eval([site_names{j},'.pressure(2,:);']),'r','linewidth',0.8);hold on
    plot(time,bottom_depth(:,j),'g','linewidth',0.8);
    set(gca,'ylim',[35 45]); axis ij
    set(gca,'xlim',[datenum(2015,1,1) datenum(2026,1,1)])
    datetick('x','yyyy','keeplimits')
    title(site_names{j},'fontsize',14)
    ylabel('Depth (m)','fontsize',14)
end
set(gcf,'color','white');

% Updated method deltah(t) = [-d(t) + d_i(t)] + h_io
% where d(t) is from the bottom pressure sensor, d_i(t) is from the
% water level logger, and h_io is the height of the instrument off the
% bottom. Also calculates the delta_z_T that was previously set to the
% nominal depth difference between the 4-m and 12-m temp sensors in the
% delta_T blowdown criterion suggested by Mickett using the angle theta
% between the vertical position of the mooring line and the blowdown
% position of the mooring line.
h_io = 42-5;
delta_h = NaN(length(time),length(site_names));
h_i = NaN(length(time),length(site_names));
theta = NaN(length(time),length(site_names));
alpha = NaN(length(time),length(site_names));
dzT = NaN(length(time),length(site_names));
for j = 1:length(site_names)
    h_i(:,j) = bottom_depth(:,j) - depth(:,j);
    if LPfilt == 'y'
        delta_h(:,j) = pl66tn(h_io - h_i(:,j),1,36);
        ind = find(pl66tn(h_i(:,j)/h_io,1,36) > 1);
        h_i(ind,j) = h_io;
        theta(:,j) = acosd(pl66tn(h_i(:,j)/h_io,1,36));
    else
        delta_h(:,j) = h_io - h_i(:,j);
        ind = find(h_i(:,j)/h_io > 1);
        h_i(ind,j) = h_io;
        theta(:,j) = acos(h_i(:,j)/h_io);
    end
alpha(:,j) = 90-theta(:,j);
dzT(:,j) = sin(alpha(:,j)) * 8;
end

figure('position',[10 10 600 1000])
for j = 1:length(site_names)
    subplot(length(site_names),1,j)
    plot(time,delta_h(:,j),'k','linewidth',0.8);hold on
    set(gca,'ylim',[-5 20]); axis ij
    set(gca,'xlim',[datenum(2015,1,1) datenum(2026,1,1)])
    datetick('x','yyyy','keeplimits')
    title(site_names{j},'fontsize',14)
    ylabel('\Deltah (m)','fontsize',14)
end
set(gcf,'color','white');

load('~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_VT.mat')

addpath('~/Desktop/NHLine/ADCP_NH10','~/Desktop/NHLine/ADCP_OOI');
conf = 0.95;
timeVel = datenum(2000,1,1):1/24:datenum(2026,1,1);
for j = 1:length(site_names)
    if j < 5
    % Remove noisy depth signal at TH042 at end of 2015
    if strcmp(site_names{j},'TH042')
        ind = find(time >= datenum(2015,9,4,20,0,0) & time < datenum(2016,1,1));
        depth(ind,j) = NaN;
    end
    [~,depth_clim(:,j),depth_stddev(:,j),depth_ci(:,:,j)] = daily_clim(conf,depth(:,j),time,0);
     dum = eval(['VT_L1_',site_names{j},'_038']); 
     vTime = dum(:,1); 
     vTilt = FillData3(vTime,dum(:,8),maxGap,timeVel);
     uVel = FillData3(vTime,dum(:,3),maxGap,timeVel);
     vVel = FillData3(vTime,dum(:,2),maxGap,timeVel);
     vSpeed = sqrt(uVel.^2+vVel.^2);
     if LPfilt == 'y'
        vtiltLP(:,j) = pl66tn(vTilt,1,36);
        uVelLP(:,j) = pl66tn(uVel,1,36);
        vVelLP(:,j) = pl66tn(vVel,1,36);
        vSpeedLP(:,j) = pl66tn(vSpeed,1,36);
     else
        vtiltLP(:,j) = vTilt;
        uVelLP(:,j) = uVel;
        vVelLP(:,j) = vVel;
        vSpeedLP(:,j) = vSpeed;
     end
     [~,tilt_clim(:,j),tilt_stddev(:,j),tilt_ci(:,:,j)] = daily_clim(conf,vTilt,timeVel,0);
    else
     vtiltLP(:,j) = NaN(length(timeVel),1);
     uVelLP(:,j) = NaN(length(timeVel),1);
     vVelLP(:,j) = NaN(length(timeVel),1);
     vSpeedLP(:,j) = NaN(length(timeVel),1);
     tilt_clim(:,j) = NaN(365,1);
     tilt_stddev(:,j) = NaN(365,1);
     tilt_ci(:,j) = NaN(365,1);
    end
end

colors = cmocean('phase',7); colors = colors(1:end-1,:); colors = colors(1:2:5,:);
colors3 = colors;
%%% This section is the old method of identifying blowdown events
%dum = cmocean('balance',100); pink = dum(60,:); red = dum(90,:);
%time_peak = cell(1,length(site_names));
%for k = 1:length(years)-1
%    if leapyear(years(k))
%        ind = find(time >= datenum(years(k),1,1) & time < datenum(years(k),2,29) | ...
%            time >= datenum(years(k),3,1) & time < datenum(years(k+1),1,1)); 
%    else
%        ind = find(time >= datenum(years(k),1,1) & time < datenum(years(k+1),1,1)); 
%    end
%    time_ref = time(ind(1));
%    time_plot = time(ind) - time_ref;
%    figure('position',[10 10 600 1000])
%    for j = 1:length(site_names)
%        dum = eval(['VT_L1_',site_names{j}]); 
%        vTime = dum(:,1); 
%        vTilt = FillData3(vTime,dum(:,8),maxGap,time);
%        depth_window = depth_clim(:,j)+3*depth_stddev(:,j);
%        tilt_window = tilt_clim(:,j)+3*tilt_stddev(:,j);
%        depth_int = interp1(1:1:365,depth_window,1/24:1/24:365);
%        tilt_int = interp1(1:1:365,tilt_window,1/24:1/24:365);
%        depth_peak = find(depth(ind,j)' >= depth_int);
%        tilt_peak = find(vTilt(ind) >= tilt_int | isnan(vTilt(ind)));
%        both_peak = intersect(depth_peak,tilt_peak);
%        time_peak{j} = [time_peak{j} time(ind(both_peak))];
%        p=find(diff(both_peak)==1); 
%        if ~isempty(p)
%            q=[p p(end)+1];
%        else
%            q = [];
%        end
%        disp(site_names{j}); disp('')
%        disp(datestr(time(ind(both_peak)))); disp('')
%        subplot(3,1,j)
%        yyaxis left
%        plot(time_plot,vTilt(ind),'color',pink,'linewidth',.5); hold on
%        plot(1:365,tilt_clim(:,j),'-','color',red,'linewidth',1.2)
%        plot(time_plot(both_peak(q)),vTilt(ind(both_peak(q))),'.','color',red,'markersize',10);
%        set(gca,'ylim',[5 50],'ycolor',red,'ytick',5:5:50);
%        set(gca,'xlim',[120 304],'xtick',[120 151 181 212 243 273 304]);
%        set(get(gca,'YLabel'),'String','Current Meter Tilt (\circ)','fontsize',14) 
%        yyaxis right
%        plot(time_plot,depth(ind,j),'color',[.75 .75 .75],'linewidth',.5); hold on
%        plot(1:365,depth_clim(:,j),'-','color','k','linewidth',1.2)
%        plot(time_plot(both_peak(q)),depth(ind(both_peak(q)),j),'k.','markersize',10); 
%        set(gca,'ylim',[3 35],'ycolor','k','ytick',5:5:40); 
%        set(gca,'xlim',[120 304],'xtick',[120 151 181 212 243 273 304]);
%        set(get(gca,'YLabel'),'String','Current Meter Depth (m)','fontsize',14)
%        set(gca,'xticklabel',[{'May'};{'June'};{'July'};{'August'};{'September'};{'October'};{'November'}])
%        xlabel(num2str(years(k)),'fontsize',14)
%        good = find(~isnan(vTilt(ind))' & ~isnan(depth(ind,j)));
%        r = min(min(corrcoef(vTilt(ind(good)),depth(ind(good),j))));
%        tt = ['r = ',num2str(round(r,2))];
%        text(125,32,tt,'fontsize',12)
%        if j == 1
%        text(296,32,'a','fontsize',16)
%        elseif j == 2
%        text(296,32,'b','fontsize',16)
%        else
%        text(296,32,'c','fontsize',16)
%        end
%        title(site_text{j},'fontsize',14)
%     end
%     set(gcf,'color','white')
%     tt = ['~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/CompDepthTilt_',num2str(years(k)),'.png'];
%     %saveas(gcf,tt)
%end

%figure('position',[11 506 560 300])
%width_save = [];
%for j = 1:length(site_names)
%    site_names{j}
%    sb = subplot(3,1,j); sbpos = get(sb,'position');
%    set(sb,'position',[sbpos(1) sbpos(2) sbpos(3) sbpos(4)+.065]);
%    breaks = find(time_peak{j}(2:end) - time_peak{j}(1:end-1) > 2/24); 
%    breaks = [0 breaks length(time_peak{j})];
%    for k = 1:length(breaks)-1
%        width = breaks(k+1)-breaks(k);
%        if width > 1
%        width_save = [width_save width];
%        width = width * 6;
%        b = bar(time_peak{j}(breaks(k)+1)+width/2,1,width); hold on
%        set(b,'facecolor',colors(j,:),'edgecolor',colors(j,:))
%        end
%    end
%    set(gca,'xlim',[datenum(years(1),1,1) datenum(years(end)+1,1,1)])
%    set(gca,'xtick',datenum(years(1):1:years(end)+1,1,1))
%    if j == 3
%        datetick('x','yyyy','KeepLimits')
%    else
%        set(gca,'xticklabel',[]);
%    end
%    set(gca,'ytick',[0 1],'yticklabel',[])
%    ylabel({site_text2{j*2-1};site_text2{j*2}})
%    set(gca,'fontsize',12)
%    if j == 1
%        text(datenum(2024,9,1),0.9,'a','fontsize',16)
%    elseif j == 2
%        text(datenum(2024,9,1),0.9,'b','fontsize',16)
%    else
%        text(datenum(2024,9,1),0.9,'c','fontsize',16)
%    end
%end
%et(gcf,'color','white')
%tt = '~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/BlowdownTimeline.png';
%saveas(gcf,tt)

% Quantitative event identification from John Mickett
% What deltaT criterion makes sense?
% Plot low-pass filtered depth and velocity
nom_depth = 5;
nom_dzT = 8;
cutoff_delta_h = 7;
for j = 1:length(site_names)
    save_ind = [];
    comp_int = find(eval([site_names{j},'.timeAvg']) >= time_int(1));
    %dtdz = pl66tn(eval([site_names{j},'.tempAvg(4,:)']),1,36) - ...
    %            pl66tn(eval([site_names{j},'.tempAvg(2,:)']),1,36);
    %BDevent = find(depthLP(:,j) >= 10 & abs(dtdz(comp_int)) > 1); 
    if const_dzT == 'y'
    if LPfilt == 'y'
        dtdz = (pl66tn(eval([site_names{j},'.tempAvg(4,:)']),1,36) - ...
                pl66tn(eval([site_names{j},'.tempAvg(2,:)']),1,36))/nom_dzT;
    else
        dtdz = (eval([site_names{j},'.tempAvg(4,:)']) - ...
                eval([site_names{j},'.tempAvg(2,:)']))/nom_dzT;
    end
    else
        dzT_int(:,j) = interp1(time,dzT(:,j),timeAvg);
    if LPfilt == 'y'
        dtdz = (pl66tn(eval([site_names{j},'.tempAvg(4,:)']),1,36) - ...
                pl66tn(eval([site_names{j},'.tempAvg(2,:)']),1,36))./pl66tn(dzT_int(:,j),1,36);
    else
        dtdz = (eval([site_names{j},'.tempAvg(4,:)']) - ...
                eval([site_names{j},'.tempAvg(2,:)']))./dzT_int(:,j)';
    end
    end
        dtdzInt = interp1(eval([site_names{j},'.timeAvg']),dtdz,time_int);
        dt = (depthLP(:,j)-nom_depth) .* dtdzInt';
    % Update this blowdown event criteria to use the "back of the envelope" 
    % calculation of the impact of blowdown on T (after feedback from Mickett)
    switch BDevent_method
        case 'dtdz'
            BDevent = find(dt < -1);     
        case 'delta_h'
            BDevent = find(delta_h(:,j) > cutoff_delta_h);
    end
    breaks = find(BDevent(2:end) - BDevent(1:end-1) > 12); breaks = [breaks; length(BDevent)];
    BDstart{j}(1) = 1; BDend{j}(1) = breaks(1);
    for ll = 1:length(breaks)-1
        BDstart{j}(ll+1) = breaks(ll)+1;
        BDend{j}(ll+1) = breaks(ll+1);
    end
    BDstart{j} = BDevent(BDstart{j}); BDend{j} = BDevent(BDend{j});

    % Save blowdown criteria variables to structure for netcdf output
    dumdt = [NaN(length(timeVel(find(timeVel<datenum(2015,1,1)))),1); dt];
    eval([site_names{j},'.deltaT_deltaZ = -dumdt;'])
    dumdh = [NaN(length(timeVel(find(timeVel<datenum(2015,1,1)))),1); delta_h(:,j)];
    eval([site_names{j},'.deltaA = -dumdh;'])
            
% Prior to availability of water level logger data,
% first try determining the vtilt at which the blowdown criteria is
% satisfied after 2015 and apply that to all pre-2015 data, but this 
% leads to very few blowdown events
    %good = find(~isnan(vtiltLP(ind,j)));
    %sortedData = sort(vtiltLP(ind(good),j), 'descend');
    %q = sortedData(length(BDstart{j})+1); % Value
    %BDeventPre = find(vtiltLP(1:ind(1)-1,j) >= q); 
% Next, use CM tilt and deltaT since CM tilt and CM depth
% are highly correlated. Determine threshold for CM tilt
% from linear regression of low-pass filtered CM depth and low-pass
% filtered CM tilt during overlapping times for each site. This currently
% leads to too many events with CM tilt compared to CM depth...
    ind = find(timeVel >= time(1) & timeVel < datenum(2025,1,1)); 
    ind2 = find(timeVel < time(1));
    ind3 = find(time < datenum(2025,1,1));
    good = find(~isnan(vtiltLP(ind,j)) & ~isnan(depthLP(ind3,j)));
    [p,S] = polyfit(vtiltLP(ind(good),j),depthLP(good,j),1);
    figure(j); clf
    plot(vtiltLP(ind(good),j),depthLP(good,j),'b.'); hold on
    A = find(timeVel > datenum(2025,1,1)); 
    B = find(time > datenum(2025,1,1));
    plot(vtiltLP(A,j),depthLP(B,j),'r.');
    tt = ['r^2 between water level logger depth and CM tilt at ',site_names{j},' is: ',num2str(S.rsquared)];
    disp(tt); disp(' ')
    xlabel('Current Meter Tilt'); ylabel('Depth from HOBO Water Level Logger (m)'); title(site_names{j})
    set(gcf,'color','white'); tt = ['Vtilt_Depth_',site_names{j},'.png']; saveas(gcf,tt)
    depthPolyfit = p(2) + p(1)*vtiltLP(ind2,j);
    % Need to reset dtdz with nominal depth difference prior to 2015
    dtdz = (eval([site_names{j},'.tempAvg(4,:)']) - ...
                eval([site_names{j},'.tempAvg(2,:)']))/nom_dzT;
    dtdzInt = interp1(eval([site_names{j},'.timeAvg']),dtdz,timeVel(ind2));
    dt = (depthPolyfit-nom_depth) .* dtdzInt';
    % Update this blowdown event criteria to use the "back of the envelope" 
    % calculation of the impact of blowdown on T (after feedback from Mickett)
    BDeventPre = find(dt < -1);     
    breaks = find(BDeventPre(2:end) - BDeventPre(1:end-1) > 12); breaks = [breaks; length(BDeventPre)];
    BDstartPre{j}(1) = 1; BDendPre{j}(1) = breaks(1);
    for ll = 1:length(breaks)-1
        BDstartPre{j}(ll+1) = breaks(ll)+1;
        BDendPre{j}(ll+1) = breaks(ll+1);
    end
    if ~isempty(BDeventPre)
    BDstartPre{j} = BDeventPre(BDstartPre{j}); BDendPre{j} = BDeventPre(BDendPre{j});
    tt = [num2str(length(BDeventPre)),' Pre-Pressure Sensor Blowdown data points are found at ',site_names{j},'. ']; disp(tt)
        for kk = 1:length(eval([site_names{j}]).tempDepth)
            if eval([site_names{j}]).tempDepth(kk) < 20     % only flag temp above 20 meters
                eval([site_names{j},'.tempFlagAvg(kk,BDeventPre) = 3;']);
            end
        end
        eval([site_names{j},'.salFlagAvg(1,BDeventPre) = 3;']);        % only flag near-surface salinity
        eval([site_names{j},'.velNorthFlagAvg(1,BDeventPre) = 3;']);
        eval([site_names{j},'.velEastFlagAvg(1,BDeventPre) = 3;']);
        save_ind = [save_ind BDeventPre];
    end
    disp(' ')
    tt = [num2str(length(BDevent)),' Blowdown data points are found at ',site_names{j},'. ']; disp(tt)
        for kk = 1:length(eval([site_names{j}]).tempDepth)
            if eval([site_names{j}]).tempDepth(kk) < 20             % only flag temp above 20 meters
                eval([site_names{j},'.tempFlagAvg(kk,comp_int(BDevent)) = 3;']);
            end
        end
        eval([site_names{j},'.salFlagAvg(1,comp_int(BDevent)) = 3;']);      % only flag near-surface salinity
        eval([site_names{j},'.velNorthFlagAvg(1,comp_int(BDevent)) = 3;']);
        eval([site_names{j},'.velEastFlagAvg(1,comp_int(BDevent)) = 3;']);
        save_ind = [save_ind; BDevent];
    disp(' ')
    % Update percentage to be in terms of actual data that's available, not full time series
    yearsVel = 2005:2026; indAvail = [];
    for k = 1:length(yearsVel)-1
        ind4 = find(timeVel >= datenum(yearsVel(k),1,1) & timeVel < datenum(yearsVel(k+1),1,1));
        indAvail = [indAvail ind4(find(~isnan(vtiltLP(ind4,j))))];
    end
tt = ['Percentage of data flagged by blowdown criterion at ',site_names{j},' is: ',num2str(100*length(save_ind)/length(indAvail)),'%'];
    disp(tt); disp(' ')
end

yearsVel = 2005:2026;
figure
for j = 1:length(site_names)
    dataAvail = cell(1,length(yearsVel)-1);
    for k = 1:length(yearsVel)-1
        ind = find(timeVel >= datenum(yearsVel(k),1,1) & timeVel < datenum(yearsVel(k+1),1,1));
        dataAvail{k} = timeVel(ind(find(~isnan(vtiltLP(ind,j)))));
    end
subplot(3,1,j)
    for k = 1:length(yearsVel)-1
        if ~isempty(dataAvail{k})
        fill([dataAvail{k}(1) dataAvail{k}(end) dataAvail{k}(end) dataAvail{k}(1)],...
             [-1 -1 1 1],[.9 .9 .9],'Edgecolor',[.9 .9 .9]); hold on
        end
    end
for i = 1:length(BDstartPre{j})
    X = [eval([site_names{j},'.timeAvg(BDstartPre{j}(i))']) ...
         eval([site_names{j},'.timeAvg(BDendPre{j}(i))']) ...
         eval([site_names{j},'.timeAvg(BDendPre{j}(i))']) ... 
         eval([site_names{j},'.timeAvg(BDstartPre{j}(i))'])];
    Y = [-1 -1 1 1];
    fill(X,Y,colors(j,:),'EdgeColor',colors(j,:)); hold on
end
for i = 1:length(BDstart{j})
    X = [eval([site_names{j},'.timeAvg(comp_int(BDstart{j}(i)))']) ...
         eval([site_names{j},'.timeAvg(comp_int(BDend{j}(i)))']) ...
         eval([site_names{j},'.timeAvg(comp_int(BDend{j}(i)))']) ... 
         eval([site_names{j},'.timeAvg(comp_int(BDstart{j}(i)))'])];
    Y = [-1 -1 1 1];
    fill(X,Y,colors(j,:),'EdgeColor',colors(j,:)); hold on
end
    set(gca,'xlim',[datenum(2005,1,1) datenum(years(end)+1,1,1)])
    datetick('x','yyyy','KeepLimits')
    set(gca,'ylim',[-1 1],'yticklabel',[])
    set(gca,'fontsize',12)
    title(site_text{j},'fontsize',16)
end
set(gcf,'color','white')
exportgraphics(gcf, '~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/BlowdownTimelineV5.png', 'ContentType', 'vector')
%saveas(gcf,'~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/BlowdownTimelineV3.png')

% Plots of delta_T, current meter depth, and temperature for each year
    colors2 = cmocean('phase',8); colors2 = colors2(1:end-1,:);
    green = cmocean('algae',3); green = green(2,:);
%for k = 1:length(years)-1
for k = 9
    if leapyear(years(k))
        ind_thresh = find(time >= datenum(years(k),1,1) & time < datenum(years(k),2,29) | ...
            time >= datenum(years(k),3,1) & time < datenum(years(k+1),1,1)); 
    else
        ind_thresh = find(time >= datenum(years(k),1,1) & time < datenum(years(k+1),1,1)); 
    end
    Vind_year = find(timeVel >= datenum(years(k),1,1) & timeVel < datenum(years(k+1),1,1)); 
    ind_year = find(time >= datenum(years(k),1,1) & time < datenum(years(k+1),1,1)); 
    ref_time = datenum(years(k),1,1);
    start_save = []; end_save = [];
    figure('position',[10 10 1500 1000]); n(k) = get(gcf,'number');
    for j = 1:length(site_names)
        start_save = [start_save min(find(~isnan(vVelLP(Vind_year,j))))];
        end_save = [end_save max(find(~isnan(vVelLP(Vind_year,j))))];
        filepath = ['~/Desktop/OCNMS/OCNMS_CTD_Data_2005_2023/netcdf_files/binned_profiles/',ctd_site_names{j},'/'];
        files = dir(filepath); files = files(3:end);
    for f = 1:length(files)
        chk = startsWith(files(f).name,ctd_site_names{j});
            if chk == 1
                file = [filepath,files(f).name];
                eval(['ctd_',ctd_site_names{j},'.depth{f} = ncread(file,''depth'');'])
                eval(['ctd_',ctd_site_names{j},'.time(f) = ncread(file,''time'')/86400 + datenum(1970,1,1);'])
                eval(['ctd_',ctd_site_names{j},'.temp{f} = ncread(file,''temperature'');'])
                eval(['ctd_',ctd_site_names{j},'.sal{f} = ncread(file,''salinity'');'])
                eval(['ctd_',ctd_site_names{j},'.oxy{f} = ncread(file,''dissolved_oxygen'');'])
            end
    end
    dv = datevec(eval(['ctd_',site_names{j},'.time'])); 
    mm = dv(:,2); yy = dv(:,1); 
    start_ind = min(find(~isnan(depthLP(ind_year,j))));
    end_ind = max(find(~isnan(depthLP(ind_year,j))));
    Vind = Vind_year(min(find(~isnan(vVelLP(Vind_year,j)))):max(find(~isnan(vVelLP(Vind_year,j)))));
    ind = ind_year(start_ind:end_ind);
    ind_axes = Vind_year(min(start_save):max(end_save));
    depthDum = depthLP(ind,j);
    dum = eval(['VT_L1_',site_names{j},'_038']); 
    vTime = dum(:,1); 
    vTilt = FillData3(vTime,dum(:,8),maxGap,time);
    depth_window = depth_clim(:,j)+3*depth_stddev(:,j);
    tilt_window = tilt_clim(:,j)+3*tilt_stddev(:,j);
    depth_int = interp1(1:1:365,depth_window,1/24:1/24:365);
    tilt_int = interp1(1:1:365,tilt_window,1/24:1/24:365);
    depth_peak = find(depth(ind_thresh,j)' >= depth_int);
    tilt_peak = find(vTilt(ind_thresh) >= tilt_int | isnan(vTilt(ind_thresh)));
    both_peak = intersect(depth_peak,tilt_peak); save_peak = [];
    if length(both_peak) > 1   
    breaks = diff(both_peak);
    save_peak1 = both_peak(find(breaks == 1)+1);
    save_peak2 = both_peak(find(breaks == 1));
    save_peak = union(save_peak1,save_peak2);
    end
    % LHS Plot
    if k == 3 & j == 1; save_peak = []; end
    if k == 7 & j == 3; save_peak = []; end
    sb = subplot(3,2,j*2-1); sbpos = get(sb,'position'); set(sb,'position',[.05 sbpos(2) sbpos(3) sbpos(4)]);
    yyaxis left
    switch left_plot
        case 'speed'
            if ~isempty(save_peak)
                b = bar(time(ind_thresh(save_peak))-ref_time,60,1,'HandleVisibility','off'); hold on
                set(b,'facecolor',[.75 .75 .75],'edgecolor',[.75 .75 .75]); 
            end
            plot(time(ind)-ref_time,vSpeedLP(Vind,j),'b-','linewidth',1.5); hold on
            set(gca,'ylim',[0 60],'ycolor','b','ytick',0:5:60)
            set(get(gca,'YLabel'),'String','Speed (cm/s)','fontsize',14)
        case 'dtdz'
            if ~isempty(BDstart{j})
                x = [eval([site_names{j},'.timeAvg(comp_int(BDstart{j}))']) - ref_time; ...
                     eval([site_names{j},'.timeAvg(comp_int(BDend{j}))']) - ref_time];
            end
            nom_depth = 5; % Nominal deployment depth of CMs below MLLW
            if LPfilt == 'y'
                dtdz = (pl66tn(eval([site_names{j},'.tempAvg(4,:)']),1,36) - ...
                        pl66tn(eval([site_names{j},'.tempAvg(2,:)']),1,36))/8;
            else
                dtdz = (eval([site_names{j},'.tempAvg(4,:)']) - ...
                        eval([site_names{j},'.tempAvg(2,:)']))/8;
            end
            dtdzInt = interp1(eval([site_names{j},'.timeAvg']),dtdz,time_int);
            dt = (depthLP(:,j)-nom_depth) .* dtdzInt';
            %plot(eval([site_names{j},'.timeAvg'])-ref_time,dtdz,'k-','linewidth',1.5); hold on
            plot(time_int-ref_time,-1*ones(1,length(dt)),'k--','linewidth',1.5,'HandleVisibility','off'); hold on
            plot(time_int-ref_time,dt,'k-','linewidth',1.5); hold on
            %dtdz = pl66tn(eval([site_names{j},'.tempAvg(3,:)']),1,36) - ...
            %    pl66tn(eval([site_names{j},'.tempAvg(2,:)']),1,36);
            %plot(eval([site_names{j},'.timeAvg'])-ref_time,dtdz,'k-','linewidth',1.5); hold on
            %dtdz = pl66tn(eval([site_names{j},'.tempAvg(4,:)']),1,36) - ...
            %    pl66tn(eval([site_names{j},'.tempAvg(3,:)']),1,36);
            %plot(eval([site_names{j},'.timeAvg'])-ref_time,dtdz,'k-','linewidth',.5); hold on
            set(gca,'ylim',[-2 0.1],'ycolor','k','ytick',-4:.5:0.5)
            set(get(gca,'YLabel'),'String','\circC','fontsize',14)
            %if j == 1
            %    legend('4-7 m','7-12 m','location','southwest','box','off')
            %end
    end
    indi = find(yy == years(k));
    for f = 1:length(indi)
        yl = get(gca,'ylim');
    plot(ones(1,length(yl(1):.1:yl(2)))*eval(['ctd_',ctd_site_names{j},'.time(indi(f))'])-ref_time,...
         yl(1):.1:yl(2),'-','color',colors2(f,:), 'linewidth',2,'HandleVisibility','off'); hold on
    end
    yyaxis right
    switch BDevent_method
        case 'dtdz'
            plot(time(ind)-ref_time,depthDum,'-','color',green,'linewidth',1.5,'HandleVisibility','off'); hold on
            set(gca,'ycolor',green,'ylim',[0 16],'ytick',0:2:16,'fontsize',12); axis ij
            set(get(gca,'YLabel'),'String','Current Meter Depth (m)','fontsize',14)
        case 'delta_h'
            plot(time(ind)-ref_time,delta_h(ind,j),'-','color',green,'linewidth',1.5,'HandleVisibility','off'); hold on
            set(gca,'ycolor',green,'ylim',[0 10],'ytick',0:2:10,'fontsize',12); axis ij
            set(get(gca,'YLabel'),'String','\Deltah (m)','fontsize',14)
    end
    %plot(time(ind)-ref_time,4*ones(1,length(ind)),'k--','HandleVisibility','off'); 
    %plot(time(ind)-ref_time,7*ones(1,length(ind)),'--','color',green,'linewidth',1.5,'HandleVisibility','off');
    %plot(time(ind)-ref_time,12*ones(1,length(ind)),'k--','HandleVisibility','off');
    if k == 9
    ind = find(timeVel(ind_axes) >= datenum(2023,6,10) & timeVel(ind_axes) <= datenum(2023,7,25));
    set(gca,'xlim',[timeVel(ind_axes(ind(1)))-ref_time timeVel(ind_axes(ind(end)))-ref_time],'xtick',[160 170 181 190 200]);
    set(gca,'xticklabel',[{'June 10'};{'June 20'};{'July 1'};{'July 10'};{'July 20'}])
    else
    set(gca,'xlim',[timeVel(ind_axes(1))-ref_time-2 timeVel(ind_axes(end))-ref_time+2],'xtick',[120 151 181 212 243 273 304]);
    set(gca,'xticklabel',[{'May'};{'Jun'};{'Jul'};{'Aug'};{'Sep'};{'Oct'};{'Nov'}])
    end
    xlabel(num2str(years(k)),'fontsize',14)
    title(site_text{j},'fontsize',14)
    sb = subplot(3,2,j*2); sbpos = get(sb,'position'); set(sb,'position',[.65 sbpos(2) sbpos(3) sbpos(4)]);
    switch rhs_plot
        case 'vel_vectors'
            quiver(time(ind(1:5:end))'-ref_time,zeros(1,length(ind(1:5:end))),uVelLP(Vind(1:5:end),j),vVelLP(Vind(1:5:end),j),0,'.','color','b'); hold on
            set(gca,'ylim',[-40 40],'ycolor','b','ytick',-40:10:40)
            set(get(gca,'YLabel'),'String','Velocity (cm/s)','fontsize',14)
        case 'temp'
            if ~isempty(BDstart{j})
                x = [eval([site_names{j},'.timeAvg(comp_int(BDstart{j}))']) - ref_time; ...
                     eval([site_names{j},'.timeAvg(comp_int(BDend{j}))']) - ref_time];
                for ll = 1:size(x,2)
                    fill([x(1,ll) x(2,ll) x(2,ll) x(1,ll)],[6 6 18 18],[.75 .75 .75],'edgecolor',[.75 .75 .75],'HandleVisibility','off'); hold on
                end
            end
            for dloop = 2:4
                tempLP = pl66tn(eval([site_names{j},'.tempAvg(dloop,:)']),1,36);
                plot(eval([site_names{j},'.timeAvg']) - ref_time,tempLP,'k','linewidth',2.5-.5*dloop); hold on
            end
        set(gca,'ylim',[6 18])
        ylabel('Temperature (\circC)','fontsize',14)
        if j == 1
            legend(num2str(eval([site_names{j},'.tempDepth(2:4)'])),'location','southeast','box','off')
        end
        for f = 1:length(indi)
            plot(ones(1,61)*eval(['ctd_',ctd_site_names{j},'.time(indi(f))'])-ref_time,...
            0:1:60,'-','color',colors2(f,:), 'linewidth',2,'HandleVisibility','off'); hold on
        end
    end
    set(gca,'xlim',[timeVel(ind_axes(1))-ref_time-2 timeVel(ind_axes(end))-ref_time+2],'xtick',[120 151 181 212 243 273 304]);
    set(gca,'xticklabel',[{'May'};{'Jun'};{'Jul'};{'Aug'};{'Sep'};{'Oct'};{'Nov'}],'fontsize',12)
    xlabel(num2str(years(k)),'fontsize',14)
    title(site_text{j},'fontsize',14)
    end
    set(gcf,'color','white')
    tt = ['~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/CompDepthVelVectors_',num2str(years(k)),'.png'];
    %saveas(gcf,tt)
end

% Load CTD data to look at MLD during blowdown events
%for i = 1:length(ctd_site_names)
    %filepath = ['~/Desktop/OCNMS/OCNMS_CTD_Data_2005_2023/netcdf_files/binned_profiles/',ctd_site_names{i},'/'];
    %files = dir(filepath); files = files(3:end);
    %for j = 1:length(files)
    %    chk = startsWith(files(j).name,ctd_site_names{i});
    %        if chk == 1
    %           file = [filepath,files(j).name];
    %            eval(['ctd_',ctd_site_names{i},'.depth{j} = ncread(file,''depth'');'])
    %            eval(['ctd_',ctd_site_names{i},'.time(j) = ncread(file,''time'')/86400 + datenum(1970,1,1);'])
    %            eval(['ctd_',ctd_site_names{i},'.temp{j} = ncread(file,''temperature'');'])
    %            eval(['ctd_',ctd_site_names{i},'.sal{j} = ncread(file,''salinity'');'])
    %            eval(['ctd_',ctd_site_names{i},'.oxy{j} = ncread(file,''dissolved_oxygen'');'])
    %        end
    %end
    %time = eval([ctd_site_names{i},'.time']);
    %depth = eval([ctd_site_names{i},'.tempDepth']); depth(1) = 1;
    %temp = eval([ctd_site_names{i},'.temp']);
    %if isfield(eval(ctd_site_names{i}),'sal')
    %    sal = eval([ctd_site_names{i},'.sal']);
    %    sal_depth = eval([ctd_site_names{i},'.salDepth']);
    %end
    %if isfield(eval(ctd_site_names{i}),'oxy')
    %    oxy = eval([ctd_site_names{i},'.oxy']);
    %    oxy_depth = eval([ctd_site_names{i},'.oxyDepth']);
    %end
    %if isfield(eval(ctd_site_names{i}),'sal') & isfield(eval(ctd_site_names{i}),'oxy')
    %    figure('position',[50 50 450 1000]); plotnum = 3;
    %elseif isfield(eval(ctd_site_names{i}),'sal') & ~isfield(eval(ctd_site_names{i}),'oxy')
    %    figure('position',[50 50 450 667]); plotnum = 2;
    %else
    %    figure('position',[50 50 450 333]); plotnum = 1;
    %end
    %for j = 1:length(files)
    %    ctd_time = eval(['ctd_',ctd_site_names{i},'.time(j)']);
    %    ctd_depth = eval(['ctd_',ctd_site_names{i},'.depth{j}']);
    %    ctd_temp = eval(['ctd_',ctd_site_names{i},'.temp{j}']);
    %    temp_int = interp1(ctd_depth,ctd_temp,depth);
    %    if isfield(eval(ctd_site_names{i}),'sal')
    %        ctd_sal = eval(['ctd_',ctd_site_names{i},'.sal{j}']);
    %        sal_int = interp1(ctd_depth,ctd_sal,sal_depth);
    %    end
    %    if isfield(eval(ctd_site_names{i}),'oxy')
    %        ctd_oxy = eval(['ctd_',ctd_site_names{i},'.oxy{j}']);
    %        oxy_int = interp1(ctd_depth,ctd_oxy,oxy_depth);
    %    end
    %    ind = find(abs(time - ctd_time) == min(abs(time - ctd_time)));
    %    
    %    subplot(plotnum,1,1); 
    %    plot(5:1:15,5:1:15,'k','handlevisibility','off'); hold on
    %    for k = 1:length(depth)
    %        plot(temp(k,ind),temp_int(k),'.','color',colors(k,:),'markersize',10); hold on
    %    end
    %    axis([5 15 5 15])
    %    xlabel('Mooring Temperature (\circC)')
    %    ylabel('CTD Temperature (\circC)')
    %    l = legend(num2str(depth),'Location','SouthEast','Box','off');
    %    set(get(l,'title'),'string','Depth (m)')
    %    set(gca,'fontsize',14);
    %    title(ctd_site_names{i},'fontsize',18)
    %    if isfield(eval(ctd_site_names{i}),'sal')
    %    subplot(plotnum,1,2); 
    %    plot(32:.5:34,32:.5:34,'k','handlevisibility','off'); hold on
    %    for k = 1:length(sal_depth)
    %        indd = find(sal_depth(k) == depth);
    %        plot(sal(k,ind),sal_int(k),'.','color',colors(indd,:),'markersize',10); hold on
    %    end
    %    axis([32 34 32 34])
    %    xlabel('Mooring Salinity (psu)')
    %    ylabel('CTD Salinity (psu)')
    %    set(gca,'fontsize',14);
    %    end
    %    if isfield(eval(ctd_site_names{i}),'oxy')
    %    subplot(plotnum,1,3); 
    %    plot(0:1:6,0:1:6,'k','handlevisibility','off'); hold on
    %    for k = 1:length(oxy_depth)
    %        indd = find(oxy_depth(k) == depth);
    %        plot(oxy(k,ind),oxy_int(k),'.','color',colors(indd,:),'markersize',10); hold on
    %    end
    %    axis([0 6 0 6])
    %    xlabel('Mooring Dissolved Oxygen (mg/L)')
    %    ylabel('CTD Dissolved Oxygen (mg/L)')
    %    set(gca,'fontsize',14);
    %    end
    %end
    %set(gcf,'color','white');
    %set(l,'position',[0.8344 0.7124 0.1489 0.1614])  
    %tt = ['~/Desktop/OCNMS/OCNMS_Moorings/',ctd_site_names{i},'_Compare_CTD_Moorings.png']; 
    %saveas(gcf,tt)   

% Middle Plots - CTD profiles
ypos = [.7093 .4096 .11];    
for i = 1:length(ctd_site_names)
colors = cmocean('phase',length(eval([ctd_site_names{i},'.tempDepth']))+1); colors = colors(1:end-1,:);
dv = datevec(eval(['ctd_',site_names{i},'.time'])); 
mm = dv(:,2); yy = dv(:,1); 
%for k = 1:length(years)-2
for k = 9
        f = figure(n(k));        
        sb = subplot('position',[.44 ypos(i) .17 .2157]);
        ind = find(yy == years(k));
        for j = 1:length(ind)
            if j ==2 | j == 3
        plot(cell2mat(eval(['ctd_',ctd_site_names{i},'.temp(ind(j))'])),...
            cell2mat(eval(['ctd_',ctd_site_names{i},'.depth(ind(j))'])),...
            'color',colors(j,:), 'linewidth',2); hold on
            else
        plot(cell2mat(eval(['ctd_',ctd_site_names{i},'.temp(ind(j))'])),...
            cell2mat(eval(['ctd_',ctd_site_names{i},'.depth(ind(j))'])),...
            'color',colors(j,:), 'linewidth',1); hold on
            end
        T4 = interp1(cell2mat(eval(['ctd_',ctd_site_names{i},'.depth(ind(j))'])),cell2mat(eval(['ctd_',ctd_site_names{i},'.temp(ind(j))'])),4);
        plot(T4,4,'.','color',colors(j,:),'markersize',15,'HandleVisibility','off')
        T7 = interp1(cell2mat(eval(['ctd_',ctd_site_names{i},'.depth(ind(j))'])),cell2mat(eval(['ctd_',ctd_site_names{i},'.temp(ind(j))'])),7);
        plot(T7,7,'.','color',colors(j,:),'markersize',15,'HandleVisibility','off')
        T12 = interp1(cell2mat(eval(['ctd_',ctd_site_names{i},'.depth(ind(j))'])),cell2mat(eval(['ctd_',ctd_site_names{i},'.temp(ind(j))'])),12);
        plot(T12,12,'.','color',colors(j,:),'markersize',15,'HandleVisibility','off')
        end
        legend(datestr(eval(['ctd_',ctd_site_names{i},'.time(ind)']),'mmm dd'),'location','northwest','box','off')
        axis ij; xlabel('Temperature (\circC)')
        set(gca,'xlim',[5 15],'ylim',[0 16],'ytick',0:2:16,'fontsize',12);
        title(site_text{i},'fontsize',14)
    if i == length(ctd_site_names)
        tt = ['~/Desktop/OCNMS/OCNMS_Moorings/WaterLevel/CompDeltaTDeltaHProfiles_',num2str(years(k)),'_LP.png'];
        saveas(gcf,tt)
    end
end
end
if plot_ctd_separately == 'y'
    
ctd_site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};
for i = 1:length(ctd_site_names)
    filepath = ['~/Desktop/OCNMS/OCNMS_CTD_Data_2005_2023/netcdf_files/binned_profiles/',ctd_site_names{i},'/'];
    files = dir(filepath); files = files(3:end);
    for j = 1:length(files)
        chk = startsWith(files(j).name,ctd_site_names{i});
            if chk == 1
                file = [filepath,files(j).name];
                eval(['ctd_',ctd_site_names{i},'.depth{j} = ncread(file,''depth'');'])
                eval(['ctd_',ctd_site_names{i},'.time(j) = ncread(file,''time'')/86400 + datenum(1970,1,1);'])
                eval(['ctd_',ctd_site_names{i},'.temp{j} = ncread(file,''temperature'');'])
                eval(['ctd_',ctd_site_names{i},'.sal{j} = ncread(file,''salinity'');'])
                eval(['ctd_',ctd_site_names{i},'.oxy{j} = ncread(file,''dissolved_oxygen'');'])
            end
    end
end

for i = 1:length(ctd_site_names)
        if contains(ctd_site_names{i},'015')
            depthi{i} = 0:1:15;
        elseif contains(ctd_site_names{i},'027')
            depthi{i} = 0:1:27;
        elseif contains(ctd_site_names{i},'042')
            depthi{i} = 0:1:42;
        elseif contains(ctd_site_names{i},'050')
            depthi{i} = 0:1:50;
        elseif contains(ctd_site_names{i},'065')
            depthi{i} = 0:1:65;
        end
    for j = 1:length(eval(['ctd_',ctd_site_names{i},'.temp']))
        temp(:,j) = interp1(eval(['ctd_',ctd_site_names{i},'.depthi{j}']),eval(['ctd_',ctd_site_names{i},'.temp{j}']),depthi{i});
        sal(:,j) = interp1(eval(['ctd_',ctd_site_names{i},'.depthi{j}']),eval(['ctd_',ctd_site_names{i},'.sal{j}']),depthi{i});
        oxy(:,j) = interp1(eval(['ctd_',ctd_site_names{i},'.depthi{j}']),eval(['ctd_',ctd_site_names{i},'.oxy{j}']),depthi{i});
    end
        mean_temp{i} = nanmean(temp,2);
        mean_sal{i} = nanmean(sal,2);
        mean_oxy{i} = nanmean(oxy,2);
        clear temp sal oxy
end
colors = cmocean('phase',6); colors = colors(1:end-1,:);
colors2 = [repmat(colors(1,:),2,1); repmat(colors(2,:),3,1); repmat(colors(3,:),3,1); repmat(colors(4,:),3,1); repmat(colors(5,:),3,1)];

figure('position',[500 500 800 600])
    ind = find(contains(ctd_site_names,'015'));
    sb = subplot(1,3,3); sbpos = [0.7  0.739  0.2134  0.1881]; 
    for i = 1:length(ind)
        plot(mean_temp{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 15],'xlim',[7 14],'fontsize',20); set(sb,'position',sbpos);
        title('15-m Sites','fontsize',20);  ylabel('Depth (m)','fontsize',20)
    end
    ind = find(contains(ctd_site_names,'027') | contains(ctd_site_names,'042'));
    sb = subplot(1,3,2); sbpos = [0.4  0.3984  0.2134  0.5266]; 
    for i = 1:length(ind)
        plot(mean_temp{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 42],'xlim',[7 14],'fontsize',20); set(sb,'position',sbpos);
        title('42-m Sites','fontsize',20);  ylabel('Depth (m)','fontsize',20)
    end
    legend(site_text3,'location','southoutside','box','off'); set(sb,'position',sbpos);
    ind = find(contains(ctd_site_names,'050') | contains(ctd_site_names,'065'));
    sb = subplot(1,3,1); sbpos = [0.1  0.11  0.2134  0.815]; 
    for i = 1:length(ind)
        plot(mean_temp{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 65],'xlim',[7 14],'fontsize',20); set(sb,'position',sbpos);
        title('65-m Sites','fontsize',20); xlabel('Temperature (\circC)','fontsize',20); ylabel('Depth (m)','fontsize',20)
    end
set(gcf,'color','white')
saveas(gcf,'CTD_Temp_Mean_Profiles.png')

mean_sal{8}(2) = NaN;
figure('position',[500 500 800 600])
    ind = find(contains(ctd_site_names,'015'));
    sb = subplot(1,3,3); sbpos = [0.7  0.739  0.2134  0.1881]; 
    for i = 1:length(ind)
        plot(mean_sal{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 15],'xlim',[29 34],'fontsize',20); set(sb,'position',sbpos);
        title('15-m Sites','fontsize',20); ylabel('Depth (m)','fontsize',20)
    end
    ind = find(contains(ctd_site_names,'027') | contains(ctd_site_names,'042'));
    sb = subplot(1,3,2); sbpos = [0.4  0.3984  0.2134  0.5266]; 
    for i = 1:length(ind)
        plot(mean_sal{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 42],'xlim',[29 34],'fontsize',20); set(sb,'position',sbpos);
        title('42-m Sites','fontsize',20); ylabel('Depth (m)','fontsize',20)
    end
    legend(site_text3,'location','southoutside','box','off'); set(sb,'position',sbpos);
    ind = find(contains(ctd_site_names,'050') | contains(ctd_site_names,'065'));
    sb = subplot(1,3,1); sbpos = [0.1  0.11  0.2134  0.815]; 
    for i = 1:length(ind)
        plot(mean_sal{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 65],'xlim',[29 34],'fontsize',20); set(sb,'position',sbpos);
        title('65-m Sites','fontsize',20); xlabel('Salinity (psu)','fontsize',20); ylabel('Depth (m)','fontsize',20)
    end
set(gcf,'color','white')
saveas(gcf,'CTD_Sal_Mean_Profiles.png')

figure('position',[500 500 800 600])
    ind = find(contains(ctd_site_names,'015'));
    sb = subplot(1,3,3); sbpos = [0.7  0.739  0.2134  0.1881]; 
    for i = 1:length(ind)
        plot(mean_oxy{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 15],'xlim',[0 8],'fontsize',20,'xtick',0:2:8); set(sb,'position',sbpos);
        title('15-m Sites','fontsize',20);  ylabel('Depth (m)','fontsize',20)
    end
    ind = find(contains(ctd_site_names,'027') | contains(ctd_site_names,'042'));
    sb = subplot(1,3,2); sbpos = [0.4  0.3984  0.2134  0.5266]; 
    for i = 1:length(ind)
        plot(mean_oxy{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 42],'xlim',[0 8],'fontsize',20,'xtick',0:2:8); set(sb,'position',sbpos);
        title('42-m Sites','fontsize',20);  ylabel('Depth (m)','fontsize',20)
    end
    legend(site_text3,'location','southoutside','box','off'); set(sb,'position',sbpos);
    ind = find(contains(ctd_site_names,'050') | contains(ctd_site_names,'065'));
    sb = subplot(1,3,1); sbpos = [0.1  0.11  0.2134  0.815]; 
    for i = 1:length(ind)
        plot(mean_oxy{ind(i)},depthi{ind(i)},'color',colors2(ind(i),:),'linewidth',1.2); hold on
        axis ij; set(gca,'ylim',[0 65],'xlim',[0 8],'fontsize',20,'xtick',0:2:8); set(sb,'position',sbpos);
        title('65-m Sites','fontsize',20); xlabel('Dissolved Oxygen (mL L^-^1)','fontsize',20); ylabel('Depth (m)','fontsize',20)
    end
set(gcf,'color','white')
saveas(gcf,'CTD_Oxy_Mean_Profiles.png')
end

% Save updated structures with pressure data and flags determined by blowdown to new .mat file
tt = ['~/Desktop/OCNMS/Raw_Data/OCNMS_Moorings_Fully_Processed_Structures_',num2str(2000),'_',num2str(years(end)),'_V7.mat'];
save(tt,'CA015','CA042','CA065','CA100','CE015','CE042','CE065','KL015','KL027','KL050','MB015','MB042','TH015','TH042','TH065')

