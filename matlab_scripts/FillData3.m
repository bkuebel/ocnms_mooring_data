function dataOut = FillData3(timeIn,dataIn,maxGap,timeOut)

% maxGap - maximum allowable gap in data (usually 1.5 days)
% timeStep - timeStep for interpolated time series (days)

% Interpolate to timeStep while retaining large data gaps
bad = find(timeIn(2:end)-timeIn(1:end-1) > maxGap); 
dum = interp1(timeIn,dataIn,timeOut);
for i = 1:length(bad)
    ind = find(timeOut > timeIn(bad(i)) & timeOut < timeIn(bad(i)+1));
    dum(ind) = NaN;
end
dataOut = dum; 
end