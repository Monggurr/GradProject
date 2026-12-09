function [t, A, B] = syncTracks(gpsA, gpsB, dt)
%SYNCTRACKS  두 GPS 트랙을 겹치는 구간의 공통 시간축으로 보간한다.
%
%   [t, A, B] = syncTracks(gpsA, gpsB, dt)
%     dt : 시간 간격 [s]. 비우면 두 트랙 중 더 짧은 샘플 간격(중앙값) 사용
%     A, B : 필드 lat, lon (, heading) 을 가진 구조체 (t 와 같은 길이)

    if nargin < 3 || isempty(dt)
        dt = min(median(diff(gpsA.t)), median(diff(gpsB.t)));
    end

    t0 = max(gpsA.t(1),   gpsB.t(1));
    t1 = min(gpsA.t(end), gpsB.t(end));
    if t1 <= t0
        error('syncTracks:noOverlap', '두 GPS 데이터의 시간 구간이 겹치지 않습니다.');
    end
    t = (t0:dt:t1)';

    A = interpTrack(gpsA, t);
    B = interpTrack(gpsB, t);
    A.dt = dt;  B.dt = dt;   % 침로(COG) 계산 시 속도 산출용
end

function S = interpTrack(gps, t)
    S.lat = interp1(gps.t, gps.lat, t, 'linear');
    % 날짜변경선(±180도) 통과에 대비해 경도는 unwrap 후 보간
    lonU  = rad2deg(unwrap(deg2rad(gps.lon(:))));
    S.lon = mod(interp1(gps.t, lonU, t, 'linear') + 180, 360) - 180;
    if isfield(gps, 'heading') && ~isempty(gps.heading)
        % 각도는 sin/cos 로 보간 (359 → 1 도 넘어갈 때 오류 방지)
        s = interp1(gps.t, sind(gps.heading(:)), t, 'linear');
        c = interp1(gps.t, cosd(gps.heading(:)), t, 'linear');
        S.heading = mod(atan2d(s, c), 360);
    end
end
