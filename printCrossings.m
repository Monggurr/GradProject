function printCrossings(results, gpsA, bearingMode)
%PRINTCROSSINGS  지정 방위 통과 시각을 명령창에 표로 출력한다.

    if strcmpi(bearingMode, 'relative'), name = '상대방위'; else, name = '진방위'; end

    timeRef = [];
    if isfield(gpsA, 'timeRef') && ~isempty(gpsA.timeRef) && exist('datetime', 'class')
        timeRef = datetime(gpsA.timeRef, 'InputFormat', 'yyyy-MM-dd HH:mm:ss');
    end

    for k = 1:numel(results)
        r = results(k);
        fprintf('\n=== %s %.2f deg 에 위치한 시각 ===\n', name, r.target);
        if isempty(r.tCross)
            fprintf('  해당 방위를 지나는 시점이 없습니다.\n');
            continue;
        end
        fprintf('  %-4s %-14s %-14s %-12s %s\n', 'No', '시간 [s]', '시각', '거리 [m]', '통과 방향');
        for i = 1:numel(r.tCross)
            if isempty(timeRef)
                clock = secToHMS(r.tCross(i));
            else
                clock = char(timeRef + seconds(r.tCross(i)), 'HH:mm:ss.SS');
            end
            if r.direction(i) > 0, dirStr = '증가(시계방향)'; else, dirStr = '감소(반시계방향)'; end
            fprintf('  %-4d %-14.2f %-14s %-12.1f %s\n', i, r.tCross(i), clock, r.range(i), dirStr);
        end
    end
    fprintf('\n');
end

function s = secToHMS(sec)
% datetime 이 없을 때(Octave 등) 초 → hh:mm:ss.ss (t=0 기준 경과 시간)
    h = floor(sec / 3600);
    m = floor(mod(sec, 3600) / 60);
    s = sprintf('%02d:%02d:%05.2f', h, m, mod(sec, 60));
end
