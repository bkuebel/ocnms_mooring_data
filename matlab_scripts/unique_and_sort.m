function [B,I] = unique_and_sort(A);            

[C,IA,~] = unique(A);   % C = A(IA);

bad = find(C(2:end) < C(1:end-1));
if ~isempty(bad)
    all_bad = find(C(bad:end) < C(bad-1));
    C(bad+all_bad-1) = [];
    IA(bad+all_bad-1) = [];
end

I = IA;
B = C;
