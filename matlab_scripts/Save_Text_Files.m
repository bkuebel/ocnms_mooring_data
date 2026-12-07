% Save .txt files for Joe Schumacker - oxy data in local time

load('~/Desktop/OCNMS/Raw_Data/OCNMS_Moorings_Fully_Processed_Structures_2000_2024.mat')

for i = 1:length(site_names)
    if isfield(eval([site_names{i}]),'oxy')
        eval(['time = ',site_names{i},'.time;'])
        eval(['oxy = ',site_names{i},'.oxy;']); oxy = round(oxy,8);
        eval(['sal = ',site_names{i},'.sal(end,:);']); sal = round(sal,8);
        eval(['temp = ',site_names{i},'.temp(end,:);']); temp = round(temp,8);

% Adjust time stamp from GMT to PDT
time = time - 7/24; time = time';

good = find(~isnan(oxy)); 

        if max(time(good)) > datenum(2024,1,1)

T = table(datestr(time(good),'yyyy-mm-dd'),datestr(time(good),'HH:MM:SS'),oxy(good)',temp(good)',sal(good)','VariableNames', {'Day','Time (PDT)','Oxygen (mg/l)','Temperature (degrees C)','Salinity (psu)'});
eval(['outfile = ''~/Desktop/OCNMS/OCNMS_Moorings/QuinaultTribeData/',site_names{i},'_2000_2024.txt'''])
writetable(T,outfile)

        end
    end
end
