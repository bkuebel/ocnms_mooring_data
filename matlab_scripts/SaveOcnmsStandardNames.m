
clear
S = load('Orig2001.mat');
C = fieldnames(S); dum = C;
C = strrep(C,'CA1','CA015'); C = strrep(C,'CA2','CA042');
C = strrep(C,'MB1','MB015'); C = strrep(C,'MB2','MB042');
% Note: changed TH2 rename from TH042 to TH031 because 
% ocnms_moorings_historical shows TH2 is on the 31-m isobath
% TH1 is on the 15-m isobath. TH031 stations will now exist for
% some instruments for 2000-2005. 08/04/23
C = strrep(C,'TH1','TH015'); C = strrep(C,'TH2','TH031');
C = strrep(C,'KL1','KL015'); C = strrep(C,'KL2','KL027');
C = strrep(C,'CE1','CE015'); C = strrep(C,'CE2','CE042');
for i = 1:length(C)
    depth = C{i}(end-1:end);
    new_depth = ['0' num2str(round(str2num(depth)/5) * 5)];
    if new_depth == '0'; new_depth = '01'; end
    if length(new_depth) < 3
        new_depth = ['0' new_depth];
    end
    C{i} = C{i}(1:end-2);
    C{i} = append(C{i},new_depth);
end
for i = 1:length(C)
    eval([C{i},' = struct([]);'])
    eval([C{i},' = S.',dum{i},';'])
end
clear C dum i S ans depth new_depth
save('2001.mat')

clear
S = load('Orig2002.mat');
C = fieldnames(S); dum = C;
C = strrep(C,'CA1','CA015'); C = strrep(C,'CA2','CA042');
C = strrep(C,'MB1','MB015'); C = strrep(C,'MB2','MB042');
C = strrep(C,'TH1','TH015'); C = strrep(C,'TH2','TH031');
C = strrep(C,'KL1','KL015'); C = strrep(C,'KL2','KL027');
C = strrep(C,'CE1','CE015'); C = strrep(C,'CE2','CE042');
for i = 1:length(C)
    if startsWith(C{i},'T')
    depth = C{i}(end-1:end);
    new_depth = ['0' num2str(round(str2num(depth)/5) * 5)];
    if new_depth == '0'; new_depth = '01'; end
    if length(new_depth) < 3
        new_depth = ['0' new_depth];
    end
        C{i} = C{i}(1:end-2);
        C{i} = append(C{i},new_depth);
    else
        if endsWith(C{i},'999')
            if contains(C{i},'KL027')
                new_depth = '023';
            else
                new_depth = '038';
            end
            C{i} = C{i}(1:end-3);
            C{i} = append(C{i},new_depth);
        end
    end
end
for i = 1:length(C)
    eval([C{i},' = struct([]);'])
    eval([C{i},' = S.',dum{i},';'])
end
clear C dum i S ans depth new_depth
save('2002.mat')

clear
S = load('Orig2003.mat');
C = fieldnames(S); dum = C;
C = strrep(C,'CA1','CA015'); C = strrep(C,'CA2','CA042');
C = strrep(C,'MB1','MB015'); C = strrep(C,'MB2','MB042');
C = strrep(C,'TH1','TH015'); C = strrep(C,'TH2','TH031');
C = strrep(C,'KL1','KL015'); C = strrep(C,'KL2','KL027');
C = strrep(C,'CE1','CE015'); C = strrep(C,'CE2','CE042');
for i = 1:length(C)
    if startsWith(C{i},'T')
    depth = C{i}(end-1:end);
    new_depth = ['0' num2str(round(str2num(depth)/5) * 5)];
    if new_depth == '0'; new_depth = '01'; end
    if length(new_depth) < 3
        new_depth = ['0' new_depth];
    end
        C{i} = C{i}(1:end-2);
        C{i} = append(C{i},new_depth);
    else
        if endsWith(C{i},'999')
            if contains(C{i},'KL027')
                new_depth = '023';
            else
                new_depth = '038';
            end
            C{i} = C{i}(1:end-3);
            C{i} = append(C{i},new_depth);
        end
    end
end
for i = 1:length(C)
    eval([C{i},' = struct([]);'])
    eval([C{i},' = S.',dum{i},';'])
end
clear C dum i S ans depth new_depth
save('2003.mat')

clear
S = load('Orig2004.mat');
C = fieldnames(S); dum = C;
C = strrep(C,'CA1','CA015'); C = strrep(C,'CA2','CA042');
C = strrep(C,'MB1','MB015'); C = strrep(C,'MB2','MB042');
C = strrep(C,'TH1','TH015'); C = strrep(C,'TH2','TH031');
C = strrep(C,'KL1','KL015'); C = strrep(C,'KL2','KL027');
C = strrep(C,'CE1','CE015'); C = strrep(C,'CE2','CE042');
for i = 1:length(C)
    if startsWith(C{i},'T')
    depth = C{i}(end-1:end);
    new_depth = ['0' num2str(round(str2num(depth)/5) * 5)];
    if new_depth == '0'; new_depth = '01'; end
    if length(new_depth) < 3
        new_depth = ['0' new_depth];
    end
        C{i} = C{i}(1:end-2);
        C{i} = append(C{i},new_depth);
    else
        if endsWith(C{i},'999')
            if contains(C{i},'KL027')
                new_depth = '023';
            else
                new_depth = '038';
            end
            C{i} = C{i}(1:end-3);
            C{i} = append(C{i},new_depth);
        elseif endsWith(C{i},'SS')
            if contains(C{i},'KL027')
                new_depth = '023';
            else
                new_depth = '038';
            end
            C{i} = C{i}(1:end-2);
            C{i} = append(C{i},new_depth);
        end
    end
end
for i = 1:length(C)
    eval([C{i},' = struct([]);'])
    eval([C{i},' = S.',dum{i},';'])
end
clear C dum i S ans depth new_depth
save('2004.mat')

clear
S = load('Orig2005.mat');
C = fieldnames(S); dum = C;
C = strrep(C,'CA1','CA015'); C = strrep(C,'CA2','CA042');
C = strrep(C,'MB1','MB015'); C = strrep(C,'MB2','MB042');
C = strrep(C,'TH1','TH015'); C = strrep(C,'TH2','TH031');
C = strrep(C,'KL1','KL015'); C = strrep(C,'KL2','KL027');
C = strrep(C,'CE1','CE015'); C = strrep(C,'CE2','CE042');
for i = 1:length(C)
    if startsWith(C{i},'T')
    depth = C{i}(end-1:end);
    new_depth = ['0' num2str(round(str2num(depth)/5) * 5)];
    if new_depth == '0'; new_depth = '01'; end
    if length(new_depth) < 3
        new_depth = ['0' new_depth];
    end
        C{i} = C{i}(1:end-2);
        C{i} = append(C{i},new_depth);
    else
        if endsWith(C{i},'BB')
            new_depth = '001';
        elseif endsWith(C{i},'SS')
            if contains(C{i},'KL027')
                new_depth = '023';
            else
                new_depth = '038';
            end
        end
        C{i} = C{i}(1:end-2);
        C{i} = append(C{i},new_depth);
    end
end
for i = 1:length(C)
    eval([C{i},' = struct([]);'])
    eval([C{i},' = S.',dum{i},';'])
end
clear C dum i S ans depth new_depth
save('2005.mat')


