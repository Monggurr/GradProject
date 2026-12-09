# GradProject

GPS 데이터 두 개(기준점 A, 대상점 B)를 읽어 다음을 수행하는 MATLAB 코드입니다.

1. 두 지점 사이의 **상대거리** 그래프 (Figure 1)
2. A에서 본 B의 **방위** 그래프 (Figure 2, 진방위 또는 상대방위)
3. 사용자가 지정한 방위(예: 5°)에 B가 위치하는 **시각** 출력 (+ 그 시점의 거리, 통과 방향)

## 실행 방법

MATLAB에서 이 폴더를 열고 `main.m`의 **사용자 설정**을 고친 뒤 실행합니다.

```matlab
cfg.useSampleData = true;     % 예제 데이터로 실행 (GPS 파일 읽기 구현 전)
cfg.targetBearing = 5;        % 찾을 방위 [deg], 여러 개 가능: [5 90 355]
cfg.bearingMode   = 'true';   % 'true' = 진방위, 'relative' = 상대방위(A 선수 기준)
```

출력 예시:

```
=== 진방위 5.00 deg 에 위치한 시각 ===
  No   시간 [s]     시각         거리 [m]   통과 방향
  1    515.29       09:08:35.29  881.4      증가(시계방향)
```

## 파일 구성

| 파일 | 역할 |
|---|---|
| `main.m` | 실행 스크립트 (설정 → 읽기 → 동기화 → 계산 → 출력 → 그래프) |
| `readGPSFile.m` | GPS 파일 읽기 — **아직 미구현 (TODO)** |
| `generateSampleGPS.m` | 테스트용 가상 GPS 데이터 |
| `syncTracks.m` | 두 트랙을 공통 시간축으로 보간 |
| `computeRelativeGeometry.m` | 상대거리(Haversine), 진방위/상대방위 계산 |
| `findBearingCrossings.m` | 지정 방위 통과 시각 탐색 (선형 보간, 0/360° 경계 처리) |
| `printCrossings.m` | 결과 표 출력 |
| `plotRelativeGeometry.m` | 거리·방위 그래프 (별도 figure) |

## GPS 파일 읽기 (TODO)

`readGPSFile.m`만 파일 형식에 맞게 채우면 나머지는 그대로 동작합니다. 반환 형식:

| 필드 | 내용 |
|---|---|
| `gps.t` | 시간 [s], N×1 (두 파일이 같은 기준) |
| `gps.lat`, `gps.lon` | 위도·경도 [deg] |
| `gps.heading` | (선택) 선수방위 [deg] — 없으면 상대방위 모드에서 GPS 침로(COG)로 대체 |
| `gps.timeRef` | (선택) t = 0의 실제 시각, 예: `'2026-12-09 09:00:00'` |

## 참고

- 별도 툴박스(Mapping Toolbox 등) 없이 기본 MATLAB만으로 동작합니다.
- 거리는 구면 지구(반경 6,371,008.8 m) 가정의 Haversine 공식, 방위는 대권 초기방위입니다.
