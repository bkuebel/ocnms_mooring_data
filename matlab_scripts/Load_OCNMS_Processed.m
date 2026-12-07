% Load_OCNMS_Processed

% Loads the raw OCNMS mooring files to be processed by OCNMS_QC_Raw.m
clear; close all
years = 2015:2025; 
root_path = '~/Desktop/OCNMS/OCNMS_Moorings/';
site_names = {'MB015';'MB042'; ...
              'CA015';'CA042';'CA065';'CA100'; ...
              'TH015';'TH042';'TH065'; ...
              'KL015';'KL027';'KL050'; ...
              'CE015';'CE042';'CE065'};
          
% Initialize variable names as instrument names used during years
ind = find(contains(site_names,'042') | contains(site_names,'KL015') | ...
     contains(site_names,'KL027') & ~contains(site_names,'CE'));
for i = 1:length(ind)
    eval(['CT_',site_names{ind(i)},'_time = [];'])
    eval(['CT_',site_names{ind(i)},'_temp = [];'])
    eval(['CT_',site_names{ind(i)},'_cond = [];'])
    eval(['CT_',site_names{ind(i)},'_pres = [];'])
    eval(['CT_',site_names{ind(i)},'_sal = [];'])
    eval(['CT_',site_names{ind(i)},'_dens = [];'])
    %eval(['CT_',site_names{ind(i)},'_dtime = [];'])
    %eval(['CT_',site_names{ind(i)},'_rtime = [];'])
end
ind = find(contains(site_names,'CE042') | contains(site_names,'TH015') | ...
    contains(site_names,'TH042'));
for i = 1:length(ind)
    eval(['CTP_',site_names{ind(i)},'_time = [];'])
    eval(['CTP_',site_names{ind(i)},'_temp = [];'])
    eval(['CTP_',site_names{ind(i)},'_cond = [];'])
    eval(['CTP_',site_names{ind(i)},'_pres = [];'])
    eval(['CTP_',site_names{ind(i)},'_sal = [];'])
    eval(['CTP_',site_names{ind(i)},'_dens = [];'])
    eval(['CTP_',site_names{ind(i)},'_depth = [];'])
end
ind = find(contains(site_names,'CE015'));
for i = 1:length(ind)
    eval(['CTO_',site_names{ind(i)},'_time = [];'])
    eval(['CTO_',site_names{ind(i)},'_temp = [];'])
    eval(['CTO_',site_names{ind(i)},'_cond = [];'])
    eval(['CTO_',site_names{ind(i)},'_pres = [];'])
    eval(['CTO_',site_names{ind(i)},'_oxy = [];'])
    eval(['CTO_',site_names{ind(i)},'_sal = [];'])
    eval(['CTO_',site_names{ind(i)},'_dens = [];'])
end
ind = find(contains(site_names,'042') | contains(site_names,'015') | ...
    contains(site_names,'027'));
for i = 1:length(ind)
    eval(['CTPO_',site_names{ind(i)},'_time = [];'])
    eval(['CTPO_',site_names{ind(i)},'_temp = [];'])
    eval(['CTPO_',site_names{ind(i)},'_cond = [];'])
    eval(['CTPO_',site_names{ind(i)},'_pres = [];'])
    eval(['CTPO_',site_names{ind(i)},'_oxy = [];'])
    eval(['CTPO_',site_names{ind(i)},'_sal = [];'])
    eval(['CTPO_',site_names{ind(i)},'_dens = [];'])
    eval(['CTPO_',site_names{ind(i)},'_depth = [];'])
end 
%clear CTPO_MB015* CTPO_KL015*      % BTC 12/22/2025 These instruments
% collected data in 2025, but not in previous years, so comment out
ind = find(contains(site_names,'015') & ~contains(site_names,'CE'));
for i = 1:length(ind)
    eval(['T2_',site_names{ind(i)},'_time = [];'])
    eval(['T2_',site_names{ind(i)},'_temp = [];'])
