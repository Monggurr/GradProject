function gps = readGPSFile(filename)
%READGPSFILE  GPS 파일을 읽어 표준 구조체로 반환한다.
%
%   gps = readGPSFile(filename)
%
%   ※ 파일 형식이 아직 정해지지 않아 이 함수는 비어 있습니다.
%     형식이 정해지면 이 함수 "안쪽만" 채우면 되고, 나머지 코드는 그대로 동작합니다.
%
%   반환 구조체 (나머지 코드가 기대하는 형식):
%     gps.t        Nx1 double  시간 [s] (오름차순, 두 파일이 같은 기준이어야 함.
%                              예: 당일 00:00:00 UTC 기준 초, 또는 POSIX time)
%     gps.lat      Nx1 double  위도 [deg] (북위 +)
%     gps.lon      Nx1 double  경도 [deg] (동경 +)
%     gps.heading  Nx1 double  (선택) 선수방위 [deg], 없으면 필드를 만들지 않음
%     gps.timeRef  (선택) t = 0 에 해당하는 시각 문자열, 예: '2026-12-09 00:00:00'
%                  → 결과를 실제 시각(시:분:초)으로 출력할 때 사용
%
%   예) NMEA($GPGGA/$GPRMC), CSV, u-blox 로그 등 형식에 맞춰 구현

    if ~exist(filename, 'file')
        error('readGPSFile:fileNotFound', '파일을 찾을 수 없습니다: %s', filename);
    end

    % ---------------- TODO: 파일 형식에 맞게 구현 ----------------
    error('readGPSFile:notImplemented', ...
        ['GPS 파일 읽기 방식이 아직 구현되지 않았습니다.\n' ...
         'readGPSFile.m 을 파일 형식에 맞게 채우거나, main.m 에서 cfg.useSampleData = true 로 실행하세요.']);
    % -------------------------------------------------------------

    % 구현 후 마지막에 아래 정리 과정을 거치도록 할 것
    gps = cleanGPS(gps); %#ok<UNRCH>
end

function gps = cleanGPS(gps)
% 열벡터화, 시간순 정렬, 중복 시간/결측치 제거
    f = {'t', 'lat', 'lon', 'heading'};
    for i = 1:numel(f)
        if isfield(gps, f{i}), gps.(f{i}) = gps.(f{i})(:); end
    end
    [gps.t, idx] = unique(gps.t);
    keep = ~isnan(gps.lat(idx)) & ~isnan(gps.lon(idx));
    idx = idx(keep);
    gps.t = gps.t(keep);
    gps.lat = gps.lat(idx);
    gps.lon = gps.lon(idx);
    if isfield(gps, 'heading'), gps.heading = gps.heading(idx); end
end
