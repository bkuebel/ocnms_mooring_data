clear; close all;  % db

save_raw = 'n';  
save_processed = 'n';
save_record_means = 'n';
save_csv = 'y';

load('~/Desktop/OCNMS/Raw_Data/OCNMS_Moorings_Fully_Processed_Structures_2000_2025_V7.mat')

site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065'; 'CA100'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};

latitude = [48.325; 48.324; 48.166; 48.166; 48.165; 48.165; 47.876; 47.876; ...
            47.877; 47.601; 47.595; 47.593; 47.357; 47.353; 47.355];

longitude = [-124.68; -124.74; -124.76; -124.82; -124.89; -124.93; -124.62; -124.73; ...
            -124.8; -124.43; -124.5; -124.61; -124.35; -124.49; -124.57];

if save_raw == 'y'
cd('~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/Raw_Files')
    for j = 1:length(site_names)
        if ~matches(site_names{j},'CA100')
        for k = 1:length(eval([site_names{j},'.tempDepth']))
            tt1 = strcat(site_names{j},'_raw_temperature_');
            tt2 = strcat(num2str(eval([site_names{j},'.tempDepth(k)'])),'m.nc');
            netcdf_filename = strcat(tt1,tt2);
            cmode = netcdf.getConstant('NETCDF4');
            ncid = netcdf.create(netcdf_filename,cmode);
            LatDimID = netcdf.defDim(ncid, 'latitude', 1);
            LonDimID = netcdf.defDim(ncid, 'longitude', 1);
            DepDimID = netcdf.defDim(ncid, 'depth', 1);
            TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.tempTimeRaw{k}']))); % changes for different files
            % ---------------------------- SET GLOBAL ATTRIBUTES ----------------------------
            VarID = netcdf.getConstant('NC_GLOBAL');
            netcdf.putAtt(ncid, VarID, 'title', ['OCNMS Mooring Site ',site_names{j},' Raw Temperature and Quality Flags at ',num2str(eval([site_names{j},'.tempDepth(k)'])), ' meters depth, 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'summary', ['This file contains raw hydrographic mooring data collected at OCNMS station ',site_names{j},' at ',num2str(eval([site_names{j},'.tempDepth(k)'])), ' meters depth from 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'date_created', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'history', strcat('Created: ',datestr(now,'yyyy-mm-ddTHH:MM:SS')));
            netcdf.putAtt(ncid, VarID, 'keywords', 'OCNMS, NOAA, OSU, Washington, Makah Bay, Cape Alava, Teahwhit Head, Kalaloch, Cape Elizabeth, CTD, velocity, dissolved oxygen, pressure, salinity, temperature');
            netcdf.putAtt(ncid, VarID, 'keyword_vocabulary', 'GCMD');
            netcdf.putAtt(ncid, VarID, 'reference', 'Brandy T. Cervantes, Kathryn R. Hough, Jeannette Waddell, Melanie R. Fewings, Craig M. Risien, and John B. Mickett, 2026. 26 Years of Mooring Data from Olympic Coast National Marine Sanctuary. Submitted');
            netcdf.putAtt(ncid, VarID, 'Conventions', 'CF-1.6');
            netcdf.putAtt(ncid, VarID, 'comments', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            
            netcdf.putAtt(ncid, VarID, 'publisher_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'publisher_url', 'https://ceoas.oregonstate.edu/brandy-cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_type', 'position');
            netcdf.putAtt(ncid, VarID, 'publisher_institution', 'College of Earth, Ocean, and Atmospheric Sciences; Oregon State University');
            netcdf.putAtt(ncid, VarID, 'publisher_address', '126 SW McKenzie Avenue');
            netcdf.putAtt(ncid, VarID, 'publisher_city', 'Corvallis');
            netcdf.putAtt(ncid, VarID, 'publisher_phone', '+1-541-737-0011');
            netcdf.putAtt(ncid, VarID, 'publisher_postalcode', '97333');
            netcdf.putAtt(ncid, VarID, 'publisher_state', 'Oregon');

            netcdf.putAtt(ncid, VarID, 'contributor_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'contributor_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'contributor_role', 'processor');
            netcdf.putAtt(ncid, VarID, 'contributor_role_vocabulary', 'https://vocab.nerc.ac.uk/collection/G04/current/');

            netcdf.putAtt(ncid, VarID, 'geospatial_lat_min',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_max',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_units', 'degrees_north'); 

            netcdf.putAtt(ncid, VarID, 'geospatial_lon_min',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_max',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_units', 'degrees_east'); 

            netcdf.putAtt(ncid, VarID, 'source', 'OCNMS mooring data');
            netcdf.putAtt(ncid, VarID, 'standard_name_vocabulary', 'CF Standard Name Table v72');
            %netcdf.putAtt(ncid, VarID, 'references', 'https://doi.org/10.5281/zenodo.7582475');
            netcdf.putAtt(ncid, VarID, 'cdm_data_type', 'Station');
            netcdf.putAtt(ncid, VarID, 'featureType', 'TimeSeries');
            netcdf.putAtt(ncid, VarID, 'license', 'Creative Commons Attribution-ShareAlike 4.0 International Licence');

            netcdf.putAtt(ncid, VarID, 'acknowledgment', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            netcdf.putAtt(ncid, VarID, 'id', 'OCNMS_Mooring');
            netcdf.putAtt(ncid, VarID, 'naming_authority', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'comment', 'NA');
            netcdf.putAtt(ncid, VarID, 'institution', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'project', 'OCNMS Oceanographic Mooring Data Program');
            netcdf.putAtt(ncid, VarID, 'processing_level', 'Level 1');
            netcdf.putAtt(ncid, VarID, 'geospatial_bounds', ['POLYGON(',num2str(longitude(j)+360),' ',num2str(longitude(j)+360),' ',num2str(latitude(j)),' ',num2str(latitude(j)),')']);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_min', 0);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_max', str2num(site_names{j}(3:end)));
            netcdf.putAtt(ncid, VarID, 'time_coverage_start', '2000-01-01T01:00:00');  
            netcdf.putAtt(ncid, VarID, 'time_coverage_end', '2026-01-01T00:00:00');    
            netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.tempTimeRaw{k}(end)']) - eval([site_names{j},'.tempTimeRaw{k}(1)']))*24),' hours']); 
            netcdf.putAtt(ncid, VarID, 'time_coverage_resolution', '1-30 minutes');       % changes for different files
            netcdf.putAtt(ncid, VarID, 'keywords_vocabulary', 'GCMD Science Keywords');
            netcdf.putAtt(ncid, VarID, 'date_modified', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'date_issued', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_units', 'meter');
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_positive', 'down');
            
            % ---------------------------- DEFINE VARIABLES ----------------------------
            VarIdLatitude = netcdf.defVar(ncid, 'latitude' , 'NC_FLOAT', LatDimID);
            netcdf.putAtt(ncid, VarIdLatitude, 'units', 'degrees_north');
            netcdf.putAtt(ncid, VarIdLatitude, 'long_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'standard_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'axis', 'Y');

            VarIdLongitude = netcdf.defVar(ncid, 'longitude' , 'NC_FLOAT', LonDimID);
            netcdf.putAtt(ncid, VarIdLongitude, 'units', 'degrees_east');
            netcdf.putAtt(ncid, VarIdLongitude, 'long_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'standard_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'axis', 'X');

            VarIdDepth = netcdf.defVar(ncid, 'depth' , 'NC_FLOAT', DepDimID);
            netcdf.putAtt(ncid, VarIdDepth, 'units', 'm');
            netcdf.putAtt(ncid, VarIdDepth, 'long_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'standard_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'positive', 'down');
            netcdf.putAtt(ncid, VarIdDepth, 'axis', 'Z');

            VarIdTime = netcdf.defVar(ncid, 'time' , 'double', TimeDimID);
            netcdf.putAtt(ncid, VarIdTime, 'units', 'hours since 2000-01-01T00:00:00');
            netcdf.putAtt(ncid, VarIdTime, 'long_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'standard_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'axis', 'T');
            
            VarIdTEMP = netcdf.defVar(ncid, 'temperature', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdTEMP, 'units', 'degree_C');
            netcdf.putAtt(ncid, VarIdTEMP, 'long_name', 'sea_water_temperature');
            netcdf.putAtt(ncid, VarIdTEMP, 'standard_name', 'sea_water_temperature');
            netcdf.putAtt(ncid, VarIdTEMP, 'coordinates', 'depth time');

            VarIdTEMPFlag = netcdf.defVar(ncid, 'temperature_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdTEMP, 'units', '1');
            netcdf.putAtt(ncid, VarIdTEMP, 'long_name', 'sea_water_temperature_quality_flag');
            netcdf.putAtt(ncid, VarIdTEMP, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdTEMP, 'coordinates', 'depth time');
            
            netcdf.endDef(ncid)  % Leave define mode ... important.

            % ---------------------------- STORE THE DATA ----------------------------
            netcdf.putVar(ncid,VarIdLongitude,longitude(j)+360);
            netcdf.putVar(ncid,VarIdLatitude,latitude(j));
            netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.tempTimeRaw{k}'])-datenum(2000,1,1))*24);
            netcdf.putVar(ncid, VarIdDepth,eval([site_names{j},'.tempDepth(k)']));
            netcdf.putVar(ncid,VarIdTEMP,eval([site_names{j},'.tempRaw{k}']));
            netcdf.putVar(ncid,VarIdTEMPFlag,eval([site_names{j},'.tempFlag{k}']));
            
            % Close the file
            netcdf.sync(ncid)
            netcdf.close(ncid)
        end 
        end
        if isfield(eval(site_names{j}),'sal')
        for k = 1:length(eval([site_names{j},'.salDepth']))
            tt1 = strcat(site_names{j},'_raw_salinity_');
            tt2 = strcat(num2str(eval([site_names{j},'.salDepth(k)'])),'m.nc');
            netcdf_filename = strcat(tt1,tt2);
            cmode = netcdf.getConstant('NETCDF4');
            ncid = netcdf.create(netcdf_filename,cmode);
            LatDimID = netcdf.defDim(ncid, 'latitude', 1);
            LonDimID = netcdf.defDim(ncid, 'longitude', 1);
            DepDimID = netcdf.defDim(ncid, 'depth', 1);
            if length(eval([site_names{j},'.salDepth'])) > 1
                TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.salTimeRaw{k}']))); % changes for different files
            else
                TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.salTimeRaw']))); % changes for different files
            end
            % ---------------------------- SET GLOBAL ATTRIBUTES ----------------------------
            VarID = netcdf.getConstant('NC_GLOBAL');
            netcdf.putAtt(ncid, VarID, 'title', ['OCNMS Mooring Site ',site_names{j},' Raw Salinity and Quality Flags at ',num2str(eval([site_names{j},'.salDepth(k)'])), ' meters depth, 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'summary', ['This file contains raw hydrographic mooring data collected at OCNMS station ',site_names{j},' at ',num2str(eval([site_names{j},'.salDepth(k)'])), ' meters depth from 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'date_created', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'history', strcat('Created: ',datestr(now,'yyyy-mm-ddTHH:MM:SS')));
            netcdf.putAtt(ncid, VarID, 'keywords', 'OCNMS, NOAA, OSU, Washington, Makah Bay, Cape Alava, Teahwhit Head, Kalaloch, Cape Elizabeth, CTD, velocity, dissolved oxygen, pressure, salinity, temperature');
            netcdf.putAtt(ncid, VarID, 'keyword_vocabulary', 'GCMD');
            netcdf.putAtt(ncid, VarID, 'reference', 'Brandy T. Cervantes, Kathryn R. Hough, Jeannette Waddell, Melanie R. Fewings, Craig M. Risien, and John B. Mickett, 2026. 26 Years of Mooring Data from Olympic Coast National Marine Sanctuary. Submitted');
            netcdf.putAtt(ncid, VarID, 'Conventions', 'CF-1.6');
            netcdf.putAtt(ncid, VarID, 'comments', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            
            netcdf.putAtt(ncid, VarID, 'publisher_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'publisher_url', 'https://ceoas.oregonstate.edu/brandy-cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_type', 'position');
            netcdf.putAtt(ncid, VarID, 'publisher_institution', 'College of Earth, Ocean, and Atmospheric Sciences; Oregon State University');
            netcdf.putAtt(ncid, VarID, 'publisher_address', '126 SW McKenzie Avenue');
            netcdf.putAtt(ncid, VarID, 'publisher_city', 'Corvallis');
            netcdf.putAtt(ncid, VarID, 'publisher_phone', '+1-541-737-0011');
            netcdf.putAtt(ncid, VarID, 'publisher_postalcode', '97333');
            netcdf.putAtt(ncid, VarID, 'publisher_state', 'Oregon');

            netcdf.putAtt(ncid, VarID, 'contributor_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'contributor_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'contributor_role', 'processor');
            netcdf.putAtt(ncid, VarID, 'contributor_role_vocabulary', 'https://vocab.nerc.ac.uk/collection/G04/current/');

            netcdf.putAtt(ncid, VarID, 'geospatial_lat_min',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_max',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_units', 'degrees_north'); 

            netcdf.putAtt(ncid, VarID, 'geospatial_lon_min',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_max',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_units', 'degrees_east'); 

            netcdf.putAtt(ncid, VarID, 'source', 'OCNMS mooring data');
            netcdf.putAtt(ncid, VarID, 'standard_name_vocabulary', 'CF Standard Name Table v72');
            %netcdf.putAtt(ncid, VarID, 'references', 'https://doi.org/10.5281/zenodo.7582475');
            netcdf.putAtt(ncid, VarID, 'cdm_data_type', 'Station');
            netcdf.putAtt(ncid, VarID, 'featureType', 'TimeSeries');
            netcdf.putAtt(ncid, VarID, 'license', 'Creative Commons Attribution-ShareAlike 4.0 International Licence');

            netcdf.putAtt(ncid, VarID, 'acknowledgment', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            netcdf.putAtt(ncid, VarID, 'id', 'OCNMS_Mooring');
            netcdf.putAtt(ncid, VarID, 'naming_authority', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'comment', 'NA');
            netcdf.putAtt(ncid, VarID, 'institution', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'project', 'OCNMS Oceanographic Mooring Data Program');
            netcdf.putAtt(ncid, VarID, 'processing_level', 'Level 1');
            netcdf.putAtt(ncid, VarID, 'geospatial_bounds', ['POLYGON(',num2str(longitude(j)+360),' ',num2str(longitude(j)+360),' ',num2str(latitude(j)),' ',num2str(latitude(j)),')']);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_min', 0);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_max', str2num(site_names{j}(3:end)));
            netcdf.putAtt(ncid, VarID, 'time_coverage_start', '2000-01-01T01:00:00');  
            netcdf.putAtt(ncid, VarID, 'time_coverage_end', '2026-01-01T00:00:00');    
            if length(eval([site_names{j},'.salDepth'])) > 1
                netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.salTimeRaw{k}(end)']) - eval([site_names{j},'.salTimeRaw{k}(1)']))*24),' hours']); 
            else
                netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.salTimeRaw(end)']) - eval([site_names{j},'.salTimeRaw(1)']))*24),' hours']); 
            end
            netcdf.putAtt(ncid, VarID, 'time_coverage_resolution', '1-30 minutes');       % changes for different files
            netcdf.putAtt(ncid, VarID, 'keywords_vocabulary', 'GCMD Science Keywords');
            netcdf.putAtt(ncid, VarID, 'date_modified', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'date_issued', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_units', 'meter');
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_positive', 'down');
            
            % ---------------------------- DEFINE VARIABLES ----------------------------
            VarIdLatitude = netcdf.defVar(ncid, 'latitude' , 'NC_FLOAT', LatDimID);
            netcdf.putAtt(ncid, VarIdLatitude, 'units', 'degrees_north');
            netcdf.putAtt(ncid, VarIdLatitude, 'long_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'standard_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'axis', 'Y');

            VarIdLongitude = netcdf.defVar(ncid, 'longitude' , 'NC_FLOAT', LonDimID);
            netcdf.putAtt(ncid, VarIdLongitude, 'units', 'degrees_east');
            netcdf.putAtt(ncid, VarIdLongitude, 'long_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'standard_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'axis', 'X');

            VarIdDepth = netcdf.defVar(ncid, 'depth' , 'NC_FLOAT', DepDimID);
            netcdf.putAtt(ncid, VarIdDepth, 'units', 'm');
            netcdf.putAtt(ncid, VarIdDepth, 'long_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'standard_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'positive', 'down');
            netcdf.putAtt(ncid, VarIdDepth, 'axis', 'Z');

            VarIdTime = netcdf.defVar(ncid, 'time' , 'double', TimeDimID);
            netcdf.putAtt(ncid, VarIdTime, 'units', 'hours since 2000-01-01T00:00:00');
            netcdf.putAtt(ncid, VarIdTime, 'long_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'standard_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'axis', 'T');
            
            VarIdSALT = netcdf.defVar(ncid, 'salinity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdSALT, 'units', '1');
            netcdf.putAtt(ncid, VarIdSALT, 'long_name', 'sea_water_practical_salinity');
            netcdf.putAtt(ncid, VarIdSALT, 'standard_name', 'sea_water_practical_salinity');
            netcdf.putAtt(ncid, VarIdSALT, 'coordinates', 'depth time');
            
            VarIdSALTFlag = netcdf.defVar(ncid, 'salinity_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdSALTFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdSALTFlag, 'long_name', 'sea_water_practical_salinity_quality_flag');
            netcdf.putAtt(ncid, VarIdSALTFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdSALTFlag, 'coordinates', 'depth time');
            
            netcdf.endDef(ncid)  % Leave define mode ... important.

            % ---------------------------- STORE THE DATA ----------------------------
            netcdf.putVar(ncid,VarIdLongitude,longitude(j)+360);
            netcdf.putVar(ncid,VarIdLatitude,latitude(j));
            if length(eval([site_names{j},'.salDepth'])) > 1
                netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.salTimeRaw{k}'])-datenum(2000,1,1))*24);
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.salDepth(k)']));
                netcdf.putVar(ncid,VarIdSALT,eval([site_names{j},'.salRaw{k}']));
                netcdf.putVar(ncid,VarIdSALTFlag,eval([site_names{j},'.salFlag{k}']));
            else
                netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.salTimeRaw'])-datenum(2000,1,1))*24);
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.salDepth']));
                netcdf.putVar(ncid,VarIdSALT,eval([site_names{j},'.salRaw']));
                netcdf.putVar(ncid,VarIdSALTFlag,eval([site_names{j},'.salFlag']));
            end

            % Close the file
            netcdf.sync(ncid)
            netcdf.close(ncid)
        end
        end
        
        if isfield(eval(site_names{j}),'oxy')
            tt1 = strcat(site_names{j},'_raw_oxygen_');
            tt2 = strcat(num2str(eval([site_names{j},'.oxyDepth'])),'m.nc');
            netcdf_filename = strcat(tt1,tt2);
            cmode = netcdf.getConstant('NETCDF4');
            ncid = netcdf.create(netcdf_filename,cmode);
            LatDimID = netcdf.defDim(ncid, 'latitude', 1);
            LonDimID = netcdf.defDim(ncid, 'longitude', 1);
            DepDimID = netcdf.defDim(ncid, 'depth', 1);
            TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.oxyTimeRaw']))); % changes for different files
            % ---------------------------- SET GLOBAL ATTRIBUTES ----------------------------
            VarID = netcdf.getConstant('NC_GLOBAL');
            netcdf.putAtt(ncid, VarID, 'title', ['OCNMS Mooring Site ',site_names{j},' Raw Oxygen and Quality Flags at ',num2str(eval([site_names{j},'.oxyDepth'])), ' meters depth, 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'summary', ['This file contains raw hydrographic mooring data collected at OCNMS station ',site_names{j},' at ',num2str(eval([site_names{j},'.oxyDepth'])), ' meters depth from 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'date_created', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'history', strcat('Created: ',datestr(now,'yyyy-mm-ddTHH:MM:SS')));
            netcdf.putAtt(ncid, VarID, 'keywords', 'OCNMS, NOAA, OSU, Washington, Makah Bay, Cape Alava, Teahwhit Head, Kalaloch, Cape Elizabeth, CTD, velocity, dissolved oxygen, pressure, salinity, temperature');
            netcdf.putAtt(ncid, VarID, 'keyword_vocabulary', 'GCMD');
            netcdf.putAtt(ncid, VarID, 'reference', 'Brandy T. Cervantes, Kathryn R. Hough, Jeannette Waddell, Melanie R. Fewings, Craig M. Risien, and John B. Mickett, 2026. 26 Years of Mooring Data from Olympic Coast National Marine Sanctuary. Submitted');
            netcdf.putAtt(ncid, VarID, 'Conventions', 'CF-1.6');
            netcdf.putAtt(ncid, VarID, 'comments', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            
            netcdf.putAtt(ncid, VarID, 'publisher_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'publisher_url', 'https://ceoas.oregonstate.edu/brandy-cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_type', 'position');
            netcdf.putAtt(ncid, VarID, 'publisher_institution', 'College of Earth, Ocean, and Atmospheric Sciences; Oregon State University');
            netcdf.putAtt(ncid, VarID, 'publisher_address', '126 SW McKenzie Avenue');
            netcdf.putAtt(ncid, VarID, 'publisher_city', 'Corvallis');
            netcdf.putAtt(ncid, VarID, 'publisher_phone', '+1-541-737-0011');
            netcdf.putAtt(ncid, VarID, 'publisher_postalcode', '97333');
            netcdf.putAtt(ncid, VarID, 'publisher_state', 'Oregon');

            netcdf.putAtt(ncid, VarID, 'contributor_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'contributor_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'contributor_role', 'processor');
            netcdf.putAtt(ncid, VarID, 'contributor_role_vocabulary', 'https://vocab.nerc.ac.uk/collection/G04/current/');

            netcdf.putAtt(ncid, VarID, 'geospatial_lat_min',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_max',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_units', 'degrees_north'); 

            netcdf.putAtt(ncid, VarID, 'geospatial_lon_min',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_max',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_units', 'degrees_east'); 

            netcdf.putAtt(ncid, VarID, 'source', 'OCNMS mooring data');
            netcdf.putAtt(ncid, VarID, 'standard_name_vocabulary', 'CF Standard Name Table v72');
            %netcdf.putAtt(ncid, VarID, 'references', 'https://doi.org/10.5281/zenodo.7582475');
            netcdf.putAtt(ncid, VarID, 'cdm_data_type', 'Station');
            netcdf.putAtt(ncid, VarID, 'featureType', 'TimeSeries');
            netcdf.putAtt(ncid, VarID, 'license', 'Creative Commons Attribution-ShareAlike 4.0 International Licence');

            netcdf.putAtt(ncid, VarID, 'acknowledgment', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            netcdf.putAtt(ncid, VarID, 'id', 'OCNMS_Mooring');
            netcdf.putAtt(ncid, VarID, 'naming_authority', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'comment', 'NA');
            netcdf.putAtt(ncid, VarID, 'institution', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'project', 'OCNMS Oceanographic Mooring Data Program');
            netcdf.putAtt(ncid, VarID, 'processing_level', 'Level 1');
            netcdf.putAtt(ncid, VarID, 'geospatial_bounds', ['POLYGON(',num2str(longitude(j)+360),' ',num2str(longitude(j)+360),' ',num2str(latitude(j)),' ',num2str(latitude(j)),')']);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_min', 0);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_max', str2num(site_names{j}(3:end)));
            netcdf.putAtt(ncid, VarID, 'time_coverage_start', '2000-01-01T01:00:00');  
            netcdf.putAtt(ncid, VarID, 'time_coverage_end', '2026-01-01T00:00:00');    
            netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.oxyTimeRaw(end)']) - eval([site_names{j},'.oxyTimeRaw(1)']))*24),' hours']); 
            netcdf.putAtt(ncid, VarID, 'time_coverage_resolution', '1-30 minutes');       % changes for different files
            netcdf.putAtt(ncid, VarID, 'keywords_vocabulary', 'GCMD Science Keywords');
            netcdf.putAtt(ncid, VarID, 'date_modified', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'date_issued', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_units', 'meter');
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_positive', 'down');
            
            % ---------------------------- DEFINE VARIABLES ----------------------------
            VarIdLatitude = netcdf.defVar(ncid, 'latitude' , 'NC_FLOAT', LatDimID);
            netcdf.putAtt(ncid, VarIdLatitude, 'units', 'degrees_north');
            netcdf.putAtt(ncid, VarIdLatitude, 'long_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'standard_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'axis', 'Y');

            VarIdLongitude = netcdf.defVar(ncid, 'longitude' , 'NC_FLOAT', LonDimID);
            netcdf.putAtt(ncid, VarIdLongitude, 'units', 'degrees_east');
            netcdf.putAtt(ncid, VarIdLongitude, 'long_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'standard_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'axis', 'X');

            VarIdDepth = netcdf.defVar(ncid, 'depth' , 'NC_FLOAT', DepDimID);
            netcdf.putAtt(ncid, VarIdDepth, 'units', 'm');
            netcdf.putAtt(ncid, VarIdDepth, 'long_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'standard_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'positive', 'down');
            netcdf.putAtt(ncid, VarIdDepth, 'axis', 'Z');

            VarIdTime = netcdf.defVar(ncid, 'time' , 'double', TimeDimID);
            netcdf.putAtt(ncid, VarIdTime, 'units', 'hours since 2000-01-01T00:00:00');
            netcdf.putAtt(ncid, VarIdTime, 'long_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'standard_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'axis', 'T');
            
            VarIdOXY = netcdf.defVar(ncid, 'oxygen', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdOXY, 'units', 'kg m-3');
            netcdf.putAtt(ncid, VarIdOXY, 'long_name', 'mass_concentration_of_oxygen_in_sea_water');
            netcdf.putAtt(ncid, VarIdOXY, 'standard_name', 'mass_concentration_of_oxygen_in_sea_water');
            netcdf.putAtt(ncid, VarIdOXY, 'coordinates', 'depth time');
            
            VarIdOXYFlag = netcdf.defVar(ncid, 'oxygen_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdOXYFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdOXYFlag, 'long_name', 'mass_concentration_of_oxygen_in_sea_water_quality_flag');
            netcdf.putAtt(ncid, VarIdOXYFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdOXYFlag, 'coordinates', 'depth time');
                        
            netcdf.endDef(ncid)  % Leave define mode ... important.

            % ---------------------------- STORE THE DATA ----------------------------
            netcdf.putVar(ncid,VarIdLongitude,longitude(j)+360);
            netcdf.putVar(ncid,VarIdLatitude,latitude(j));
            netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.oxyTimeRaw'])-datenum(2000,1,1))*24);
            netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.oxyDepth']));
            dum = eval([site_names{j},'.oxyRaw']);
            netcdf.putVar(ncid,VarIdOXY,dum/1000);
            netcdf.putVar(ncid,VarIdOXYFlag,eval([site_names{j},'.oxyFlag']));
            
            % Close the file
            netcdf.sync(ncid)
            netcdf.close(ncid)
        end
        if isfield(eval(site_names{j}),'pressure') %oxy
        for k = 1:length(eval([site_names{j},'.pressureDepth']))
            tt1 = strcat(site_names{j},'_raw_pressure_');
            tt2 = strcat(num2str(eval([site_names{j},'.pressureDepth(k)'])),'m.nc');
            netcdf_filename = strcat(tt1,tt2);
            cmode = netcdf.getConstant('NETCDF4');
            ncid = netcdf.create(netcdf_filename,cmode);
            LatDimID = netcdf.defDim(ncid, 'latitude', 1);
            LonDimID = netcdf.defDim(ncid, 'longitude', 1);
            DepDimID = netcdf.defDim(ncid, 'depth', 1);
            if length(eval([site_names{j},'.pressureDepth'])) > 1
                TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.pressureTimeRaw{k}']))); % changes for different files
            else
                TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.pressureTimeRaw']))); % changes for different files
            end
            % ---------------------------- SET GLOBAL ATTRIBUTES ----------------------------
            VarID = netcdf.getConstant('NC_GLOBAL');
            netcdf.putAtt(ncid, VarID, 'title', ['OCNMS Mooring Site ',site_names{j},' Raw Pressure and Quality Flags at ',num2str(eval([site_names{j},'.pressureDepth(k)'])), ' meters depth, 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'summary', ['This file contains raw hydrographic mooring data collected at OCNMS station ',site_names{j},' at ',num2str(eval([site_names{j},'.pressureDepth(k)'])), ' meters depth from 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'date_created', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'history', strcat('Created: ',datestr(now,'yyyy-mm-ddTHH:MM:SS')));
            netcdf.putAtt(ncid, VarID, 'keywords', 'OCNMS, NOAA, OSU, Washington, Makah Bay, Cape Alava, Teahwhit Head, Kalaloch, Cape Elizabeth, CTD, velocity, dissolved oxygen, pressure, salinity, temperature');
            netcdf.putAtt(ncid, VarID, 'keyword_vocabulary', 'GCMD');
            netcdf.putAtt(ncid, VarID, 'reference', 'Brandy T. Cervantes, Kathryn R. Hough, Jeannette Waddell, Melanie R. Fewings, Craig M. Risien, and John B. Mickett, 2026. 26 Years of Mooring Data from Olympic Coast National Marine Sanctuary. Submitted');
            netcdf.putAtt(ncid, VarID, 'Conventions', 'CF-1.6');
            netcdf.putAtt(ncid, VarID, 'comments', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            
            netcdf.putAtt(ncid, VarID, 'publisher_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'publisher_url', 'https://ceoas.oregonstate.edu/brandy-cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_type', 'position');
            netcdf.putAtt(ncid, VarID, 'publisher_institution', 'College of Earth, Ocean, and Atmospheric Sciences; Oregon State University');
            netcdf.putAtt(ncid, VarID, 'publisher_address', '126 SW McKenzie Avenue');
            netcdf.putAtt(ncid, VarID, 'publisher_city', 'Corvallis');
            netcdf.putAtt(ncid, VarID, 'publisher_phone', '+1-541-737-0011');
            netcdf.putAtt(ncid, VarID, 'publisher_postalcode', '97333');
            netcdf.putAtt(ncid, VarID, 'publisher_state', 'Oregon');

            netcdf.putAtt(ncid, VarID, 'contributor_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'contributor_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'contributor_role', 'processor');
            netcdf.putAtt(ncid, VarID, 'contributor_role_vocabulary', 'https://vocab.nerc.ac.uk/collection/G04/current/');

            netcdf.putAtt(ncid, VarID, 'geospatial_lat_min',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_max',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_units', 'degrees_north'); 

            netcdf.putAtt(ncid, VarID, 'geospatial_lon_min',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_max',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_units', 'degrees_east'); 

            netcdf.putAtt(ncid, VarID, 'source', 'OCNMS mooring data');
            netcdf.putAtt(ncid, VarID, 'standard_name_vocabulary', 'CF Standard Name Table v72');
            %netcdf.putAtt(ncid, VarID, 'references', 'https://doi.org/10.5281/zenodo.7582475');
            netcdf.putAtt(ncid, VarID, 'cdm_data_type', 'Station');
            netcdf.putAtt(ncid, VarID, 'featureType', 'TimeSeries');
            netcdf.putAtt(ncid, VarID, 'license', 'Creative Commons Attribution-ShareAlike 4.0 International Licence');

            netcdf.putAtt(ncid, VarID, 'acknowledgment', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            netcdf.putAtt(ncid, VarID, 'id', 'OCNMS_Mooring');
            netcdf.putAtt(ncid, VarID, 'naming_authority', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'comment', 'NA');
            netcdf.putAtt(ncid, VarID, 'institution', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'project', 'OCNMS Oceanographic Mooring Data Program');
            netcdf.putAtt(ncid, VarID, 'processing_level', 'Level 1');
            netcdf.putAtt(ncid, VarID, 'geospatial_bounds', ['POLYGON(',num2str(longitude(j)+360),' ',num2str(longitude(j)+360),' ',num2str(latitude(j)),' ',num2str(latitude(j)),')']);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_min', 0);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_max', str2num(site_names{j}(3:end)));
            netcdf.putAtt(ncid, VarID, 'time_coverage_start', '2000-01-01T01:00:00');  
            netcdf.putAtt(ncid, VarID, 'time_coverage_end', '2026-01-01T00:00:00');    
            if length(eval([site_names{j},'.pressureDepth'])) > 1
                netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.pressureTimeRaw{k}(end)']) - eval([site_names{j},'.pressureTimeRaw{k}(1)']))*24),' hours']); 
            else
                netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.pressureTimeRaw(end)']) - eval([site_names{j},'.pressureTimeRaw(1)']))*24),' hours']); 
            end
            netcdf.putAtt(ncid, VarID, 'time_coverage_resolution', '1-30 minutes');       % changes for different files
            netcdf.putAtt(ncid, VarID, 'keywords_vocabulary', 'GCMD Science Keywords');
            netcdf.putAtt(ncid, VarID, 'date_modified', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'date_issued', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_units', 'meter');
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_positive', 'down');
            
            % ---------------------------- DEFINE VARIABLES ----------------------------
            VarIdLatitude = netcdf.defVar(ncid, 'latitude' , 'NC_FLOAT', LatDimID);
            netcdf.putAtt(ncid, VarIdLatitude, 'units', 'degrees_north');
            netcdf.putAtt(ncid, VarIdLatitude, 'long_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'standard_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'axis', 'Y');

            VarIdLongitude = netcdf.defVar(ncid, 'longitude' , 'NC_FLOAT', LonDimID);
            netcdf.putAtt(ncid, VarIdLongitude, 'units', 'degrees_east');
            netcdf.putAtt(ncid, VarIdLongitude, 'long_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'standard_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'axis', 'X');

            VarIdDepth = netcdf.defVar(ncid, 'depth' , 'NC_FLOAT', DepDimID);
            netcdf.putAtt(ncid, VarIdDepth, 'units', 'm');
            netcdf.putAtt(ncid, VarIdDepth, 'long_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'standard_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'positive', 'down');
            netcdf.putAtt(ncid, VarIdDepth, 'axis', 'Z');

            VarIdTime = netcdf.defVar(ncid, 'time' , 'double', TimeDimID);
            netcdf.putAtt(ncid, VarIdTime, 'units', 'hours since 2000-01-01T00:00:00');
            netcdf.putAtt(ncid, VarIdTime, 'long_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'standard_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'axis', 'T');
            
            VarIdPRES = netcdf.defVar(ncid, 'pressure', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdPRES, 'units', 'dbar');
            netcdf.putAtt(ncid, VarIdPRES, 'long_name', 'sea_water_pressure');
            netcdf.putAtt(ncid, VarIdPRES, 'standard_name', 'sea_water_pressure');
            netcdf.putAtt(ncid, VarIdPRES, 'coordinates', 'depth time');
            
            VarIdPRESFlag = netcdf.defVar(ncid, 'pressure_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdPRESFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdPRESFlag, 'long_name', 'sea_water_pressure_quality_flag');
            netcdf.putAtt(ncid, VarIdPRESFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdPRESFlag, 'coordinates', 'depth time');
                        
            netcdf.endDef(ncid)  % Leave define mode ... important.

            % ---------------------------- STORE THE DATA ----------------------------
            netcdf.putVar(ncid,VarIdLongitude,longitude(j)+360);
            netcdf.putVar(ncid,VarIdLatitude,latitude(j));
            if length(eval([site_names{j},'.pressureDepth'])) > 1
                netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.pressureTimeRaw{k}'])-datenum(2000,1,1))*24);
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.pressureDepth(k)']));
                netcdf.putVar(ncid,VarIdPRES,eval([site_names{j},'.pressureRaw{k}']));
                netcdf.putVar(ncid,VarIdPRESFlag,eval([site_names{j},'.pressureFlag{k}']));
            else
                netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.pressureTimeRaw'])-datenum(2000,1,1))*24);
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.pressureDepth']));
                netcdf.putVar(ncid,VarIdPRES,eval([site_names{j},'.pressureRaw']));
                netcdf.putVar(ncid,VarIdPRESFlag,eval([site_names{j},'.pressureFlag']));
            end
            
            % Close the file
            netcdf.sync(ncid)
            netcdf.close(ncid)
        end
        end
        if isfield(eval(site_names{j}),'velNorth')
        for k = 1:length(eval([site_names{j},'.velDepth']))
            tt1 = strcat(site_names{j},'_raw_velocity_');
            tt2 = strcat(num2str(eval([site_names{j},'.velDepth(k)'])),'m.nc');
            netcdf_filename = strcat(tt1,tt2);
            cmode = netcdf.getConstant('NETCDF4');
            ncid = netcdf.create(netcdf_filename,cmode);
            LatDimID = netcdf.defDim(ncid, 'latitude', 1);
            LonDimID = netcdf.defDim(ncid, 'longitude', 1);
            DepDimID = netcdf.defDim(ncid, 'depth', 1);
            if length(eval([site_names{j},'.velDepth'])) > 1
                TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.velTimeRaw{k}']))); % changes for different files
            else
                TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.velTimeRaw']))); % changes for different files
            end
            % ---------------------------- SET GLOBAL ATTRIBUTES ----------------------------
            VarID = netcdf.getConstant('NC_GLOBAL');
            netcdf.putAtt(ncid, VarID, 'title', ['OCNMS Mooring Site ',site_names{j},' Raw Velocity and Quality Flags at ',num2str(eval([site_names{j},'.velDepth(k)'])), ' meters depth, 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'summary', ['This file contains raw hydrographic mooring data collected at OCNMS station ',site_names{j},' at ',num2str(eval([site_names{j},'.velDepth(k)'])), ' meters depth from 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'date_created', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'history', strcat('Created: ',datestr(now,'yyyy-mm-ddTHH:MM:SS')));
            netcdf.putAtt(ncid, VarID, 'keywords', 'OCNMS, NOAA, OSU, Washington, Makah Bay, Cape Alava, Teahwhit Head, Kalaloch, Cape Elizabeth, CTD, velocity, dissolved oxygen, pressure, salinity, temperature');
            netcdf.putAtt(ncid, VarID, 'keyword_vocabulary', 'GCMD');
            netcdf.putAtt(ncid, VarID, 'reference', 'Brandy T. Cervantes, Kathryn R. Hough, Jeannette Waddell, Melanie R. Fewings, Craig M. Risien, and John B. Mickett, 2026. 26 Years of Mooring Data from Olympic Coast National Marine Sanctuary. Submitted');
            netcdf.putAtt(ncid, VarID, 'Conventions', 'CF-1.6');
            netcdf.putAtt(ncid, VarID, 'comments', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            
            netcdf.putAtt(ncid, VarID, 'publisher_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'publisher_url', 'https://ceoas.oregonstate.edu/brandy-cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_type', 'position');
            netcdf.putAtt(ncid, VarID, 'publisher_institution', 'College of Earth, Ocean, and Atmospheric Sciences; Oregon State University');
            netcdf.putAtt(ncid, VarID, 'publisher_address', '126 SW McKenzie Avenue');
            netcdf.putAtt(ncid, VarID, 'publisher_city', 'Corvallis');
            netcdf.putAtt(ncid, VarID, 'publisher_phone', '+1-541-737-0011');
            netcdf.putAtt(ncid, VarID, 'publisher_postalcode', '97333');
            netcdf.putAtt(ncid, VarID, 'publisher_state', 'Oregon');

            netcdf.putAtt(ncid, VarID, 'contributor_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'contributor_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'contributor_role', 'processor');
            netcdf.putAtt(ncid, VarID, 'contributor_role_vocabulary', 'https://vocab.nerc.ac.uk/collection/G04/current/');

            netcdf.putAtt(ncid, VarID, 'geospatial_lat_min',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_max',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_units', 'degrees_north'); 

            netcdf.putAtt(ncid, VarID, 'geospatial_lon_min',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_max',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_units', 'degrees_east'); 

            netcdf.putAtt(ncid, VarID, 'source', 'OCNMS mooring data');
            netcdf.putAtt(ncid, VarID, 'standard_name_vocabulary', 'CF Standard Name Table v72');
            %netcdf.putAtt(ncid, VarID, 'references', 'https://doi.org/10.5281/zenodo.7582475');
            netcdf.putAtt(ncid, VarID, 'cdm_data_type', 'Station');
            netcdf.putAtt(ncid, VarID, 'featureType', 'TimeSeries');
            netcdf.putAtt(ncid, VarID, 'license', 'Creative Commons Attribution-ShareAlike 4.0 International Licence');

            netcdf.putAtt(ncid, VarID, 'acknowledgment', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            netcdf.putAtt(ncid, VarID, 'id', 'OCNMS_Mooring');
            netcdf.putAtt(ncid, VarID, 'naming_authority', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'comment', 'NA');
            netcdf.putAtt(ncid, VarID, 'institution', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'project', 'OCNMS Oceanographic Mooring Data Program');
            netcdf.putAtt(ncid, VarID, 'processing_level', 'Level 1');
            netcdf.putAtt(ncid, VarID, 'geospatial_bounds', ['POLYGON(',num2str(longitude(j)+360),' ',num2str(longitude(j)+360),' ',num2str(latitude(j)),' ',num2str(latitude(j)),')']);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_min', 0);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_max', str2num(site_names{j}(3:end)));
            netcdf.putAtt(ncid, VarID, 'time_coverage_start', '2000-01-01T01:00:00');  
            netcdf.putAtt(ncid, VarID, 'time_coverage_end', '2026-01-01T00:00:00');    
            if length(eval([site_names{j},'.velDepth'])) > 1
                netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.velTimeRaw{k}(end)']) - eval([site_names{j},'.velTimeRaw{k}(1)']))*24),' hours']); 
            else
                netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.velTimeRaw(end)']) - eval([site_names{j},'.velTimeRaw(1)']))*24),' hours']); 
            end
            netcdf.putAtt(ncid, VarID, 'time_coverage_resolution', '1-30 minutes');       % changes for different files
            netcdf.putAtt(ncid, VarID, 'keywords_vocabulary', 'GCMD Science Keywords');
            netcdf.putAtt(ncid, VarID, 'date_modified', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'date_issued', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_units', 'meter');
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_positive', 'down');
            
            % ---------------------------- DEFINE VARIABLES ----------------------------
            VarIdLatitude = netcdf.defVar(ncid, 'latitude' , 'NC_FLOAT', LatDimID);
            netcdf.putAtt(ncid, VarIdLatitude, 'units', 'degrees_north');
            netcdf.putAtt(ncid, VarIdLatitude, 'long_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'standard_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'axis', 'Y');

            VarIdLongitude = netcdf.defVar(ncid, 'longitude' , 'NC_FLOAT', LonDimID);
            netcdf.putAtt(ncid, VarIdLongitude, 'units', 'degrees_east');
            netcdf.putAtt(ncid, VarIdLongitude, 'long_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'standard_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'axis', 'X');

            VarIdDepth = netcdf.defVar(ncid, 'depth' , 'NC_FLOAT', DepDimID);
            netcdf.putAtt(ncid, VarIdDepth, 'units', 'm');
            netcdf.putAtt(ncid, VarIdDepth, 'long_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'standard_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'positive', 'down');
            netcdf.putAtt(ncid, VarIdDepth, 'axis', 'Z');

            VarIdTime = netcdf.defVar(ncid, 'time' , 'double', TimeDimID);
            netcdf.putAtt(ncid, VarIdTime, 'units', 'hours since 2000-01-01T00:00:00');
            netcdf.putAtt(ncid, VarIdTime, 'long_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'standard_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'axis', 'T');
            
            VarIdU = netcdf.defVar(ncid, 'eastward_velocity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdU, 'units', 'm s-1');
            netcdf.putAtt(ncid, VarIdU, 'long_name', 'eastward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdU, 'standard_name', 'eastward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdU, 'coordinates', 'longitude latitude depth time');
            VarIdUFlag = netcdf.defVar(ncid, 'eastward_velocity_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdUFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdUFlag, 'long_name', 'eastward_sea_water_velocity_quality_flag');
            netcdf.putAtt(ncid, VarIdUFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdUFlag, 'coordinates', 'depth time');

            VarIdV = netcdf.defVar(ncid, 'northward_velocity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdV, 'units', 'm s-1');
            netcdf.putAtt(ncid, VarIdV, 'long_name', 'northward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdV, 'standard_name', 'northward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdV, 'coordinates', 'longitude latitude depth time');
            VarIdVFlag = netcdf.defVar(ncid, 'northward_velocity_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdVFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdVFlag, 'long_name', 'northward_sea_water_velocity_quality_flag');
            netcdf.putAtt(ncid, VarIdVFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdVFlag, 'coordinates', 'depth time');
            
            netcdf.endDef(ncid)  % Leave define mode ... important.

            % ---------------------------- STORE THE DATA ----------------------------
            netcdf.putVar(ncid,VarIdLongitude,longitude(j)+360);
            netcdf.putVar(ncid,VarIdLatitude,latitude(j));
            if length(eval([site_names{j},'.velDepth'])) > 1
                netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.velTimeRaw{k}'])-datenum(2000,1,1))*24);
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.velDepth(k)']));
                dum = eval([site_names{j},'.velEastRaw{k}']);
                netcdf.putVar(ncid,VarIdU,dum/100);
                dum = eval([site_names{j},'.velNorthRaw{k}']);
                netcdf.putVar(ncid,VarIdV,dum/100);
                netcdf.putVar(ncid,VarIdUFlag,eval([site_names{j},'.velEastFlag{k}']));
                netcdf.putVar(ncid,VarIdVFlag,eval([site_names{j},'.velNorthFlag{k}']));
            else
                netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.velTimeRaw'])-datenum(2000,1,1))*24);
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.velDepth']));
                dum = eval([site_names{j},'.velEastRaw']);
                netcdf.putVar(ncid,VarIdU,dum/100);
                dum = eval([site_names{j},'.velNorthRaw']);
                netcdf.putVar(ncid,VarIdV,dum/100);
                netcdf.putVar(ncid,VarIdUFlag,eval([site_names{j},'.velEastFlag']));
                netcdf.putVar(ncid,VarIdVFlag,eval([site_names{j},'.velNorthFlag']));
            end
            
            % Close the file
            netcdf.sync(ncid)
            netcdf.close(ncid)
        end  
        end
    end
end

if save_processed == 'y'
cd('~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/Hourly_Processed_Files')
    for j = 1:length(site_names)
            netcdf_filename = [strcat(site_names{j},'_processed.nc')];
            cmode = netcdf.getConstant('NETCDF4');
            ncid = netcdf.create(netcdf_filename,'NETCDF4');
            LatDimID = netcdf.defDim(ncid, 'latitude', 1);
            LonDimID = netcdf.defDim(ncid, 'longitude', 1);
            DepDimID = netcdf.defDim(ncid, 'depth', length(eval([site_names{j},'.tempDepth'])));
            TimeDimID = netcdf.defDim(ncid,'time',length(eval([site_names{j},'.timeAvg']))); % changes for different files
            % ---------------------------- SET GLOBAL ATTRIBUTES ----------------------------
            VarID = netcdf.getConstant('NC_GLOBAL');
            netcdf.putAtt(ncid, VarID, 'title', ['OCNMS Mooring Site ',site_names{j},' hourly-averaged Temperature, Salinity, Pressure, Dissolved Oxygen, and Velocity, 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'summary', ['This file contains hourly-averaged hydrographic mooring data collected at OCNMS station ',site_names{j},' from 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'date_created', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'history', strcat('Created: ',datestr(now,'yyyy-mm-ddTHH:MM:SS')));
            netcdf.putAtt(ncid, VarID, 'keywords', 'OCNMS, NOAA, OSU, Washington, Makah Bay, Cape Alava, Teahwhit Head, Kalaloch, Cape Elizabeth, CTD, velocity, dissolved oxygen, pressure, salinity, temperature');
            netcdf.putAtt(ncid, VarID, 'keyword_vocabulary', 'GCMD');
            netcdf.putAtt(ncid, VarID, 'reference', 'Brandy T. Cervantes, Kathryn R. Hough, Jeannette Waddell, Melanie R. Fewings, Craig M. Risien, and John B. Mickett, 2026. 26 Years of Mooring Data from Olympic Coast National Marine Sanctuary. Submitted');
            netcdf.putAtt(ncid, VarID, 'Conventions', 'CF-1.6');
            netcdf.putAtt(ncid, VarID, 'comments', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            
            netcdf.putAtt(ncid, VarID, 'publisher_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'publisher_url', 'https://ceoas.oregonstate.edu/brandy-cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_type', 'position');
            netcdf.putAtt(ncid, VarID, 'publisher_institution', 'College of Earth, Ocean, and Atmospheric Sciences; Oregon State University');
            netcdf.putAtt(ncid, VarID, 'publisher_address', '126 SW McKenzie Avenue');
            netcdf.putAtt(ncid, VarID, 'publisher_city', 'Corvallis');
            netcdf.putAtt(ncid, VarID, 'publisher_phone', '+1-541-737-0011');
            netcdf.putAtt(ncid, VarID, 'publisher_postalcode', '97333');
            netcdf.putAtt(ncid, VarID, 'publisher_state', 'Oregon');

            netcdf.putAtt(ncid, VarID, 'contributor_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'contributor_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'contributor_role', 'processor');
            netcdf.putAtt(ncid, VarID, 'contributor_role_vocabulary', 'https://vocab.nerc.ac.uk/collection/G04/current/');

            netcdf.putAtt(ncid, VarID, 'geospatial_lat_min',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_max',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_units', 'degrees_north'); 

            netcdf.putAtt(ncid, VarID, 'geospatial_lon_min',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_max',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_units', 'degrees_east'); 

            netcdf.putAtt(ncid, VarID, 'source', 'OCNMS mooring data');
            netcdf.putAtt(ncid, VarID, 'standard_name_vocabulary', 'CF Standard Name Table v72');
            netcdf.putAtt(ncid, VarID, 'cdm_data_type', 'Station');
            netcdf.putAtt(ncid, VarID, 'featureType', 'TimeSeries');
            netcdf.putAtt(ncid, VarID, 'license', 'Creative Commons Attribution-ShareAlike 4.0 International Licence');

            netcdf.putAtt(ncid, VarID, 'acknowledgment', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            netcdf.putAtt(ncid, VarID, 'id', 'OCNMS_Mooring');
            netcdf.putAtt(ncid, VarID, 'naming_authority', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'comment', 'NA');
            netcdf.putAtt(ncid, VarID, 'institution', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'project', 'OCNMS Oceanographic Mooring Data Program');
            netcdf.putAtt(ncid, VarID, 'processing_level', 'Level 3');
            netcdf.putAtt(ncid, VarID, 'geospatial_bounds', ['POLYGON(',num2str(longitude(j)+360),' ',num2str(longitude(j)+360),' ',num2str(latitude(j)),' ',num2str(latitude(j)),')']);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_min', 0);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_max', str2num(site_names{j}(3:end)));
            netcdf.putAtt(ncid, VarID, 'time_coverage_start', '2000-01-01T01:00:00');  
            netcdf.putAtt(ncid, VarID, 'time_coverage_end', '2026-01-01T00:00:00');    
            netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.time(end)']) - eval([site_names{j},'.time(1)']))*24),' hours']); 
            netcdf.putAtt(ncid, VarID, 'time_coverage_resolution', 'hourly');       % changes for different files
            netcdf.putAtt(ncid, VarID, 'keywords_vocabulary', 'GCMD Science Keywords');
            netcdf.putAtt(ncid, VarID, 'date_modified', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'date_issued', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_units', 'meter');
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_positive', 'down');
            
            % ---------------------------- DEFINE VARIABLES ----------------------------
            VarIdLatitude = netcdf.defVar(ncid, 'latitude' , 'NC_FLOAT', LatDimID);
            netcdf.putAtt(ncid, VarIdLatitude, 'units', 'degrees_north');
            netcdf.putAtt(ncid, VarIdLatitude, 'long_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'standard_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'axis', 'Y');

            VarIdLongitude = netcdf.defVar(ncid, 'longitude' , 'NC_FLOAT', LonDimID);
            netcdf.putAtt(ncid, VarIdLongitude, 'units', 'degrees_east');
            netcdf.putAtt(ncid, VarIdLongitude, 'long_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'standard_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'axis', 'X');

            VarIdDepth = netcdf.defVar(ncid, 'depth' , 'NC_FLOAT', DepDimID);
            netcdf.putAtt(ncid, VarIdDepth, 'units', 'm');
            netcdf.putAtt(ncid, VarIdDepth, 'long_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'standard_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'positive', 'down');
            netcdf.putAtt(ncid, VarIdDepth, 'axis', 'Z');

            VarIdTime = netcdf.defVar(ncid, 'time' , 'double', TimeDimID);
            netcdf.putAtt(ncid, VarIdTime, 'units', 'hours since 2000-01-01T00:00:00 UTC');
            netcdf.putAtt(ncid, VarIdTime, 'long_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'standard_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'axis', 'T');
            
            VarIdTEMP = netcdf.defVar(ncid, 'temperature', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdTEMP, 'units', 'degree_C');
            netcdf.putAtt(ncid, VarIdTEMP, 'long_name', 'sea_water_temperature');
            netcdf.putAtt(ncid, VarIdTEMP, 'standard_name', 'sea_water_temperature');
            netcdf.putAtt(ncid, VarIdTEMP, 'coordinates', 'depth time');

            VarIdTEMPFlag = netcdf.defVar(ncid, 'temperature_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdTEMPFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdTEMPFlag, 'long_name', 'sea_water_temperature_quality_flag');
            netcdf.putAtt(ncid, VarIdTEMPFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdTEMPFlag, 'coordinates', 'depth time');

            if isfield(eval(site_names{j}),'sal')
            VarIdSALT = netcdf.defVar(ncid, 'salinity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdSALT, 'units', '1');
            netcdf.putAtt(ncid, VarIdSALT, 'long_name', 'sea_water_practical_salinity');
            netcdf.putAtt(ncid, VarIdSALT, 'standard_name', 'sea_water_practical_salinity');
            netcdf.putAtt(ncid, VarIdSALT, 'coordinates', 'depth time');

            VarIdSALTFlag = netcdf.defVar(ncid, 'salinity_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdSALTFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdSALTFlag, 'long_name', 'sea_water_practical_salinity_quality_flag');
            netcdf.putAtt(ncid, VarIdSALTFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdSALTFlag, 'coordinates', 'depth time');
            end

            if isfield(eval(site_names{j}),'oxy')
            VarIdOXY = netcdf.defVar(ncid, 'oxygen', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdOXY, 'units', 'kg m-3');
            netcdf.putAtt(ncid, VarIdOXY, 'long_name', 'mass_concentration_of_oxygen_in_sea_water');
            netcdf.putAtt(ncid, VarIdOXY, 'standard_name', 'mass_concentration_of_oxygen_in_sea_water');
            netcdf.putAtt(ncid, VarIdOXY, 'coordinates', 'depth time');

            VarIdOXYFlag = netcdf.defVar(ncid, 'oxygen_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdOXYFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdOXYFlag, 'long_name', 'mass_concentration_of_oxygen_in_sea_water_quality_flag');
            netcdf.putAtt(ncid, VarIdOXYFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdOXYFlag, 'coordinates', 'depth time');
            end
            
            if isfield(eval(site_names{j}),'velNorth')
            VarIdU = netcdf.defVar(ncid, 'eastward_velocity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdU, 'units', 'm s-1');
            netcdf.putAtt(ncid, VarIdU, 'long_name', 'eastward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdU, 'standard_name', 'eastward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdU, 'coordinates', 'depth time');

            VarIdUFlag = netcdf.defVar(ncid, 'eastward_velocity_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdUFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdUFlag, 'long_name', 'eastward_sea_water_velocity_quality_flag');
            netcdf.putAtt(ncid, VarIdUFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdUFlag, 'coordinates', 'depth time');

            VarIdV = netcdf.defVar(ncid, 'northward_velocity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdV, 'units', 'm s-1');
            netcdf.putAtt(ncid, VarIdV, 'long_name', 'northward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdV, 'standard_name', 'northward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdV, 'coordinates', 'depth time');

            VarIdVFlag = netcdf.defVar(ncid, 'northward_velocity_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdVFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdVFlag, 'long_name', 'northward_sea_water_velocity_quality_flag');
            netcdf.putAtt(ncid, VarIdVFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdVFlag, 'coordinates', 'depth time');
            end
            
            if isfield(eval(site_names{j}),'pressure')
            VarIdPRES = netcdf.defVar(ncid, 'pressure', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdPRES, 'units', 'dbar');
            netcdf.putAtt(ncid, VarIdPRES, 'long_name', 'sea_water_pressure');
            netcdf.putAtt(ncid, VarIdPRES, 'standard_name', 'sea_water_pressure');
            netcdf.putAtt(ncid, VarIdPRES, 'coordinates', 'depth time');

            VarIdPRESFlag = netcdf.defVar(ncid, 'pressure_flag', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdPRESFlag, 'units', '1');
            netcdf.putAtt(ncid, VarIdPRESFlag, 'long_name', 'sea_water_pressure_quality_flag');
            netcdf.putAtt(ncid, VarIdPRESFlag, 'standard_name', 'quality_flag');
            netcdf.putAtt(ncid, VarIdPRESFlag, 'coordinates', 'depth time');
            end

            switch site_names{j}
                case{'MB042','TH042','CE042'} 
            VarIddTdZ = netcdf.defVar(ncid, 'blowdown_criterion', 'float', TimeDimID);
            netcdf.putAtt(ncid, VarIddTdZ, 'units', 'degree_C');
            netcdf.putAtt(ncid, VarIddTdZ, 'long_name', 'change_in_sea_water_temperature_caused_by_mooring_blowdown');
            netcdf.putAtt(ncid, VarIddTdZ, 'standard_name', 'blowdown_criterion');
            netcdf.putAtt(ncid, VarIddTdZ, 'coordinates', 'time');

            VarIdda = netcdf.defVar(ncid, 'blowdown_altitude_change', 'float', TimeDimID);
            netcdf.putAtt(ncid, VarIdda, 'units', 'm');
            netcdf.putAtt(ncid, VarIdda, 'long_name', 'change_in_instrument_altitude_caused_by_mooring_blowdown');
            netcdf.putAtt(ncid, VarIdda, 'standard_name', 'blowdown_altitude_change');
            netcdf.putAtt(ncid, VarIdda, 'coordinates', 'time');
            end
            netcdf.endDef(ncid)  % Leave define mode

            % ---------------------------- STORE THE DATA ----------------------------
                netcdf.putVar(ncid,VarIdLongitude,longitude(j)+360);
                netcdf.putVar(ncid,VarIdLatitude,latitude(j));
                netcdf.putVar(ncid,VarIdTime,(eval([site_names{j},'.timeAvg'])-datenum(2000,1,1))*24);
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.tempDepth']));
                netcdf.putVar(ncid,VarIdTEMP,eval([site_names{j},'.tempAvg']));
                netcdf.putVar(ncid,VarIdTEMPFlag,eval([site_names{j},'.tempFlagAvg']));
                if isfield(eval(site_names{j}),'sal')
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.salDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.salAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdSALT,dum);
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.salFlagAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdSALTFlag,dum);
                end
                if isfield(eval(site_names{j}),'oxy')
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.oxyDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.oxyAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdOXY,dum/1000);
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.oxyFlagAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdOXYFlag,dum);
                end
                if isfield(eval(site_names{j}),'velNorth')
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.velDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.velEastAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdU,dum/100);
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.velNorthAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdV,dum/100);
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.velEastFlagAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdUFlag,dum);
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.velNorthFlagAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdVFlag,dum);
                end
                if isfield(eval(site_names{j}),'pressure')
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.pressureDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.pressureAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdPRES,dum);
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),length(eval([site_names{j},'.timeAvg'])));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.pressureFlagAvg(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdPRESFlag,dum);
                end
            
            switch site_names{j}
                case{'MB042','TH042','CE042'} 
                    % Flip the sign of these criteria because of the way z
                    % and change in altitude are defined
                    dum = NaN(length(eval([site_names{j},'.timeAvg'])),1);
                    dum = eval([site_names{j},'.deltaT_deltaZ']);
                    netcdf.putVar(ncid,VarIddTdZ,dum);

                    dum = NaN(length(eval([site_names{j},'.timeAvg'])),1);
                    dum = eval([site_names{j},'.deltaA']);
                    netcdf.putVar(ncid,VarIdda,dum);
            end
            % Close the file
            netcdf.sync(ncid)
            netcdf.close(ncid)
    end
end

if save_record_means == 'y'
cd('~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/Record_Means')
    for j = 1:length(site_names)
            netcdf_filename = strcat(site_names{j},'_record_means.nc');
            cmode = netcdf.getConstant('NETCDF4');
            ncid = netcdf.create(netcdf_filename,'NETCDF4');
            LatDimID = netcdf.defDim(ncid, 'latitude', 1);
            LonDimID = netcdf.defDim(ncid, 'longitude', 1);
            DepDimID = netcdf.defDim(ncid, 'depth', length(eval([site_names{j},'.tempDepth'])));
            TimeDimID = netcdf.defDim(ncid,'time',365);
            MeanDimID = netcdf.defDim(ncid,'record_mean_bounds',2);
            % ---------------------------- SET GLOBAL ATTRIBUTES ----------------------------
            VarID = netcdf.getConstant('NC_GLOBAL');
            netcdf.putAtt(ncid, VarID, 'title', ['OCNMS Mooring Site ',site_names{j},' Temperature, Salinity, Pressure, Dissolved Oxygen, and Velocity Record Means, 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'summary', ['This file contains record means derived from hydrographic mooring data collected at OCNMS station ',site_names{j},' from 2000-2025']);
            netcdf.putAtt(ncid, VarID, 'date_created', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'history', strcat('Created: ',datestr(now,'yyyy-mm-ddTHH:MM:SS')));
            netcdf.putAtt(ncid, VarID, 'keywords', 'OCNMS, NOAA, OSU, Washington, Makah Bay, Cape Alava, Teahwhit Head, Kalaloch, Cape Elizabeth, CTD, velocity, dissolved oxygen, pressure, salinity, temperature, climatology');
            netcdf.putAtt(ncid, VarID, 'keyword_vocabulary', 'GCMD');
            netcdf.putAtt(ncid, VarID, 'reference', 'Brandy T. Cervantes, Kathryn R. Hough, Jeannette Waddell, Melanie R. Fewings, Craig M. Risien, and John B. Mickett, 2026. 26 Years of Mooring Data from Olympic Coast National Marine Sanctuary. Submitted');
            netcdf.putAtt(ncid, VarID, 'Conventions', 'CF-1.6');
            netcdf.putAtt(ncid, VarID, 'comments', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            
            netcdf.putAtt(ncid, VarID, 'publisher_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'publisher_url', 'https://ceoas.oregonstate.edu/brandy-cervantes');
            netcdf.putAtt(ncid, VarID, 'publisher_type', 'position');
            netcdf.putAtt(ncid, VarID, 'publisher_institution', 'College of Earth, Ocean, and Atmospheric Sciences; Oregon State University');
            netcdf.putAtt(ncid, VarID, 'publisher_address', '126 SW McKenzie Avenue');
            netcdf.putAtt(ncid, VarID, 'publisher_city', 'Corvallis');
            netcdf.putAtt(ncid, VarID, 'publisher_phone', '+1-541-737-0011');
            netcdf.putAtt(ncid, VarID, 'publisher_postalcode', '97333');
            netcdf.putAtt(ncid, VarID, 'publisher_state', 'Oregon');

            netcdf.putAtt(ncid, VarID, 'contributor_name', 'Brandy Cervantes');
            netcdf.putAtt(ncid, VarID, 'contributor_email', 'brandy.cervantes@oregonstate.edu');
            netcdf.putAtt(ncid, VarID, 'contributor_role', 'processor');
            netcdf.putAtt(ncid, VarID, 'contributor_role_vocabulary', 'https://vocab.nerc.ac.uk/collection/G04/current/');

            netcdf.putAtt(ncid, VarID, 'geospatial_lat_min',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_max',latitude(j)); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lat_units', 'degrees_north'); 

            netcdf.putAtt(ncid, VarID, 'geospatial_lon_min',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_max',longitude(j)+360); 
            netcdf.putAtt(ncid, VarID, 'geospatial_lon_units', 'degrees_east'); 

            netcdf.putAtt(ncid, VarID, 'source', 'OCNMS mooring data');
            netcdf.putAtt(ncid, VarID, 'standard_name_vocabulary', 'CF Standard Name Table v72');
            netcdf.putAtt(ncid, VarID, 'cdm_data_type', 'Station');
            netcdf.putAtt(ncid, VarID, 'featureType', 'TimeSeries');
            netcdf.putAtt(ncid, VarID, 'license', 'Creative Commons Attribution-ShareAlike 4.0 International Licence');

            netcdf.putAtt(ncid, VarID, 'acknowledgment', 'Data collected by Olympic Coast National Marine Sanctuary and combined at Oregon State University with funding from NOAA.');
            netcdf.putAtt(ncid, VarID, 'id', 'OCNMS_Mooring');
            netcdf.putAtt(ncid, VarID, 'naming_authority', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'comment', 'NA');
            netcdf.putAtt(ncid, VarID, 'institution', 'OCNMS');
            netcdf.putAtt(ncid, VarID, 'project', 'OCNMS Oceanographic Mooring Data Program');
            netcdf.putAtt(ncid, VarID, 'processing_level', 'Level 4');
            netcdf.putAtt(ncid, VarID, 'geospatial_bounds', ['POLYGON(',num2str(longitude(j)+360),' ',num2str(longitude(j)+360),' ',num2str(latitude(j)),' ',num2str(latitude(j)),')']);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_min', 0);
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_max', str2num(site_names{j}(3:end)));
            netcdf.putAtt(ncid, VarID, 'time_coverage_start', '2000-01-01T01:00:00');  
            netcdf.putAtt(ncid, VarID, 'time_coverage_end', '202601-01T00:00:00');    
            netcdf.putAtt(ncid, VarID, 'time_coverage_duration', [num2str((eval([site_names{j},'.time(end)']) - eval([site_names{j},'.time(1)']))),' days']); 
            netcdf.putAtt(ncid, VarID, 'time_coverage_resolution', 'daily');       % changes for different files
            netcdf.putAtt(ncid, VarID, 'keywords_vocabulary', 'GCMD Science Keywords');
            netcdf.putAtt(ncid, VarID, 'date_modified', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'date_issued', datestr(now,'yyyy-mm-ddTHH:MM:SS'));
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_units', 'meter');
            netcdf.putAtt(ncid, VarID, 'geospatial_vertical_positive', 'down');
            
            % ---------------------------- DEFINE VARIABLES ----------------------------
            VarIdLatitude = netcdf.defVar(ncid, 'latitude' , 'NC_FLOAT', LatDimID);
            netcdf.putAtt(ncid, VarIdLatitude, 'units', 'degrees_north');
            netcdf.putAtt(ncid, VarIdLatitude, 'long_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'standard_name', 'latitude');
            netcdf.putAtt(ncid, VarIdLatitude, 'axis', 'Y');

            VarIdLongitude = netcdf.defVar(ncid, 'longitude' , 'NC_FLOAT', LonDimID);
            netcdf.putAtt(ncid, VarIdLongitude, 'units', 'degrees_east');
            netcdf.putAtt(ncid, VarIdLongitude, 'long_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'standard_name', 'longitude');
            netcdf.putAtt(ncid, VarIdLongitude, 'axis', 'X');

            VarIdDepth = netcdf.defVar(ncid, 'depth' , 'NC_FLOAT', DepDimID);
            netcdf.putAtt(ncid, VarIdDepth, 'units', 'm');
            netcdf.putAtt(ncid, VarIdDepth, 'long_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'standard_name', 'depth');
            netcdf.putAtt(ncid, VarIdDepth, 'positive', 'down');
            netcdf.putAtt(ncid, VarIdDepth, 'axis', 'Z');

            VarIdTime = netcdf.defVar(ncid, 'time' , 'double', TimeDimID);
            netcdf.putAtt(ncid, VarIdTime, 'units', 'days since 2000-01-01T00:00:00');
            netcdf.putAtt(ncid, VarIdTime, 'long_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'standard_name', 'time');
            netcdf.putAtt(ncid, VarIdTime, 'record mean', 'record mean bounds');
            netcdf.putAtt(ncid, VarIdTime, 'mean_period', '2000/01/01 - 2025/12/31');
            netcdf.putAtt(ncid, VarIdTime, 'axis', 'T');
            
            VarIdMean = netcdf.defVar(ncid, 'record_mean_bounds' , 'double', [TimeDimID MeanDimID]);
            netcdf.putAtt(ncid, VarIdMean, 'long_name', 'Record Mean Time Boundaries');
            netcdf.putAtt(ncid, VarIdMean, 'units', 'days since 2000-01-01T00:00:00');

            VarIdTEMP = netcdf.defVar(ncid, 'temperature', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdTEMP, 'units', 'degree_C');
            netcdf.putAtt(ncid, VarIdTEMP, 'long_name', 'sea_water_temperature_record_mean');
            netcdf.putAtt(ncid, VarIdTEMP, 'standard_name', 'sea_water_temperature');
            netcdf.putAtt(ncid, VarIdTEMP, 'coordinates', 'depth time');

            if isfield(eval(site_names{j}),'sal')
            VarIdSALT = netcdf.defVar(ncid, 'salinity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdSALT, 'units', '1');
            netcdf.putAtt(ncid, VarIdSALT, 'long_name', 'sea_water_practical_salinity_record_mean');
            netcdf.putAtt(ncid, VarIdSALT, 'standard_name', 'sea_water_practical_salinity');
            netcdf.putAtt(ncid, VarIdSALT, 'coordinates', 'depth time');
            end

            if isfield(eval(site_names{j}),'oxy')
            VarIdOXY = netcdf.defVar(ncid, 'oxygen', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdOXY, 'units', 'kg m-3');
            netcdf.putAtt(ncid, VarIdOXY, 'long_name', 'mass_concentration_of_oxygen_in_sea_water_record_mean');
            netcdf.putAtt(ncid, VarIdOXY, 'standard_name', 'mass_concentration_of_oxygen_in_sea_water');
            netcdf.putAtt(ncid, VarIdOXY, 'coordinates', 'depth time');
            end
            
            if isfield(eval(site_names{j}),'velNorth')
            VarIdU = netcdf.defVar(ncid, 'eastward_velocity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdU, 'units', 'm s-1');
            netcdf.putAtt(ncid, VarIdU, 'long_name', 'eastward_sea_water_velocity_record_mean');
            netcdf.putAtt(ncid, VarIdU, 'standard_name', 'eastward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdU, 'coordinates', 'depth time');

            VarIdV = netcdf.defVar(ncid, 'northward_velocity', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdV, 'units', 'm s-1');
            netcdf.putAtt(ncid, VarIdV, 'long_name', 'northward_sea_water_velocity_record_mean');
            netcdf.putAtt(ncid, VarIdV, 'standard_name', 'northward_sea_water_velocity');
            netcdf.putAtt(ncid, VarIdV, 'coordinates', 'depth time');
            end
            
            if isfield(eval(site_names{j}),'pressure')
            VarIdPRES = netcdf.defVar(ncid, 'pressure', 'float', [DepDimID TimeDimID]);
            netcdf.putAtt(ncid, VarIdPRES, 'units', 'dbar');
            netcdf.putAtt(ncid, VarIdPRES, 'long_name', 'sea_water_pressure_record_mean');
            netcdf.putAtt(ncid, VarIdPRES, 'standard_name', 'sea_water_pressure');
            netcdf.putAtt(ncid, VarIdPRES, 'coordinates', 'depth time');
            end

            netcdf.endDef(ncid)  % Leave define mode ... important.

            % ---------------------------- STORE THE DATA ----------------------------
            netcdf.putVar(ncid,VarIdLongitude,longitude(j)+360);
            netcdf.putVar(ncid,VarIdLatitude,latitude(j));
            climTime = [datenum(2000,1,1,12,0,0):1:datenum(2000,2,28,12,0,0) ...
                datenum(2000,3,1,12,0,0):1:datenum(2000,12,31,12,0,0)]-datenum(2000,1,1);
            climTime1 = [datenum(2000,1,1,12,0,0):1:datenum(2000,2,28,12,0,0) ...
                datenum(2000,3,1,12,0,0):1:datenum(2000,12,31,12,0,0)]-1/2-datenum(2000,1,1);
            climTime2 = [datenum(2025,1,2):1:datenum(2025,2,28,0,0,0) ...
                datenum(2025,3,1,0,0,0):1:datenum(2025,12,31,24,0,0)]-datenum(2000,1,1);
                netcdf.putVar(ncid,VarIdTime,climTime);
                netcdf.putVar(ncid,VarIdMean,cat(1,climTime1,climTime2));
                netcdf.putVar(ncid,VarIdDepth,eval([site_names{j},'.tempDepth']));
                netcdf.putVar(ncid,VarIdTEMP,eval([site_names{j},'.tempClim']));
                if isfield(eval(site_names{j}),'sal')
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),365);
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.salDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.salClim(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdSALT,dum);
                end
                if isfield(eval(site_names{j}),'oxy')
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),365);
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.oxyDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.oxyClim(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdOXY,dum/1000);
                end
                if isfield(eval(site_names{j}),'velNorth')
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),365);
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.velDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.velEastClim(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdU,dum/100);
                    dum = NaN(length(eval([site_names{j},'.tempDepth'])),365);
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.velDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.velNorthClim(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdV,dum/100);
                end
            
                if isfield(eval(site_names{j}),'pressure')
                    dum = NaN(length(eval([site_names{j},'.pressureDepth'])),365);
                    [~,ind] = intersect(eval([site_names{j},'.tempDepth']),eval([site_names{j},'.pressureDepth']));
                    for i = 1:length(ind)
                        dum(ind(i),:) = eval([site_names{j},'.pressureClim(i,:)']);
                    end
                    netcdf.putVar(ncid,VarIdPRES,dum);
                end

            % Close the file
            netcdf.sync(ncid)
            netcdf.close(ncid)
    end
end

if save_csv == 'y'
    for j = 1:length(site_names)
        time = []; depth = []; temp = []; 
        eval(['outfile = ''~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/CSV_Files/',site_names{j},'_temperature.csv'''])
        for k = 1:length(eval([site_names{j},'.tempDepth']))
            good = find(eval([site_names{j},'.tempFlagAvg(k,:)']) == 1 | eval([site_names{j},'.tempFlagAvg(k,:)']) == 9 & ~isnan(eval([site_names{j},'.tempAvg(k,:)'])));
            eval(['time = [time ',site_names{j},'.timeAvg(good)];'])
            utcTime = datetime(time, 'TimeZone', 'UTC','ConvertFrom','datenum');
            pdtTime = datetime(utcTime, 'TimeZone', 'America/Los_Angeles');
            eval(['depth = [depth repmat(',site_names{j},'.tempDepth(k),1,length(good))];'])
            eval(['temp = [temp ',site_names{j},'.tempAvg(k,good)];'])
        end
        T = table(datestr(pdtTime,'yyyy-mm-dd'),datestr(pdtTime,'HH:MM:SS'),depth',temp','VariableNames', {'Day','Time (PDT)','Depth (m)','Temperature (degrees C)'});
        writetable(T,outfile)
        if isfield(eval(site_names{j}),'sal')
        time = []; depth = []; sal = []; 
        eval(['outfile = ''~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/CSV_Files/',site_names{j},'_salinity.csv'''])
        for k = 1:length(eval([site_names{j},'.salDepth']))
            good = find(eval([site_names{j},'.salFlagAvg(k,:)']) == 1 | eval([site_names{j},'.salFlagAvg(k,:)']) == 9 & ~isnan(eval([site_names{j},'.salAvg(k,:)'])));
            eval(['time = [time ',site_names{j},'.timeAvg(good)];'])
            utcTime = datetime(time, 'TimeZone', 'UTC','ConvertFrom','datenum');
            pdtTime = datetime(utcTime, 'TimeZone', 'America/Los_Angeles');
            eval(['depth = [depth repmat(',site_names{j},'.salDepth(k),1,length(good))];'])
            eval(['sal = [sal ',site_names{j},'.salAvg(k,good)];'])
        end
        T = table(datestr(pdtTime,'yyyy-mm-dd'),datestr(pdtTime,'HH:MM:SS'),depth',sal','VariableNames', {'Day','Time (PDT)','Depth (m)','Salinity (psu)'});
        writetable(T,outfile)
        end
        if isfield(eval(site_names{j}),'pressure')
        time = []; depth = []; pressure = []; 
        eval(['outfile = ''~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/CSV_Files/',site_names{j},'_pressure.csv'''])
        for k = 1:length(eval([site_names{j},'.pressureDepth']))
            good = find(eval([site_names{j},'.pressureFlagAvg(k,:)']) == 1 | eval([site_names{j},'.pressureFlagAvg(k,:)']) == 9 & ~isnan(eval([site_names{j},'.pressureAvg(k,:)'])));
            eval(['time = [time ',site_names{j},'.timeAvg(good)];'])
            utcTime = datetime(time, 'TimeZone', 'UTC','ConvertFrom','datenum');
            pdtTime = datetime(utcTime, 'TimeZone', 'America/Los_Angeles');
            eval(['depth = [depth repmat(',site_names{j},'.pressureDepth(k),1,length(good))];'])
            eval(['pressure = [pressure ',site_names{j},'.pressureAvg(k,good)];'])
        end
        T = table(datestr(pdtTime,'yyyy-mm-dd'),datestr(pdtTime,'HH:MM:SS'),depth',pressure','VariableNames', {'Day','Time (PDT)','Depth (m)','Pressure (dbar)'});
        writetable(T,outfile)
        end
        if isfield(eval(site_names{j}),'oxy')
        eval(['outfile = ''~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/CSV_Files/',site_names{j},'_oxygen.csv'''])
        good = find(eval([site_names{j},'.oxyFlagAvg']) == 1 | eval([site_names{j},'.oxyFlagAvg']) == 9 & ~isnan(eval([site_names{j},'.oxyAvg'])));
        eval(['time = ',site_names{j},'.timeAvg(good);'])
        utcTime = datetime(time, 'TimeZone', 'UTC','ConvertFrom','datenum');
        pdtTime = datetime(utcTime, 'TimeZone', 'America/Los_Angeles');
        eval(['depth = repmat(',site_names{j},'.oxyDepth,1,length(good));'])
        eval(['oxy = ',site_names{j},'.oxyAvg(good)/1000;'])
        T = table(datestr(pdtTime,'yyyy-mm-dd'),datestr(pdtTime,'HH:MM:SS'),depth',oxy','VariableNames', {'Day','Time (PDT)','Depth (m)','Dissolved Oxygen (kg m-3)'});
        writetable(T,outfile)
        end
        if isfield(eval(site_names{j}),'velNorth')
        time = []; depth = []; velNorth = [];  velEast = [];
        eval(['outfile = ''~/Desktop/OCNMS/Raw_Data/FINAL_NETCDF_FILES/CSV_Files/',site_names{j},'_velocity.csv'''])
        for k = 1:length(eval([site_names{j},'.velDepth']))
            good = find(eval([site_names{j},'.velNorthFlagAvg(k,:)']) == 1 | eval([site_names{j},'.velNorthFlagAvg(k,:)']) == 9 & ~isnan(eval([site_names{j},'.velNorthAvg(k,:)'])));
            eval(['time = [time ',site_names{j},'.timeAvg(good)];'])
            utcTime = datetime(time, 'TimeZone', 'UTC','ConvertFrom','datenum');
            pdtTime = datetime(utcTime, 'TimeZone', 'America/Los_Angeles');
            eval(['depth = [depth repmat(',site_names{j},'.velDepth(k),1,length(good))];'])
            eval(['velNorth = [velNorth ',site_names{j},'.velNorthAvg(k,good)/100];'])
            eval(['velEast = [velEast ',site_names{j},'.velEastAvg(k,good)/100];'])
        end
        T = table(datestr(pdtTime,'yyyy-mm-dd'),datestr(pdtTime,'HH:MM:SS'),depth',velNorth',velEast','VariableNames', {'Day','Time (PDT)','Depth (m)','Northward Velocity (m/s)','Eastward Velocity (m/s)'});
        writetable(T,outfile)
        end
    end
end
