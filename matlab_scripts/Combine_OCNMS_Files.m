% Combine_OCNMS_Files 
% This code compares the intermediate and processed OCNMS mooring data and 
% saves as .mat files for each instrument type 
% (OCNMS_L0_L1_T.mat, T2, CT, CTO, CTP, CTPO, CM) 
% Several years and/or instruments need to be handled individually because of
% different intermediate file formats and duplicates of deployments. 

% Created by Brandy Cervantes
 
clear; close all
years = 2000:2025; 
raw_path = '~/Desktop/OCNMS/Raw_Data/';
L1_path = '~/Desktop/OCNMS/OCNMS_Moorings/';
site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065'; 'CA100'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};
type_to_save = 'CM';  % T,T2,CT,CTO,CTP,CTPO,CM
plot_test = 'n';

if matches(type_to_save,'CM')
ind = find(contains(site_names,'042') | contains(site_names,'KL027'));
for i = 1:length(ind)
    if (contains(site_names{ind(i)},'MB042') | contains(site_names{ind(i)},'TH042') | contains(site_names{ind(i)},'CE042'))
        alt = {'001';'038'};
    else
        alt = {'038'};
    end
    for j = 1:length(alt)
        eval(['VT_L0_',site_names{ind(i)},'_',alt{j},' = [];'])
        eval(['VT_L1_',site_names{ind(i)},'_',alt{j},' = [];'])
    end
end
    
elseif matches(type_to_save,'CT')
ind = find(contains(site_names,'042') | contains(site_names,'KL015') | ...
      contains(site_names,'CE015') | contains(site_names,'TH031') | ...
      contains(site_names,'KL027'));
for i = 1:length(ind)
    if contains(site_names{ind(i)},'042') | contains(site_names{ind(i)},'031')
        alt = {'001';'038'};
    elseif matches(site_names{ind(i)},'CE015')
        alt = {'011'};
    elseif matches(site_names{ind(i)},'KL015')
        alt = {'001';'011'};
    elseif matches(site_names{ind(i)},'KL027')
        alt = {'001';'023'};
    end
    for j = 1:length(alt)
        eval(['CT_L0_',site_names{ind(i)},'_',alt{j},' = [];'])
        eval(['CT_L1_',site_names{ind(i)},'_',alt{j},' = [];'])
    end
end

elseif matches(type_to_save,'CTO')
ind = find(contains(site_names,'CE015'));
for i = 1:length(ind)
     eval(['CTO_L0_',site_names{ind(i)},' = [];'])
     eval(['CTO_L1_',site_names{ind(i)},' = [];'])
end

elseif matches(type_to_save,'CTP')
ind = find(contains(site_names,'CE042') | contains(site_names,'TH015') | ...
    contains(site_names,'TH042'));
for i = 1:length(ind)
     eval(['CTP_L0_',site_names{ind(i)},' = [];'])
     eval(['CTP_L1_',site_names{ind(i)},' = [];'])
end

elseif matches(type_to_save,'CTPO')
ind = find(contains(site_names,'042') | contains(site_names,'KL') | ...
    contains(site_names,'CA065') | contains(site_names,'CA015') | ...
    contains(site_names,'CE065') | contains(site_names,'CE015') | ...
    contains(site_names,'TH015') | contains(site_names,'TH065') | ...
    contains(site_names,'CA100') | contains(site_names,'MB015'));
for i = 1:length(ind)
     eval(['CTPO_L0_',site_names{ind(i)},' = [];'])
     eval(['CTPO_L1_',site_names{ind(i)},' = [];'])
end