end
ind = find(contains(site_names,'015')); alt = ['001';'005';'010';'015'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_time = [];'])
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_temp = [];'])
    end
end
ind = find(contains(site_names,'042') & ~contains(site_names,'TH')); 
alt = ['001';'010';'020';'030';'035';'042'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_time = [];'])
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_temp = [];'])
    end
end
ind = find(contains(site_names,'042') & contains(site_names,'TH')); 
alt = ['001';'009';'010';'014';'020';'024';'030';'034';'035';'042'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_time = [];'])
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_temp = [];'])
    end
end
ind = find(contains(site_names,'027')); alt = ['001';'010';'015';'020';'027'];
for i = 1:length(ind)
    for j = 1:length(alt)
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_time = [];'])
        eval(['T_',site_names{ind(i)},'_',alt(j,:),'_temp = [];'])
    end
end
clear ind alt i j 

for i = 1:length(years)
    file = [root_path,num2str(years(i)),'.mat'];
    load(file)
    C = who('-file',file);

    % CT files
    for j = 1:length(site_names)
        ind = find(contains(C,'CT_') & contains(C,site_names{j}));
        time = []; temp = []; cond = []; pres = []; sal = []; dens = [];
        dtime = []; rtime = [];
        if ~isempty(ind)
            for k = 1:length(ind)
                eval(['time = [time; ',char(C(ind(k))),'.data.time];']);
                eval(['temp = [temp; ',char(C(ind(k))),'.data.temp];']);
                eval(['cond = [cond; ',char(C(ind(k))),'.data.cond];']);
                eval(['pres = [pres; ',char(C(ind(k))),'.data.pres];']);
                eval(['sal = [sal; ',char(C(ind(k))),'.data.sal];']);
                eval(['dens = [dens; ',char(C(ind(k))),'.data.dens];']);
                eval(['dum = getfield(',char(C(ind(k))),'.db,''DeploymentTime'');'])
                dtime = [dtime; datenum(str2double(dum(1:4)),str2double(dum(6:7)),...
                    str2double(dum(9:10)),str2double(dum(12:13)),...
                    str2double(dum(15:16)),str2double(dum(18:19)))];
                eval(['dum = getfield(',char(C(ind(k))),'.db,''RecoveryTime'');'])
                rtime = [rtime; datenum(str2double(dum(1:4)),str2double(dum(6:7)),...
                    str2double(dum(9:10)),str2double(dum(12:13)),...
                    str2double(dum(15:16)),str2double(dum(18:19)))];
            end
        % Move columns to time,Temp,Cond,Pres,Sal,Dens
        eval(['CT_',site_names{j},'_time = [CT_',site_names{j},'_time; time];'])
        eval(['CT_',site_names{j},'_temp = [CT_',site_names{j},'_temp; temp];'])
        eval(['CT_',site_names{j},'_cond = [CT_',site_names{j},'_cond; cond];'])
        eval(['CT_',site_names{j},'_pres = [CT_',site_names{j},'_pres; pres];'])
        eval(['CT_',site_names{j},'_sal =  [CT_',site_names{j},'_sal; sal];'])
        eval(['CT_',site_names{j},'_dens = [CT_',site_names{j},'_dens; dens];'])
        %eval(['CT_',site_names{j},'_dtime =  [CT_',site_names{j},'_dtime; dtime];'])
        %eval(['CT_',site_names{j},'_rtime = [CT_',site_names{j},'_rtime; rtime];'])
        end
    end
    clear time temp cond pres sal dens dtime rtime

    % CTP files
    for j = 1:length(site_names)
        ind = find(contains(C,'CTP_') & contains(C,site_names{j}));
        time = []; temp = []; cond = []; pres = []; sal = []; dens = []; depth = [];
        if ~isempty(ind)
            for k = 1:length(ind)
                eval(['time = [time; ',char(C(ind(k))),'.data.time];']);
                eval(['temp = [temp; ',char(C(ind(k))),'.data.temp];']);
                eval(['cond = [cond; ',char(C(ind(k))),'.data.cond];']);
                eval(['pres = [pres; ',char(C(ind(k))),'.data.pres];']);
                eval(['sal = [sal; ',char(C(ind(k))),'.data.sal];']);
                eval(['dens = [dens; ',char(C(ind(k))),'.data.dens];']);
                eval(['depth = [depth; ',char(C(ind(k))),'.data.depth];']);
            end
        % Move columns to time,Temp,Cond,Pres,Sal,Dens,Depth
        eval(['CTP_',site_names{j},'_time = [CTP_',site_names{j},'_time; time];'])
        eval(['CTP_',site_names{j},'_temp = [CTP_',site_names{j},'_temp; temp];'])
        eval(['CTP_',site_names{j},'_cond = [CTP_',site_names{j},'_cond; cond];'])
        eval(['CTP_',site_names{j},'_pres = [CTP_',site_names{j},'_pres; pres];'])
        eval(['CTP_',site_names{j},'_sal = [CTP_',site_names{j},'_sal; sal];'])
        eval(['CTP_',site_names{j},'_dens = [CTP_',site_names{j},'_dens; dens];'])
        eval(['CTP_',site_names{j},'_depth = [CTP_',site_names{j},'_depth; depth];'])
        end
    end
    clear time temp cond pres sal dens depth
    
    % CTO files
    for j = 1:length(site_names)
        ind = find(contains(C,'CTO_') & contains(C,site_names{j}));
        time = []; temp = []; cond = []; pres = []; oxy = []; sal = []; dens = [];
        if ~isempty(ind)
            for k = 1:length(ind)
                eval(['time = [time; ',char(C(ind(k))),'.data.time];']);
                eval(['temp = [temp; ',char(C(ind(k))),'.data.temp];']);
                eval(['cond = [cond; ',char(C(ind(k))),'.data.cond];']);
                eval(['pres = [pres; ',char(C(ind(k))),'.data.pres];']);
                eval(['oxy = [oxy; ',char(C(ind(k))),'.data.oxy_mg];']);
                eval(['sal = [sal; ',char(C(ind(k))),'.data.sal];']);
                eval(['dens = [dens; ',char(C(ind(k))),'.data.dens];']);
            end
        % Move columns to time,Temp,Cond,Pres,Oxy,Sal,Dens
        eval(['CTO_',site_names{j},'_time = [CTO_',site_names{j},'_time; time];'])
        eval(['CTO_',site_names{j},'_temp = [CTO_',site_names{j},'_temp; temp];'])
        eval(['CTO_',site_names{j},'_cond = [CTO_',site_names{j},'_cond; cond];'])
        eval(['CTO_',site_names{j},'_pres = [CTO_',site_names{j},'_pres; pres];'])
        eval(['CTO_',site_names{j},'_oxy = [CTO_',site_names{j},'_oxy; oxy];'])
        eval(['CTO_',site_names{j},'_sal = [CTO_',site_names{j},'_sal; sal];'])
        eval(['CTO_',site_names{j},'_dens = [CTO_',site_names{j},'_dens; dens];'])
        end
    end
    clear time temp cond pres oxy sal dens
    
    % CTPO files
    for j = 1:length(site_names)
        ind = find(contains(C,'CTPO_') & contains(C,site_names{j}));
        time = []; temp = []; cond = []; pres = []; oxy = []; sal = []; dens = []; depth = [];
        if ~isempty(ind)
            for k = 1:length(ind)
                eval(['time = [time; ',char(C(ind(k))),'.data.time];']);
                eval(['temp = [temp; ',char(C(ind(k))),'.data.temp];']);
                eval(['cond = [cond; ',char(C(ind(k))),'.data.cond];']);
                eval(['pres = [pres; ',char(C(ind(k))),'.data.pres];']);
                eval(['oxy = [oxy; ',char(C(ind(k))),'.data.oxy_mg];']);
                eval(['sal = [sal; ',char(C(ind(k))),'.data.sal];']);
                eval(['dens = [dens; ',char(C(ind(k))),'.data.dens];']);
                eval(['depth = [depth; ',char(C(ind(k))),'.data.depth];']);
            end
        % Move columns to time,Temp,Cond,Pres,Oxy,Sal,Dens,Depth
        eval(['CTPO_',site_names{j},'_time = [CTPO_',site_names{j},'_time; time];'])
        eval(['CTPO_',site_names{j},'_temp = [CTPO_',site_names{j},'_temp; temp];'])
        eval(['CTPO_',site_names{j},'_cond = [CTPO_',site_names{j},'_cond; cond];'])
        eval(['CTPO_',site_names{j},'_pres = [CTPO_',site_names{j},'_pres; pres];'])
        eval(['CTPO_',site_names{j},'_oxy = [CTPO_',site_names{j},'_oxy; oxy];'])
        eval(['CTPO_',site_names{j},'_sal = [CTPO_',site_names{j},'_sal; sal];'])
        eval(['CTPO_',site_names{j},'_dens = [CTPO_',site_names{j},'_dens; dens];'])
        eval(['CTPO_',site_names{j},'_depth = [CTPO_',site_names{j},'_depth; depth];'])
        end
    end
    clear time temp cond pres oxy sal dens depth
    
    % T2 files
    for j = 1:length(site_names)
        ind = find(contains(C,'T39_') & contains(C,site_names{j}));
        time = []; temp = []; 
        if ~isempty(ind)
            for k = 1:length(ind)
                eval(['time = [time; ',char(C(ind(k))),'.data.time];']);
                eval(['temp = [temp; ',char(C(ind(k))),'.data.temp];']);
            end
        % Move columns to time,Temp
        eval(['T2_',site_names{j},'_time = [T2_',site_names{j},'_time; time];'])
        eval(['T2_',site_names{j},'_temp = [T2_',site_names{j},'_temp; temp];'])
        end
    end
    clear time temp

    % T files
    for j = 1:length(site_names)
        if contains(site_names{j},'015')
            alt = ['001';'005';'010';'015']; altn = [1;5;10;15];
        elseif contains(site_names{j},'042') & ~contains(site_names{j},'TH')
            alt = ['001';'010';'020';'030';'035';'042']; altn = [1;10;20;30;35;42];
        elseif contains(site_names{j},'042') & contains(site_names{j},'TH')
            alt = ['001';'009';'010';'014';'020';'024';'030';'034';'035';'042'];
            altn = [1;9;10;14;20;24;30;34;35;42];
        elseif contains(site_names{j},'027')
            alt = ['001';'010';'015';'020';'027']; altn = [1;10;15;20;27];
        end
        ind = find(startsWith(C,'T_') & contains(C,site_names{j}));
        if ~isempty(ind)
        for l = 1:length(altn)
            time = []; temp = []; 
            indind = find(endsWith(C(ind),alt(l,:)));
            if ~isempty(indind)
            for k = 1:length(indind)
                eval(['time = [time; ',char(C(ind(indind(k)))),'.data.time];']);
                eval(['temp = [temp; ',char(C(ind(indind(k)))),'.data.temp];']);
            end
            eval(['T_',site_names{j},'_',alt(l,:),'_time = [T_',site_names{j},'_',alt(l,:),'_time; time];'])
            eval(['T_',site_names{j},'_',alt(l,:),'_temp = [T_',site_names{j},'_',alt(l,:),'_temp; temp];'])
            end
        end
        end
    end
    clear time temp
end

for j = 1:length(site_names)
    if exist(['CT_',site_names{j},'_time'])
        eval(['CT_L1_',site_names{j},'(:,1) = CT_',site_names{j},'_time;'])
        eval(['CT_L1_',site_names{j},'(:,2) = CT_',site_names{j},'_temp;'])
        eval(['CT_L1_',site_names{j},'(:,3) = CT_',site_names{j},'_cond;'])
        eval(['CT_L1_',site_names{j},'(:,4) = CT_',site_names{j},'_pres;'])
        eval(['CT_L1_',site_names{j},'(:,5) = CT_',site_names{j},'_sal;'])
        eval(['CT_L1_',site_names{j},'(:,6) = CT_',site_names{j},'_dens;'])
    end
    if exist(['CTP_',site_names{j},'_time'])
        eval(['CTP_L1_',site_names{j},'(:,1) = CTP_',site_names{j},'_time;'])
        eval(['CTP_L1_',site_names{j},'(:,2) = CTP_',site_names{j},'_temp;'])
        eval(['CTP_L1_',site_names{j},'(:,3) = CTP_',site_names{j},'_cond;'])
        eval(['CTP_L1_',site_names{j},'(:,4) = CTP_',site_names{j},'_pres;'])
        eval(['CTP_L1_',site_names{j},'(:,5) = CTP_',site_names{j},'_sal;'])
        eval(['CTP_L1_',site_names{j},'(:,6) = CTP_',site_names{j},'_dens;'])
        eval(['CTP_L1_',site_names{j},'(:,7) = CTP_',site_names{j},'_depth;'])
    end
    if exist(['CTO_',site_names{j},'_time'])
        eval(['CTO_L1_',site_names{j},'(:,1) = CTO_',site_names{j},'_time;'])
        eval(['CTO_L1_',site_names{j},'(:,2) = CTO_',site_names{j},'_temp;'])
        eval(['CTO_L1_',site_names{j},'(:,3) = CTO_',site_names{j},'_cond;'])
        eval(['CTO_L1_',site_names{j},'(:,4) = CTO_',site_names{j},'_pres;'])
        eval(['CTO_L1_',site_names{j},'(:,5) = CTO_',site_names{j},'_oxy;'])
        eval(['CTO_L1_',site_names{j},'(:,6) = CTO_',site_names{j},'_sal;'])
        eval(['CTO_L1_',site_names{j},'(:,7) = CTO_',site_names{j},'_dens;'])
    end
    if exist(['CTPO_',site_names{j},'_time'])
        eval(['CTPO_L1_',site_names{j},'(:,1) = CTPO_',site_names{j},'_time;'])
        eval(['CTPO_L1_',site_names{j},'(:,2) = CTPO_',site_names{j},'_temp;'])
        eval(['CTPO_L1_',site_names{j},'(:,3) = CTPO_',site_names{j},'_cond;'])
        eval(['CTPO_L1_',site_names{j},'(:,4) = CTPO_',site_names{j},'_pres;'])
        eval(['CTPO_L1_',site_names{j},'(:,5) = CTPO_',site_names{j},'_oxy;'])
        eval(['CTPO_L1_',site_names{j},'(:,6) = CTPO_',site_names{j},'_sal;'])
        eval(['CTPO_L1_',site_names{j},'(:,7) = CTPO_',site_names{j},'_dens;'])
        eval(['CTPO_L1_',site_names{j},'(:,8) = CTPO_',site_names{j},'_depth;'])
    end
    if exist(['T2_',site_names{j},'_time'])
        eval(['T2_L1_',site_names{j},'(:,1) = T2_',site_names{j},'_time;'])
        eval(['T2_L1_',site_names{j},'(:,2) = T2_',site_names{j},'_temp;'])
    end
        if contains(site_names{j},'015')
            alt = ['001';'005';'010';'015']; altn = [1;5;10;15];
        elseif contains(site_names{j},'042') & ~contains(site_names{j},'TH')
            alt = ['001';'010';'020';'030';'035';'042']; altn = [1;10;20;30;35;42];
        elseif contains(site_names{j},'042') & contains(site_names{j},'TH')
            alt = ['001';'009';'010';'014';'020';'024';'030';'034';'035';'042'];
            altn = [1;9;10;14;20;24;30;34;35;42];
        elseif contains(site_names{j},'027')
            alt = ['001';'010';'015';'020';'027']; altn = [1;10;15;20;27];
        end
        for l = 1:length(altn)
            if exist(['T_',site_names{j},'_',alt(l,:),'_time'])
                eval(['T_L1_',site_names{j},'_',alt(l,:),'(:,1) = T_',site_names{j},'_',alt(l,:),'_time;'])
                eval(['T_L1_',site_names{j},'_',alt(l,:),'(:,2) = T_',site_names{j},'_',alt(l,:),'_temp;'])
            end
        end
end

clear *_15* *_16* *_17* *_18* *_19* *_20* *_21* *_22* *_23*
clear *_time *_temp *_cond *_sal *_pres *_dens *_oxy *_depth
clear i j k l ind indind C alt altn

% Add above for T_ files with altitude included
save Load_OCNMS_Processed_2000_2025.mat C* T*
