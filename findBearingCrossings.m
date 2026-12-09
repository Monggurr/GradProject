function [tCross, direction] = findBearingCrossings(t, bearing, target)
%FINDBEARINGCROSSINGS  방위가 지정 값(target)을 지나는 시각을 찾는다.
%
%   [tCross, direction] = findBearingCrossings(t, bearing, target)
%     t       : 시간 [s] (Nx1)
%     bearing : 방위 [deg] (Nx1, 0~360)
%     target  : 찾을 방위 [deg] (예: 5, -5 는 355 로 처리)
%
%     tCross    : 지정 방위에 위치한 시각 [s] (선형 보간)
%     direction : +1 = 방위가 증가하며 통과(시계방향), -1 = 감소하며 통과
%
%   0/360 도 경계를 넘어가는 경우(예: 358 → 2 도)도 올바르게 처리하며,
%   반대편(target+180 도)에서 생기는 ±180 점프는 통과로 보지 않는다.

    t = t(:); bearing = bearing(:);
    d = wrapTo180deg(bearing - target);     % target 과의 차이 (-180 ~ 180]

    d0 = d(1:end-1);  d1 = d(2:end);
    valid  = ~isnan(d0) & ~isnan(d1);
    signCh = (d0 .* d1 < 0) | (d0 == 0);
    notWrap = abs(d1 - d0) < 180;           % 반대편 ±180 점프 제외
    idx = find(valid & signCh & notWrap);

    % 마지막 샘플이 정확히 target 인 경우
    if ~isnan(d(end)) && d(end) == 0
        idx = [idx; numel(d)];
    end

    tCross = zeros(numel(idx), 1);
    direction = zeros(numel(idx), 1);
    for i = 1:numel(idx)
        k = idx(i);
        if d(k) == 0
            tCross(i) = t(k);
            if k < numel(d), direction(i) = sign(d(k+1));
            else,            direction(i) = sign(-d(k-1));
            end
        else
            frac = d(k) / (d(k) - d(k+1));     % 선형 보간
            tCross(i) = t(k) + frac * (t(k+1) - t(k));
            direction(i) = sign(d(k+1) - d(k));
        end
    end
end

function a = wrapTo180deg(a)
% 각도를 (-180, 180] 범위로 (Mapping Toolbox 없이)
    a = mod(a + 180, 360) - 180;
    a(a == -180) = 180;
end
