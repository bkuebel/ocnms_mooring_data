function [timeOut,dataOut] = FillData2(timeIn,dataIn,maxGap,timeStep)

% maxGap - maximum allowable gap in data (usually 1.5 days)
% timeStep - timeStep for interpolated time series (days)
% if timeStep = 0, don't interpolate 

if timeStep > 0
    timeOut = timeIn(1):timeStep:timeIn(end);
    dum = interp1(timeIn,dataIn,timeOut);
else
    timeOut = timeIn;
    dum = dataIn;
end
% Interpolate to timeStep while retaining large data gaps
bad = find(timeIn(2:end)-timeIn(1:end-1) > maxGap); 
for i = 1:length(bad)
    ind = find(timeOut > timeIn(bad(i)) & timeOut < timeIn(bad(i)+1));
    dum(ind) = NaN;
end
dataOut = dum; 
end