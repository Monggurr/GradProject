function [gpsA, gpsB] = generateSampleGPS()
%GENERATESAMPLEGPS  코드 동작 확인용 가상 GPS 데이터 생성.
%   A: 북쪽으로 8 m/s 이동 (1 s 간격)
%   B: 동쪽으로 5 m/s 이동 (2 s 간격, 0.5 s 어긋난 시각) + 약간의 GPS 잡음
%   → A에서 본 B의 방위가 약 333도 → 0 → 5 → ... → 90도 이상으로 변한다.

    R = 6371008.8;                     % 지구 평균 반경 [m]
    lat0 = 35.00; lon0 = 129.00;       % A 시작점
    m2lat = @(m) rad2deg(m / R);
    m2lon = @(m, lat) rad2deg(m ./ (R * cosd(lat)));

    % --- A (기준점) ---
    gpsA.t = (0:1:1800)';
    northA = 8 * gpsA.t;
    gpsA.lat = lat0 + m2lat(northA);
    gpsA.lon = lon0 + zeros(size(gpsA.t));
    gpsA.heading = zeros(size(gpsA.t));    % 정북 진행
    gpsA.timeRef = '2026-12-09 09:00:00';

    % --- B (대상점) ---
    rng_state = rand('state'); rand('state', 1); randn('state', 1); %#ok<RAND>
    gpsB.t = (0.5:2:1800)';
    northB = 5000 + zeros(size(gpsB.t));  % A 시작점에서 북쪽 5 km
    eastB  = -2500 + 5 * gpsB.t;          % 서쪽 2.5 km 에서 동쪽으로 진행
    noise  = 2;                           % GPS 잡음 [m]
    gpsB.lat = lat0 + m2lat(northB + noise * randn(size(gpsB.t)));
    gpsB.lon = lon0 + m2lon(eastB + noise * randn(size(gpsB.t)), gpsB.lat);
    rand('state', rng_state); %#ok<RAND>
end
