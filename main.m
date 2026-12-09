%% main.m
% GPS 파일 두 개(기준점 A, 대상점 B)를 읽어
%   1) 두 지점 사이의 상대거리
%   2) A에서 본 B의 방위(진방위 또는 상대방위)
% 를 각각 별도 그래프로 그리고,
% 사용자가 지정한 방위(예: 5도)에 B가 위치하는 시각을 찾아 출력한다.
%
% 사용법: 아래 "사용자 설정"을 고친 뒤 실행 (F5 또는 >> main)

clear; clc; close all;

%% ===================== 사용자 설정 =====================
cfg.useSampleData = true;           % true: 예제 데이터로 실행 / false: 실제 GPS 파일 사용
cfg.fileA = 'data/gps_A.txt';       % 기준점(관측자) GPS 파일
cfg.fileB = 'data/gps_B.txt';       % 대상점 GPS 파일

cfg.targetBearing = 5;              % 찾고 싶은 방위 [deg] (여러 개 가능, 예: [5 90 -5])
cfg.bearingMode   = 'true';         % 'true'     : 진방위 (진북 기준, 0~360)
                                    % 'relative' : 상대방위 (A의 선수방위/침로 기준, 0~360)
cfg.minSpeedForCOG = 0.5;           % 'relative'에서 heading이 없을 때 침로(COG) 계산 최소 속도 [m/s]
cfg.dt = [];                        % 동기화 시간 간격 [s] (비우면 자동)
cfg.doPlot = true;                  % 그래프 표시 여부
%% =======================================================

%% 1. GPS 데이터 읽기
if cfg.useSampleData
    [gpsA, gpsB] = generateSampleGPS();
else
    gpsA = readGPSFile(cfg.fileA);
    gpsB = readGPSFile(cfg.fileB);
end

%% 2. 두 트랙을 공통 시간축으로 동기화
[t, A, B] = syncTracks(gpsA, gpsB, cfg.dt);

%% 3. 상대거리 / 방위 계산
geo = computeRelativeGeometry(A, B, cfg.bearingMode, cfg.minSpeedForCOG);

%% 4. 지정 방위에 위치하는 시각 탐색
results = struct('target', {}, 'tCross', {}, 'direction', {}, 'range', {});
for k = 1:numel(cfg.targetBearing)
    [tc, dir] = findBearingCrossings(t, geo.bearing, cfg.targetBearing(k));
    results(k).target    = mod(cfg.targetBearing(k), 360);
    results(k).tCross    = tc;
    results(k).direction = dir;
    results(k).range     = interp1(t, geo.range, tc);
end

%% 5. 결과 출력
printCrossings(results, gpsA, cfg.bearingMode);

%% 6. 그래프
if cfg.doPlot
    plotRelativeGeometry(t, geo, results, cfg.bearingMode);
end
