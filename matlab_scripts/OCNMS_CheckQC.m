clear; close all; 

addpath('/Users/kuebelb/Desktop/NHLine','/Users/kuebelb/Desktop/NHLine/ADCP_NH10','/Users/kuebelb/Desktop/NHLine/ADCP_OOI','/Users/kuebelb/Documents/MATLAB/ooi_m2m');

plot_AnnualMoorings = 'n'; 
calc_daily_means = 'y';
check_ellipses = 'n';
ellipse_season = 'summer'; % winter
calc_harmonics = 'n';
if calc_harmonics == 'y'
    correct_endpts = 'n';
else
    correct_endpts = 'y';
end
load_harmonics_file = 'n'; 
conf = 95;
%harmonics = [1 2 3 4 6 12];   % cycles/year to include
harmonics = [1 2 3];   % cycles/year to include
ref_yrday = datenum(2001,01,01):1:datenum(2001,12,31); 
if correct_endpts == 'y'
    dum=datevec(ref_yrday(1));
    clim_keep = find(ref_yrday >= datenum(dum(1),5,1) & ref_yrday < datenum(dum(1),10,1));
else
    clim_keep = 1:365;
end

years = string(2000:1:2025);        % Begins in 2000, only data after 2005 is considered "good"
yy = [str2double(years) str2double(years(end))+1];
loadfile = ['~/Desktop/OCNMS/OCNMS_Moorings/OCNMSMooringData_',char(years(1)),'_',char(years(end)),'.mat'];
load(loadfile)

%%%%%%%%%%%%%%%%%%%%%%%% Velocity Section %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Correct OCNMS velocities magnetic declination
%compass_corr = -15.88;  % Check difference in ellipses removing mag dec applied in TrimCM.m
compass_corr = 0;  
ve_orig = ve; vn_orig = vn;
for i = 1:length(site_names)
    dir{i} = dir{i} + compass_corr;
    dir{i} = mod(dir{i}, 360);
    ve{i} = spd{i} .* sin(dir{i} *pi/180);
    vn{i} = spd{i} .* cos(dir{i} *pi/180);
end

% Calculate velocity principal axes and variance ellipses
along = cell(1,length(site_names));
across = cell(1,length(site_names));
along_daily = cell(1,length(site_names));
across_daily = cell(1,length(site_names));
along_lp = cell(1,length(site_names));
across_lp = cell(1,length(site_names));
ci_along = cell(1,length(site_names));
N_along = cell(1,length(site_names));
stddev_along = cell(1,length(site_names));
daily_mean_along = cell(1,length(site_names));
if calc_harmonics == 'y'
vel_harmfit = cell(1,length(site_names));
skill_vel = cell(1,length(site_names));
scrit_vel = cell(1,length(site_names));
for i = 1:length(site_names)
    vel_harmfit{i} = NaN(length(ref_yrday),1);
    skill_vel{i} = NaN(length(harmonics),1);
    scrit_vel{i} = NaN(length(harmonics),1);
end
end
count = 0;
for i = 1:length(site_names)
    along{i} = NaN(length(time),length(altitude{i}));
    along_daily{i} = NaN(length(time_daily),length(altitude{i}));
    across{i} = NaN(length(time),length(altitude{i}));
    across_daily{i} = NaN(length(time_daily),length(altitude{i}));
    along_lp{i} = NaN(length(time),length(altitude{i}));
    across_lp{i} = NaN(length(time),length(altitude{i}));
    N_along{i} = NaN(365,length(altitude{i}));
    stddev_along{i} = NaN(365,length(altitude{i}));
    ci_along{i} = NaN(365,2,length(altitude{i}));
    daily_mean_along{i} = NaN(365,length(altitude{i}));
    if (contains(site_names{i},'042') | contains(site_names{i},'027'))
    count = count + 1;
    for j = 1:length(altitude{i})
