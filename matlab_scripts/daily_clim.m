function [N,daily_mean,stddev,ci] = daily_clim(conf,data,time,mean_window,varargin)

addpath('~/Desktop/NHLine/ADCP_OOI')

if nargin == 4
    window_start = 1;
    window_end = 365;
else
    window_start = varargin{1};
    window_end = varargin{2};
end
if conf > 1
    conf = conf/100;
end
% Calculate means for each year day for an annual climatology 
% and confidence intervals on mean values
window = mean_window;    % Number of days for moving mean window to calculate
                         % daily mean values from as in Hobday et al.
                         % Set to 0 if using daily means w/o moving average
dt = mean(diff(time));      % Account for input time different than daily
if dt < 1
    window = window * 1/dt;
end
if window > 0
    data = movmean(data,window,'omitnan');
end
ref_yrday = datenum(2000,01,01):1:datenum(2000,12,31); 
time_yrday = cellstr(datestr(time,6)); 
N = NaN(length(ref_yrday),1); 
Nstar = NaN(length(ref_yrday),1); 
daily_mean = NaN(length(ref_yrday),1); 
stddev = NaN(length(ref_yrday),1); 
ci = NaN(length(ref_yrday),2); 
alpha = 1-conf; pLo = alpha/2; pUp = 1-alpha/2;
    for i = 1:366
        ind = find(strcmp(time_yrday,datestr(ref_yrday(i),6)));
        good = find(~isnan(data(ind)));
        Y = data(ind(good));
        [edofart,~] = edof(Y,Y,length(Y),0.4*length(Y),0.8*length(Y));
        Nstar(i) = floor(edofart); 
        N(i) = Nstar(i);
        if ~isempty(ind)
            data_ind = data(ind);
            daily_mean(i) = mean(data_ind,'omitnan');
            stddev(i) = std(data_ind,'omitnan');
            se = std(data_ind,'omitnan')/sqrt(N(i));
            crit = tinv([pLo pUp],N(i)-1);
            ci(i,:) = daily_mean(i) + crit*se;
        end
    end
N = [N(1:59); N(61:366)];
daily_mean = [daily_mean(1:59); daily_mean(61:366)];
stddev = [stddev(1:59); stddev(61:366)];
ci = [ci(1:59,:); ci(61:366,:)];

% Use provided windows of days over which to perform averaging to crop time
% series
N = N(window_start:window_end);
daily_mean = daily_mean(window_start:window_end);
stddev = stddev(window_start:window_end);
ci = ci(window_start:window_end,:);