elseif matches(type_to_save,'T')        
% Initialize T variable names as instrument names 
ind = find(contains(site_names,'015')); alt = ['001';'005';'010';'015'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_L0_',site_names{ind(i)},'_',alt(j,:),' = [];'])
        eval(['T_L1_',site_names{ind(i)},'_',alt(j,:),' = [];'])
    end
end
ind = find(contains(site_names,'042')); alt = ['001';'010';'020';'030';'035';'042'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_L0_',site_names{ind(i)},'_',alt(j,:),' = [];'])
        eval(['T_L1_',site_names{ind(i)},'_',alt(j,:),' = [];'])
    end
end
ind = find(contains(site_names,'027')); alt = ['001';'010';'015';'020';'027'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_L0_',site_names{ind(i)},'_',alt(j,:),' = [];'])
        eval(['T_L1_',site_names{ind(i)},'_',alt(j,:),' = [];'])
    end
end
ind = find(contains(site_names,'050')); alt = ['001';'010';'020';'030';'040';'050'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_L0_',site_names{ind(i)},'_',alt(j,:),' = [];'])
        eval(['T_L1_',site_names{ind(i)},'_',alt(j,:),' = [];'])
    end
end
ind = find(contains(site_names,'065')); alt = ['001';'010';'020';'030';'040';'050';'060';'065'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_L0_',site_names{ind(i)},'_',alt(j,:),' = [];'])
        eval(['T_L1_',site_names{ind(i)},'_',alt(j,:),' = [];'])
    end
end
ind = find(contains(site_names,'100')); alt = ['001';'010';'020';'030';'040';'050';'060';'070';'080';'090';'100'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_L0_',site_names{ind(i)},'_',alt(j,:),' = [];'])
        eval(['T_L1_',site_names{ind(i)},'_',alt(j,:),' = [];'])
    end
end
clear ind alt i j 

elseif matches(type_to_save,'T2')        
% Initialize T2 variable names as instrument names 
ind = find(contains(site_names,'015') & ~contains(site_names,'CE'));
for i = 1:length(ind)
        eval(['T2_L0_',site_names{ind(i)},' = [];'])
        eval(['T2_L1_',site_names{ind(i)},' = [];'])
end
end

% Load file type, match up raw and processed files and save as
% two structures in a combined file with all deployments

if matches(type_to_save,'CM')
for i = 1:length(years)

    % CM/VT files
    file = [L1_path,num2str(years(i)),'.mat'];load(file)
    C = who('-file',file); clear T_* FN* FTN* CT* T39* F_*  
    yearpath = [raw_path,num2str(years(i)),'/'];
    filepath = [yearpath,'CM_*'];
    files_st = dir(filepath); 
    if ~isempty(files_st)
    files = cell(1,length(files_st));
    for j = 1:length(files_st)
        files{j} = files_st(j).name;
    end   
    for j = 1:length(site_names)
    if years(i) >= 2025 & (contains(site_names{j},'MB042') | contains(site_names{j},'TH042') | contains(site_names{j},'CE042'))
        altu = '001';
    else
        altu = '038';
    end
        ind_raw = find(contains(files,site_names{j}));
        ind_L1 = find(contains(C,'VT_') & contains(C,site_names{j}));
        if ~isempty(ind_raw)
        data = [];
        data_L1 = [];
            for k = 1:length(ind_raw)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.AVN;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.AVE;']);
                if eval(['isfield(',char(C(ind_L1(k))),'.data,''ASPD'')'])
                    eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.ASPD;']);
                else
                    eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.AVSPD;']);
                end
                eval(['tt4_L1 = ',char(C(ind_L1(k))),'.data.AVDIR;']);
                eval(['tt5_L1 = ',char(C(ind_L1(k))),'.data.VN;']);
                eval(['tt6_L1 = ',char(C(ind_L1(k))),'.data.VE;']);
                if eval(['isfield(',char(C(ind_L1(k))),'.data,''ATLT'')'])
                    eval(['tt7_L1 = ',char(C(ind_L1(k))),'.data.ATLT;']);
                else
                    tt7_L1 = NaN(length(tt6_L1),1);
                end
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                file = files{ind_raw(k)}; fid = fopen([yearpath,file],'r');
                while 1
                    hdr = fgetl(fid);
                    if contains(hdr,'AVN'), break, end
                end
                if endsWith(file,'.Dat')
                    HH = strsplit(hdr); HH = HH(~cellfun('isempty',HH));
                    datadum = textscan(fid,'%f%f%f%f%f%s%f%f%f%f%f%f%f%f%f%f%f%f%f','Delimiter',',');
                    ind = find(isnan(datadum{1}));
                    for cols = 1:length(datadum)
                        datadum{cols}(ind) = [];
                    end
                    dum = char(datadum{6});
                    t = datenum(str2num(dum(:,16:19)),str2num(dum(:,10:11)),str2num(dum(:,13:14)),...
                    str2num(dum(:,1:2)),str2num(dum(:,4:5)),str2num(dum(:,7:8)));
                elseif endsWith(file,'.dat') & years(i) == 2013
                    HH = strsplit(hdr,{',',', '}); HH = HH(~cellfun('isempty',HH));
                    HH = cellfun(@(s) strrep(s, ' ', ''), HH, 'UniformOutput', false);
                    datadum = textscan(fid,'%f%f%f%f%f%s%s%f%f%f%f%f%f%f%f','Delimiter',',');
                    dum1 = char(datadum{6}); dum2 = char(datadum{7});
                    t = datenum(str2num(dum2(:,7:10)),str2num(dum2(:,1:2)),str2num(dum2(:,4:5)),...
                    str2num(dum1(:,1:2)),str2num(dum1(:,4:5)),str2num(dum1(:,7:8)));
                elseif endsWith(file,'.dat') & years(i) == 2014
                    HH = strsplit(hdr); HH = HH(~cellfun('isempty',HH));
                    datadum = textscan(fid,'%f%f%f%f%f%f%s%s%f%f%f%f%f%f%f%f%f%f','Delimiter',',');
                    dum1 = char(datadum{7}); dum2 = char(datadum{8});
                    t = datenum(str2num(dum2(:,7:10)),str2num(dum2(:,1:2)),str2num(dum2(:,4:5)),...
                    str2num(dum1(:,1:2)),str2num(dum1(:,4:5)),str2num(dum1(:,7:8)));
                elseif contains(site_names{j},'MB042') & k == 2 & years(i) == 2017
                    HH = strsplit(hdr); HH = HH(~cellfun('isempty',HH));
                    datadum = textscan(fid,'%f%f%f%f%f%s%s%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f%f','Delimiter',',');
                    dum1 = char(datadum{6}); dum2 = char(datadum{7});
                    t = datenum(str2num(dum2(:,7:10)),str2num(dum2(:,1:2)),str2num(dum2(:,4:5)),...
                    str2num(dum1(:,1:2)),str2num(dum1(:,4:5)),str2num(dum1(:,7:8)));
                else
                    HH = strsplit(hdr); HH = HH(~cellfun('isempty',HH));
                    datadum = textscan(fid,'%f%f%f%f%f%s%s%f%f%f%f%f%f%f%f%f%f%f%f%f','Delimiter',',');
                    dum1 = char(datadum{6}); dum2 = char(datadum{7});
                    t = datenum(str2num(dum2(:,7:10)),str2num(dum2(:,1:2)),str2num(dum2(:,4:5)),...
                    str2num(dum1(:,1:2)),str2num(dum1(:,4:5)),str2num(dum1(:,7:8)));
                end
                fclose(fid);
                if size(HH,2) > size(datadum,2)
                    i1 = find(matches(HH,'TIME')); i2 = find(matches(HH,'DATE'));
                    HH{i1} = 'TIME-DATE'; HH{i2}=[]; HH = HH(~cellfun('isempty',HH));
                end
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t(1) < datenum(2014,1,1)
                    dum = datetime(t,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t = datenum(dum);
                    clear dum
                end
                tt1 = cell2mat(datadum(:,find(matches(HH,'AVN')))); % AVN
                tt2 = cell2mat(datadum(:,find(matches(HH,'AVE')))); % AVE
                tt3 = cell2mat(datadum(:,find(matches(HH,'AVSPD') | matches(HH,'ASPD')))); % AVSPD
                tt4 = cell2mat(datadum(:,find(matches(HH,'AVDIR')))); % AVDIR
                tt5 = cell2mat(datadum(:,find(matches(HH,'VN')))); %VN
                tt6 = cell2mat(datadum(:,find(matches(HH,'VE')))); %VE
                tt7 = cell2mat(datadum(:,find(matches(HH,'ATLT')))); %VE
                if length(t_L1) < 50
                    t_L1 = [];
                    tt1_L1 = []; tt5_L1 = [];
                    tt2_L1 = []; tt6_L1 = [];
                    tt3_L1 = []; tt7_L1 = [];
                    tt4_L1 = []; 
                elseif k > 1 & k < length(ind_raw)
                    ind = find(t > t_L1(end));
                    t(ind) = []; tt1(ind) = [];
                    tt2(ind) = []; tt3(ind) = [];
                    tt4(ind) = []; tt5(ind) = [];
                    tt6(ind) = []; tt7(ind) = [];
                elseif k == length(ind_raw)
                    ind = find(t < t_L1(1));
                    t(ind) = []; tt1(ind) = [];
                    tt2(ind) = []; tt3(ind) = [];
                    tt4(ind) = []; tt5(ind) = [];
                    tt6(ind) = []; tt7(ind) = [];
                end
                clear datadum
                datadum = [t tt1 tt2 tt3 tt4 tt5 tt6 tt7];
                [~,pass] = intersect(t,t_L1);
                [~,fail] = setdiff(t,t_L1);                
                flag = ones(length(t),1);
                flag(find(isnan(tt2))) = 9;
                flag(fail) = 4;   
                bad = min(find(isnan(tt1_L1)));
                if ~isempty(bad)
                    ind = find(t >= t_L1(bad));
                    flag(ind) = 4;
                end
                data = [data; datadum flag];
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1 tt4_L1 tt5_L1 tt6_L1 tt7_L1];
                clear fid file hdr pass fail
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data(:,1),data(:,2),'b'); hold on
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    bad = find(data(:,6) == 4);
                    plot(data(bad,1),data(bad,2),'g.'); 
                    tt = ['VT VN ',site_names{j}];
                    title(tt)
                    pause
            end
        eval(['VT_L0_',site_names{j},'_',altu,' = [VT_L0_',site_names{j},'_',altu,'; data];'])
        eval(['VT_L1_',site_names{j},'_',altu,' = [VT_L1_',site_names{j},'_',altu,'; data_L1];'])
        end
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    else % is ~isempty(files_st) - if no raw file exists
    for j = 1:length(site_names)
    if years(i) >= 2025 & (contains(site_names{j},'MB042') | contains(site_names{j},'TH042') | contains(site_names{j},'CE042'))
        altu = '001';
    else
        altu = '038';
    end
        ind_L1 = find(contains(C,'VT_') & contains(C,site_names{j}));
        if ~isempty(ind_L1)
            data_L1 = [];
            for k = 1:length(ind_L1)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.AVN;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.AVE;']);
                if eval(['isfield(',char(C(ind_L1(k))),'.data,''ASPD'')'])
                    eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.ASPD;']);
                else
                    eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.AVSPD;']);
                end
                eval(['tt4_L1 = ',char(C(ind_L1(k))),'.data.AVDIR;']);
                eval(['tt5_L1 = ',char(C(ind_L1(k))),'.data.VN;']);
                eval(['tt6_L1 = ',char(C(ind_L1(k))),'.data.VE;']);
                if eval(['isfield(',char(C(ind_L1(k))),'.data,''ATLT'')'])
                    eval(['tt7_L1 = ',char(C(ind_L1(k))),'.data.ATLT;']);
                else
                    tt7_L1 = NaN(length(tt6_L1),1);
                end
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1 tt4_L1 tt5_L1 tt6_L1 tt7_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    tt = ['VT VN ',site_names{j}];
                    title(tt)
                    pause
            end
        eval(['VT_L1_',site_names{j},'_',altu,' = [VT_L1_',site_names{j},'_',altu,'; data_L1];'])
        end
        clear ind_raw ind_L1 
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    end
end
save '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_VT.mat' VT_L1* VT_L0*

elseif matches(type_to_save,'CT')
    
for i = 1:length(years)

    % CT files
    file = [L1_path,num2str(years(i)),'.mat'];load(file)
    C = who('-file',file); clear T_* CTPO* FN* FTN* VT* CTO* CTP* T39* F_*  
    yearpath = [raw_path,num2str(years(i)),'/'];
    filepath = [yearpath,'CT_*'];
    files_st = dir(filepath); 
    if ~isempty(files_st)
    files = cell(1,length(files_st));
    for j = 1:length(files_st)
        files{j} = files_st(j).name;
    end
    for j = 1:length(site_names)
        ind_raw = find(contains(files,site_names{j}));
        ind_L1 = find(contains(C,'CT_') & contains(C,site_names{j}));
        if ~isempty(ind_raw)
            alt_raw = cell(1,length(ind_raw));
            alt_L1 = cell(1,length(ind_L1));
        for k = 1:length(ind_raw)
            alt_raw(k) = extractBetween(files{ind_raw(k)},17,19);
            alt_L1(k) = extractBetween(C{ind_L1(k)},17,19);
        end
        altu = unique(alt_raw);
        for l = 1:length(altu)
            ind_alt_raw = find(matches(alt_raw, altu(l)));
            ind_alt_L1 = find(matches(alt_L1, altu(l)));
            data = [];
            data_L1 = [];
            for k = 1:length(ind_alt_raw)
                eval(['t_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.cond;']);
                eval(['tt3_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.sal;']);
                eval(['dum = getfield(',char(C(ind_L1(ind_alt_L1(k)))),'.db,''DeploymentTime'');'])
                dtime = datenum(str2double(dum(1:4)),str2double(dum(6:7)),...
                    str2double(dum(9:10)),str2double(dum(12:13)),...
                    str2double(dum(15:16)),str2double(dum(18:19)));
                eval(['dum = getfield(',char(C(ind_L1(ind_alt_L1(k)))),'.db,''RecoveryTime'');'])
                rtime = datenum(str2double(dum(1:4)),str2double(dum(6:7)),...
                    str2double(dum(9:10)),str2double(dum(12:13)),...
                    str2double(dum(15:16)),str2double(dum(18:19)));
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                
                file = files{ind_raw(ind_alt_raw(k))}; fid = fopen([yearpath,file],'r');
                colnum = [];
                while 1
                    hdr = fgetl(fid);
                    if contains(hdr,'END'), break, end
                    if contains(hdr,'span 8'); colnum = 9; end
                end
                if isempty(colnum); colnum = 7; end
                datadum = fscanf(fid,'%f',[colnum inf])';
                fclose(fid);
                dum = datadum(:,[4 1 2 5]); datadum = dum;
                t = datenum(years(i),0,0,0,0,0) + datadum(:,1);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t(1) < datenum(2014,1,1)
                    dum = datetime(t,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t = datenum(dum);
                    clear dum
                end
                if k > 1 & k < length(ind_alt_raw)
                    ind = find(t < t_L1(1));
                    t(ind) = []; datadum(ind,:) = [];
                end
                if (years(i) == 2013 & contains(site_names{j},'CA042') & k == 3)
                    ind = find(t >= data(end,1));
                    t = t(ind:end);
                    datadum = datadum(ind:end,:);
                end
                if (years(i) == 2013 & contains(site_names{j},'TH042') & k == 3)
                    ind = min(find(isnan(tt1_L1)));
                    tt1_L1(ind:end) = datadum(ind+2:end,2);
                    tt2_L1(ind:end) = datadum(ind+2:end,3);
                    tt3_L1(ind:end) = datadum(ind+2:end,4);
                    bad = find(tt3_L1 < 5);
                    tt3_L1(bad) = NaN;
                end
                if (years(i) == 2023 & contains(site_names{j},'MB042') & k == 2)
                    dum = t_L1 - 12/24;
                    t_L1 = dum;
                end
                dumt = datetime(t,'ConvertFrom','datenum');
                [~,pass] = intersect(t,t_L1);
                if isempty(pass)
                    ind1 = find(abs(t-t_L1(1)) == min(abs(t-t_L1(1))));
                    ind2 = find(abs(t-t_L1(end)) == min(abs(t-t_L1(end))));
                    dumt = t(ind1:ind2);
                else
                    dumt = t(pass(1):pass(end));
                end
                tt1_L1 = interp1(t_L1,tt1_L1,dumt);
                tt2_L1 = interp1(t_L1,tt2_L1,dumt);
                tt3_L1 = interp1(t_L1,tt3_L1,dumt);
                t_L1 = dumt; datadum(:,1) = t;
                [~,pass] = intersect(t,t_L1);
                [~,fail] = setdiff(t,t_L1);                
                flag = ones(length(t),1);
                flag(find(isnan(datadum(:,2)))) = 9;
                flag(fail) = 4;   
                data = [data; datadum flag];
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data(:,1),data(:,2),'b'); hold on
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    bad = find(data(:,5) == 4);
                    plot(data(bad,1),data(bad,2),'g.'); 
                    tt = ['CT T ',site_names{j},', ',alt_L1{k},' m from bottom'];
                    title(tt)
                    pause
            end
        eval(['CT_L0_',site_names{j},'_',altu{l},' = [CT_L0_',site_names{j},'_',altu{l},'; data];'])
        eval(['CT_L1_',site_names{j},'_',altu{l},' = [CT_L1_',site_names{j},'_',altu{l},'; data_L1];'])
        end
        end
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    else % if ~ismepty(files_st) - if no raw file exists 
    for j = 1:length(site_names)
        ind_L1 = find(contains(C,'CT_') & contains(C,site_names{j}));
        if ~isempty(ind_L1)
            alt_L1 = cell(1,length(ind_L1));
        for k = 1:length(ind_L1)
            alt_L1(k) = extractBetween(C{ind_L1(k)},17,19);
        end
        altu = unique(alt_L1);
        for l = 1:length(altu)
            ind_alt_L1 = find(matches(alt_L1, altu(l)));
            data_L1 = [];
            for k = 1:length(ind_alt_L1)
                eval(['t_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.cond;']);
                eval(['tt3_L1 = ',char(C(ind_L1(ind_alt_L1(k)))),'.data.sal;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1];
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    tt = ['CT T ',site_names{j},', ',alt_L1{k},' m from bottom'];
                    title(tt)
                    pause
            end
        eval(['CT_L1_',site_names{j},'_',altu{l},' = [CT_L1_',site_names{j},'_',altu{l},'; data_L1];'])
        end
        clear ind_raw ind_L1 alt_raw alt_L1
        end
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    end
end
save '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CT.mat' CT_L1* CT_L0*
    
elseif matches(type_to_save,'CTO')
    
for i = 1:length(years)

    % CTO files
    file = [L1_path,num2str(years(i)),'.mat'];load(file)
    C = who('-file',file); clear T_* CT_* CTPO* FN* FTN* VT* CTP* T39* F_*   
    yearpath = [raw_path,num2str(years(i)),'/'];
    filepath = [yearpath,'CTO_*'];
    files_st = dir(filepath);  
    if ~isempty(files_st)
    files = cell(1,length(files_st));
    for j = 1:length(files_st)
        files{j} = files_st(j).name;
    end
    for j = 1:length(site_names)
        ind_raw = find(contains(files,site_names{j}));
        ind_L1 = find(contains(C,'CTO_') & contains(C,site_names{j}));
        if ~isempty(ind_raw)
        data = [];
        data_L1 = [];
            for k = 1:length(ind_raw)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.sal;']);
                eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.oxy_mg;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                
                file = files{ind_raw(k)}; fid = fopen([yearpath,file],'r');
                while 1
                    hdr = fgetl(fid);
                    if contains(hdr,'END'), break, end
                    if contains(hdr,'name 0');var1 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 1');var2 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 2');var3 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 3');var4 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 4');var5 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 5');var6 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 6');var7 = extractBetween(hdr,':','[');end
                end
                datadum = fscanf(fid,'%f',[8 inf])';
                fclose(fid);
                cols = [var1;var2;var3;var4;var5;var6;var7];
                col_order = [find(contains(cols,'Time')) ...
                    find(contains(cols,'Temperature')) ...
                    find(contains(cols,'Salinity')) ...
                    find(contains(cols,'Oxygen'))];
                dum = datadum(:,[col_order]); datadum = dum;
                t = datenum(years(i),0,0,0,0,0) + datadum(:,1);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t(1) < datenum(2014,1,1)
                    dum = datetime(t,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t = datenum(dum);
                    clear dum
                end
                % Throw out wildly bad data with very wrong times
                ind = find(t > datenum(now));
                t(ind) = []; datadum(ind,:) = [];
                dumt = datetime(t,'ConvertFrom','datenum');
                [~,pass] = intersect(t,t_L1);
                if isempty(pass)
                    ind1 = find(abs(t-t_L1(1)) == min(abs(t-t_L1(1))));
                    ind2 = find(abs(t-t_L1(end)) == min(abs(t-t_L1(end))));
                    dumt = t(ind1:ind2);
                else
                    dumt = t(pass(1):pass(end));
                end
                tt1_L1 = interp1(t_L1,tt1_L1,dumt);
                tt2_L1 = interp1(t_L1,tt2_L1,dumt);
                tt3_L1 = interp1(t_L1,tt3_L1,dumt);
                t_L1 = dumt; datadum(:,1) = t;
                [~,pass] = intersect(t,t_L1);
                [~,fail] = setdiff(t,t_L1);                
                flag = ones(length(t),1);
                flag(find(isnan(datadum(:,2)))) = 9;
                flag(fail) = 4;   
                data = [data; datadum flag];
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data(:,1),data(:,2),'b'); hold on
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    bad = find(data(:,5) == 4);
                    plot(data(bad,1),data(bad,2),'g.'); 
                    tt = ['CTO T ',site_names{j}];
                    title(tt)
                    pause
            end
        eval(['CTO_L0_',site_names{j},' = [CTO_L0_',site_names{j},'; data];'])
        eval(['CTO_L1_',site_names{j},' = [CTO_L1_',site_names{j},'; data_L1];'])
        end
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    else % is ~isempty(files_st) - if no raw file exists
    for j = 1:length(site_names)
        ind_L1 = find(contains(C,'CTO_') & contains(C,site_names{j}));
        if ~isempty(ind_L1)
            data_L1 = [];
            for k = 1:length(ind_L1)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.sal;']);
                eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.oxy_mg;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    tt = ['CTO T ',site_names{j}];
                    title(tt)
                    pause
            end
        eval(['CTO_L1_',site_names{j},' = [CTO_L1_',site_names{j},'; data_L1];'])
        end
        clear ind_raw ind_L1 
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    end
end
save '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CTO.mat' CTO_L1* CTO_L0*

elseif matches(type_to_save,'CTP')
    
for i = 1:length(years)

    % CTP files
    file = [L1_path,num2str(years(i)),'.mat'];load(file)
    C = who('-file',file); clear T_* CT_* CTPO* FN* FTN* VT* CTO* T39* F_*   
    yearpath = [raw_path,num2str(years(i)),'/'];
    filepath = [yearpath,'CTP_*'];
    files_st = dir(filepath);  
    if ~isempty(files_st)
    files = cell(1,length(files_st));
    for j = 1:length(files_st)
        files{j} = files_st(j).name;
    end
    for j = 1:length(site_names)
        ind_raw = find(contains(files,site_names{j}));
        ind_L1 = find(contains(C,'CTP_') & contains(C,site_names{j}));
        if ~isempty(ind_raw)
        data = [];
        data_L1 = [];
            for k = 1:length(ind_raw)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.sal;']);
                eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.pres;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                
                file = files{ind_raw(k)}; fid = fopen([yearpath,file],'r'); col9_exist = [];
                while 1
                    hdr = fgetl(fid);
                    if contains(hdr,'END'), break, end
                    if contains(hdr,'name 0');var1 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 1');var2 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 2');var3 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 3');var4 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 4');var5 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 5');var6 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 6');var7 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 7');var8 = extractBetween(hdr,':','[');end
                    if contains(hdr,'name 8');col9_exist = 'y';end
                end
                if isempty(col9_exist)
                    datadum = fscanf(fid,'%f',[8 inf])';
                else
                    datadum = fscanf(fid,'%f',[9 inf])';
                end
                fclose(fid);
                cols = [var1;var2;var3;var4;var5;var6;var7];
                col_order = [find(contains(cols,'Time')) ...
                    find(contains(cols,'Temperature')) ...
                    find(contains(cols,'Salinity')) ...
                    find(contains(cols,'Pressure'))];
                dum = datadum(:,[col_order]); datadum = dum;
                t = datenum(years(i),0,0,0,0,0) + datadum(:,1);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t(1) < datenum(2014,1,1)
                    dum = datetime(t,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t = datenum(dum);
                    clear dum
                end
                % Throw out wildly bad data with very wrong times
                ind = find(t > datenum(now));
                t(ind) = []; datadum(ind,:) = [];
                dumt = datetime(t,'ConvertFrom','datenum');
                [~,pass] = intersect(t,t_L1);
                if isempty(pass)
                    ind1 = find(abs(t-t_L1(1)) == min(abs(t-t_L1(1))));
                    ind2 = find(abs(t-t_L1(end)) == min(abs(t-t_L1(end))));
                    dumt = t(ind1:ind2);
                else
                    dumt = t(pass(1):pass(end));
                end
                tt1_L1 = interp1(t_L1,tt1_L1,dumt);
                tt2_L1 = interp1(t_L1,tt2_L1,dumt);
                tt3_L1 = interp1(t_L1,tt3_L1,dumt);
                t_L1 = dumt; datadum(:,1) = t;
                [~,pass] = intersect(t,t_L1);
                [~,fail] = setdiff(t,t_L1);                
                flag = ones(length(t),1);
                flag(find(isnan(datadum(:,2)))) = 9;
                flag(fail) = 4;   
                data = [data; datadum flag];
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data(:,1),data(:,2),'b'); hold on
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    bad = find(data(:,5) == 4);
                    plot(data(bad,1),data(bad,2),'g.'); 
                    tt = ['CTP T ',site_names{j}];
                    title(tt)
                    pause
            end
        eval(['CTP_L0_',site_names{j},' = [CTP_L0_',site_names{j},'; data];'])
        eval(['CTP_L1_',site_names{j},' = [CTP_L1_',site_names{j},'; data_L1];'])
        end
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    else % is ~isempty(files_st) - if no raw file exists
    for j = 1:length(site_names)
        ind_L1 = find(contains(C,'CTP_') & contains(C,site_names{j}));
        if ~isempty(ind_L1)
            data_L1 = [];
            for k = 1:length(ind_L1)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.sal;']);
                eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.pres;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    tt = ['CTP T ',site_names{j}];
                    title(tt)
                    pause
            end
        eval(['CTP_L1_',site_names{j},' = [CTP_L1_',site_names{j},'; data_L1];'])
        end
        clear ind_raw ind_L1 
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    end
end
save '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CTP.mat' CTP_L1* CTP_L0*

elseif matches(type_to_save,'CTPO')
    
for i = 1:length(years)

    % CTPO files
    file = [L1_path,num2str(years(i)),'.mat'];load(file)
    C = who('-file',file); clear T_* CT_* CTO_* FN* FTN* VT* CTP_* T39* F_*  
    yearpath = [raw_path,num2str(years(i)),'/'];
    if years(i) < 2013
        filepath = [yearpath,'CO_*'];
    else
        filepath = [yearpath,'CTPO_*'];
    end
    files_st = dir(filepath);  
    if ~isempty(files_st)
    for j = 1:length(files_st)
        files{j} = files_st(j).name;
    end
    for j = 1:length(site_names)
        ind_raw = find(contains(files,site_names{j}));
        ind_L1 = find(contains(C,'CTPO_') & contains(C,site_names{j}));
        if ~isempty(ind_raw)
        data = [];
        data_L1 = [];
            for k = 1:length(ind_L1)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.sal;']);
                eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.oxy_mg;']);
                eval(['tt4_L1 = ',char(C(ind_L1(k))),'.data.pres;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                if years(i) == 2023 & contains(site_names{j},'CE015') & k == 3
                else
                file = files{ind_raw(k)}; fid = fopen([yearpath,file],'r');
                colnum = [];
                while 1
                    hdr = fgetl(fid);
                    if contains(hdr,'END'), break, end
                    if contains(hdr,'span 9'); colnum = 10; end
                end
                if isempty(colnum); colnum = 9; end
                datadum = fscanf(fid,'%f',[colnum inf])';
                fclose(fid);
                dum = datadum(:,[5 3 6 4 1]); datadum = dum;
                t = datenum(years(i),0,0,0,0,0) + datadum(:,1);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t(1) < datenum(2014,1,1)
                    dum = datetime(t,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t = datenum(dum);
                    clear dum
                end
                if k > 1 & k <= length(ind_raw)
                    ind = find(t < t_L1(1));
                    t(ind) = []; datadum(ind,:) = [];
                end
                if (years(i) == 2010 & contains(site_names{j},'CE065') & k == 1)
                    ind = find(t >= t_L1(1) & t <= t_L1(end));
                    datadum(ind,3) = tt2_L1;
                    datadum(ind,4) = tt3_L1;
                end
                if (years(i) == 2013 & contains(site_names{j},'042') & k == 3)
                    ind = find(t >= data(end,1));
                    t = t(ind:end);
                    datadum = datadum(ind:end,:);
                end
                if (years(i) == 2017 & contains(site_names{j},'TH042') & k == 1)
                    tdif = t_L1(1) - t(1);
                    t = t + tdif;
                end    
                dumt = datetime(t,'ConvertFrom','datenum');
                [~,pass] = intersect(t,t_L1);
                if isempty(pass)
                    ind1 = find(abs(t-t_L1(1)) == min(abs(t-t_L1(1))));
                    ind2 = find(abs(t-t_L1(end)) == min(abs(t-t_L1(end))));
                    dumt = t(ind1:ind2);
                else
                    dumt = t(pass(1):pass(end));
                end
                tt1_L1 = interp1(t_L1,tt1_L1,dumt);
                tt2_L1 = interp1(t_L1,tt2_L1,dumt);
                tt3_L1 = interp1(t_L1,tt3_L1,dumt);
                tt4_L1 = interp1(t_L1,tt4_L1,dumt);
                t_L1 = dumt; datadum(:,1) = t;
                [~,pass] = intersect(t,t_L1);
                [~,fail] = setdiff(t,t_L1);                
                flag = ones(length(t),1);
                flag(find(isnan(datadum(:,2)))) = 9;
                flag(fail) = 4; 
                if years(i) == 2010 & contains(site_names{j},'CA042') & k == 1
                    ind = find(isnan(tt1_L1));
                    tt1_L1(ind) = datadum(ind,2);
                    tt2_L1(ind) = datadum(ind,3);
                    tt3_L1(ind) = datadum(ind,4);
                    tt4_L1(ind) = datadum(ind,5);
                end
                if (years(i) == 2013 & contains(site_names{j},'CA042') & k == 1)
                    ind = min(find(isnan(tt1_L1)));
                    tt1_L1(ind:end) = datadum(ind:end,2);
                    tt2_L1(ind:end) = datadum(ind:end,3);
                    %tt3_L1(ind:end) = datadum(ind:end,4);
                    %tt4_L1(ind:end) = datadum(ind:end,5);
                end
                if (years(i) == 2013 & contains(site_names{j},'TH042') & k == 3)
                    ind = min(find(isnan(tt1_L1)));
                    tt1_L1(ind:end) = datadum(ind:end,2);
                    tt2_L1(ind:end) = datadum(ind:end,3);
                    tt3_L1(ind:end) = datadum(ind:end,4);
                    tt4_L1(ind:end) = datadum(ind:end,5);
                end
                data = [data; datadum flag];
                end
                if years(i) == 2024 & contains(site_names{j},'CE015')
                    ind = find(t_L1 <= datenum(2024,8,29,0,0,41));
                    t_L1(ind) = [];
                    tt1_L1(ind) = [];
                    tt2_L1(ind) = [];    
                    tt2_L1 = NaN(length(t_L1),1);  % salinity values are bad in 2024
                    tt3_L1(ind) = [];
                    tt4_L1(ind) = [];
                end
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1 tt4_L1];
                clear fid file hdr pass fail h m s 
            end
            if years(i) >= 2023 & contains(site_names{j},'CE015')
            if plot_test == 'y'
                for pl = 1:4
                    figure(pl); 
                    plot(data(:,1),data(:,pl+1),'b.','markersize',12); hold on
                    if years(i) == 2023
                    plot(data_L1(:,1),data_L1(:,pl+1),'g.','markersize',8); datetick('x','mm/dd/yy');
                    else
                    plot(data_L1(:,1),data_L1(:,pl+1),'k.','markersize',5); datetick('x','mm/dd/yy');
                    end
                    bad = find(data(:,6) == 4);
                    plot(data(bad,1),data(bad,pl+1),'r.'); 
                    if pl == 1
                    tt = ['CTPO Temp ',site_names{j}];
                    elseif pl == 2
                    tt = ['CTPO Sal ',site_names{j}];
                    elseif pl == 3
                    tt = ['CTPO Oxy ',site_names{j}];
                    else
                    tt = ['CTPO Pressure ',site_names{j}];
                    end
                    title(tt)
                    pause
                end
            end
            end
        eval(['CTPO_L0_',site_names{j},' = [CTPO_L0_',site_names{j},'; data];'])
        eval(['CTPO_L1_',site_names{j},' = [CTPO_L1_',site_names{j},'; data_L1];'])
        end
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    else % is ~isempty(files_st) - if no raw file exists
        for j = 1:length(site_names)
            ind_L1 = find(contains(C,'CTPO_') & contains(C,site_names{j}));
            if ~isempty(ind_L1)
            data_L1 = [];
            for k = 1:length(ind_L1)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt1_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                eval(['tt2_L1 = ',char(C(ind_L1(k))),'.data.sal;']);
                eval(['tt3_L1 = ',char(C(ind_L1(k))),'.data.oxy_mg;']);
                eval(['tt4_L1 = ',char(C(ind_L1(k))),'.data.depth;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                data_L1 = [data_L1; t_L1 tt1_L1 tt2_L1 tt3_L1 tt4_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    tt = ['CTPO T ',site_names{j}];
                    title(tt)
                    pause
            end
            eval(['CTPO_L1_',site_names{j},' = [CTPO_L1_',site_names{j},'; data_L1];'])
            end
        clear ind_raw ind_L1 
        end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    end
end    
save '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_CTPO.mat' CTPO_L1* CTPO_L0*

elseif matches(type_to_save,'T')
% Fill T variables, create flags based on differences between raw and processed 
% files, and save to file
for i = 1:length(years) 
    file = [L1_path,num2str(years(i)),'.mat']; load(file)
    C = who('-file',file);
    yearpath = [raw_path,num2str(years(i)),'/'];
    if years(i) <= 2013
        filepath = [yearpath,'TB_*'];
    else
        filepath = [yearpath,'T_*'];
    end
    files_st = dir(filepath);  
    if ~isempty(files_st)
    for j = 1:length(files_st)
        files{j} = files_st(j).name;
        if years(i) <= 2013
            alt(j) = extractBetween(files{j},17,19);
        else
            alt(j) = extractBetween(files{j},16,18);
        end
    end
    for j = 1:length(site_names)
        if contains(site_names{j},'015')
            alt_L1 = ['001';'005';'010';'015']; altn = [1;5;10;15];
        elseif contains(site_names{j},'042') & ~contains(site_names{j},'TH')
            alt_L1 = ['001';'010';'020';'030';'035';'042']; altn = [1;10;20;30;35;42];
        elseif contains(site_names{j},'042') & contains(site_names{j},'TH')
            alt_L1 = ['001';'010';'020';'030';'035';'042'];
            altn = [1;10;20;30;35;42];
        elseif contains(site_names{j},'027')
            alt_L1 = ['001';'010';'015';'020';'027']; altn = [1;10;15;20;27];
        elseif contains(site_names{j},'050')
            alt_L1 = ['001';'010';'020';'030';'040';'050'];
            altn = [1;10;20;30;40;50];
        elseif contains(site_names{j},'065')
            alt_L1 = ['001';'010';'020';'030';'040';'050';'060';'065'];
            altn = [1;10;20;30;40;50;60;65];
        elseif contains(site_names{j},'100')
            alt_L1 = ['001';'010';'020';'030';'040';'050';'060';'070';'080';'090';'100'];
            altn = [1;10;20;30;40;50;60;70;80;90;100];
        end
        
        ind_raw = find(contains(files,site_names{j}));
        ind_L1 = find(startsWith(C,'T_') & contains(C,site_names{j}));
        if ~isempty(ind_raw)
            if years(i) == 2016 & contains(site_names{j},'TH042')
                altu = [{'001'} {'010'} {'020'} {'030'} {'035'} {'042'}];
            else
                altu = unique(alt(ind_raw));
            end
        for l = 1:length(altu)
            data_L1= [];
            data{l} = [];
            altu2 =  ['_',altu{l},'.'];
            indind_raw = find(contains(files,site_names{j}) & contains(files,altu2)); 
            indind_L1 = find(endsWith(C(ind_L1),alt_L1(l,:))); 
            if ~isempty(indind_raw) & ~isempty(indind_L1)
            for k = 1:max(length(indind_raw),length(indind_L1))
                % Processed mat files
                eval(['t_L1 = ',char(C(ind_L1(indind_L1(k)))),'.data.time;']);
                eval(['tt_L1 = ',char(C(ind_L1(indind_L1(k)))),'.data.temp;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                % Raw csv files
                if k <= length(indind_raw)
                    file = files{indind_raw(k)}; fid = fopen([yearpath,file],'r');
                    while 1
                        hdr = fgetl(fid);
                        if contains(hdr,'Logged'), break, end
                        if length(hdr) < 100, break, end
                    end
                    ll = extractBefore(hdr,'Logged');
                    cc = extractAfter(hdr,'Logged');
                    %if years(i) == 2011 & matches(site_names{j},'CA065') & k == 1 & l > 1
                    if isempty(ll) & isempty(cc)
                        dum = textscan(fid,'%d,%d-%d-%d,%d:%d:%d,%f');
                    elseif length(str2num(ll)) > 3
                        dum = textscan(fid,['%d,%d-%d-%d,%d:%d:%d,%f,%f,',cc]);
                    else
                        dum = textscan(fid,['%d,%d-%d-%d,%d:%d:%d,%f,',cc]);
                    end
                    fclose(fid);
                    ll = cellfun(@length,dum); ll = min(ll);
                    t = datenum(double(dum{2}(1:ll)),double(dum{3}(1:ll)),...
                        double(dum{4}(1:ll)),double(dum{5}(1:ll)),...
                        double(dum{6}(1:ll)),double(dum{7}(1:ll)));
                    tt = double(dum{8}(1:ll));
                else
                    if exist('t_dum','var')
                        t = t_dum; 
                        tt = tt_dum;
                    else
                        t = t_L1;
                        tt = tt_L1;
                    end
                end
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t(1) < datenum(2014,1,1)
                    dum = datetime(t,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t = datenum(dum);
                    clear dum
                end
                % Fix the few deployments that have shifts and other errors
                if years(i) == 2011 & contains(site_names{j},'MB015') & k == 4
                    ind = find(t > t_L1(end));
                    t(ind) = []; tt(ind) = [];
                end
                if years(i) == 2011 & contains(site_names{j},'MB015') & k == 5
                    ind = find(t < t_L1(1));
                    t(ind) = []; tt(ind) = [];
                    ind = find(t_L1(2:end) < t_L1(1:end-1));
                    indind = find(t_L1 == t_L1(ind));
                    t_L1(indind(1)+1:indind(2)) = []; tt_L1(indind(1)+1:indind(2)) = [];
                end
                if years(i) == 2012 & contains(site_names{j},'MB015') & k == 1
                    ind = find(t <= datenum(2012,6,23,9,30,0));
                    t(ind) = []; tt(ind) = [];
                    ind = find(t_L1 <= datenum(2012,6,23,9,30,0));
                    t_L1(ind) = []; tt_L1(ind) = [];
                end
                if years(i) == 2012 & contains(site_names{j},'CA015') & l == 4 & k == 1
                    ind = find(t_L1 >= datenum(2012,7,14,23,0,0));
                    t_L1(ind) = []; tt_L1(ind) = [];
                end
                if years(i) == 2013 & contains(site_names{j},'CE015') & k == 1
                    ind = find(t > t_L1(end));
                    t(ind) = []; tt(ind) = [];
                end                
                if years(i) == 2013 & contains(site_names{j},'CE015') & k == 2
                    ind = find(t < t_L1(1));
                    t(ind) = []; tt(ind) = [];
                end       
                if years(i) == 2013 & contains(site_names{j},'MB015') & (l == 2 | l == 3)
                    ind = find(t >= datenum(2014,5,20,16,10,0));
                    t(ind) = NaN; tt(ind) = NaN;
                    ind = find(t_L1 >= datenum(2014,5,20,16,10,0));
                    t_L1(ind) = []; tt_L1(ind) = [];
                    ind = find(t >= datenum(2013,10,11,10,20,0));
                    t_dum = t(ind); tt_dum = tt(ind);
                    t(ind) = NaN; tt(ind) = NaN;
                end
                if years(i) == 2013 & contains(site_names{j},'MB015') & l > 1 & k == 4
                    ind = find(t < t_L1(1));
                    t(ind) = []; tt(ind) = [];
                    ind = find(t_L1(2:end) < t_L1(1:end-1));
                    indind = find(t_L1 == t_L1(ind));
                    t_L1(indind(1)+1:indind(2)) = []; tt_L1(indind(1)+1:indind(2)) = [];
                end
                if years(i) == 2013 & contains(site_names{j},'MB015') & l == 4 & k == 3
                    %ind = find(t > datenum(2013,8,23,12,40,0));
                    ind = find(t > datenum(2013,8,23,20,0,0));
                    t_L1 = t(ind); tt_L1 = tt(ind);
                    ind = find(t_L1(2:end) < t_L1(1:end-1));
                    indind = find(t_L1 == t_L1(ind));
                    t_L1(indind(1)+1:indind(2)) = []; tt_L1(indind(1)+1:indind(2)) = [];
                end
                if years(i) == 2014 & contains(site_names{j},'MB015') & l == 4 & k == 1
                    t = []; tt = [];
                    t_L1 = []; tt_L1 = [];
                end
                if years(i) == 2016 & contains(site_names{j},'KL015') & l == 1 & k == 1
                    ind = find(t_L1 >= datenum(2016,6,20,4,30,0));
                    t_L1(ind) = []; tt_L1(ind) = [];
                end                
                if years(i) == 2017 & contains(site_names{j},'CA042') & k == 3
                    dumt = zeros(length(t_L1),1);
                    dumt(1:end-2) = t_L1(3:end); 
                    dumt(end-1) = dumt(end-2)+min(diff(t_L1));
                    dumt(end) = dumt(end-1)+min(diff(t_L1));
                    t_L1 = dumt;
                    t_interp = [(t(1):2/1440:t_L1(1))'; t_L1(2:end-1); ...
                    (t_L1(end):2/1440:t(end))'];
                    tt_interp = interp1(t,tt,t_interp);
                    t = t_interp; tt = tt_interp;
                end
                if years(i) == 2017 & contains(site_names{j},'TH042') & l == 6 & k == 1
                    [~,pass] = intersect(t,t_L1);
                    tt_L1 = tt(pass); t_L1 = t(pass);               
                end
                if years(i) == 2018 & contains(site_names{j},'KL027') & l == 5 & k == 2
                    [~,pass] = intersect(t,t_L1); pass = pass(1:end-2350);
                    tt_L1 = tt(pass); t_L1 = t(pass);
                end
                if years(i) == 2019 & contains(site_names{j},'CA042') & k == 1
                    [~,pass] = intersect(t,t_L1);
                    tt_L1 = tt(pass); t_L1 = t(pass);
                end
                if years(i) == 2019 & contains(site_names{j},'CA042') & k == length(indind_raw)
                    [~,pass] = intersect(t,t_L1);
                    tt_L1 = tt(pass); t_L1 = t(pass);
                end
                if years(i) == 2020 & contains(site_names{j},'CA042') & k == length(indind_raw)
                    [~,pass] = intersect(t,t_L1);
                    tt_L1 = tt(pass); t_L1 = t(pass);
                end
                if years(i) == 2020 & contains(site_names{j},'TH042') & k == length(indind_L1)
                    ind = find(t_L1 >= datenum(2021,6,8,22,12,0));
                    t_L1(ind) = []; tt_L1(ind) = [];
                    t = t_L1; tt = tt_L1;
                end
                if years(i) >= 2024 & contains(site_names{j},'CE015') & l < 4
                    ind = find(t_L1 <= datenum(2024,6,27,8,20,0));
                    t_L1(ind) = []; tt_L1(ind) = [];
                    ind = find(t <= datenum(2024,6,27,8,20,0));
                    t(ind) = []; tt(ind) = [];
                end
                if years(i) == 2025 & contains(site_names{j},'MB015') & k == 4
                    t_L1 = []; tt_L1 = [];       
                end
                
                flag = ones(length(t),1);
                flag(find(isnan(tt))) = 9;
                [~,pass] = intersect(t,t_L1);
                [~,fail] = setdiff(t,t_L1);
                if length(fail) < length(t)    
                    flag(fail) = 4;
                elseif years(i) == 2014 & contains(site_names{j},'MB042') & l == 2 & k == 1
                    flag(fail) = 4;
                else
                    flag(fail) = 9;
                end
                fail = find(tt < 0);
                flag(fail) = 4;
                if years(i) == 2010 & contains(site_names{j},'CE015') & l == 3 & k == 2
                    flag(fail:end) = 4;
                end
                data{l} = [data{l}; t tt flag];
                data_L1 = [data_L1; t_L1 tt_L1];
            %if plot_test == 'y'
                    %bad = find(data{l}(:,3) == 4);
                    %plot(data{l}(bad,1),data{l}(bad,2),'g.'); 
                    %tt = [site_names{j},' T, ',alt_L1(l,:),' m from bottom'];
                    %title(tt)
            %end
                clear fid file dum hdr pass fail 
            end
            eval(['T_L1_',site_names{j},'_',alt_L1(l,:),' = [T_L1_',site_names{j},'_',alt_L1(l,:),'; data_L1];'])
            eval(['T_L0_',site_names{j},'_',altu{l},' = [T_L0_',site_names{j},'_',altu{l},'; data{l}];'])
            end  
            clear altu2 pass
        end
        end
        clear alt_L1 altu altn t tt t_L1 tt_L1 t_dum tt_dum
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    else % is ~isempty(files_st) - if no raw file exists
    for j = 1:length(site_names)
        if contains(site_names{j},'015')
            alt_L1 = ['001';'005';'010';'015']; 
        elseif contains(site_names{j},'042')
            alt_L1 = ['001';'010';'020';'030';'035';'042']; 
        elseif contains(site_names{j},'027')
            alt_L1 = ['001';'010';'015';'020';'027']; 
        elseif contains(site_names{j},'050')
            alt_L1 = ['001';'010';'020';'030';'040';'050']; 
        elseif contains(site_names{j},'065')
            alt_L1 = ['001';'010';'020';'030';'040';'050';'060';'065'];
        elseif contains(site_names{j},'100')
            alt_L1 = ['001';'010';'020';'030';'040';'050';'060';'070';'080';'090';'100'];
        end
        
        ind_L1 = find(startsWith(C,'T_') & contains(C,site_names{j}));
        if ~isempty(ind_L1)
            altu = length(alt_L1);
        for l = 1:altu
            data_L1= [];
            indind_L1 = find(endsWith(C(ind_L1),alt_L1(l,:))); 
            if ~isempty(indind_L1)
            for k = 1:length(indind_L1)
                % Processed mat files
                eval(['t_L1 = ',char(C(ind_L1(indind_L1(k)))),'.data.time;']);
                eval(['tt_L1 = ',char(C(ind_L1(indind_L1(k)))),'.data.temp;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                if years(i) == 2012 & contains(site_names{j},'MB015') & k == 1
                    ind = find(t_L1 <= datenum(2012,6,23,2,30,0));
                    t_L1(ind) = []; tt_L1(ind) = [];       
                elseif years(i) == 2025 & contains(site_names{j},'MB015') & k == 4
                    t_L1 = []; tt_L1 = [];       
                end
                data_L1 = [data_L1; t_L1 tt_L1];
            end
                if plot_test == 'y'
                    if years(i) == 2025
                    figure(1); clf
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    tt = [site_names{j},' T, ',alt_L1(l,:),' m from bottom'];
                    title(tt)
                    pause
                    end
                end
            eval(['T_L1_',site_names{j},'_',alt_L1(l,:),' = [T_L1_',site_names{j},'_',alt_L1(l,:),'; data_L1];'])
            end  
        end
        end
        clear alt_L1 altu altn t_L1 tt_L1
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    end
end
clear data temp time i j k l ll ind_L1 ind_raw indind_L1 indind_raw L1_path raw_path years
clear CT* FT* FN* VT* T39*

save '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_T.mat' T_L1* T_L0*

elseif matches(type_to_save,'T2')
    
for i = 1:length(years)

    % T2 files
    file = [L1_path,num2str(years(i)),'.mat'];load(file)
    C = who('-file',file); clear T_* CT_* CTO_* CTPO* FN* FTN* VT* CTP* F_*   
    yearpath = [raw_path,num2str(years(i)),'/'];
    filepath = [yearpath,'T2_*'];
    files_st = dir(filepath);  
    if ~isempty(files_st)
    files = cell(1,length(files_st));
    for j = 1:length(files_st)
        files{j} = files_st(j).name;
    end
    for j = 1:length(site_names)
        ind_raw = find(contains(files,site_names{j}));
        ind_L1 = find(contains(C,'T39_') & contains(C,site_names{j}));
        if ~isempty(ind_raw)
        data = [];
        data_L1 = [];
            for k = 1:length(ind_raw)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                
                file = files{ind_raw(k)}; fid = fopen([yearpath,file],'r');
                while 1
                    hdr = fgetl(fid);
                    if contains(hdr,'END'), break, end
                end
                datadum = fscanf(fid,'%f',[3 inf])';
                fclose(fid);
                dum = datadum(:,[2 1]); datadum = dum;
                t = datenum(years(i),0,0,0,0,0) + datadum(:,1);
                tt = datadum(:,2); clear datadum
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t(1) < datenum(2014,1,1)
                    dum = datetime(t,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t = datenum(dum);
                    clear dum
                end
                if years(i) > 2019 & years(i) < 2022
                    if k == 1
                        ind = find(t > t_L1(end));
                        t(ind) = []; tt(ind) = [];
                    elseif k == 2
                        ind = find(t < t_L1(1));
                        t(ind) = []; tt(ind) = [];
                    end
                end
                if years(i) >= 2022
                    if k == 1 
                        ind = find(t > t_L1(end));
                        t(ind) = []; tt(ind) = [];
                    elseif k > 1 & k < length(ind_raw)
                        ind = find(t < t_L1(1) | t > t_L1(end));
                        t(ind) = []; tt(ind) = [];
                    else
                        ind = find(t < t_L1(1));
                        t(ind) = []; tt(ind) = [];
                    end
                end
                datadum(:,1) = t; datadum(:,2) = tt;
                [~,pass] = intersect(t,t_L1);
                [~,fail] = setdiff(t,t_L1);                
                flag = ones(length(t),1);
                flag(find(isnan(tt))) = 9;
                flag(fail) = 4;   
                data = [data; datadum flag];
                data_L1 = [data_L1; t_L1 tt_L1];
                clear fid file hdr pass fail h m s 
            end
                if plot_test == 'y'
                    figure(1); clf
                    plot(data(:,1),data(:,2),'b'); hold on
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    bad = find(data(:,3) == 4);
                    plot(data(bad,1),data(bad,2),'g.'); 
                    tt = [site_names{j},' T2'];
                    title(tt)
                    pause
                end
        eval(['T2_L0_',site_names{j},' = [T2_L0_',site_names{j},'; data];'])
        eval(['T2_L1_',site_names{j},' = [T2_L1_',site_names{j},'; data_L1];'])
        end
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    else % is ~isempty(files_st) - if no raw file exists
    for j = 1:length(site_names)
        ind_L1 = find(contains(C,'T39_') & contains(C,site_names{j}));
        if ~isempty(ind_L1)
            data_L1 = [];
            for k = 1:length(ind_L1)
                eval(['t_L1 = ',char(C(ind_L1(k))),'.data.time;']);
                eval(['tt_L1 = ',char(C(ind_L1(k))),'.data.temp;']);
                % Adjust time stamp from PDT to GMT prior to 2014 cruises
                if t_L1(1) < datenum(2014,1,1)
                    dum = datetime(t_L1,'ConvertFrom','datenum','TimeZone','America/Los_Angeles');
                    dum.TimeZone = 'UTC';
                    t_L1 = datenum(dum);
                    clear dum
                end
                data_L1 = [data_L1; t_L1 tt1_L1];
                clear fid file hdr pass fail h m s 
            end
            if plot_test == 'y'
                    figure(1); clf
                    plot(data_L1(:,1),data_L1(:,2),'r'); datetick('x','mm/dd/yy'); 
                    tt = [site_names{j},' T2'];
                    title(tt)
                    pause
            end
        eval(['T2_L1_',site_names{j},' = [T2_L1_',site_names{j},'; data_L1];'])
        end
        clear ind_raw ind_L1 
    end
    clear data files_st files hdr yearpath filepath fid file dum h m s j k
    end
end
save '~/Desktop/OCNMS/Raw_Data/OCNMS_L0_L1_T2.mat' T2_L1* T2_L0*

end