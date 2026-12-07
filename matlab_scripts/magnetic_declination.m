function mag_dec = magnetic_declination(location,model,time)

% Calculates the magnetic declination correction for OOI adcp output that is
% uncorrected using either the World/Enhanced Magnetic Model (WMM/EMM) or
% the International Geomagnetic Reference Field (IGRF).  

% Inputs:
% location - in the form of an OOI Endurance Array mooring location: 
%            ce01, ce02, ce04, ce06, ce07, or ce09
% model - mm for World/Enhanced Magnetic Model or
%         igrf for the International Geomagnetic Reference Field
% years - should be matlab time corresponding to the velocity time

% Corrections below begin on 1/1/2014 and the change in
% declination on https://www.ngdc.noaa.gov/geomag/declination.shtml 
% can be used to interpolate between calendar years.
% All angles below are East of North.

% Modified 09/18/2024 by BTC to correct OCNMS moorings use of a single
% magnetic_declination value for all moorings 
% From TrimCM.m used by OCNMS to process current meter data
% magenetic declination corrections, in degrees
% 2021 = 15.88 degrees East, mid-season July 21, 2022, WMM-2020
% Above correction are for mid-point b/t Cape Elizabeth and Makah Bay 42m
% moorings (47.83855 N, 124.61206 W), mid-point deployment season, and WMM
% Model.  Values input to http://www.ngdc.noaa.gov/geomag-web/#declination
% magenetic declination corrections, in degrees, from TrimCm_10232025.m

%2013 correction = 16.80 degrees East, mid-season August 6, 2013, WMM2010
%2014 correction = 16.62 degrees East, mid-season July 29, 2014, WMM2010
%2015 correction = 16.50 degrees East, mid-season July 28, 2015, WMM2015
%2016 correction = 16.35 degrees East, mid-season August 1, 2016, WMM2015
%2017 correction = 16.21 degrees East, mid-season July 27, 2017, WMM2015
%2018 correction = 16.06 degrees East, mid-season August 2, 2018, WMM2015 
%2019 correction = 16.06 degrees East, mid-season July 29, 2019, WMM2015V2
%2020 correction = 15.97 degrees East, mid-season August 21, 2020, WMM-2020
%2021 correction = 15.88 degrees East, mid-season August 10, 2021, WMM-2020
%2022 correction = 15.79 degrees East, mid-season July 21, 2022, WMM-2020
%2023 correction = 15.69 degrees East, mid-season July 29, 2023, WMM-2020
%2024 correction = 15.60 degrees East, mid-season July 13, 2024, WMM-2020
%2025 correction = 15.42 degrees East, mid-season July 23, 2025, WMM-2025

switch location
    case {'ce01','ce02','ce04','ce06','ce07','ce09'}
        calc_years = datenum(2013:1:2022,1,1);
    otherwise
        calc_years = [datenum(2001:1:2012,7,21) datenum(2013,8,6) datenum(2014,7,29) datenum(2015,7,28) datenum(2016,8,1)...
            datenum(2017,7,27) datenum(2018,8,2) datenum(2019,7,29) datenum(2020,8,21) datenum(2021,8,10) datenum(2022,7,21)...
            datenum(2023,7,29) datenum(2024,7,13) datenum(2025,7,23)];
end

switch location
    case 'ce01'
    case 'ce02'        
    switch model
        case 'mm'
        mag_years = [16.02; 15.89; 15.77; 15.66; 15.56; 15.46; 15.37; 15.22; 15.13; 15.04];
        case 'igrf'
        mag_years = [15.99; 15.84; 15.69; 15.60; 15.50; 15.41; 15.31; 15.21; 15.13; 15.05];
    end    
    case 'ce04'
    case 'ce06'
    case 'ce07'
    case 'ce09'
    case 'CA042' % 48.1660, -124.8234
        mag_years = [19.11; 18.93; 18.75; 18.57; 18.39; 18.21; 18.03; 17.84; 17.66; 17.48; 17.30; 17.13; 16.95; 16.77; 16.63; 16.52; 16.41; 16.30; 16.19; 16.08; 15.97; 15.86; 15.76; 15.65; 15.53];
    case 'CE042' % 47.3531, -124.4887
        mag_years = [18.73; 18.56; 18.39; 18.22; 18.05; 17.87; 17.70; 17.52; 17.35; 17.18; 17.01; 16.84; 16.67; 16.50; 16.37; 16.26; 16.15; 16.05; 15.94; 15.84; 15.73; 15.63; 15.52; 15.42; 15.3];
    case 'KL027' % 47.5946, -124.497
        mag_years = [18.83; 18.66; 18.48; 18.31; 18.14; 17.96; 17.78; 17.60; 17.43; 17.25; 17.08; 16.91; 16.74; 16.57; 16.43; 16.32; 16.22; 16.11; 16.00; 15.89; 15.79; 15.68; 15.58; 15.47; 15.36];
    case 'MB042' % 48.3240, -124.735
        mag_years = [19.16; 18.98; 18.80; 18.62; 18.44; 18.25; 18.07; 17.88; 17.70; 17.52; 17.34; 17.16; 16.98; 16.80; 16.66; 16.55; 16.44; 16.33; 16.22; 16.11; 16.0; 15.89; 15.78; 15.67; 15.55];
    case 'TH042' % 47.8762, -124.7334
        mag_years = [18.98; 18.80; 18.63; 18.45; 18.27; 18.09; 17.91; 17.73; 17.55; 17.38; 17.20; 17.03; 16.85; 16.68; 16.54; 16.43; 16.32; 16.21; 16.10; 16.0; 15.88; 15.78; 15.67; 15.57; 15.45];
    case 'OCNMS_midway' % 47.83855, -124.61206 
        % BTC Modified mag_years on 2/19/2026 to account for updated TrimCM sent by Kathy with true mid-season dates used to calculate
        % magnetic declination correction applied at OCNMS. Retain values before 2013 before Kathy was at OCNMS with July 21 mid-season date.
        mag_years = [18.94; 18.77; 18.59; 18.42; 18.24; 18.06; 17.88; 17.70; 17.52; 17.35; 17.17; 17.00; 16.8; 16.62; 16.5; 16.35; 16.21; 16.06; 16.06; 15.97; 15.88; 15.79; 15.69; 15.6; 15.42];
        %mag_years = [18.94; 18.77; 18.59; 18.42; 18.24; 18.06; 17.88; 17.70; 17.52; 17.35; 17.17; 17.00; 16.83; 16.65; 16.51; 16.41; 16.30; 16.19; 16.08; 15.98; 15.89; 15.80; 15.71; 15.62];
end

mag_dec = interp1(calc_years,mag_years,time);

