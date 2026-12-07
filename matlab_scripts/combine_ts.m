function varargout = combine_ts(v1,v2,varargin)

% Combines two time series using the non-NaN values from the primary
% time series, v1, then filling any gaps with non-NaN values from the
% secondary time series, v2, to create time series v3. Created when working
% with the OCNMS data, which has multiple instruments at some locations,
% with SBE instruments a higher priority for temperature than Tidbit sensors.

% Time series v1 and v2 are on the same timebase (processed and averaged OCNMS data)
nargin = length(varargin);
if nargin == 0
    bad = find(isnan(v1));
    fillBad = find(~isnan(v2(bad)));
    v3 = v1; 
    v3(bad(fillBad)) = v2(bad(fillBad));
    varargout{1} = v3;
    
% Time series v1 and v2 are not on the same timebase and need to be
% combined without interpolating (raw OCNMS data)
else
    t1 = varargin{1}; t2 = varargin{2}; 
    if min(t2) < min(t1) & max(t2) > max(t1)
        [C,IA,IB]=intersect(t1,t2);
        fillGaps1 = find(t2 < t1(IA(1)));
        fillGaps2 = find(t2 > t1(IA(end)));
        t3 = [t2(fillGaps1); t1; t2(fillGaps2)];
        v3 = [v2(fillGaps1); v1; v2(fillGaps2)];
    elseif min(t2) < min(t1)
        [C,IA,IB]=intersect(t1,t2);
        if ~isempty(IA)
            fillGaps = find(t2 < t1(IA(1)));
            t3 = [t2(fillGaps); t1];
            v3 = [v2(fillGaps); v1];
        else
            t3 = [t2; t1];
            v3 = [v2; v1];
        end
    elseif max(t2) > max(t1)
        [C,IA,IB]=intersect(t1,t2);
        if ~isempty(IA)
            fillGaps = find(t2 > t1(IA(end)));
            t3 = [t1; t2(fillGaps)];
            v3 = [v1; v2(fillGaps)];
        else
            t3 = [t1; t2];
            v3 = [v1; v2];
        end
    else
        t3 = t1;
        v3 = v1; 
    end
    varargout{1} = v3; varargout{2} = t3;
end