%inds = find(contains(site_names,'042') | contains(site_names,'027'));
%l1=NaN(1,length(inds));
%l2=NaN(1,length(inds));
%thetap=NaN(1,length(inds));
%for j = 1:length(inds) 
    if check_ellipses == 'y'
    switch ellipse_season
        case 'summer'
            ind = find(str2num(datestr(time,'mm')) >= 3 & str2num(datestr(time,'mm')) <= 8);
        case 'winter'
            ind = find(str2num(datestr(time,'mm')) >= 9 | str2num(datestr(time,'mm')) <= 2);
    end
    else
            ind = find(str2num(datestr(time,'mm')) >= 1 & str2num(datestr(time,'mm')) <= 12);
    end
    a=nanmean(ve{i}(ind,j),2);
    b=nanmean(vn{i}(ind,j),2);
    a = pl66tn(a,1,36); b = pl66tn(b,1,36);
    a(isnan(b))=nan; b(isnan(a))=nan;    
    a=a(~isnan(a)); b=b(~isnan(b));
    
    if calc_daily_means == 'y'
        if correct_endpts == 'y'
            dum=datevec(ref_yrday(1));
            clim_keep = find(ref_yrday >= datenum(dum(1),5,1) & ref_yrday < datenum(dum(1),10,1));
        else
            clim_keep = 1:365;
        end        
    [theta,maj,minn,wr]=princax(complex(a,b));
    if theta < 0
        theta = pi/4-theta;
    end
    thetap(count)=theta;
    l1(count)=maj;
    l2(count)=minn;
    [along{i}(:,j),across{i}(:,j)] = rotate2princax(ve{i}(:,j),vn{i}(:,j),theta*180/pi);
    [~,along_daily{i}(:,j)] = daily_average(time,along{i}(:,j));
    [~,across_daily{i}(:,j)] = daily_average(time,across{i}(:,j));
    along_lp{i}(:,j)=pl66tn(along{i}(:,j),1,36);
    across_lp{i}(:,j)=pl66tn(across{i}(:,j),1,36);
    [N_along{i}(:,j),dum_mean_along,stddev_along{i}(:,j),ci_along{i}(:,:,j)] = daily_clim(conf,along{i}(:,j),time,1,365);
    daily_mean_along{i}(clim_keep,j) = dum_mean_along(clim_keep);
    end
    if calc_harmonics == 'y'
        good1 = min(find(~isnan(daily_mean_along{i})));
        good2 = max(find(~isnan(daily_mean_along{i})));
    % Cutoff the beginning and end of time series when confidence
    % intervals are large due to low number of sampling years
    % Not working for velocity
    %good1 = min(find(abs(ci_along(:,2,j)-daily_mean_along(:,j) < 0.2*nanmean(daily_mean_along(:,j)))));
    %good2 = max(find(abs(ci_along(:,2,j)-daily_mean_along(:,j) < 0.2*nanmean(daily_mean_along(:,j)))));
        x = (ref_yrday(good1:good2) - ref_yrday(good1))/(365.2422); % time in years
        y = daily_mean_along{i}(good1:good2,j);
        [edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
        Nstar_vel(j) = floor(edofart);
        [vel_harmfit{i}(good1:good2),skill_vel{i},scrit_vel{i},f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_vel(j),harmonics);
    end
    end
    end
end

% Compare OCNMS velocities with OOI moorings
file1 = '~/Desktop/OCNMS/WA_Endurance/ooi-ce06issm-rid16-eastward_velocity.nc';
file2 = '~/Desktop/OCNMS/WA_Endurance/ooi-ce06issm-rid16-northward_velocity.nc';
time_ce06 = ncread(file1,'time')/86400 + datenum(1970,1,1);
ve_ce06 = ncread(file1,'eastward_sea_water_velocity')*100;
vn_ce06 = ncread(file2,'northward_sea_water_velocity')*100;
ce06_lat = 47.1336; ce06_lon = -124.272;

if check_ellipses == 'y'
switch ellipse_season
    case 'summer'
        ind = find(str2num(datestr(time_ce06,'mm')) >= 3 & str2num(datestr(time_ce06,'mm')) <= 8);
    case 'winter'
        ind = find(str2num(datestr(time_ce06,'mm')) >= 9 | str2num(datestr(time_ce06,'mm')) <= 2);
end
else
        ind = find(str2num(datestr(time_ce06,'mm')) >= 1 & str2num(datestr(time_ce06,'mm')) <= 12);
end
a=pl66tn(ve_ce06(ind),0.5,36);
b=pl66tn(vn_ce06(ind),0.5,36);
a(isnan(b))=nan; b(isnan(a))=nan;    
a=a(~isnan(a)); b=b(~isnan(b));
[theta_ce06,maj_ce06,min_ce06,wr]=princax(complex(a,b));
    if theta_ce06 < 0
        theta_ce06 = pi/4-theta_ce06;
    end
if calc_daily_means == 'y'
[along_ce06,across_ce06] = rotate2princax(ve_ce06,vn_ce06,theta_ce06*180/pi);
[time_daily_ce06,along_daily_ce06] = daily_average(time_ce06,along_ce06);
time_daily_ce06 = fillmissing(time_daily_ce06,'linear');
[~,across_daily_ce06] = daily_average(time_ce06,across_ce06);
along_lp_ce06=pl66tn(along_ce06,0.5,36);
across_lp_ce06=pl66tn(across_ce06,0.5,36);
[N_along_ce06,daily_mean_along_ce06,stddev_along_ce06,ci_along_ce06] = daily_clim(conf,along_ce06,time_ce06,1,365);
end
if calc_harmonics == 'y'
    x = (ref_yrday - ref_yrday(1))/(365.2422); % time in years
    y = daily_mean_along_ce06;
    [edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
    Nstar_ce06 = floor(edofart);
    [vel_harmfit_ce06,skill_vel_ce06,scrit_vel_ce06,f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_ce06,harmonics);
end

file1 = '~/Desktop/OCNMS/WA_Endurance/ooi-ce07shsm-rid26-eastward_velocity.nc';
file2 = '~/Desktop/OCNMS/WA_Endurance/ooi-ce07shsm-rid26-northward_velocity.nc';
dum_time = ncread(file1,'time')/86400 + datenum(1970,1,1);
dum_ve = ncread(file1,'eastward_sea_water_velocity')*100;
dum_vn = ncread(file2,'northward_sea_water_velocity')*100;
ce07_lat = 46.9859; ce07_lon = -124.566;
[time_ce07,ve_ce07] = FillData2(dum_time,dum_ve,1.5,.0104);
[time_ce07,vn_ce07] = FillData2(dum_time,dum_vn,1.5,.0104);

if check_ellipses == 'y'
switch ellipse_season
    case 'summer'
        ind = find(str2num(datestr(time_ce07,'mm')) >= 3 & str2num(datestr(time_ce07,'mm')) <= 8);
    case 'winter'
        ind = find(str2num(datestr(time_ce07,'mm')) >= 9 | str2num(datestr(time_ce07,'mm')) <= 2);
end
else
        ind = find(str2num(datestr(time_ce07,'mm')) >= 1 | str2num(datestr(time_ce07,'mm')) <= 12);
end
a=pl66tn(ve_ce07(ind),0.5,36);
b=pl66tn(vn_ce07(ind),0.5,36);
a(isnan(b))=nan; b(isnan(a))=nan;    
a=a(~isnan(a)); b=b(~isnan(b));
[theta_ce07,maj_ce07,min_ce07,wr]=princax(complex(a,b));
    if theta_ce07 < 0
        theta_ce07 = pi/4-theta_ce07;
    end
if calc_daily_means == 'y'
[along_ce07,across_ce07] = rotate2princax(ve_ce07,vn_ce07,theta_ce07*180/pi);
[time_daily_ce07,along_daily_ce07] = daily_average(time_ce07,along_ce07);
[~,across_daily_ce07] = daily_average(time_ce07,across_ce07);
along_lp_ce07=pl66tn(along_ce07,0.25,36);
across_lp_ce07=pl66tn(across_ce07,0.25,36);
[N_along_ce07,daily_mean_along_ce07,stddev_along_ce07,ci_along_ce07] = daily_clim(conf,along_ce07,time_ce07,1,365);
end
if calc_harmonics == 'y'
    x = (ref_yrday - ref_yrday(1))/(365.2422); % time in years
    y = daily_mean_along_ce07;
    [edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
    Nstar_ce07 = floor(edofart);
    [vel_harmfit_ce07,skill_vel_ce07,scrit_vel_ce07,f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_ce07,harmonics);
end

% Check OCNMS data using similar techniques as for OOI (comparing nearby
% sensors, variance ellipses for velocity, gross ranges)
if check_ellipses == 'y'
bathy = [0 50 75 100 150 200 500 1000 2000 3000];
file = '~/Desktop/OCNMS/gebco_2022_n60.0_s40.0_w-160.0_e-120.0.nc';
lat = ncread(file,'lat'); lon = ncread(file,'lon');
[LON,LAT] = meshgrid(lon,lat);
z = -double(ncread(file,'elevation')); z(z<0) = NaN;
z2 = z; z2(isnan(z2)) = -1;
load('~/Desktop/NHLine/NorthAmericaCoast_gshhs_f.mat');

site_lon = [-124.6768  -124.7354 -124.7568 -124.8234 -124.8931 -124.9319...
    -124.6195 -124.7334 -124.7967 -124.4284 -124.4971 -124.6112...
    -124.3481 -124.4887 -124.5669];
site_lat = [48.3254 48.324 48.1663 48.166 48.165 48.165...
    47.8761 47.8762 47.8767 47.6008 47.5946 47.5933...
    47.3568 47.3531 47.3528];	

m_proj('Lambert Conformal Conic','lon',[-125.5 -124.0],'lat',[46.8 48.6]);
[X,Y]=m_ll2xy(LON,LAT);
[X1,Y1] = m_ll2xy(-125.5,46.8);
[X2,Y2] = m_ll2xy(-124,48.6);
[X_ref,Y_ref]=m_ll2xy(-125.3,47.1);
figure('position',[50 50 1500 1000])
contour(X,Y,z',bathy,'k');  hold on; 
axis([X1 X2 Y1 Y2])
ax=axis; x_dist = diff(ax(1:2)); y_dist = diff(ax(3:4));
c_adj = cosd(mean(ax(3:4))); dar = [1 c_adj 1]; pbar = [x_dist*c_adj/y_dist 1 1 ];
set(gca, 'DataAspectRatio',dar,'PlotBoxAspectRatio',pbar);
contour(X,Y,z2',[0 0],'k','linewidth',1.5); 
set(gca,'ytick',Y1:(Y2-Y1)/8:Y2,'yticklabel',47:.2:48.6,'fontsize',14,'yaxislocation','right'); 
set(gca,'xtick',X1:(X2-X1)/3:X2,'xticklabel',-125.5:.5:-124,'fontsize',14);
plot(X_ref,Y_ref,'k.','markersize',15)
ellipse(10/10000,10/10000,0,X_ref,Y_ref,'k');
h=quiver(X_ref,Y_ref,8/10000,8/10000);
set(h,'color','k','linewidth',2)
text(X_ref-.0008,Y_ref-.0015,'10 cm/s','fontsize',10)
    for j = 1:length(inds)
        if ~isnan(thetap(j))
            m_proj('Lambert Conformal Conic','lon',[-125.5 -124.0],'lat',[46.8 48.6]);
            [X3,Y3]=m_ll2xy(site_lon(inds(j)),site_lat(inds(j)));
            plot(X3,Y3,'b.','markersize',15)
            ellipse(l1(j)/10000,l2(j)/10000,thetap(j),X3,Y3,'b');
        end
    end
m_proj('Lambert Conformal Conic','lon',[-125.5 -124.0],'lat',[46.8 48.6]);
[X4,Y4]=m_ll2xy(ce06_lon,ce06_lat);
plot(X4,Y4,'b.','markersize',15)
ellipse(maj_ce06/10000,min_ce06/10000,theta_ce06,X4,Y4,'b');
[X5,Y5]=m_ll2xy(ce07_lon,ce07_lat);
plot(X5,Y5,'b.','markersize',15)
ellipse(maj_ce07/10000,min_ce07/10000,theta_ce07,X5,Y5,'b');
set(gcf,'color','white');
switch ellipse_season
    case 'summer'
        tt = ['Spring/Summer 4m Mean Velocities, ',num2str(yy(1)),'-',num2str(yy(end-1))];
        title(tt,'fontsize',14)
        if compass_corr ~= 0
            saveas(gcf,'~/Desktop/OCNMS/SummerVelocityEllipses_removemagdec.png')     
        else
            saveas(gcf,'~/Desktop/OCNMS/SummerVelocityEllipses.png')  
        end
    case 'winter'
        tt = ['Fall/Winter 4m Mean Velocities, ',num2str(yy(1)),'-',num2str(yy(end-1))];
        title(tt,'fontsize',14)
        if compass_corr ~= 0
            saveas(gcf,'~/Desktop/OCNMS/WinterVelocityEllipses_removemagdec.png')     
        else
            saveas(gcf,'~/Desktop/OCNMS/WinterVelocityEllipses.png')  
        end
end

end
%%%%%%%%%%%%%%%%%%%%%%% End Velocity Section %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
mtime = datenum(2014,1,1):1/1440:datenum(2022,12,31,23,59,0); % Common timebase for all mooring data
start_date = '2014-01-01T00:00:00Z'; 
end_date = '2023-12-31T23:59:00Z';
station = ['ce06issm';'ce07shsm';'ce09ossm';'ce09ospm'];
% Overwriting OCNMS variables - need to change line below
%[temp,pres,sal,oxy,station_ids] = read_ooi_errdap(station, mtime, start_date, end_date);

% Compare T,S,O with WA OOI moorings
% Load data from OOI Data Explorer for quick plots
% For more thorough comparisons later, load data from THREDDS catalog and 
% process as previous Oregon EA data
if calc_daily_means == 'y'
file = '~/Desktop/OCNMS/WA_Endurance/ooi-ce06issm-sbd17.nc';
time_ce06_sbd = ncread(file,'time')/86400 + datenum(1970,1,1);
temp_ce06_sbd = ncread(file,'sea_water_temperature');
[timeOut,dataOut] = FillData2(time_ce06_sbd,temp_ce06_sbd,1.5,.0069);
[time_daily_ce06_sbd,temp_daily_ce06_sbd] = daily_average(timeOut,dataOut);
[N_temp_ce06_sbd,daily_mean_temp_ce06_sbd,stddev_temp_ce06_sbd,ci_temp_ce06_sbd] = daily_clim(conf,temp_ce06_sbd,time_ce06_sbd,11);
sal_ce06_sbd = ncread(file,'sea_water_practical_salinity');
[timeOut,dataOut] = FillData2(time_ce06_sbd,sal_ce06_sbd,1.5,.0069);
[~,sal_daily_ce06_sbd] = daily_average(timeOut,dataOut);
[N_sal_ce06_sbd,daily_mean_sal_ce06_sbd,stddev_sal_ce06_sbd,ci_sal_ce06_sbd] = daily_clim(conf,sal_ce06_sbd,time_ce06_sbd,11);

file = '~/Desktop/OCNMS/WA_Endurance/ooi-ce06issm-rid16.nc';
time_ce06_nsif = ncread(file,'time')/86400 + datenum(1970,1,1);
temp_ce06_nsif = ncread(file,'sea_water_temperature');
[timeOut,dataOut] = FillData2(time_ce06_nsif,temp_ce06_nsif,1.5,.0069);
[time_daily_ce06_nsif,temp_daily_ce06_nsif] = daily_average(timeOut,dataOut);
[N_temp_ce06_nsif,daily_mean_temp_ce06_nsif,stddev_temp_ce06_nsif,ci_temp_ce06_nsif] = daily_clim(conf,temp_ce06_nsif,time_ce06_nsif,11);
sal_ce06_nsif = ncread(file,'sea_water_practical_salinity');
sal_ce06_nsif(find(sal_ce06_nsif < 25)) = NaN;
[timeOut,dataOut] = FillData2(time_ce06_nsif,sal_ce06_nsif,1.5,.0069);
[~,sal_daily_ce06_nsif] = daily_average(timeOut,dataOut);
[N_sal_ce06_nsif,daily_mean_sal_ce06_nsif,stddev_sal_ce06_nsif,ci_sal_ce06_nsif] = daily_clim(conf,sal_ce06_nsif,time_ce06_nsif,11);
dum = ncread(file,'mole_concentration_of_dissolved_molecular_oxygen_in_sea_water')*.032; % convert from micromol/L to mg/L using molar mass of O2
dum_time = ncread(file,'time')/86400 + datenum(1970,1,1);
oxy_ce06_nsif = interp1(dum_time,dum,time_ce06_nsif);
[timeOut,dataOut] = FillData2(time_ce06_nsif,oxy_ce06_nsif,1.5,.0069);
[~,oxy_daily_ce06_nsif] = daily_average(timeOut,dataOut);
[N_oxy_ce06_nsif,daily_mean_oxy_ce06_nsif,stddev_oxy_ce06_nsif,ci_oxy_ce06_nsif] = daily_clim(conf,oxy_ce06_nsif,time_ce06_nsif,11);

file = '~/Desktop/OCNMS/WA_Endurance/ooi-ce06issm-mfd37.nc';
time_ce06_mfn = ncread(file,'time')/86400 + datenum(1970,1,1);
temp_ce06_mfn = ncread(file,'sea_water_temperature');
[timeOut,dataOut] = FillData2(time_ce06_mfn,temp_ce06_mfn,1.5,.0069);
[time_daily_ce06_mfn,temp_daily_ce06_mfn] = daily_average(timeOut,dataOut);
[N_temp_ce06_mfn,daily_mean_temp_ce06_mfn,stddev_temp_ce06_mfn,ci_temp_ce06_mfn] = daily_clim(conf,temp_ce06_mfn,time_ce06_mfn,11);
sal_ce06_mfn = ncread(file,'sea_water_practical_salinity');
sal_ce06_mfn(find(sal_ce06_mfn < 25)) = NaN;
[timeOut,dataOut] = FillData2(time_ce06_mfn,sal_ce06_mfn,1.5,.0069);
[~,sal_daily_ce06_mfn] = daily_average(timeOut,dataOut);
[N_sal_ce06_mfn,daily_mean_sal_ce06_mfn,stddev_sal_ce06_mfn,ci_sal_ce06_mfn] = daily_clim(conf,sal_ce06_mfn,time_ce06_mfn,11);
dum = ncread(file,'mole_concentration_of_dissolved_molecular_oxygen_in_sea_water')*.032; % convert from micromol/L to mg/L using molar mass of O2
dum_time = ncread(file,'time')/86400 + datenum(1970,1,1);
oxy_ce06_mfn = interp1(dum_time,dum,time_ce06_mfn);
[timeOut,dataOut] = FillData2(time_ce06_mfn,oxy_ce06_mfn,1.5,.0069);
[~,oxy_daily_ce06_mfn] = daily_average(timeOut,dataOut);
[N_oxy_ce06_mfn,daily_mean_oxy_ce06_mfn,stddev_oxy_ce06_mfn,ci_oxy_ce06_mfn] = daily_clim(conf,oxy_ce06_mfn,time_ce06_mfn,11);

file = '~/Desktop/OCNMS/WA_Endurance/ooi-ce07shsm-sbd11.nc';
time_ce07_sbd = ncread(file,'time')/86400 + datenum(1970,1,1);
temp_ce07_sbd = ncread(file,'sea_surface_temperature');
temp_ce07_sbd(find(temp_ce07_sbd < 7)) = NaN;
[timeOut,dataOut] = FillData2(time_ce07_sbd,temp_ce07_sbd,1.5,.0069);
[time_daily_ce07_sbd,temp_daily_ce07_sbd] = daily_average(timeOut,dataOut);
[N_temp_ce07_sbd,daily_mean_temp_ce07_sbd,stddev_temp_ce07_sbd,ci_temp_ce07_sbd] = daily_clim(conf,temp_ce07_sbd,time_ce07_sbd,11);
sal_ce07_sbd = ncread(file,'sea_water_practical_salinity');
sal_ce07_sbd(find(sal_ce07_sbd < 20)) = NaN;
time_ce07_sbd2 = ncread(file,'time')/86400 + datenum(1970,1,1);
[timeOut,dataOut] = FillData2(time_ce07_sbd2,sal_ce07_sbd,1.5,.0069);
[time_daily_ce07_sbd2,sal_daily_ce07_sbd] = daily_average(timeOut,dataOut);
[N_sal_ce07_sbd,daily_mean_sal_ce07_sbd,stddev_sal_ce07_sbd,ci_sal_ce07_sbd] = daily_clim(conf,sal_ce07_sbd,time_ce07_sbd2,11);

file = '~/Desktop/OCNMS/WA_Endurance/ooi-ce07shsm-rid27.nc';
time_ce07_nsif = ncread(file,'time')/86400 + datenum(1970,1,1);
temp_ce07_nsif = ncread(file,'sea_water_temperature');
sal_ce07_nsif = ncread(file,'sea_water_practical_salinity');
[timeOut,dataOut] = FillData2(time_ce07_nsif,temp_ce07_nsif,1.5,1/24/60);
[time_daily_ce07_nsif,temp_daily_ce07_nsif] = daily_average(timeOut,dataOut);
[N_temp_ce07_nsif,daily_mean_temp_ce07_nsif,stddev_temp_ce07_nsif,ci_temp_ce07_nsif] = daily_clim(conf,temp_ce07_nsif,time_ce07_nsif,11);
[timeOut,dataOut] = FillData2(time_ce07_nsif,sal_ce07_nsif,1.5,1/24/60);
[~,sal_daily_ce07_nsif] = daily_average(timeOut,dataOut);
[N_sal_ce07_nsif,daily_mean_sal_ce07_nsif,stddev_sal_ce07_nsif,ci_sal_ce07_nsif] = daily_clim(conf,sal_ce07_nsif,time_ce07_nsif,11);
dum = ncread(file,'mole_concentration_of_dissolved_molecular_oxygen_in_sea_water')*.032; % convert from micromol/L to mg/L using molar mass of O2
dumt = ncread(file,'time')/86400 + datenum(1970,1,1);
oxy_ce07_nsif = interp1(dumt,dum,time_ce07_nsif);
oxy_ce07_nsif(find(oxy_ce07_nsif > 20)) = NaN;
[timeOut,dataOut] = FillData2(time_ce07_nsif,oxy_ce07_nsif,1.5,1/24/4);
[~,oxy_daily_ce07_nsif] = daily_average(time_ce07_nsif,oxy_ce07_nsif);
[N_oxy_ce07_nsif,daily_mean_oxy_ce07_nsif,stddev_oxy_ce07_nsif,ci_oxy_ce07_nsif] = daily_clim(conf,oxy_ce07_nsif,time_ce07_nsif,11);

file = '~/Desktop/OCNMS/WA_Endurance/ooi-ce07shsm-mfd37.nc';
time_ce07_mfn = ncread(file,'time')/86400 + datenum(1970,1,1);
temp_ce07_mfn = ncread(file,'sea_water_temperature');
sal_ce07_mfn = ncread(file,'sea_water_practical_salinity');
sal_ce07_mfn(find(sal_ce07_mfn < 32)) = NaN;
[timeOut,dataOut] = FillData2(time_ce07_mfn,temp_ce07_mfn,1.5,1/24/4);
[time_daily_ce07_mfn,temp_daily_ce07_mfn] = daily_average(timeOut,dataOut);
[N_temp_ce07_mfn,daily_mean_temp_ce07_mfn,stddev_temp_ce07_mfn,ci_temp_ce07_mfn] = daily_clim(conf,temp_ce07_mfn,time_ce07_mfn,11);
[timeOut,dataOut] = FillData2(time_ce07_mfn,sal_ce07_mfn,1.5,1/24/4);
[~,sal_daily_ce07_mfn] = daily_average(timeOut,dataOut);
[N_sal_ce07_mfn,daily_mean_sal_ce07_mfn,stddev_sal_ce07_mfn,ci_sal_ce07_mfn] = daily_clim(conf,sal_ce07_mfn,time_ce07_mfn,11);
dum = ncread(file,'mole_concentration_of_dissolved_molecular_oxygen_in_sea_water')*.032; % convert from micromol/L to mg/L using molar mass of O2
dumt = ncread(file,'time')/86400 + datenum(1970,1,1);;
oxy_ce07_mfn = interp1(dumt,dum,time_ce07_mfn);
oxy_ce07_mfn(find(oxy_ce07_mfn > 12)) = NaN;
[timeOut,dataOut] = FillData2(time_ce07_mfn,oxy_ce07_mfn,1.5,1/24/4);
[~,oxy_daily_ce07_mfn] = daily_average(time_ce07_mfn,oxy_ce07_mfn);
[N_oxy_ce07_mfn,daily_mean_oxy_ce07_mfn,stddev_oxy_ce07_mfn,ci_oxy_ce07_mfn] = daily_clim(conf,oxy_ce07_mfn,time_ce07_mfn,11);
end

% Plot all locations of T,S at similar depths for each year together
% 015 and ce06 - bottom values of T,S,O; nsif values of T
% 042 and ce07 - bottom values of T,S,O; nsif values of T,S

if plot_AnnualMoorings == 'y'
% Bottom T/S
for looploop = 1:2
    if looploop == 1
        inds = find(contains(site_names,'015')); 
        isoname = '15m'; ooi_site = 'ce06'; lname = 'OOI 06';
    else
        inds = find(contains(site_names,'042') | contains(site_names,'027'));
        isoname = '42m'; ooi_site = 'ce07'; lname = 'OOI 07';
    end
colors = cmocean('phase',length(inds)+2); colors = colors(1:end-1,:);
for loop = 1:3
    if loop == 1
        varname = 'Temperature'; axlim = [6 16]; var1 = temp_daily; 
        eval(['var2 = temp_daily_',ooi_site,'_mfn;']); yl = '\circC';
    elseif loop == 2
        varname = 'Salinity'; var1 = sal_daily; yl = 'psu';
        eval(['var2 = sal_daily_',ooi_site,'_mfn;']);
        if looploop == 1; axlim = [26 36]; else
            axlim = [30 35]; end
    else
        varname = 'Oxygen'; var1 = oxy_daily; yl = 'mg L^-^1';
        eval(['var2 = oxy_daily_',ooi_site,'_mfn;']);
        if looploop == 1; axlim = [0 15]; else
            axlim = [0 12]; end
    end
        eval(['time_ooi = time_daily_',ooi_site,'_mfn;']);
for i = 1:length(years)
    if i == 1 || i==6 || i==11
        figure('position',[100 100 1000 1000])
    end
    if i < 6
        sb=subplot(5,1,i);pos=get(sb,'position');
    elseif i > 5 && i < 11
        sb=subplot(5,1,i-5);pos=get(sb,'position');
    else
        sb=subplot(5,1,i-10);pos=get(sb,'position');
    end
    ind = find(time_daily >= datenum(yy(i),1,1) & time_daily < datenum(yy(i+1),1,1));
    for j = 1:length(inds)
        plot(time_daily(ind),var1{inds(j)}(ind,end),'color',colors(j,:),'linewidth',1.5); hold on
    end
    if yy(i) >= 2014
        ind = find(time_ooi >= datenum(yy(i),1,1) & time_ooi < datenum(yy(i+1),1,1));
        plot(time_ooi(ind),var2(ind),'color','k','linewidth',1.5); hold on
    end
    set(gca,'xlim',[datenum(yy(i),5,1) datenum(yy(i),11,1)])
    set(gca,'ylim',axlim)
    ylabel(yl)
    datetick('x','mmm','keeplimits')
    tt = [num2str(yy(i)),' Bottom ',varname]; title(tt,'fontsize',16)
    if i == 3 || i==8 || i==13
        legend([site_names(inds); lname],'Location','EastOutside','Box','Off')
        set(sb,'position',pos)
    end
    if i == 5 || i == 10 || i == length(years)
        set(gcf,'color','white');
        tt = ['~/Desktop/OCNMS/',isoname,'_Bottom',varname,'_',num2str(yy(i)-4),'_',num2str(yy(i)),'.png'];
        saveas(gcf,tt)
    end
end
end
end

% Near Surface T/S
for looploop = 1:2
    if looploop == 1
        inds = find(contains(site_names,'015')); loopnum = 1;
        isoname = '15m'; ooi_site = 'ce06'; lname = 'OOI 06';
    else
        inds = find(contains(site_names,'042') | contains(site_names,'027'));
        isoname = '42m'; ooi_site = 'ce07'; lname = 'OOI 07'; loopnum = 2;
    end
colors = cmocean('phase',length(inds)+2); colors = colors(1:end-1,:);
yy = [str2double(years) 2023];
for loop = 1:loopnum
    if loop == 1
        varname = 'Temperature'; axlim = [6 16]; var1 = temp_daily; 
        eval(['var2 = temp_daily_',ooi_site,'_nsif;']); yl = '\circC';
        eval(['time_ooi = time_daily_',ooi_site,'_nsif;']);
    else
        varname = 'Salinity'; axlim = [28 34]; var1 = sal_daily; 
        eval(['var2 = sal_daily_',ooi_site,'_nsif;']); yl = 'psu';      
        eval(['time_ooi = time_daily_',ooi_site,'_nsif;']);
    end
for i = 1:length(years)
    if i == 1 || i==6 || i==11
        figure('position',[100 100 1000 1000])
    end
    if i < 6
        sb=subplot(5,1,i);pos=get(sb,'position');
    elseif i > 5 && i < 11
        sb=subplot(5,1,i-5);pos=get(sb,'position');
    else
        sb=subplot(5,1,i-10);pos=get(sb,'position');
    end
    ind = find(time_daily >= datenum(yy(i),1,1) & time_daily < datenum(yy(i+1),1,1));
    for j = 1:length(inds)
        plot(time_daily(ind),var1{inds(j)}(ind,2),'color',colors(j,:),'linewidth',1.5); hold on
    end
    if yy(i) >= 2014
        ind = find(time_ooi >= datenum(yy(i),1,1) & time_ooi < datenum(yy(i+1),1,1));
        plot(time_ooi(ind),var2(ind),'color','k','linewidth',1.5); hold on
    end
    set(gca,'xlim',[datenum(yy(i),5,1) datenum(yy(i),11,1)])
    set(gca,'ylim',axlim)
    ylabel(yl)
    datetick('x','mmm','keeplimits')
    tt = [num2str(yy(i)),' Near Surface ',varname]; title(tt,'fontsize',16)
    if i == 3 || i==8 || i==13
        legend([site_names(inds); lname],'Location','EastOutside','Box','Off')
        set(sb,'position',pos)
    end
    if i == 5 || i == 10 || i == length(years)
        set(gcf,'color','white');
        tt = ['~/Desktop/OCNMS/',isoname,'_NearSurface',varname,'_',num2str(yy(i)-4),'_',num2str(yy(i)),'.png'];
        saveas(gcf,tt)
    end
end
end
end

% Near Surface Velocity
isoname = '42m'; ooi_site = 'ce07'; lname = 'OOI 07'; loopnum = 2;
colors = cmocean('phase',length(inds)+2); colors = colors(1:end-1,:);
yy = [str2double(years) 2023];
for loop = 1:loopnum
    if loop == 1
        varname = 'Along-shelf Velocity'; axlim = [-50 50]; var1 = along_lp; 
        eval(['var2 = along_lp_',ooi_site,';']);
        eval(['time_ooi = time_',ooi_site,';']);
    else
        varname = 'Across-shelf Velocity'; axlim = [-50 50]; var1 = across_lp; 
        eval(['var2 = across_lp_',ooi_site,';']);           
        eval(['time_ooi = time_',ooi_site,';']);
    end
for i = 1:length(years)
    if i == 1 || i==6 || i==11
        figure('position',[100 100 1000 1000])
    end
    if i < 6
        sb=subplot(5,1,i);pos=get(sb,'position');
    elseif i > 5 && i < 11
        sb=subplot(5,1,i-5);pos=get(sb,'position');
    else
        sb=subplot(5,1,i-10);pos=get(sb,'position');
    end
    ind = find(time >= datenum(yy(i),1,1) & time < datenum(yy(i+1),1,1));
    for j = 1:length(inds)
        plot(time(ind),var1(ind,j),'color',colors(j,:),'linewidth',1.5); hold on
    end
    if yy(i) >= 2014
        ind = find(time_ooi >= datenum(yy(i),1,1) & time_ooi < datenum(yy(i+1),1,1));
        plot(time_ooi(ind),var2(ind),'color','k','linewidth',1.5); hold on
    end
    set(gca,'xlim',[datenum(yy(i),5,1) datenum(yy(i),11,1)])
    set(gca,'ylim',axlim)
    ylabel('cm s^-^1')
    datetick('x','mmm','keeplimits')
    tt = [num2str(yy(i)),' Near Surface ',varname]; title(tt,'fontsize',16)
    if i == 3 || i==8 || i==13
        legend([site_names(inds); lname],'Location','EastOutside','Box','Off')
        set(sb,'position',pos)
    end
    if i == 5 || i == 10 || i == length(years)
        set(gcf,'color','white');
        tt = ['~/Desktop/OCNMS/',isoname,'_NearSurface',varname,'_',num2str(yy(i)-4),'_',num2str(yy(i)),'.png'];
        saveas(gcf,tt)
    end
end
end
end

if calc_daily_means == 'y'
% Plot climatology and anomaly time series for each site from north to
% south with common isobaths plotted together
% How to account for large gaps in time series due to no winter sampling?
% Compute daily means over all years, then harmonic fits to those daily means
N_temp = cell(1,length(site_names));
N_sal = cell(1,length(site_names));
N_oxy = cell(1,length(site_names));
daily_mean_temp = cell(1,length(site_names));
daily_mean_sal = cell(1,length(site_names));
daily_mean_oxy = cell(1,length(site_names));
stddev_temp = cell(1,length(site_names));
stddev_sal = cell(1,length(site_names));
stddev_oxy = cell(1,length(site_names));
ci_temp = cell(1,length(site_names));
ci_sal = cell(1,length(site_names));
ci_oxy = cell(1,length(site_names));
for i = 1:length(site_names)
    site_names{i}
    N_temp{i} = NaN(length(ref_yrday),length(altitude{i}));
    N_sal{i} = NaN(length(ref_yrday),length(altitude{i}));
    N_oxy{i} = NaN(length(ref_yrday),length(altitude{i}));
    daily_mean_temp{i} = NaN(length(ref_yrday),length(altitude{i}));
    daily_mean_sal{i} = NaN(length(ref_yrday),length(altitude{i}));
    daily_mean_oxy{i} = NaN(length(ref_yrday),length(altitude{i}));
    stddev_temp{i} = NaN(length(ref_yrday),length(altitude{i}));
    stddev_sal{i} = NaN(length(ref_yrday),length(altitude{i}));
    stddev_oxy{i} = NaN(length(ref_yrday),length(altitude{i}));
    ci_temp{i} = NaN(length(ref_yrday),2,length(altitude{i}));
    ci_sal{i} = NaN(length(ref_yrday),2,length(altitude{i}));
    ci_oxy{i} = NaN(length(ref_yrday),2,length(altitude{i}));
    for j = 1:length(altitude{i})
        [N_temp{i}(:,j),dum_mean_temp,stddev_temp{i}(:,j),ci_temp{i}(:,:,j)] = daily_clim(conf,temp{i}(:,j),time,11);
        [N_sal{i}(:,j),dum_mean_sal,stddev_sal{i}(:,j),ci_sal{i}(:,:,j)] = daily_clim(conf,sal{i}(:,j),time,11);
        [N_oxy{i}(:,j),dum_mean_oxy,stddev_oxy{i}(:,j),ci_oxy{i}(:,:,j)] = daily_clim(conf,oxy{i}(:,j),time,11);
        if correct_endpts == 'y'
            if contains(site_names{i},'TH042') | contains(site_names{i},'MB015')
                clim_keep = 1:365;
            else
                dum=datevec(ref_yrday(1));
                clim_keep = find(ref_yrday >= datenum(dum(1),5,1) & ref_yrday < datenum(dum(1),10,1));
            end
        else
            clim_keep = 1:365;
        end
        daily_mean_temp{i}(clim_keep,j) = dum_mean_temp(clim_keep);
        if correct_endpts == 'y'
            dum=datevec(ref_yrday(1));
            clim_keep = find(ref_yrday >= datenum(dum(1),5,1) & ref_yrday < datenum(dum(1),10,1));
        else
            clim_keep = 1:365;
        end        
        daily_mean_sal{i}(clim_keep,j) = dum_mean_sal(clim_keep);
        daily_mean_oxy{i}(clim_keep,j) = dum_mean_oxy(clim_keep);
    end
end
% Note: 9/14/23 - Cutoff daily mean at May 1 and October 1 due to small
% amounts of data before/after these dates causing lots of wiggles, except
% for temperature data at MB015 and TH042

save daily_mean_Nstar_ci_OCNMS_OOI ci* daily_mean* N_* stddev_* ...
    temp* sal* oxy* across* along* time* site_names altitude
else
    
loadfile = '~/Desktop/OCNMS/daily_mean_Nstar_ci_OCNMS_OOI.mat';
load(loadfile)

end
if calc_harmonics == 'y'
    if load_harmonics_file == 'n'
temp_harmfit = cell(1,length(site_names));
sal_harmfit = cell(1,length(site_names));
oxy_harmfit = cell(1,length(site_names));
skill_temp = cell(1,length(site_names));
skill_sal = cell(1,length(site_names));
skill_oxy = cell(1,length(site_names));
scrit_temp = cell(1,length(site_names));
scrit_sal = cell(1,length(site_names));
scrit_oxy = cell(1,length(site_names));
Nstar_temp = cell(1,length(site_names));
Nstar_sal = cell(1,length(site_names));
Nstar_oxy = cell(1,length(site_names));
for i = 1:length(site_names)
    temp_harmfit{i} = NaN(length(ref_yrday),length(altitude{i}));
    sal_harmfit{i} = NaN(length(ref_yrday),length(altitude{i}));
    oxy_harmfit{i} = NaN(length(ref_yrday),length(altitude{i}));
    skill_temp{i} = NaN(length(harmonics),length(altitude{i}));
    skill_sal{i} = NaN(length(harmonics),length(altitude{i}));
    skill_oxy{i} = NaN(length(harmonics),length(altitude{i}));
    scrit_temp{i} = NaN(length(harmonics),length(altitude{i}));
    scrit_sal{i} = NaN(length(harmonics),length(altitude{i}));
    scrit_oxy{i} = NaN(length(harmonics),length(altitude{i}));
    Nstar_temp{i} = NaN(1,length(altitude{i}));
    Nstar_sal{i} = NaN(1,length(altitude{i}));
    Nstar_oxy{i} = NaN(1,length(altitude{i}));
    for j = 1:length(altitude{i})
        % Cutoff the beginning and end of time series when confidence
        % intervals are large due to low number of sampling years
        if correct_endpts == 'y'
            good1 = min(find(ci_temp{i}(:,2,j)-daily_mean_temp{i}(:,j) < 0.2*nanmean(daily_mean_temp{i}(:,j))));
            good2 = max(find(ci_temp{i}(:,2,j)-daily_mean_temp{i}(:,j) < 0.2*nanmean(daily_mean_temp{i}(:,j))));
        else
            good1 = min(find(~isnan(daily_mean_temp{i}(:,j))));
            good2 = max(find(~isnan(daily_mean_temp{i}(:,j))));
        end            
        x = (ref_yrday(good1:good2) - ref_yrday(good1))/(365.2422); % time in years
        y = daily_mean_temp{i}(good1:good2,j);
        [edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
        Nstar_temp{i}(j) = floor(edofart);
        [temp_harmfit{i}(good1:good2,j),skill_temp{i}(:,j),scrit_temp{i}(:,j),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp{i}(j),harmonics);
        % Insert a check on skill_temp vs scrit_temp and if skill is less
        % than scrit, remove days during which number of years in daily mean is
        % less than a specified number (10? 8? 5?)
        %beta_keep = find(skill_temp{i}(:,j) > scrit_temp{i}(:,j)); count = 0;
        %while isempty(beta_keep) & ~isempty(good1) % Recalculate N* and harmonic fits
        %    count = count+1;
        %    temp_harmfit{i}(:,j) = NaN; skill_temp{i}(:,j) = NaN; scrit_temp{i}(:,j) = NaN;
        %    good1 = min(find(N_temp{i}(:,j)>=count));
        %    good2 = max(find(N_temp{i}(:,j)>=count));
        %    x = (ref_yrday(good1:good2) - ref_yrday(good1))/(365.2422); % time in years
        %    y = daily_mean_temp{i}(good1:good2,j);
        %    [edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
        %    Nstar_temp{i}(j) = floor(edofart);
        %    [temp_harmfit{i}(good1:good2,j),skill_temp{i}(:,j),scrit_temp{i}(:,j),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp{i}(j),harmonics);
        %    beta_keep = find(skill_temp{i}(:,j) > scrit_temp{i}(:,j));
        %end
        %if beta_keep < 6
        %    temp_harmfit{i}(:,j) = NaN; skill_temp{i}(:,j) = NaN; scrit_temp{i}(:,j) = NaN;
        %    [temp_harmfit{i}(good1:good2,j),skill_temp{i}(beta_keep,j),scrit_temp{i}(beta_keep,j),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp{i}(j),harmonics(beta_keep));
        %end
        % Cutoff the beginning and end of time series when confidence
        % intervals are large due to low number of sampling years
        if correct_endpts == 'y'
            good1 = min(find(ci_sal{i}(:,2,j)-daily_mean_sal{i}(:,j) < 0.2*nanmean(daily_mean_sal{i}(:,j))));
            good2 = max(find(ci_sal{i}(:,2,j)-daily_mean_sal{i}(:,j) < 0.2*nanmean(daily_mean_sal{i}(:,j))));
        else
            good1 = min(find(~isnan(daily_mean_sal{i}(:,j))));
            good2 = max(find(~isnan(daily_mean_sal{i}(:,j))));
        end
        x = (ref_yrday(good1:good2) - ref_yrday(good1))/(365.2422); % time in years
        y = daily_mean_sal{i}(good1:good2,j);
        [edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
        Nstar_sal{i}(j) = floor(edofart);
        [sal_harmfit{i}(good1:good2,j),skill_sal{i}(:,j),scrit_sal{i}(:,j),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_sal{i}(j),harmonics);
        % Cutoff the beginning and end of time series when confidence
        % intervals are large due to low number of sampling years
        if correct_endpts == 'y'
            good1 = min(find(ci_oxy{i}(:,2,j)-daily_mean_oxy{i}(:,j) < 0.2*nanmean(daily_mean_oxy{i}(:,j))));
            good2 = max(find(ci_oxy{i}(:,2,j)-daily_mean_oxy{i}(:,j) < 0.2*nanmean(daily_mean_oxy{i}(:,j))));
        else
            good1 = min(find(~isnan(daily_mean_oxy{i}(:,j))));
            good2 = max(find(~isnan(daily_mean_oxy{i}(:,j))));
        end
        x = (ref_yrday(good1:good2) - ref_yrday(good1))/(365.2422); % time in years
        y = daily_mean_oxy{i}(good1:good2,j);
        [edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
        Nstar_oxy{i}(j) = floor(edofart);
        [oxy_harmfit{i}(good1:good2,j),skill_oxy{i}(:,j),scrit_oxy{i}(:,j),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_oxy{i}(j),harmonics);
    end
end
    if correct_endpts == 'y'
        harmonics_file = ['~/Desktop/OCNMS/harmonics_',num2str(length(harmonics)),'cycles_correct_endpts_calcs.mat'];
    else
        harmonics_file = ['~/Desktop/OCNMS/harmonics_',num2str(length(harmonics)),'cycles_calcs.mat'];
    end
        save(harmonics_file,'daily_mean_temp','stddev_temp','ci_temp',...
            'temp_harmfit','skill_temp','scrit_temp','Nstar_temp',...
            'daily_mean_sal','stddev_sal','ci_sal',...
            'sal_harmfit','skill_sal','scrit_sal','Nstar_sal',...
            'daily_mean_oxy','stddev_oxy','ci_oxy',...
            'oxy_harmfit','skill_oxy','scrit_oxy','Nstar_oxy',...
            'daily_mean_along','stddev_along','ci_along',...
            'vel_harmfit','skill_vel','scrit_vel','Nstar_vel')
    else
    if correct_endpts == 'y'
        harmonics_file = ['~/Desktop/OCNMS/harmonics_',num2str(length(harmonics)),'cycles_correct_endpts_calcs.mat'];
    else
        harmonics_file = ['~/Desktop/OCNMS/harmonics_',num2str(length(harmonics)),'cycles_calcs.mat'];
    end
        load(harmonics_file)        
    end
end

% OOI Sites - need to add surface values
ooi_sites = ['CE06';'CE07'];
ooi_depths = [1 7 29
              1 7 87];
if calc_harmonics == 'y'
skill_temp_ooi = cell(1,2);     
skill_temp_ooi{1} = NaN(length(harmonics),3);
skill_temp_ooi{2} = NaN(length(harmonics),3);
scrit_temp_ooi = cell(1,2);     
scrit_temp_ooi{1} = NaN(length(harmonics),3);
scrit_temp_ooi{2} = NaN(length(harmonics),3);
Nstar_temp_ooi = NaN(2,3);
skill_sal_ooi = cell(1,2);     
skill_sal_ooi{1} = NaN(length(harmonics),3);
skill_sal_ooi{2} = NaN(length(harmonics),3);
scrit_sal_ooi = cell(1,2);     
scrit_sal_ooi{1} = NaN(length(harmonics),3);
scrit_sal_ooi{2} = NaN(length(harmonics),3);
Nstar_sal_ooi = NaN(2,3);
skill_oxy_ooi = cell(1,2);     
skill_oxy_ooi{1} = NaN(length(harmonics),3);
skill_oxy_ooi{2} = NaN(length(harmonics),3);
scrit_oxy_ooi = cell(1,2);     
scrit_oxy_ooi{1} = NaN(length(harmonics),3);
scrit_oxy_ooi{2} = NaN(length(harmonics),3);
Nstar_oxy_ooi = NaN(2,3);
x = (ref_yrday - ref_yrday(1))/(365.2422); % time in years
y = daily_mean_temp_ce06_sbd;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_temp_ooi(1,1) = floor(edofart);
[temp_harmfit_ce06_sbd,skill_temp_ooi{1}(:,1),scrit_temp_ooi{1}(:,1),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp_ooi(1,1),harmonics);
y = daily_mean_sal_ce06_sbd;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_sal_ooi(1,1) = floor(edofart);
[sal_harmfit_ce06_sbd,skill_sal_ooi{1}(:,1),scrit_sal_ooi{1}(:,1),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_sal_ooi(1,1),harmonics);
y = daily_mean_temp_ce06_nsif;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_temp_ooi(1,2) = floor(edofart);
[temp_harmfit_ce06_nsif,skill_temp_ooi{1}(:,2),scrit_temp_ooi{1}(:,2),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp_ooi(1,2),harmonics);
y = daily_mean_sal_ce06_nsif;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_sal_ooi(1,2) = floor(edofart);
[sal_harmfit_ce06_nsif,skill_sal_ooi{1}(:,2),scrit_sal_ooi{1}(:,2),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_sal_ooi(1,2),harmonics);
y = daily_mean_oxy_ce06_nsif;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_oxy_ooi(1,2) = floor(edofart);
[oxy_harmfit_ce06_nsif,skill_oxy_ooi{1}(:,2),scrit_oxy_ooi{1}(:,2),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_oxy_ooi(1,2),harmonics);
y = daily_mean_temp_ce06_mfn;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_temp_ooi(1,3) = floor(edofart);
[temp_harmfit_ce06_mfn,skill_temp_ooi{1}(:,3),scrit_temp_ooi{1}(:,3),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp_ooi(1,3),harmonics);
y = daily_mean_sal_ce06_mfn;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_sal_ooi(1,3) = floor(edofart);
[sal_harmfit_ce06_mfn,skill_sal_ooi{1}(:,3),scrit_sal_ooi{1}(:,3),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_sal_ooi(1,3),harmonics);
y = daily_mean_oxy_ce06_mfn;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_oxy_ooi(1,3) = floor(edofart);
[oxy_harmfit_ce06_mfn,skill_oxy_ooi{1}(:,3),scrit_oxy_ooi{1}(:,3),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_oxy_ooi(1,3),harmonics);

y = daily_mean_temp_ce07_sbd;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_temp_ooi(2,1) = floor(edofart);
[temp_harmfit_ce07_sbd,skill_temp_ooi{2}(:,1),scrit_temp_ooi{2}(:,1),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp_ooi(2,1),harmonics);
y = daily_mean_sal_ce07_sbd;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_sal_ooi(2,1) = floor(edofart);
[sal_harmfit_ce07_sbd,skill_sal_ooi{2}(:,1),scrit_sal_ooi{2}(:,1),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_sal_ooi(2,1),harmonics);
y = daily_mean_temp_ce07_nsif;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_temp_ooi(2,2) = floor(edofart);
[temp_harmfit_ce07_nsif,skill_temp_ooi{2}(:,2),scrit_temp_ooi{2}(:,2),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp_ooi(2,2),harmonics);
y = daily_mean_sal_ce07_nsif;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_sal_ooi(2,2) = floor(edofart);
[sal_harmfit_ce07_nsif,skill_sal_ooi{2}(:,2),scrit_sal_ooi{2}(:,2),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_sal_ooi(2,2),harmonics);
y = daily_mean_temp_ce07_mfn;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_temp_ooi(2,3) = floor(edofart);
[temp_harmfit_ce07_mfn,skill_temp_ooi{2}(:,3),scrit_temp_ooi{2}(:,3),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_temp_ooi(2,3),harmonics);
y = daily_mean_sal_ce07_mfn;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_sal_ooi(2,3) = floor(edofart);
[sal_harmfit_ce07_mfn,skill_sal_ooi{2}(:,3),scrit_sal_ooi{2}(:,3),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_sal_ooi(2,3),harmonics);
y = daily_mean_oxy_ce07_mfn;
[edofart,~] = edof(y,y,length(y),0.4*length(y),0.8*length(y));
Nstar_oxy_ooi(2,3) = floor(edofart);
[oxy_harmfit_ce07_mfn,skill_oxy_ooi{2}(:,3),scrit_oxy_ooi{2}(:,3),f,p,lhs,rhs,beta,beta_conf] = harmonic_regression(x',y,conf,Nstar_oxy_ooi(2,3),harmonics);

% Plot Model Skill, critical skill and N*
var = 'temp';
switch var
    case 'temp'
        skill = skill_temp; skill_ooi = skill_temp_ooi;
        scrit = scrit_temp; scrit_ooi = scrit_temp_ooi;
        Nstar = Nstar_temp; Nstar_ooi = Nstar_temp_ooi;
        label = 'Temperature';
    case 'sal'
        skill = skill_sal; skill_ooi = skill_sal_ooi;
        scrit = scrit_sal; scrit_ooi = scrit_sal_ooi;
        Nstar = Nstar_sal; Nstar_ooi = Nstar_sal_ooi;
        label = 'Salinity';
    case 'oxy'
        skill = skill_oxy; skill_ooi = skill_oxy_ooi;
        scrit = scrit_oxy; scrit_ooi = scrit_oxy_ooi;
        Nstar = Nstar_oxy; Nstar_ooi = Nstar_oxy_ooi;
        label = 'Oxygen';
    case 'vel'
        skill = skill_vel; skill_ooi = skill_vel_ooi;
        scrit = scrit_vel; scrit_ooi = scrit_vel_ooi;
        Nstar = Nstar_vel; Nstar_ooi = Nstar_vel_ooi;
        label = 'Velocity';
end        
count1 = 0; count2 = 0; count3 = 0; 
for i = 1:length(site_names)
        switch site_names{i}(end-2:end)
            case '015'
                figure(1); set(gcf,'position',[100 100 1000 1000])
                count1 = count1+1;
                subplot(6,1,count1)
                for k = 1:length(harmonics)
                    b = bar((1:length(altitude{i}))+k*.09,skill{i}(k,:),.08); hold on; bc = get(b,'FaceColor');
                    plot((1:length(altitude{i}))+k*.09,scrit{i}(k,:),'k.','markersize',20); hold on
                end
                xlim([0.5 length(altitude{i})+1])
                ylim([0 1.2])
                for j = 1:length(altitude{i})
                    tt = ['N*=',num2str(Nstar{i}(j))];
                    text(j,1.1,tt,'fontsize',12)
                end
                set(gca,'xtick',1.3:1:length(altitude{i})+0.3)
                set(gca,'xticklabel',(str2num(site_names{i}(end-2:end))-altitude{i}))
                ylabel(site_names{i})
                set(gca,'fontsize',14)
                if count1 == 1
                    tt = ['Regression Model Skill for ',label,', 1-6 Harmonics'];
                    title(tt)
                end
                if count1 == 5
                subplot(6,1,6)
                for k = 1:length(harmonics)
                    b = bar((1:3)+k*.09,skill_ooi{1}(k,:),.08); hold on; bc = get(b,'FaceColor');
                    plot((1:3)+k*.09,scrit_ooi{1}(k,:),'k.','markersize',20); hold on
                end
                xlim([0.5 4])
                ylim([0 1.2])
                for j = 1:3
                    tt = ['N*=',num2str(Nstar_ooi(1,j))];
                    text(j,1.1,tt,'fontsize',12)
                end
                set(gca,'xtick',1.3:1:3+0.3)
                set(gca,'xticklabel',(ooi_depths(1,:)))
                ylabel(ooi_sites(1,:))
                set(gca,'fontsize',14)
                xlabel('Depth (m)'); 
                set(gcf,'color','white'); 
                tt = ['~/Desktop/OCNMS/015_',label,'_ModelSkill.png'];
                saveas(gcf,tt);
                end
           case {'042', '027'}
                figure(2); set(gcf,'position',[100 100 1000 1000])
                count2 = count2+1;
                subplot(6,1,count2);
                for k = 1:length(harmonics)
                    b = bar((1:length(altitude{i}))+k*.09,skill{i}(k,:),.08); hold on; bc = get(b,'FaceColor');
                    plot((1:length(altitude{i}))+k*.09,scrit{i}(k,:),'k.','markersize',20); hold on
                end
                xlim([0.5 length(altitude{i})+1])
                ylim([0 1.2])
                for j = 1:length(altitude{i})
                    tt = ['N*=',num2str(Nstar{i}(j))];
                    text(j,1.1,tt,'fontsize',12)
                end
                set(gca,'xtick',1.3:1:length(altitude{i})+0.3)
                set(gca,'xticklabel',(str2num(site_names{i}(end-2:end))-altitude{i}))
                ylabel(site_names{i})
                set(gca,'fontsize',14)
                if count2 == 1
                    tt = ['Regression Model Skill for ',label,', 1-6 Harmonics'];
                    title(tt)
                end
                if count2 == 5
                subplot(6,1,6)
                for k = 1:length(harmonics)
                    b = bar((1:3)+k*.09,skill_ooi{1}(k,:),.08); hold on; bc = get(b,'FaceColor');
                    plot((1:3)+k*.09,scrit_ooi{1}(k,:),'k.','markersize',20); hold on
                end
                xlim([0.5 4])
                ylim([0 1.2])
                for j = 1:3
                    tt = ['N*=',num2str(Nstar_ooi(1,j))];
                    text(j,1.1,tt,'fontsize',12)
                end
                set(gca,'xtick',1.3:1:3+0.3)
                set(gca,'xticklabel',(ooi_depths(1,:)))
                ylabel(ooi_sites(1,:))
                set(gca,'fontsize',14)
                xlabel('Depth (m)'); 
                set(gcf,'color','white'); 
                tt = ['~/Desktop/OCNMS/042_',label,'_ModelSkill.png'];
                saveas(gcf,tt);
                end
            case {'050', '065', '100'}
                figure(3); set(gcf,'position',[100 100 1000 1000])
                count3 = count3+1;
                subplot(6,1,count3)
                for k = 1:length(harmonics)
                    b = bar((1:length(altitude{i}))+k*.09,skill{i}(k,:),.08); hold on; bc = get(b,'FaceColor');
                    plot((1:length(altitude{i}))+k*.09,scrit{i}(k,:),'k.','markersize',20); hold on
                end
                xlim([0.5 length(altitude{i})+1])
                ylim([0 1.2])
                for j = 1:length(altitude{i})
                    tt = ['N*=',num2str(Nstar{i}(j))];
                    text(j,1.1,tt,'fontsize',12)
                end
                set(gca,'xtick',1.3:1:length(altitude{i})+0.3)
                set(gca,'xticklabel',(str2num(site_names{i}(end-2:end))-altitude{i}))
                ylabel(site_names{i})
                set(gca,'fontsize',14)
                if count3 == 1
                    tt = ['Regression Model Skill for ',label,', 1-6 Harmonics'];
                    title(tt)
                end
                if count3 == 5
                subplot(6,1,6)
                for k = 1:length(harmonics)
                    b = bar((1:3)+k*.09,skill_ooi{2}(k,:),.08); hold on; bc = get(b,'FaceColor');
                    plot((1:3)+k*.09,scrit_ooi{2}(k,:),'k.','markersize',20); hold on
                end
                xlim([0.5 4])
                ylim([0 1.2])
                for j = 1:3
                    tt = ['N*=',num2str(Nstar_ooi(1,j))];
                    text(j,1.1,tt,'fontsize',12)
                end
                set(gca,'xtick',1.3:1:3+0.3)
                set(gca,'xticklabel',(ooi_depths(2,:)))
                ylabel(ooi_sites(2,:))
                set(gca,'fontsize',14)
                xlabel('Depth (m)'); 
                set(gcf,'color','white'); 
                tt = ['~/Desktop/OCNMS/065_',label,'_ModelSkill.png'];
                saveas(gcf,tt);
                end
        end
end
end
 
for depth_loop = 1:3
for var_loop = 1:4
    if var_loop == 1
        var = temp; ci = ci_temp; daily_mean = daily_mean_temp;
        ylim = [7 15]; varname = 'Temp'; yl = ('Temperature (\circC)');
        if depth_loop < 3
        ooi_sbd = daily_mean_temp_ce06_sbd; ooi_ci_sbd = ci_temp_ce06_sbd;
        ooi_nsif = daily_mean_temp_ce06_nsif; ooi_ci_nsif = ci_temp_ce06_nsif;
        ooi_mfn = daily_mean_temp_ce06_mfn; ooi_ci_mfn = ci_temp_ce06_mfn;
        else
        ooi_sbd = daily_mean_temp_ce07_sbd; ooi_ci_sbd = ci_temp_ce07_sbd;
        ooi_nsif = daily_mean_temp_ce07_nsif; ooi_ci_nsif = ci_temp_ce07_nsif;
        ooi_mfn = daily_mean_temp_ce07_mfn; ooi_ci_mfn = ci_temp_ce07_mfn;
        end
        if calc_harmonics == 'y'
            harmfit = temp_harmfit; 
            ooi_harmfit_sbd = temp_harmfit_ce06_sbd;
            ooi_harmfit_nsif = temp_harmfit_ce06_nsif;
            ooi_harmfit_mfn = temp_harmfit_ce06_mfn;
        end
    elseif var_loop == 2
        var = sal; ci = ci_sal; daily_mean = daily_mean_sal;
        varname = 'Sal'; yl = ('Salinity (psu)');
        if depth_loop < 3
        ylim = [26 34]; 
        ooi_sbd = daily_mean_sal_ce06_sbd; ooi_ci_sbd = ci_sal_ce06_sbd;
        ooi_nsif = daily_mean_sal_ce06_nsif; ooi_ci_nsif = ci_sal_ce06_nsif;
        ooi_mfn = daily_mean_sal_ce06_mfn; ooi_ci_mfn = ci_sal_ce06_mfn;
        else
        ylim = [32 34]; 
        ooi_sbd = NaN(365,1); ooi_ci_sbd = NaN(365,2);
        ooi_nsif = NaN(365,1); ooi_ci_nsif = NaN(365,2);
        ooi_mfn = daily_mean_sal_ce07_mfn; ooi_ci_mfn = ci_sal_ce07_mfn;
        end
        if calc_harmonics == 'y'
            harmfit = sal_harmfit; 
            ooi_harmfit_sbd = sal_harmfit_ce06_sbd;
            ooi_harmfit_nsif = sal_harmfit_ce06_nsif;
            ooi_harmfit_mfn = sal_harmfit_ce06_mfn;
        end
    elseif var_loop == 3
        var = oxy; ci = ci_oxy; daily_mean = daily_mean_oxy;
        ylim = [0 10]; varname = 'Oxy'; yl = ('Oxygen (mg L^-^1)');
        ooi_sbd = NaN(365,1); ooi_ci_sbd = NaN(365,2);
        %ooi_nsif = daily_mean_oxy_ce06_nsif; ooi_ci_nsif = ci_oxy_ce06_nsif;
        ooi_nsif = NaN(365,1); ooi_ci_nsif = NaN(365,2);
        if depth_loop < 3        
        ooi_mfn = daily_mean_oxy_ce06_mfn; ooi_ci_mfn = ci_oxy_ce06_mfn;
        else
        ooi_mfn = daily_mean_oxy_ce07_mfn; ooi_ci_mfn = ci_oxy_ce07_mfn;
        end
        if calc_harmonics == 'y'
            harmfit = oxy_harmfit; 
            ooi_harmfit_sbd = NaN(365,1);
            %ooi_harmfit_nsif = oxy_harmfit_ce06_nsif;
            ooi_harmfit_nsif = NaN(365,1);
            ooi_harmfit_mfn = oxy_harmfit_ce06_mfn;
        end
    else
        var = along; ci = ci_along; daily_mean = daily_mean_along;
        ylim = [-20 20]; varname = 'Along'; yl = ('Velocity (cm s^-^1)');
        if depth_loop < 3
        ooi_sbd = NaN(365,1); ooi_ci_sbd = NaN(365,2);
        ooi_nsif = daily_mean_along_ce06; ooi_ci_nsif = ci_along_ce06;
        ooi_mfn = NaN(365,1); ooi_ci_mfn = NaN(365,2);
        else
        ooi_sbd = NaN(365,1); ooi_ci_sbd = NaN(365,2);
        ooi_nsif = daily_mean_along_ce07; ooi_ci_nsif = ci_along_ce07;
        ooi_mfn = NaN(365,1); ooi_ci_mfn = NaN(365,2);
        end
        if calc_harmonics == 'y'
            harmfit = oxy_harmfit; 
            ooi_harmfit_sbd = NaN(365,1);
            ooi_harmfit_nsif = along_harmfit_ce06;
            ooi_harmfit_mfn = NaN(365,1);
        end
    end
% Plot of daily mean and climatologies with OOI moorings
ll = cellfun('length', altitude); 
if depth_loop == 1
    ind = find(contains(site_names,'15'));
    colors = cmocean('phase',max(ll(ind))+1); colors = colors(1:end-1,:);
elseif depth_loop == 2
    ind = find(contains(site_names,'42') | contains(site_names,'27'));
    colors = cmocean('phase',8); colors = colors(1:end-1,:);
else
    ind = find(contains(site_names,'65') | contains(site_names,'50') | contains(site_names,'100'));
    colors = cmocean('phase',max(ll(ind))+1); colors = colors(1:end-1,:);
end
%colors = cmocean('phase',7); colors = colors(1:end-1,:);
indll = find(ll(ind) == max(ll(ind)));
if (var_loop < 4 | var_loop == 4 & depth_loop == 2)
f = figure(var_loop+4*(depth_loop-1)); set(f,'position',[100 100 1000 1000]); clf
for i = 1:length(ind)
    sb = subplot(length(ind)+1,1,i); sbpos = get(sb,'position');
    %ind2 = find(ismember(altitude{ind(i)},[15 10 5 1]));
    if contains(site_names{ind(i)},'42')
        ind2 = find(ismember(altitude{ind(i)},[42 38 35 30 20 10 1]));
        ind3 = 1:length(ind2);
    elseif contains(site_names{ind(i)},'27')
        ind2 = find(ismember(altitude{ind(i)},[27 23 20 15 10 1]));
        ind3 = 1:length(ind2);
    elseif contains(site_names{ind(i)},'65')
        ind2 = find(ismember(altitude{ind(i)},[65 60 50 40 30 20 1]));
        ind3 = 1:length(ind2);
    elseif contains(site_names{ind(i)},'50')
        ind2 = find(ismember(altitude{ind(i)},[50 40 30 20 10 1]));
        ind3 = 1:length(ind2);
    elseif contains(site_names{ind(i)},'100')
        ind2 = find(ismember(altitude{ind(i)},[100 90 80 70 60 50 40 20 1]));
        ind3 = 1:length(ind2);
    else
        ind2 = 1:length(altitude{ind(i)}); 
        ind3 = find(ismember(altitude{ind(indll)},altitude{ind(i)}));
    end
    savl = [];
    for j = 1:length(ind2)  
        good = find(~isnan(ci{ind(i)}(:,2,ind2(j))));
        short_ts = length(find(~isnan(var{ind(i)}(:,ind2(j)))));
        if ~(var_loop == 1 & i == 4 & j == 2)
        if short_ts > 6*24*120 | (var_loop == 1 & depth_loop == 3)
        if ~isempty(good)
        if contains(site_names{ind(i)},'50')
            brk = find(good(2:end) - good(1:end-1) > 1);
            %ciplot(ci{ind(i)}(good(1:brk),1,ind2(j)),ci{ind(i)}(good(1:brk),2,ind2(j)),ref_yrday(good(1:brk)),colors(ind3(j),:)); hold on
            %ciplot(ci{ind(i)}(good((brk+1:end)),1,ind2(j)),ci{ind(i)}(good((brk+1:end)),2,ind2(j)),ref_yrday(good((brk+1:end))),colors(ind3(j),:)); hold on
        else
            %ciplot(ci{ind(i)}(good,1,ind2(j)),ci{ind(i)}(good,2,ind2(j)),ref_yrday(good),colors(ind3(j),:)); hold on
        end
        if var_loop == 4
            plot(ref_yrday,zeros(1,length(ref_yrday)),'k','HandleVisibility','off')
        end
        % Change to plot sites in single color and depths in different
        % linewidths (and remove MB015 0m outside clim_keep days)
        plot(ref_yrday,daily_mean{ind(i)}(:,ind2(j)),'color',colors(ind3(j),:),'linewidth',1.5); hold on; 
        %if i == 1 & j == 1
        %plot(ref_yrday(clim_keep),daily_mean{ind(i)}(clim_keep,ind2(j)),'color',colors(i,:),'linewidth',.5+(j-1)*.5); hold on; 
        %else
        %plot(ref_yrday,daily_mean{ind(i)}(:,ind2(j)),'color',colors(i,:),'linewidth',.5+(j-1)*.5); hold on; 
        %end
        if calc_harmonics == 'y'
            plot(ref_yrday,harmfit{ind(i)}(:,ind2(j)),'color',colors(ind3(j),:),'linewidth',1);
        end
        end
        savl = [savl altitude{ind(i)}(ind2(j))];
        end
        end
        datetick('x','mmm');
        set(gca,'ylim',[ylim(1) ylim(2)]); ylabel(yl)
        tt = [site_names{ind(i)}]; title(tt,'fontsize',14)
    end
    if var_loop < 3 && (i == 1 | i == 4 & depth_loop == 2)
    if depth_loop == 1
        l = legend(string(15-savl),'Location','NorthWest','Box','Off');
        %if i == 1; title(l,'Depth (m)'); end
    elseif depth_loop == 2
        if contains(site_names{ind(i)},'42')
            l = legend(string(42-savl),'Location','NorthWest','Box','Off');
            if var_loop == 1
            pos = get(l,'position');
            set(l,'position',[pos(1) sbpos(2)+.005 pos(3) pos(4)])
            if i == 1; text(datenum(2001,1,5),16,'Depth (m)'); end
            else
            %if i == 1; title(l,'Depth (m)'); end
            end
        elseif contains(site_names{ind(i)},'27')
            l = legend(string(27-savl),'Location','NorthWest','Box','Off');
        end
    else
        if var_loop == 1
        if contains(site_names{ind(i)},'65')
            l = legend(string(65-savl),'Location','NorthWest','Box','Off');
        elseif contains(site_names{ind(i)},'50')
            l = legend(string(50-savl),'Location','NorthWest','Box','Off');
        elseif contains(site_names{ind(i)},'100')
            l = legend(string(100-savl),'Location','NorthWest','Box','Off');
        end
        %if i == 1; title(l,'Depth (m)'); end
        end
    end
    end
end
subplot(length(ind)+1,1,i+1)
%ciplot(ooi_ci_sbd(:,1),ooi_ci_sbd(:,2),ref_yrday,colors(1,:)); hold on
plot(ref_yrday,ooi_sbd,'color',colors(1,:),'linewidth',1.5); hold on
%plot(ref_yrday,ooi_sbd,'color',colors(6,:),'linewidth',.5); hold on
if calc_harmonics == 'y'
    plot(ref_yrday,ooi_harmfit_sbd,'color',colors(1,:),'linewidth',1.5);
end
%ciplot(ooi_ci_nsif(:,1),ooi_ci_nsif(:,2),ref_yrday,colors(3,:));
if var_loop == 4
    plot(ref_yrday,zeros(1,length(ref_yrday)),'k','HandleVisibility','off')
end
plot(ref_yrday,ooi_nsif,'color',colors(3,:),'linewidth',1.5); hold on
%plot(ref_yrday,ooi_nsif,'color',colors(6,:),'linewidth',1); hold on
if calc_harmonics == 'y'
    plot(ref_yrday,ooi_harmfit_nsif,'color',colors(3,:),'linewidth',1.5);
end
if depth_loop == 1
    cl = length(colors);
elseif depth_loop == 2
    cl = length(colors)-1;
end
%ciplot(ooi_ci_mfn(:,1),ooi_ci_mfn(:,2),ref_yrday,colors(cl,:));
plot(ref_yrday,ooi_mfn,'color',colors(cl,:),'linewidth',1.5);
%plot(ref_yrday,ooi_mfn,'color',colors(6,:),'linewidth',2);
if calc_harmonics == 'y'
    plot(ref_yrday,ooi_harmfit_mfn,'color',colors(cl,:),'linewidth',1.5);
end
datetick('x','mmm');
set(gca,'ylim',[ylim(1) ylim(2)]); ylabel(yl)
if depth_loop < 3
    tt = 'OOI Inshore'; title(tt, 'fontsize',14)
if var_loop < 3
    legend('1','7','29','Location','NorthWest','Box','Off')
end
else
    tt = 'OOI Shelf'; title(tt,'fontsize',14)
if var_loop == 1
    legend('1','7','87','Location','NorthWest','Box','Off')
end
end
set(gcf,'color','white');

if depth_loop == 1
    tt = ['~/Desktop/OCNMS/015_',varname,'_Climatologies_noharmfit.png'];
elseif depth_loop == 2
    tt = ['~/Desktop/OCNMS/042_',varname,'_Climatologies_noharmfit.png'];
else
    tt = ['~/Desktop/OCNMS/065_',varname,'_Climatologies_noharmfit.png'];
end
saveas(gcf,tt)
end
end
end

d = datetime(time_daily,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
for i = 1:length(site_names)
    for j = 1:length(altitude{i})
        dumMean = [daily_mean_temp{i}(1:59,j); NaN; daily_mean_temp{i}(60:end,j)];
        temp_anom{i}(:,j) = temp_daily{i}(:,j) - dumMean(doy);
        dumMean = [daily_mean_sal{i}(1:59,j); NaN; daily_mean_sal{i}(60:end,j)];
        sal_anom{i}(:,j) = sal_daily{i}(:,j) - dumMean(doy);
        dumMean = [daily_mean_oxy{i}(1:59,j); NaN; daily_mean_oxy{i}(60:end,j)];
        oxy_anom{i}(:,j) = oxy_daily{i}(:,j) - dumMean(doy);
        dumMean = [daily_mean_along{i}(1:59,j); NaN; daily_mean_along{i}(60:end,j)];
        along_anom{i}(:,j) = along_daily{i}(:,j) - dumMean(doy);
   end
end
d = datetime(time_daily_ce06_sbd,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_temp_ce06_sbd(1:59); NaN; daily_mean_temp_ce06_sbd(60:end)];
temp_anom_ce06_sbd = temp_daily_ce06_sbd' - dumMean(doy);
dumMean = [daily_mean_sal_ce06_sbd(1:59); NaN; daily_mean_sal_ce06_sbd(60:end)];
sal_anom_ce06_sbd = sal_daily_ce06_sbd' - dumMean(doy);

d = datetime(time_daily_ce06_nsif,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_temp_ce06_nsif(1:59); NaN; daily_mean_temp_ce06_nsif(60:end)];
temp_anom_ce06_nsif = temp_daily_ce06_nsif' - dumMean(doy);
dumMean = [daily_mean_sal_ce06_nsif(1:59); NaN; daily_mean_sal_ce06_nsif(60:end)];
sal_anom_ce06_nsif = sal_daily_ce06_nsif' - dumMean(doy);
dumMean = [daily_mean_oxy_ce06_nsif(1:59); NaN; daily_mean_oxy_ce06_nsif(60:end)];
oxy_anom_ce06_nsif = oxy_daily_ce06_nsif' - dumMean(doy);

d = datetime(time_daily_ce06_mfn,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_temp_ce06_mfn(1:59); NaN; daily_mean_temp_ce06_mfn(60:end)];
temp_anom_ce06_mfn = temp_daily_ce06_mfn' - dumMean(doy);
dumMean = [daily_mean_sal_ce06_mfn(1:59); NaN; daily_mean_sal_ce06_mfn(60:end)];
sal_anom_ce06_mfn = sal_daily_ce06_mfn' - dumMean(doy);
dumMean = [daily_mean_oxy_ce06_mfn(1:59); NaN; daily_mean_oxy_ce06_mfn(60:end)];
oxy_anom_ce06_mfn = oxy_daily_ce06_mfn' - dumMean(doy);

d = datetime(time_daily_ce07_sbd,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_temp_ce07_sbd(1:59); NaN; daily_mean_temp_ce07_sbd(60:end)];
temp_anom_ce07_sbd = temp_daily_ce07_sbd' - dumMean(doy);
d = datetime(time_daily_ce07_sbd2,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_sal_ce07_sbd(1:59); NaN; daily_mean_sal_ce07_sbd(60:end)];
sal_anom_ce07_sbd = sal_daily_ce07_sbd' - dumMean(doy);

d = datetime(time_daily_ce07_nsif,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_temp_ce07_nsif(1:59); NaN; daily_mean_temp_ce07_nsif(60:end)];
temp_anom_ce07_nsif = temp_daily_ce07_nsif' - dumMean(doy);
dumMean = [daily_mean_sal_ce07_nsif(1:59); NaN; daily_mean_sal_ce07_nsif(60:end)];
sal_anom_ce07_nsif = sal_daily_ce07_nsif' - dumMean(doy);
dumMean = [daily_mean_oxy_ce07_nsif(1:59); NaN; daily_mean_oxy_ce07_nsif(60:end)];
oxy_anom_ce07_nsif = oxy_daily_ce07_nsif' - dumMean(doy);

d = datetime(time_daily_ce07_mfn,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_temp_ce07_mfn(1:59); NaN; daily_mean_temp_ce07_mfn(60:end)];
temp_anom_ce07_mfn = temp_daily_ce07_mfn' - dumMean(doy);
dumMean = [daily_mean_sal_ce07_mfn(1:59); NaN; daily_mean_sal_ce07_mfn(60:end)];
sal_anom_ce07_mfn = sal_daily_ce07_mfn' - dumMean(doy);
dumMean = [daily_mean_oxy_ce07_mfn(1:59); NaN; daily_mean_oxy_ce07_mfn(60:end)];
oxy_anom_ce07_mfn = oxy_daily_ce07_mfn' - dumMean(doy);

d = datetime(time_daily_ce06,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_along_ce06(1:59); NaN; daily_mean_along_ce06(60:end)];
along_anom_ce06 = along_daily_ce06' - dumMean(doy);
d = datetime(time_daily_ce07,'ConvertFrom','datenum'); doy = day(d,'dayofyear');
dumMean = [daily_mean_along_ce07(1:59); NaN; daily_mean_along_ce07(60:end)];
along_anom_ce07 = along_daily_ce07' - dumMean(doy);

% Surface Climatologies
for depth_loop = 1:3
if depth_loop == 1
    ind = find(contains(site_names,'015'));
elseif depth_loop == 2
    ind = find(contains(site_names,'042') | contains(site_names,'027'));
else
    ind = find(contains(site_names,'CA065') | contains(site_names,'CE065'));
end
colors = cmocean('phase',7); colors = colors(1:end-1,:);
figure(depth_loop)
if depth_loop == 3
    cind = [2 5];
else
    cind = 1:length(ind);
end
sb = subplot(3,1,1); sbpos = get(sb,'position');
for i = 1:length(ind)
plot(ref_yrday(clim_keep),daily_mean_temp{ind(i)}(clim_keep,1),'color',colors(cind(i),:),'linewidth',1.5); hold on
end
if depth_loop == 1
    plot(ref_yrday,daily_mean_temp_ce06_sbd,'color',colors(cind(i)+1,:),'linewidth',1.5)
    %legend(site_names{ind},'OOI Inshore','Orientation','Horizontal','Location','NorthOutside','box','off')
    %set(sb,'position',sbpos)
elseif depth_loop == 3
    plot(ref_yrday,daily_mean_temp_ce07_sbd,'--','color',colors(cind(i)+1,:),'linewidth',1.5)
    %legend(site_names{ind},'OOI Shelf','Orientation','Horizontal','Location','NorthOutside','box','off')
    %set(sb,'position',sbpos)
else
    plot(ref_yrday,daily_mean_temp_ce06_sbd,'color',colors(cind(i)+1,:),'linewidth',1.5)
    plot(ref_yrday,daily_mean_temp_ce07_sbd,'--','color',colors(cind(i)+1,:),'linewidth',1.5)
end
ylim = [7 16];  yl = ('Temperature (\circC)');
datetick('x','mmm'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)

if depth_loop == 2
sb = subplot(3,1,2); sbpos = get(sb,'position');
for i = 1:length(ind)
    indd = find(altitude{ind(i)} == max(altitude{ind(i)})-4);
    plot(ref_yrday,daily_mean_sal{ind(i)}(:,indd),'color',colors(i,:),'linewidth',1.5); hold on
end
plot(ref_yrday,daily_mean_sal_ce06_sbd,'color',colors(i+1,:),'linewidth',1.5)
plot(ref_yrday,daily_mean_sal_ce07_sbd,'--','color',colors(cind(i)+1,:),'linewidth',1.5)
ylim = [26 34];  yl = ('Salinity (psu)');
datetick('x','mmm'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)

sb = subplot(3,1,3); sbpos = get(sb,'position');
for i = 1:length(ind)
    indd = find(altitude{ind(i)} == max(altitude{ind(i)})-4);
    plot(ref_yrday,daily_mean_along{ind(i)}(:,indd),'color',colors(i,:),'linewidth',1.5); hold on
end
plot(ref_yrday,zeros(1,length(ref_yrday)),'k')
plot(ref_yrday,daily_mean_along_ce06,'color',colors(i+1,:),'linewidth',1.5)
plot(ref_yrday,daily_mean_along_ce07,'--','color',colors(i+1,:),'linewidth',1.5)
ylim = [-20 20];  yl = ('Velocity (cm s^-^1)');
datetick('x','mmm'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)
end
set(gcf,'color','white');
if depth_loop == 1
    tt = '~/Desktop/OCNMS/015_surfvars_clim_overlap.png';
elseif depth_loop == 2
    tt = '~/Desktop/OCNMS/042_surfvars_clim_overlap.png';
else
    tt = '~/Desktop/OCNMS/065_surfvars_clim_overlap.png';
end
saveas(gcf,tt)
end

% Bottom Climatologies
for depth_loop = 1:3
if depth_loop == 1
    ind = find(contains(site_names,'015'));
elseif depth_loop == 2
    ind = find(contains(site_names,'042') | contains(site_names,'027'));
else
    ind = find(contains(site_names,'CA065') | contains(site_names,'CE065'));
end
colors = cmocean('phase',7); colors = colors(1:end-1,:);
figure(depth_loop)
if depth_loop == 3
    cind = [2 5];
else
    cind = 1:length(ind);
end
sb = subplot(3,1,1); sbpos = get(sb,'position');
for i = 1:length(ind)
    if i == 4
        plot(ref_yrday,daily_mean_temp{ind(i)}(:,end-1),'color',colors(cind(i),:),'linewidth',1.5); hold on
    else
        plot(ref_yrday,daily_mean_temp{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',1.5); hold on
    end
end
if depth_loop == 1
    plot(ref_yrday,daily_mean_temp_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
    %legend(site_names{ind},'OOI Inshore','Orientation','Horizontal','Location','NorthOutside','box','off')
    %set(sb,'position',sbpos)
elseif depth_loop == 3
    plot(ref_yrday,daily_mean_temp_ce07_mfn,'--','color',colors(6,:),'linewidth',1.5)
    %legend(site_names{ind},'OOI Shelf','Orientation','Horizontal','Location','NorthOutside','box','off')
    %set(sb,'position',sbpos)
else
    plot(ref_yrday,daily_mean_temp_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
    plot(ref_yrday,daily_mean_temp_ce07_mfn,'--','color',colors(6,:),'linewidth',1.5)
end
ylim = [7 14];  yl = ('Temperature (\circC)');
datetick('x','mmm'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)

if depth_loop == 2
    cind = 1:length(ind);
else
    cind = [2 5];
end
sb = subplot(3,1,2); sbpos = get(sb,'position');
for i = 1:length(cind)
    if depth_loop < 3
    plot(ref_yrday,daily_mean_sal{ind(cind(i))}(:,end),'color',colors(cind(i),:),'linewidth',1.5); hold on
    else
    plot(ref_yrday,daily_mean_sal{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',1.5); hold on
    end
end
if depth_loop == 1
    plot(ref_yrday,daily_mean_sal_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
elseif depth_loop == 3
    plot(ref_yrday,daily_mean_sal_ce07_mfn,'--','color',colors(6,:),'linewidth',1.5)
else
    plot(ref_yrday,daily_mean_sal_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
    plot(ref_yrday,daily_mean_sal_ce07_mfn,'--','color',colors(6,:),'linewidth',1.5)
end
ylim = [28 34];  yl = ('Salinity (psu)');
datetick('x','mmm'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)

sb = subplot(3,1,3); sbpos = get(sb,'position');
for i = 1:length(cind)
    if depth_loop < 3
        plot(ref_yrday,daily_mean_oxy{ind(cind(i))}(:,end),'color',colors(cind(i),:),'linewidth',1.5); hold on
    else
        plot(ref_yrday,daily_mean_oxy{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',1.5); hold on
    end
end
if depth_loop == 1
    plot(ref_yrday,daily_mean_oxy_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
elseif depth_loop == 3
    plot(ref_yrday,daily_mean_oxy_ce07_mfn,'--','color',colors(6,:),'linewidth',1.5)
else
    plot(ref_yrday,daily_mean_oxy_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
    plot(ref_yrday,daily_mean_oxy_ce07_mfn,'--','color',colors(6,:),'linewidth',1.5)
end
ylim = [0 10];  yl = ('Oxygen (mg L^-^1)');
datetick('x','mmm'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)

set(gcf,'color','white');
if depth_loop == 1
    tt = '~/Desktop/OCNMS/015_botvars_clim_overlap.png';
elseif depth_loop == 2
    tt = '~/Desktop/OCNMS/042_botvars_clim_overlap.png';
else
    tt = '~/Desktop/OCNMS/065_botvars_clim_overlap.png';
end
saveas(gcf,tt)
end

% Climatologies plotted at each of 5 sites with for each depth
% in different line type to show across-shelf variability more
% clearly at surface and bottom
f = figure; set(f,'position',[46 514 400 420])
colors = cmocean('phase',7); colors = colors(1:end-1,:);
for site_loop = 1:5
if site_loop == 1
    ind = find(contains(site_names,'MB'));
elseif site_loop == 2
    ind = find(contains(site_names,'CA') & ~contains(site_names,'100'));
elseif site_loop == 3
    ind = find(contains(site_names,'TH') & ~contains(site_names,'065'));
elseif site_loop == 4
    ind = find(contains(site_names,'KL') & ~contains(site_names,'050'));
else
    ind = find(contains(site_names,'CE'));
end
sb = subplot(6,1,site_loop); sbpos = get(sb,'position');
for i = 1:length(ind)
    if i == 1
        lt = '-';
    elseif i == 2
        lt = '--';
    else
        lt = ':';
    end
        plot(ref_yrday,daily_mean_temp{ind(i)}(:,1),lt,'color',colors(site_loop,:),'linewidth',1.5-.25*i); hold on
end
ylim = [7 16];  set(gca,'ytick',[8:4:16])
datetick('x','mmm'); set(gca,'xticklabel',[])
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)
end
subplot(6,1,6)
plot(ref_yrday,daily_mean_temp_ce06_sbd,'color',colors(6,:),'linewidth',1.5); hold on
plot(ref_yrday,daily_mean_temp_ce07_sbd,'--','color',colors(6,:),'linewidth',1.5)
ylim = [7 16];  set(gca,'ytick',[8:4:16])
datetick('x','mmm'); set(gca,'xticklabel',[])
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)
set(gcf,'color','white');
tt = '~/Desktop/OCNMS/SurfTemp_clim_sites.png';
saveas(gcf,tt)

f = figure; set(f,'position',[46 514 400 420])
colors = cmocean('phase',7); colors = colors(1:end-1,:);
for site_loop = 1:5
if site_loop == 1
    ind = find(contains(site_names,'MB'));
elseif site_loop == 2
    ind = find(contains(site_names,'CA') & ~contains(site_names,'100'));
elseif site_loop == 3
    ind = find(contains(site_names,'TH') & ~contains(site_names,'065'));
elseif site_loop == 4
    ind = find(contains(site_names,'KL') & ~contains(site_names,'050'));
else
    ind = find(contains(site_names,'CE'));
end
sb = subplot(6,1,site_loop); sbpos = get(sb,'position');
for i = 1:length(ind)
    if i == 1
        lt = '-';
    elseif i == 2
        lt = '--';
    else
        lt = ':';
    end
    if site_loop == 4
        plot(ref_yrday,daily_mean_temp{ind(i)}(:,end-1),lt,'color',colors(site_loop,:),'linewidth',1.5); hold on
    else
        plot(ref_yrday,daily_mean_temp{ind(i)}(:,end),lt,'color',colors(site_loop,:),'linewidth',1.5); hold on
    end
end
ylim = [7 14];  yl = ('Temperature (\circC)');
datetick('x','mmm'); set(gca,'xticklabel',[])
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)
end
subplot(6,1,6)
plot(ref_yrday,daily_mean_temp_ce06_mfn,'color',colors(6,:),'linewidth',1.5); hold on
plot(ref_yrday,daily_mean_temp_ce07_mfn,'--','color',colors(6,:),'linewidth',1.5)
ylim = [7 14];  yl = ('Temperature (\circC)');
datetick('x','mmm'); set(gca,'xticklabel',[])
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)
set(gcf,'color','white');
tt = '~/Desktop/OCNMS/BotTemp_clim_sites.png';
saveas(gcf,tt)

% Calculate anomalies
% Plot climatologies and anomalies of T,S,oxy at the bottom and
% T,velocity at the surface with sites overlaid in the
% alongshelf direction and across-shelf direction
% Detect anomalies by Hobday criteria using MHW detect code
% Likely need to modify to deal with large wintertime gaps
%Fill winters in OCNMS data with climatology for MHW detection code to work
addpath('~/Desktop/NHLine/ADCP_NH10','~/Documents/MATLAB/m_mhw1.0-master');
MHW_start = time_daily(1); MHW_end = time_daily(end);
clim_start = time_daily(1); clim_end = time_daily(end);
for i = 1:length(site_names)
    temp_clim{i} = NaN(365,1);
    temp_mhw_thresh{i} = NaN(365,1);
    temp_mcs_thresh{i} = NaN(365,1);
    sal_clim{i} = NaN(365,1);
    sal_mhw_thresh{i} = NaN(365,1);
    sal_mcs_thresh{i} = NaN(365,1);
    oxy_clim{i} = NaN(365,1);
    oxy_mhw_thresh{i} = NaN(365,1);
    oxy_mcs_thresh{i} = NaN(365,1);
    along_clim{i} = NaN(365,1);
    along_mhw_thresh{i} = NaN(365,1);
    along_mcs_thresh{i} = NaN(365,1);
    MHW_temp{i} = cell(1,length(altitude{i}));
    MHW_sal{i} = cell(1,length(altitude{i}));
    MHW_oxy{i} = cell(1,length(altitude{i}));
    MHW_along{i} = cell(1,length(altitude{i}));
    for j = 1:length(altitude{i})
        % Temperature
        good = find(~isnan(temp_daily{i}(:,j)));
        if length(good) > 150
        resize(1,1,:) = temp_daily{i}(:,j);
        [MHW_table,mclim,m90,m10,mts] = detect_rmleapyear(resize,time_daily,clim_start,clim_end,MHW_start,MHW_end);
        if ~isempty(MHW_table)
            MHW_temp{i}{j} = table2array(MHW_table);
        else
            MHW_temp{i}{j} = [];
        end
        temp_clim{i}(:,j) = squeeze(mclim);
        temp_mhw_thresh{i}(:,j) = squeeze(m90);
        temp_mcs_thresh{i}(:,j) = squeeze(m10);
        end
        % Salinity
        good = find(~isnan(sal_daily{i}(:,j)));
        if length(good) > 150
        resize(1,1,:) = sal_daily{i}(:,j);
        [MHW_table,mclim,m90,m10,mts] = detect_rmleapyear(resize,time_daily,clim_start,clim_end,MHW_start,MHW_end);
        if ~isempty(MHW_table)
            MHW_sal{i}{j} = table2array(MHW_table);
        else
            MHW_sal{i}{j} = [];
        end
        sal_clim{i}(:,j) = squeeze(mclim);
        sal_mhw_thresh{i}(:,j) = squeeze(m90);
        sal_mcs_thresh{i}(:,j) = squeeze(m10);
        end
        % Oxygen
        good = find(~isnan(oxy_daily{i}(:,j)));
        if length(good) > 150
        resize(1,1,:) = oxy_daily{i}(:,j);
        [MHW_table,mclim,m90,m10,mts] = detect_rmleapyear(resize,time_daily,clim_start,clim_end,MHW_start,MHW_end);
        if ~isempty(MHW_table)
            MHW_oxy{i}{j} = table2array(MHW_table);
        else
            MHW_oxy{i}{j} = [];
        end
        oxy_clim{i}(:,j) = squeeze(mclim);
        oxy_mhw_thresh{i}(:,j) = squeeze(m90);
        oxy_mcs_thresh{i}(:,j) = squeeze(m10);
        end
        % Velocity
        good = find(~isnan(along_daily{i}(:,j)));
        if length(good) > 150
        resize(1,1,:) = along_daily{i}(:,j);
        [MHW_table,mclim,m90,m10,mts] = detect_rmleapyear(resize,time_daily,clim_start,clim_end,MHW_start,MHW_end);
        if ~isempty(MHW_table)
            MHW_along{i}{j} = table2array(MHW_table);
        else
            MHW_along{i}{j} = [];
        end
        along_clim{i}(:,j) = squeeze(mclim);
        along_mhw_thresh{i}(:,j) = squeeze(m90);
        along_mcs_thresh{i}(:,j) = squeeze(m10);
        end
    end
end
num_events = 26;
for i = 1:length(site_names)
        start_temp{i} = NaN(num_events,length(altitude{i})); 
        en_temp{i} = NaN(num_events,length(altitude{i}));
        duration_temp{i} = NaN(num_events,length(altitude{i}));
        intmax_temp{i} = NaN(num_events,length(altitude{i}));
        intmean_temp{i} = NaN(num_events,length(altitude{i}));
        intvar_temp{i} = NaN(num_events,length(altitude{i}));
        intcum_temp{i} = NaN(num_events,length(altitude{i}));
        start_sal{i} = NaN(num_events,length(altitude{i})); 
        en_sal{i} = NaN(num_events,length(altitude{i}));
        duration_sal{i} = NaN(num_events,length(altitude{i}));
        intmax_sal{i} = NaN(num_events,length(altitude{i}));
        intmean_sal{i} = NaN(num_events,length(altitude{i}));
        intvar_sal{i} = NaN(num_events,length(altitude{i}));
        intcum_sal{i} = NaN(num_events,length(altitude{i}));
        start_oxy{i} = NaN(num_events,length(altitude{i})); 
        en_oxy{i} = NaN(num_events,length(altitude{i}));
        duration_oxy{i} = NaN(num_events,length(altitude{i}));
        intmax_oxy{i} = NaN(num_events,length(altitude{i}));
        intmean_oxy{i} = NaN(num_events,length(altitude{i}));
        intvar_oxy{i} = NaN(num_events,length(altitude{i}));
        intcum_oxy{i} = NaN(num_events,length(altitude{i}));
        start_along{i} = NaN(num_events,length(altitude{i})); 
        en_along{i} = NaN(num_events,length(altitude{i}));
        duration_along{i} = NaN(num_events,length(altitude{i}));
        intmax_along{i} = NaN(num_events,length(altitude{i}));
        intmean_along{i} = NaN(num_events,length(altitude{i}));
        intvar_along{i} = NaN(num_events,length(altitude{i}));
        intcum_along{i} = NaN(num_events,length(altitude{i}));
        if ~contains(site_names{i},'CA100') && ...
                ~contains(site_names{i},'KL050')
    for j = 1:length(altitude{i})
        % Temperature
            if ~isempty(MHW_temp{i}{j})
        yy = floor(MHW_temp{i}{j}(:,1)/1e4);
        mm = floor(MHW_temp{i}{j}(:,1)/100)-yy*100;
        dd = MHW_temp{i}{j}(:,1) - floor(MHW_temp{i}{j}(:,1)/100)*100;
        start_temp{i}(1:length(yy),j) = datenum(yy,mm,dd);                         % start date of MHW
        yy = floor(MHW_temp{i}{j}(:,2)/1e4);
        mm = floor(MHW_temp{i}{j}(:,2)/100)-yy*100;
        dd = MHW_temp{i}{j}(:,2) - floor(MHW_temp{i}{j}(:,2)/100)*100;
        en_temp{i}(1:length(yy),j) = datenum(yy,mm,dd);                           % end date of MHW
        duration_temp{i}(1:length(yy),j) = MHW_temp{i}{j}(:,3);                        % MHW duration (hours)
        intmax_temp{i}(1:length(yy),j) = MHW_temp{i}{j}(:,4);                          % highest temp anomaly value
        intmean_temp{i}(1:length(yy),j) = MHW_temp{i}{j}(:,5);                         % mean temp anomaly value
        intvar_temp{i}(1:length(yy),j) = MHW_temp{i}{j}(:,6);                          % variation in intensity of MHW
        intcum_temp{i}(1:length(yy),j) = MHW_temp{i}{j}(:,7); 
            end
        % Salinity
        if ~contains(site_names{i},'MB015')
            if ~isempty(MHW_sal{i}{j})
        yy = floor(MHW_sal{i}{j}(:,1)/1e4);
        mm = floor(MHW_sal{i}{j}(:,1)/100)-yy*100;
        dd = MHW_sal{i}{j}(:,1) - floor(MHW_sal{i}{j}(:,1)/100)*100;
        start_sal{i}(1:length(yy),j) = datenum(yy,mm,dd);                         % start date of MHW
        yy = floor(MHW_sal{i}{j}(:,2)/1e4);
        mm = floor(MHW_sal{i}{j}(:,2)/100)-yy*100;
        dd = MHW_sal{i}{j}(:,2) - floor(MHW_sal{i}{j}(:,2)/100)*100;
        en_sal{i}(1:length(yy),j) = datenum(yy,mm,dd);                           % end date of MHW
        duration_sal{i}(1:length(yy),j) = MHW_sal{i}{j}(:,3);                        % MHW duration (hours)
        intmax_sal{i}(1:length(yy),j) = MHW_sal{i}{j}(:,4);                          % highest temp anomaly value
        intmean_sal{i}(1:length(yy),j) = MHW_sal{i}{j}(:,5);                         % mean temp anomaly value
        intvar_sal{i}(1:length(yy),j) = MHW_sal{i}{j}(:,6);                          % variation in intensity of MHW
        intcum_sal{i}(1:length(yy),j) = MHW_sal{i}{j}(:,7);   
            end
        % Oxygen
        if ~contains(site_names{i},'TH015')
             if ~isempty(MHW_oxy{i}{j})
        yy = floor(MHW_oxy{i}{j}(:,1)/1e4);
        mm = floor(MHW_oxy{i}{j}(:,1)/100)-yy*100;
        dd = MHW_oxy{i}{j}(:,1) - floor(MHW_oxy{i}{j}(:,1)/100)*100;
        start_oxy{i}(1:length(yy),j) = datenum(yy,mm,dd);                         % start date of MHW
        yy = floor(MHW_oxy{i}{j}(:,2)/1e4);
        mm = floor(MHW_oxy{i}{j}(:,2)/100)-yy*100;
        dd = MHW_oxy{i}{j}(:,2) - floor(MHW_oxy{i}{j}(:,2)/100)*100;
        en_oxy{i}(1:length(yy),j) = datenum(yy,mm,dd);                           % end date of MHW
        duration_oxy{i}(1:length(yy),j) = MHW_oxy{i}{j}(:,3);                        % MHW duration (hours)
        intmax_oxy{i}(1:length(yy),j) = MHW_oxy{i}{j}(:,4);                          % highest temp anomaly value
        intmean_oxy{i}(1:length(yy),j) = MHW_oxy{i}{j}(:,5);                         % mean temp anomaly value
        intvar_oxy{i}(1:length(yy),j) = MHW_oxy{i}{j}(:,6);                          % variation in intensity of MHW
        intcum_oxy{i}(1:length(yy),j) = MHW_oxy{i}{j}(:,7);   
             end
        % Velocity
             if ~isempty(MHW_along{i}{j})
        if contains(site_names{i},'042') || contains(site_names{i},'027')
        yy = floor(MHW_along{i}{j}(:,1)/1e4);
        mm = floor(MHW_along{i}{j}(:,1)/100)-yy*100;
        dd = MHW_along{i}{j}(:,1) - floor(MHW_along{i}{j}(:,1)/100)*100;
        start_along{i}(1:length(yy),j) = datenum(yy,mm,dd);                         % start date of MHW
        yy = floor(MHW_along{i}{j}(:,2)/1e4);
        mm = floor(MHW_along{i}{j}(:,2)/100)-yy*100;
        dd = MHW_along{i}{j}(:,2) - floor(MHW_along{i}{j}(:,2)/100)*100;
        en_along{i}(1:length(yy),j) = datenum(yy,mm,dd);                           % end date of MHW
        duration_along{i}(1:length(yy),j) = MHW_along{i}{j}(:,3);                        % MHW duration (hours)
        intmax_along{i}(1:length(yy),j) = MHW_along{i}{j}(:,4);                          % highest temp anomaly value
        intmean_along{i}(1:length(yy),j) = MHW_along{i}{j}(:,5);                         % mean temp anomaly value
        intvar_along{i}(1:length(yy),j) = MHW_along{i}{j}(:,6);                          % variation in intensity of MHW
        intcum_along{i}(1:length(yy),j) = MHW_along{i}{j}(:,7); 
             end
        end
        end
        end
    end
    end
end

clear resize
MHW_start = time_daily_sbd17(1); MHW_end = time_daily_sbd17(end);
clim_start = time_daily_sbd17(1); clim_end = time_daily_sbd17(end);
resize(1,1,:) = temp_daily_sbd17;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily_sbd17,clim_start,clim_end,MHW_start,MHW_end);
MHW_temp_ce06_sbd = table2array(MHW_table);
temp_clim_ce06_sbd = squeeze(mclim);
temp_mhw_thresh_ce06_sbd = squeeze(m90);
temp_mcs_thresh_ce06_sbd = squeeze(m10);
yy = floor(MHW_temp_ce06_sbd(:,1)/1e4);
mm = floor(MHW_temp_ce06_sbd(:,1)/100)-yy*100;
dd = MHW_temp_ce06_sbd(:,1) - floor(MHW_temp_ce06_sbd(:,1)/100)*100;
start_temp_ce06_sbd = datenum(yy,mm,dd);                         % start date of MHW
yy = floor(MHW_temp_ce06_sbd(:,2)/1e4);
mm = floor(MHW_temp_ce06_sbd(:,2)/100)-yy*100;
dd = MHW_temp_ce06_sbd(:,2) - floor(MHW_temp_ce06_sbd(:,2)/100)*100;
en_temp_ce06_sbd = datenum(yy,mm,dd);                           % end date of MHW
duration_temp_ce06_sbd = MHW_temp_ce06_sbd(:,3);                        % MHW duration (hours)
intmax_temp_ce06_sbd = MHW_temp_ce06_sbd(:,4);                          % highest temp anomaly value
intmean_temp_ce06_sbd = MHW_temp_ce06_sbd(:,5);                         % mean temp anomaly value
intvar_temp_ce06_sbd = MHW_temp_ce06_sbd(:,6);                          % variation in intensity of MHW
intcum_temp_ce06_sbd = MHW_temp_ce06_sbd(:,7); 

clear resize
MHW_start = time_daily_mfd37(1); MHW_end = time_daily_mfd37(end);
clim_start = time_daily_mfd37(1); clim_end = time_daily_mfd37(end);
resize(1,1,:) = temp_daily_mfd37;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily_mfd37,clim_start,clim_end,MHW_start,MHW_end);
MHW_temp_ce06_mfn = table2array(MHW_table);
temp_clim_ce06_mfn = squeeze(mclim);
temp_mhw_thresh_ce06_mfn = squeeze(m90);
temp_mcs_thresh_ce06_mfn = squeeze(m10);
yy = floor(MHW_temp_ce06_mfn(:,1)/1e4);
mm = floor(MHW_temp_ce06_mfn(:,1)/100)-yy*100;
dd = MHW_temp_ce06_mfn(:,1) - floor(MHW_temp_ce06_mfn(:,1)/100)*100;
start_temp_ce06_mfn = datenum(yy,mm,dd);                         % start date of MHW
yy = floor(MHW_temp_ce06_mfn(:,2)/1e4);
mm = floor(MHW_temp_ce06_mfn(:,2)/100)-yy*100;
dd = MHW_temp_ce06_mfn(:,2) - floor(MHW_temp_ce06_mfn(:,2)/100)*100;
en_temp_ce06_mfn = datenum(yy,mm,dd);                           % end date of MHW
duration_temp_ce06_mfn = MHW_temp_ce06_mfn(:,3);                        % MHW duration (hours)
intmax_temp_ce06_mfn = MHW_temp_ce06_mfn(:,4);                          % highest temp anomaly value
intmean_temp_ce06_mfn = MHW_temp_ce06_mfn(:,5);                         % mean temp anomaly value
intvar_temp_ce06_mfn = MHW_temp_ce06_mfn(:,6);                          % variation in intensity of MHW
intcum_temp_ce06_mfn = MHW_temp_ce06_mfn(:,7); 
clear resize
resize(1,1,:) = sal_daily_mfd37;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily_mfd37,clim_start,clim_end,MHW_start,MHW_end);
MHW_sal_ce06_mfn = table2array(MHW_table);
sal_clim_ce06_mfn = squeeze(mclim);
sal_mhw_thresh_ce06_mfn = squeeze(m90);
sal_mcs_thresh_ce06_mfn = squeeze(m10);
clear resize
resize(1,1,:) = oxy_daily_mfd37;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily_mfd37,clim_start,clim_end,MHW_start,MHW_end);
MHW_oxy_ce06_mfn = table2array(MHW_table);
oxy_clim_ce06_mfn = squeeze(mclim);
oxy_mhw_thresh_ce06_mfn = squeeze(m90);
oxy_mcs_thresh_ce06_mfn = squeeze(m10);

clear resize
MHW_start = time_daily07_sbd11(1); MHW_end = time_daily07_sbd11(end);
clim_start = time_daily07_sbd11(1); clim_end = time_daily07_sbd11(end);
resize(1,1,:) = temp_daily_ce07_sbd;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily07_sbd11,clim_start,clim_end,MHW_start,MHW_end);
MHW_temp_ce07_sbd = table2array(MHW_table);
temp_clim_ce07_sbd = squeeze(mclim);
temp_mhw_thresh_ce07_sbd = squeeze(m90);
temp_mcs_thresh_ce07_sbd = squeeze(m10);
yy = floor(MHW_temp_ce07_sbd(:,1)/1e4);
mm = floor(MHW_temp_ce07_sbd(:,1)/100)-yy*100;
dd = MHW_temp_ce07_sbd(:,1) - floor(MHW_temp_ce07_sbd(:,1)/100)*100;
start_temp_ce07_sbd = datenum(yy,mm,dd);                         % start date of MHW
yy = floor(MHW_temp_ce07_sbd(:,2)/1e4);
mm = floor(MHW_temp_ce07_sbd(:,2)/100)-yy*100;
dd = MHW_temp_ce07_sbd(:,2) - floor(MHW_temp_ce07_sbd(:,2)/100)*100;
en_temp_ce07_sbd = datenum(yy,mm,dd);                           % end date of MHW
duration_temp_ce07_sbd = MHW_temp_ce07_sbd(:,3);                        % MHW duration (hours)
intmax_temp_ce07_sbd = MHW_temp_ce07_sbd(:,4);                          % highest temp anomaly value
intmean_temp_ce07_sbd = MHW_temp_ce07_sbd(:,5);                         % mean temp anomaly value
intvar_temp_ce07_sbd = MHW_temp_ce07_sbd(:,6);                          % variation in intensity of MHW
intcum_temp_ce07_sbd = MHW_temp_ce07_sbd(:,7); 

clear resize
MHW_start = time_daily07_mfd37(1); MHW_end = time_daily07_mfd37(end);
clim_start = time_daily07_mfd37(1); clim_end = time_daily07_mfd37(end);
resize(1,1,:) = temp_daily07_mfd37;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily07_mfd37,clim_start,clim_end,MHW_start,MHW_end);
MHW_temp_ce07_mfn = table2array(MHW_table);
temp_clim_ce07_mfn = squeeze(mclim);
temp_mhw_thresh_ce07_mfn = squeeze(m90);
temp_mcs_thresh_ce07_mfn = squeeze(m10);
yy = floor(MHW_temp_ce07_mfn(:,1)/1e4);
mm = floor(MHW_temp_ce07_mfn(:,1)/100)-yy*100;
dd = MHW_temp_ce07_mfn(:,1) - floor(MHW_temp_ce07_mfn(:,1)/100)*100;
start_temp_ce07_mfn = datenum(yy,mm,dd);                         % start date of MHW
yy = floor(MHW_temp_ce07_mfn(:,2)/1e4);
mm = floor(MHW_temp_ce07_mfn(:,2)/100)-yy*100;
dd = MHW_temp_ce07_mfn(:,2) - floor(MHW_temp_ce07_mfn(:,2)/100)*100;
en_temp_ce07_mfn = datenum(yy,mm,dd);                           % end date of MHW
duration_temp_ce07_mfn = MHW_temp_ce07_mfn(:,3);                        % MHW duration (hours)
intmax_temp_ce07_mfn = MHW_temp_ce07_mfn(:,4);                          % highest temp anomaly value
intmean_temp_ce07_mfn = MHW_temp_ce07_mfn(:,5);                         % mean temp anomaly value
intvar_temp_ce07_mfn = MHW_temp_ce07_mfn(:,6);                          % variation in intensity of MHW
intcum_temp_ce07_mfn = MHW_temp_ce07_mfn(:,7); 
clear resize
resize(1,1,:) = sal_daily07_mfd37;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily07_mfd37,clim_start,clim_end,MHW_start,MHW_end);
MHW_sal_ce07_mfn = table2array(MHW_table);
sal_clim_ce07_mfn = squeeze(mclim);
sal_mhw_thresh_ce07_mfn = squeeze(m90);
sal_mcs_thresh_ce07_mfn = squeeze(m10);
clear resize
resize(1,1,:) = oxy_daily07_mfd37;
[MHW_table,mclim,m90,m10,mts] = detect(resize,time_daily07_mfd37,clim_start,clim_end,MHW_start,MHW_end);
MHW_oxy_ce07_mfn = table2array(MHW_table);
oxy_clim_ce07_mfn = squeeze(mclim);
oxy_mhw_thresh_ce07_mfn = squeeze(m90);
oxy_mcs_thresh_ce07_mfn = squeeze(m10);

% Surface Anomalies
%xlim = [time(1) datenum(2023,1,1)];  
%xlim = [datenum(2014,1,1) datenum(2021,1,1)];  
xlim = [datenum(2006,1,1) datenum(2010,1,1)];  
for depth_loop = 1:3
if depth_loop == 1
    ind = find(contains(site_names,'015'));
elseif depth_loop == 2
    ind = find(contains(site_names,'042') | contains(site_names,'027'));
else
    ind = find(contains(site_names,'CA065') | contains(site_names,'CE065'));
end
colors = cmocean('phase',7); colors = colors(1:end-1,:);
figure(depth_loop)
if depth_loop == 3
    cind = [2 5];
else
    cind = 1:length(ind);
end
sb = subplot(3,1,1); sbpos = get(sb,'position');
ylim = [-6 6];  yl = ('Temperature (\circC)');
for i = 1:length(ind)
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,1) en_temp{ind(i)}(j,1) ...
            en_temp{ind(i)}(j,1) start_temp{ind(i)}(j,1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
if depth_loop < 3
    for j = 1:length(start_temp_ce06_sbd)
        h = fill([start_temp_ce06_sbd(j) en_temp_ce06_sbd(j) ...
            en_temp_ce06_sbd(j) start_temp_ce06_sbd(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
else
    for j = 1:length(start_temp_ce06_mfn)
        h = fill([start_temp_ce06_mfn(j) en_temp_ce06_mfn(j) ...
            en_temp_ce06_mfn(j) start_temp_ce06_mfn(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
if depth_loop < 3
    plot(time_daily_ce06_sbd,temp_anom_ce06_sbd,'color',colors(cind(length(ind))+1,:))
    %legend(site_names{ind},'OOI Inshore','Orientation','Horizontal','Location','NorthOutside','box','off')
    %set(sb,'position',sbpos)
else
    plot(time_daily_ce07_sbd,temp_anom_ce07_sbd,'color',colors(cind(length(ind))+1,:))
    %legend(site_names{ind},'OOI Shelf','Orientation','Horizontal','Location','NorthOutside','box','off')
    %set(sb,'position',sbpos)
end
for i = 1:length(ind)
plot(time_daily,temp_anom{ind(i)}(:,1),'color',colors(cind(i),:)); hold on
end
set(gca,'xlim',[xlim(1) xlim(2)])
datetick('x','yyyy','KeepLimits'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):3:ylim(2)]); %ylabel(yl)

if depth_loop == 2
sb = subplot(3,1,2); sbpos = get(sb,'position');
ylim = [-4 4];  yl = ('Salinity (psu)');
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce06_sbd,sal_anom_ce06_sbd,'color',colors(length(ind)+1,:))
for i = 1:length(ind)
    indd = find(altitude{ind(i)} == max(altitude{ind(i)})-4);
    plot(time_daily,sal_anom{ind(i)}(:,indd),'color',colors(i,:)); hold on
end
set(gca,'xlim',[xlim(1) xlim(2)])
datetick('x','yyyy','KeepLimits'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)]); %ylabel(yl)

sb = subplot(3,1,3); sbpos = get(sb,'position');
ylim = [-50 50];  yl = ('Velocity (cm s^-^1)');
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce06,along_anom_ce06,'color',colors(length(ind)+1,:))
for i = 1:length(ind)
    indd = find(altitude{ind(i)} == max(altitude{ind(i)})-4);
    plot(time_daily,along_anom{ind(i)}(:,indd),'color',colors(i,:)); hold on
end
set(gca,'xlim',[xlim(1) xlim(2)])
datetick('x','yyyy','KeepLimits'); set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):25:ylim(2)]); %ylabel(yl)
end
set(gcf,'color','white');
if depth_loop == 1
    tt = '~/Desktop/OCNMS/015_surfvars_anom_overlap.png';
elseif depth_loop == 2
    tt = '~/Desktop/OCNMS/042_surfvars_anom_overlap.png';
else
    tt = '~/Desktop/OCNMS/065_surfvars_anom_overlap.png';
end
saveas(gcf,tt)
end

% Along-shelf locations separated as subplots - surface temperature
for depth_loop = 1:3
if depth_loop == 1
    ind = find(contains(site_names,'015'));
elseif depth_loop == 2
    ind = find(contains(site_names,'042') | contains(site_names,'027'));
else
    ind = find(contains(site_names,'CA065') | contains(site_names,'CE065'));
end
colors = cmocean('phase',7); colors = colors(1:end-1,:);
f = figure(depth_loop); set(f,'position',[100 100 600 1000])
if depth_loop == 3
    cind = [2 5];
else
    cind = 1:length(ind);
end
xlim = [datenum(2007,1,1) datenum(2008,1,1)];  
%xlim = [datenum(2014,1,1) datenum(2015,1,1)];  
for i = 1:length(ind)
sb = subplot(7,3,(i*3)-2); sbpos = get(sb,'position');
ylim = [-4 6];  yl = ('Temperature (\circC)');
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,1) en_temp{ind(i)}(j,1) ...
            en_temp{ind(i)}(j,1) start_temp{ind(i)}(j,1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily,temp_anom{ind(i)}(:,1),'color',colors(cind(i),:),'linewidth',1.5); hold on
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',[])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
ylabel(site_names{ind(i)},'fontsize',14)
end
subplot(7,3,16)
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
    for j = 1:length(start_temp_ce06_sbd)
        h = fill([start_temp_ce06_sbd(j) en_temp_ce06_sbd(j) ...
            en_temp_ce06_sbd(j) start_temp_ce06_sbd(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
    plot(time_daily_ce06_sbd,temp_anom_ce06_sbd,'color',colors(cind(length(ind))+1,:),'linewidth',1.5)
    ylabel('OOI Inshore','fontsize',14)
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',[])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
if depth_loop == 2
subplot(7,3,19)
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
    for j = 1:length(start_temp_ce07_sbd)
        h = fill([start_temp_ce07_sbd(j) en_temp_ce07_sbd(j) ...
            en_temp_ce07_sbd(j) start_temp_ce07_sbd(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
    plot(time_daily_ce07_sbd,temp_anom_ce07_sbd,'color',colors(cind(length(ind))+1,:),'linewidth',1.5)
    ylabel('OOI Shelf','fontsize',14)
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',['J';'F';'M';'A';'M';'J';'J';'A';'S';'O';'N';'D';'J'])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
text(datenum(xlim(1)+150),-8,datestr(xlim(1),'yyyy'),'fontsize',16)
end
xlim = [datenum(2016,1,1) datenum(2017,1,1)];  
%xlim = [datenum(2015,1,1) datenum(2016,1,1)];  
for i = 1:length(ind)
sb = subplot(7,3,(i*3)-1); sbpos = get(sb,'position');
ylim = [-4 6];  yl = ('Temperature (\circC)');
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,1) en_temp{ind(i)}(j,1) ...
            en_temp{ind(i)}(j,1) start_temp{ind(i)}(j,1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily,temp_anom{ind(i)}(:,1),'color',colors(cind(i),:),'linewidth',1.5); hold on
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',[])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
ylabel(site_names{ind(i)},'fontsize',14)
end
subplot(7,3,17)
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
    for j = 1:length(start_temp_ce06_sbd)
        h = fill([start_temp_ce06_sbd(j) en_temp_ce06_sbd(j) ...
            en_temp_ce06_sbd(j) start_temp_ce06_sbd(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
    plot(time_daily_ce06_sbd,temp_anom_ce06_sbd,'color',colors(cind(length(ind))+1,:),'linewidth',1.5)
    %ylabel('OOI Inshore','fontsize',14)
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',[])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
if depth_loop == 2
subplot(7,3,20)
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
    for j = 1:length(start_temp_ce07_sbd)
        h = fill([start_temp_ce07_sbd(j) en_temp_ce07_sbd(j) ...
            en_temp_ce07_sbd(j) start_temp_ce07_sbd(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
    plot(time_daily_ce07_sbd,temp_anom_ce07_sbd,'color',colors(cind(length(ind))+1,:),'linewidth',1.5)
    %ylabel('OOI Shelf','fontsize',14)
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',['J';'F';'M';'A';'M';'J';'J';'A';'S';'O';'N';'D';'J'])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
text(datenum(xlim(1)+150),-8,datestr(xlim(1),'yyyy'),'fontsize',16)
end

xlim = [datenum(2019,1,1) datenum(2020,1,1)];  
%xlim = [datenum(2016,1,1) datenum(2017,1,1)];  
for i = 1:length(ind)
sb = subplot(7,3,i*3); sbpos = get(sb,'position');
ylim = [-4 6];  yl = ('Temperature (\circC)');
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,1) en_temp{ind(i)}(j,1) ...
            en_temp{ind(i)}(j,1) start_temp{ind(i)}(j,1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily,temp_anom{ind(i)}(:,1),'color',colors(cind(i),:),'linewidth',1.5); hold on
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',[])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
%title(site_names{ind(i)},'fontsize',14)
end
subplot(7,3,18)
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
    for j = 1:length(start_temp_ce06_sbd)
        h = fill([start_temp_ce06_sbd(j) en_temp_ce06_sbd(j) ...
            en_temp_ce06_sbd(j) start_temp_ce06_sbd(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily_ce06_sbd,temp_anom_ce06_sbd,'color',colors(cind(length(ind))+1,:),'linewidth',1.5)
%title('OOI Inshore','fontsize',14)
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',[])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
if depth_loop == 2
subplot(7,3,21)
plot(time_daily,zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
    for j = 1:length(start_temp_ce07_sbd)
        h = fill([start_temp_ce07_sbd(j) en_temp_ce07_sbd(j) ...
            en_temp_ce07_sbd(j) start_temp_ce07_sbd(j)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(length(ind))+1,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
    plot(time_daily_ce07_sbd,temp_anom_ce07_sbd,'color',colors(cind(length(ind))+1,:),'linewidth',1.5)
    %title('OOI Shelf','fontsize',14)
set(gca,'xlim',[xlim(1) xlim(2)])
set(gca,'xtick',[xlim(1) xlim(1)+31 xlim(1)+59 xlim(1)+90 xlim(1)+120 xlim(1)+151 xlim(1)+181 xlim(1)+212 xlim(1)+243 xlim(1)+273 xlim(1)+304 xlim(1)+334 xlim(2)])
set(gca,'xticklabel',['J';'F';'M';'A';'M';'J';'J';'A';'S';'O';'N';'D';'J'])
%datetick('x','m','KeepLimits'); 
set(gca,'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',[ylim(1):2:ylim(2)]); %ylabel(yl)
text(datenum(xlim(1)+150),-8,datestr(xlim(1),'yyyy'),'fontsize',16)
end

set(gcf,'color','white');
if depth_loop == 1
    tt = '~/Desktop/OCNMS/015_surftemp_anom.png';
elseif depth_loop == 2
    tt = '~/Desktop/OCNMS/042_surftemp_anom.png';
else
    tt = '~/Desktop/OCNMS/065_surftemp_anom.png';
end
saveas(gcf,tt)
end

% Along-shelf locations separated as subplots - bottom salinity
shade_mhw = 'y';
ref_yrday = (datenum(2001,01,02):1:datenum(2002,1,1))-datenum(2001,01,01); 
f = figure(1); set(f,'position',[100 100 800 600])
xlim = [datenum(2007,1,1) datenum(2008,1,1)]; lw = 1.5;
colors = cmocean('phase',7); colors = colors(1:end-1,:);
ind = find(contains(site_names,'CA015') | contains(site_names,'CE015'));
cind = [2 5]; ylim = [-4 4]; sbnum = [3 6];
for i = 1:length(ind)
sb = subplot(2,3,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),sal_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,sal_mhw_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,sal_mcs_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
end

ind = find(contains(site_names,'CA042') | contains(site_names,'CE042'));
cind = [2 5]; ylim = [-2 2];  sbnum = [2 5];
for i = 1:length(ind)
sb = subplot(2,3,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),sal_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,sal_mhw_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,sal_mcs_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):1:ylim(2)); %ylabel(yl)
end

ind = find(contains(site_names,'CA065') | contains(site_names,'CE065'));
cind = [2 5];ylim = [-.6 .6]; sbnum = [1 4];
for i = 1:length(ind)
sb = subplot(2,3,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),sal_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,sal_mhw_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,sal_mcs_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):.2:ylim(2)); %ylabel(yl)
end
set(gcf,'color','white');
tt = '~/Desktop/OCNMS/allsites_botsal_anom.png';
saveas(gcf,tt)

% Along-shelf locations separated as subplots - bottom oxygen
shade_mhw = 'y';
ref_yrday = (datenum(2001,01,02):1:datenum(2002,1,1))-datenum(2001,01,01); 
f = figure(2); set(f,'position',[100 100 800 600])
xlim = [datenum(2007,1,1) datenum(2008,1,1)]; lw = 1.5;
colors = cmocean('phase',7); colors = colors(1:end-1,:);
ind = find(contains(site_names,'CA015') | contains(site_names,'CE015'));
cind = [2 5]; ylim = [-6 6]; sbnum = [3 6];
for i = 1:length(ind)
sb = subplot(2,3,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),oxy_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,oxy_mhw_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,oxy_mcs_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
end

ind = find(contains(site_names,'CA042') | contains(site_names,'CE042'));
cind = [2 5]; ylim = [-4 4];  sbnum = [2 5];
for i = 1:length(ind)
sb = subplot(2,3,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),oxy_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,oxy_mhw_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,oxy_mcs_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
end

ind = find(contains(site_names,'CA065') | contains(site_names,'CE065'));
cind = [2 5];ylim = [-2 2]; sbnum = [1 4];
for i = 1:length(ind)
sb = subplot(2,3,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),oxy_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,oxy_mhw_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,oxy_mcs_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
%tind = find(time_daily >= xlim(1) & time_daily <= xlim(2));
%xx = time_daily(tind)-xlim(1);
%yy = oxy_anom{ind(i)}(tind,end);
%thresh = oxy_mhw_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end);
%outside_thresh = find(oxy_anom{ind(i)}(:,end) >= oxy_mhw_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end));
%if ~isempty(outside_thresh)
%    xx = time_daily(tind(outside_thresh))-xlim(1);
%    yy = oxy_anom{ind(i)}(tind(outside_thresh),end);
%    breaks = find(xx(2:end) - xx(1:end-1) > 1); breaks = [0 breaks length(outside_thresh)];
%    for j = 1:length(breaks)-1
%        fill(xx(breaks(j)+1:breaks(j+1)),yy(breaks(j)+1:breaks(j+1)),colors(cind(i),:),'edgecolor',colors(cind(i),:))
%    end
%end
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):1:ylim(2)); %ylabel(yl)
end
set(gcf,'color','white');
tt = '~/Desktop/OCNMS/allsites_botoxy_anom.png';
saveas(gcf,tt)

% Along-shelf locations separated as subplots - bottom salinity
shade_mhw = 'y';
ref_yrday = (datenum(2001,01,02):1:datenum(2002,1,1))-datenum(2001,01,01); 
f = figure(3); set(f,'position',[100 100 600 800])
xlim = [datenum(2019,1,1) datenum(2020,1,1)]; lw = 1.5;
colors = cmocean('phase',7); colors = colors(1:end-1,:);
ind = find(contains(site_names,'CA015') | contains(site_names,'CE015'));
cind = [2 5]; ylim = [-4 4]; sbnum = [2 4];
for i = 1:length(ind)
sb = subplot(3,2,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),sal_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,sal_mhw_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,sal_mcs_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
end

ind = find(contains(site_names,'CA042') | contains(site_names,'CE042'));
cind = [2 5]; ylim = [-2 2];  sbnum = [1 3];
for i = 1:length(ind)
sb = subplot(3,2,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),sal_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,sal_mhw_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,sal_mcs_thresh{ind(i)}(:,end)-sal_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):1:ylim(2)); %ylabel(yl)
end

ylim = [-.6 .6]; 
sb = subplot(3,2,5); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce07_mfn)
        h = fill([start_temp_ce07_mfn(j)-xlim(1) en_temp_ce07_mfn(j)-xlim(1) ...
            en_temp_ce07_mfn(j)-xlim(1) start_temp_ce07_mfn(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce07_mfn-xlim(1),sal_anom_ce07_mfn,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,sal_mhw_thresh_ce07_mfn-daily_mean_sal_ce07_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
plot(ref_yrday,sal_mcs_thresh_ce07_mfn-daily_mean_sal_ce07_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):.2:ylim(2)); %ylabel(yl)

ylim = [-4 4]; 
sb = subplot(3,2,6); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce06_mfn)
        h = fill([start_temp_ce06_mfn(j)-xlim(1) en_temp_ce06_mfn(j)-xlim(1) ...
            en_temp_ce06_mfn(j)-xlim(1) start_temp_ce06_mfn(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce06_mfn-xlim(1),sal_anom_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,sal_mhw_thresh_ce06_mfn-daily_mean_sal_ce06_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
plot(ref_yrday,sal_mcs_thresh_ce06_mfn-daily_mean_sal_ce06_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
set(gcf,'color','white');
tt = '~/Desktop/OCNMS/allsites_botsal_anom_2.png';
saveas(gcf,tt)

% Along-shelf locations separated as subplots - bottom oxygen
shade_mhw = 'y'; 
ref_yrday = (datenum(2001,01,02):1:datenum(2002,1,1))-datenum(2001,01,01); 
f = figure(4); set(f,'position',[100 100 600 800])
xlim = [datenum(2019,1,1) datenum(2020,1,1)]; lw = 1.5;
colors = cmocean('phase',7); colors = colors(1:end-1,:);
ind = find(contains(site_names,'CA015') | contains(site_names,'CE015'));
ylim = [-6 6]; sbnum = [2 4];
for i = 1:length(ind)
sb = subplot(3,2,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),oxy_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,oxy_mhw_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,oxy_mcs_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
end

ind = find(contains(site_names,'CA042') | contains(site_names,'CE042'));
ylim = [-3 3];  sbnum = [1 3];
for i = 1:length(ind)
sb = subplot(3,2,sbnum(i)); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),oxy_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,oxy_mhw_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,oxy_mcs_thresh{ind(i)}(:,end)-oxy_clim{ind(i)}(:,end),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):1:ylim(2)); %ylabel(yl)
end

ylim = [-4 4]; 
sb = subplot(3,2,5); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce07_mfn)
        h = fill([start_temp_ce07_mfn(j)-xlim(1) en_temp_ce07_mfn(j)-xlim(1) ...
            en_temp_ce07_mfn(j)-xlim(1) start_temp_ce07_mfn(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce07_mfn-xlim(1),oxy_anom_ce07_mfn,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,oxy_mhw_thresh_ce07_mfn-daily_mean_oxy_ce07_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
plot(ref_yrday,oxy_mcs_thresh_ce07_mfn-daily_mean_oxy_ce07_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)

ylim = [-6 6]; 
sb = subplot(3,2,6); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce06_mfn)
        h = fill([start_temp_ce06_mfn(j)-xlim(1) en_temp_ce06_mfn(j)-xlim(1) ...
            en_temp_ce06_mfn(j)-xlim(1) start_temp_ce06_mfn(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce06_mfn-xlim(1),oxy_anom_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,oxy_mhw_thresh_ce06_mfn-daily_mean_oxy_ce06_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
plot(ref_yrday,oxy_mcs_thresh_ce06_mfn-daily_mean_oxy_ce06_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
set(gcf,'color','white');
tt = '~/Desktop/OCNMS/allsites_botoxy_anom_2.png';
saveas(gcf,tt)

% Along-shelf locations separated as subplots - bottom temperature
shade_mhw = 'n'; 
ref_yrday = (datenum(2001,01,02):1:datenum(2002,1,1))-datenum(2001,01,01); 
f = figure(6); set(f,'position',[100 100 600 800])
xlim = [datenum(2023,1,1) datenum(2024,1,1)]; lw = 1.5;
colors = cmocean('phase',7); colors = colors(1:end-1,:); cind = [1 2 4 5];
%ind = find(contains(site_names,'CA015') | contains(site_names,'CE015'));
ind = find(contains(site_names,'015') & ~contains(site_names,'KL'));
ylim = [-5 5]; sbnum = [2 4 6 8]; yl = ['Surface T Anomaly (',char(176),'C)'];
for i = 1:length(ind)
sb = subplot(4,2,sbnum(i)); sbpos = get(sb,'position'); depth_ind = 1;
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),temp_anom{ind(i)}(:,depth_ind),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,temp_mhw_thresh{ind(i)}(:,depth_ind)-temp_clim{ind(i)}(:,depth_ind),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh{ind(i)}(:,depth_ind)-temp_clim{ind(i)}(:,depth_ind),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[120 273])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
title(site_names{ind(i)})
end
text(180,-8,'2023','fontsize',18)

ind = find(contains(site_names,'042'));
ylim = [-5 5];  sbnum = [1 3 5 7];
for i = 1:length(ind)
sb = subplot(4,2,sbnum(i)); sbpos = get(sb,'position');  depth_ind = 1;
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),temp_anom{ind(i)}(:,depth_ind),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,temp_mhw_thresh{ind(i)}(:,depth_ind)-temp_clim{ind(i)}(:,depth_ind),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh{ind(i)}(:,depth_ind)-temp_clim{ind(i)}(:,depth_ind),'color',[colors(cind(i),:) .5],'linewidth',.5); hold on
set(gca,'xlim',[120 273])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); ylabel(yl)
title(site_names{ind(i)})
end
text(180,-8,'2023','fontsize',18)
set(gcf,'color','white')

ylim = [-2 2]; 
sb = subplot(3,2,5); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce07_mfn)
        h = fill([start_temp_ce07_mfn(j)-xlim(1) en_temp_ce07_mfn(j)-xlim(1) ...
            en_temp_ce07_mfn(j)-xlim(1) start_temp_ce07_mfn(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce07_mfn-xlim(1),temp_anom_ce07_mfn,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,temp_mhw_thresh_ce07_mfn-daily_mean_temp_ce07_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh_ce07_mfn-daily_mean_temp_ce07_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):1:ylim(2)); %ylabel(yl)

ylim = [-6 6]; 
sb = subplot(3,2,6); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce06_mfn)
        h = fill([start_temp_ce06_mfn(j)-xlim(1) en_temp_ce06_mfn(j)-xlim(1) ...
            en_temp_ce06_mfn(j)-xlim(1) start_temp_ce06_mfn(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce06_mfn-xlim(1),temp_anom_ce06_mfn,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,temp_mhw_thresh_ce06_mfn-daily_mean_temp_ce06_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh_ce06_mfn-daily_mean_temp_ce06_mfn,'color',[colors(6,:) .5],'linewidth',.5); hold on
%set(gca,'xlim',[0 xlim(2)-xlim(1)])
set(gca,'xlim',[100 304])
set(gca,'xtick',[120 151 181 212 243 273 304])
set(gca,'xticklabel',['M';'J';'J';'A';'S';'O';'N'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',ylim(1):2:ylim(2)); %ylabel(yl)
set(gcf,'color','white');
tt = '~/Desktop/OCNMS/allsites_bottemp_anom_2.png';
saveas(gcf,tt)

% Bottom temperature during 2019 to compare with NH-10
shade_mhw = 'y'; 
ref_yrday = (datenum(2001,01,02):1:datenum(2002,1,1))-datenum(2001,01,01); 
f = figure(4); set(f,'position',[100 100 600 700])
xlim = [datenum(2019,1,1) datenum(2020,1,1)]; lw = 1.5;
colors = cmocean('phase',7); colors = colors(1:end-1,:);
ind = find(contains(site_names,'CA042') | contains(site_names,'CE042'));
ylim = [-5.2 5.2];  
for i = 1:length(ind)
sb = subplot(4,1,i); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,end)-xlim(1) en_temp{ind(i)}(j,end)-xlim(1) ...
            en_temp{ind(i)}(j,end)-xlim(1) start_temp{ind(i)}(j,end)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),temp_anom{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,temp_mhw_thresh{ind(i)}(:,end)-temp_clim{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh{ind(i)}(:,end)-temp_clim{ind(i)}(:,end),'color',colors(cind(i),:),'linewidth',.5); hold on
set(gca,'xlim',[0 365])
set(gca,'xtick',[0 31 59 90 120 151 181 212 243 273 304 335 365])
set(gca,'xticklabel',['J';'F';'M';'A';'M';'J';'J';'A';'S';'O';'N';'D';'J'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',-5:5:5); %ylabel(yl)
end

sb = subplot(4,1,3); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce07_mfn)
        h = fill([start_temp_ce07_mfn(j)-xlim(1) en_temp_ce07_mfn(j)-xlim(1) ...
            en_temp_ce07_mfn(j)-xlim(1) start_temp_ce07_mfn(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce07_mfn-xlim(1),temp_anom_ce07_mfn,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,temp_mhw_thresh_ce07_mfn-daily_mean_temp_ce07_mfn,'color',colors(6,:),'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh_ce07_mfn-daily_mean_temp_ce07_mfn,'color',colors(6,:),'linewidth',.5); hold on
set(gca,'xlim',[0 365])
set(gca,'xtick',[0 31 59 90 120 151 181 212 243 273 304 335 365])
set(gca,'xticklabel',['J';'F';'M';'A';'M';'J';'J';'A';'S';'O';'N';'D';'J'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',-5:5:5); %ylabel(yl)
set(gca,'fontsize',12)

set(gcf,'color','white');
tt = '~/Desktop/OCNMS/bottemp_anom_compNH10.png';
saveas(gcf,tt)

shade_mhw = 'y'; 
ref_yrday = (datenum(2001,01,02):1:datenum(2002,1,1))-datenum(2001,01,01); 
f = figure(5); set(f,'position',[100 100 600 700])
xlim = [datenum(2019,1,1) datenum(2020,1,1)]; lw = 1.5;
colors = cmocean('phase',7); colors = colors(1:end-1,:);
ind = find(contains(site_names,'CA042') | contains(site_names,'CE042'));
ylim = [-5.2 5.2];  
for i = 1:length(ind)
sb = subplot(4,1,i); sbpos = get(sb,'position');
if shade_mhw == 'y'
    for j = 1:num_events
        h = fill([start_temp{ind(i)}(j,1)-xlim(1) en_temp{ind(i)}(j,1)-xlim(1) ...
            en_temp{ind(i)}(j,1)-xlim(1) start_temp{ind(i)}(j,1)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(cind(i),:)); hold on
        set(h,'facecolor',colors(cind(i),:),'linestyle','none','facealpha',.2)
    end
end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily-xlim(1),temp_anom{ind(i)}(:,1),'color',colors(cind(i),:),'linewidth',lw); hold on
plot(ref_yrday,temp_mhw_thresh{ind(i)}(:,1)-temp_clim{ind(i)}(:,1),'color',colors(cind(i),:),'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh{ind(i)}(:,1)-temp_clim{ind(i)}(:,1),'color',colors(cind(i),:),'linewidth',.5); hold on
set(gca,'xlim',[0 365])
set(gca,'xtick',[0 31 59 90 120 151 181 212 243 273 304 335 365])
set(gca,'xticklabel',['J';'F';'M';'A';'M';'J';'J';'A';'S';'O';'N';'D';'J'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',-5:5:5); %ylabel(yl)
end

sb = subplot(4,1,3); sbpos = get(sb,'position');
    for j = 1:length(start_temp_ce07_sbd)
        h = fill([start_temp_ce07_sbd(j)-xlim(1) en_temp_ce07_sbd(j)-xlim(1) ...
            en_temp_ce07_sbd(j)-xlim(1) start_temp_ce07_sbd(j)-xlim(1)],...
            [ylim(1) ylim(1) ylim(2) ylim(2)],colors(6,:)); hold on
        set(h,'facecolor',colors(cind(length(ind))+1,:),'linestyle','none','facealpha',.2)
    end
plot(time_daily-xlim(1),zeros(1,length(time_daily)),'k','HandleVisibility','off'); hold on
plot(time_daily_ce07_sbd-xlim(1),temp_anom_ce07_sbd,'color',colors(6,:),'linewidth',1.5)
plot(ref_yrday,temp_mhw_thresh_ce07_sbd-daily_mean_temp_ce07_sbd,'color',colors(6,:),'linewidth',.5); hold on
plot(ref_yrday,temp_mcs_thresh_ce07_sbd-daily_mean_temp_ce07_sbd,'color',colors(6,:),'linewidth',.5); hold on
set(gca,'xlim',[0 365])
set(gca,'xtick',[0 31 59 90 120 151 181 212 243 273 304 335 365])
set(gca,'xticklabel',['J';'F';'M';'A';'M';'J';'J';'A';'S';'O';'N';'D';'J'],'fontsize',12)
set(gca,'ylim',[ylim(1) ylim(2)],'ytick',-5:5:5); %ylabel(yl)
set(gca,'fontsize',12)

set(gcf,'color','white');
tt = '~/Desktop/OCNMS/surftemp_anom_compNH10.png';
saveas(gcf,tt)

% Plot temperatures at each depth for each summer on top of one another to see if 
% a trend emerges for the first 5 years that indicates mooring blowdown had
% significant impact on temperature data

bad_yrs = 2000:2005; good_yrs = 2006:2023;
conf = 0.95;
colors = cmocean('phase',length(years)+1); colors = colors(1:end-1,:);
for j = 1:length(site_names)
    figure(j); 
    for i = 1:length(altitude{j})
        subplot(length(altitude{j}),1,i)
        ind = find(time >= datenum(bad_yrs(1),1,1) & time < datenum(bad_yrs(end),1,1));
        [N_bad,daily_mean_bad,stddev_bad,ci_bad] = daily_clim(conf,temp{j}(ind,i),time(ind));
        plot(1:365,daily_mean_bad,'r','linewidth',1.5); hold on
        ind = find(time >= datenum(good_yrs(1),1,1) & time < datenum(good_yrs(end),1,1));
        [N_good,daily_mean_good,stddev_good,ci_good] = daily_clim(conf,temp{j}(ind,i),time(ind));
        plot(1:365,daily_mean_good,'b','linewidth',1.5); hold on
        set(gca,'xlim',[0 365],'ylim',[7 14])
        text(10,12,[num2str(altitude{j}(i)),' m'])
    end
end
