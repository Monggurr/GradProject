function geo = computeRelativeGeometry(A, B, bearingMode, minSpeedForCOG)
%COMPUTERELATIVEGEOMETRY  A 기준 B의 상대거리와 방위 계산.
%
%   geo = computeRelativeGeometry(A, B, bearingMode, minSpeedForCOG)
%     A, B           : syncTracks 의 출력 (같은 시간축)
%     bearingMode    : 'true'     → 진방위 (진북 기준, 0~360 deg)
%                      'relative' → 상대방위 (A 선수방위 기준, 0~360 deg, 시계방향)
%     minSpeedForCOG : heading 이 없을 때 GPS 침로를 쓸 최소 속도 [m/s]
%
%   geo.range       상대거리 [m]   (Haversine, 구면 지구)
%   geo.trueBearing 진방위   [deg]
%   geo.bearing     bearingMode 에 따른 방위 [deg] (그래프/탐색에 사용)
%   geo.heading     A 의 기준 방향 [deg] ('relative' 일 때)

    if nargin < 3 || isempty(bearingMode), bearingMode = 'true'; end
    if nargin < 4 || isempty(minSpeedForCOG), minSpeedForCOG = 0.5; end

    R = 6371008.8;   % 지구 평균 반경 [m]

    lat1 = deg2rad(A.lat); lon1 = deg2rad(A.lon);
    lat2 = deg2rad(B.lat); lon2 = deg2rad(B.lon);
    dlat = lat2 - lat1;    dlon = lon2 - lon1;

    % 거리 (Haversine)
    h = sin(dlat/2).^2 + cos(lat1).*cos(lat2).*sin(dlon/2).^2;
    geo.range = 2 * R * asin(min(1, sqrt(h)));

    % 진방위 (A → B 초기 대권방위)
    y = sin(dlon) .* cos(lat2);
    x = cos(lat1).*sin(lat2) - sin(lat1).*cos(lat2).*cos(dlon);
    geo.trueBearing = mod(rad2deg(atan2(y, x)), 360);

    switch lower(bearingMode)
        case 'true'
            geo.heading = [];
            geo.bearing = geo.trueBearing;
        case 'relative'
            if isfield(A, 'heading') && ~isempty(A.heading)
                hdg = A.heading;
            else
                hdg = courseOverGround(A, R, minSpeedForCOG);
            end
            geo.heading = hdg;
            geo.bearing = mod(geo.trueBearing - hdg, 360);
        otherwise
            error('computeRelativeGeometry:mode', ...
                'bearingMode 는 ''true'' 또는 ''relative'' 이어야 합니다.');
    end
end

function cog = courseOverGround(A, R, minSpeed)
% heading 정보가 없을 때 연속된 GPS 위치로 침로(COG)를 계산.
% 속도가 너무 느린 구간은 직전 유효값을 유지한다.
    n = numel(A.lat);
    lat = deg2rad(A.lat); lon = deg2rad(A.lon);
    dlat = diff(lat); dlon = diff(lon);
    y = sin(dlon) .* cos(lat(2:end));
    x = cos(lat(1:end-1)).*sin(lat(2:end)) - sin(lat(1:end-1)).*cos(lat(2:end)).*cos(dlon);
    c = mod(rad2deg(atan2(y, x)), 360);
    h = sin(dlat/2).^2 + cos(lat(1:end-1)).*cos(lat(2:end)).*sin(dlon/2).^2;
    speed = 2 * R * asin(min(1, sqrt(h))) / A.dt;   % [m/s] (syncTracks 의 일정 간격 dt)
    c(speed < minSpeed) = NaN;

    cog = [c; c(end)];
    % NaN 은 직전 유효값으로 채움
    last = NaN;
    for k = 1:n
        if isnan(cog(k)), cog(k) = last; else, last = cog(k); end
    end
    % 맨 앞이 NaN 이면 첫 유효값으로 채움
    firstValid = find(~isnan(cog), 1);
    if isempty(firstValid)
        error('computeRelativeGeometry:noCOG', ...
            'A 가 거의 움직이지 않아 침로를 계산할 수 없습니다. heading 데이터가 필요합니다.');
    end
    cog(1:firstValid-1) = cog(firstValid);
end
