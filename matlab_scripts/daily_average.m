function [time_daily,x_daily] = daily_average(time,x)

time_temp = time(1):1:time(end);
x_daily = NaN(1,length(time_temp));
time_daily = NaN(1,length(time_temp));
for i = 1:length(time_temp)-1
    ind = find(time > time_temp(i) & time < time_temp(i+1)); 
    x_daily(i) = nanmean(x(ind));
    time_daily(i) = nanmean(time(ind));
end
x_daily(i+1) = nanmean(x(ind(end)+1:end));
time_daily(i+1) = nanmean(time(ind(end)+1:end));