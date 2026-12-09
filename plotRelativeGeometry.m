function plotRelativeGeometry(t, geo, results, bearingMode)
%PLOTRELATIVEGEOMETRY  상대거리와 방위를 각각 별도 figure 로 그린다.
%   지정 방위 통과 시점은 두 그래프 모두에 표시한다.

    if strcmpi(bearingMode, 'relative'), name = '상대방위'; else, name = '진방위'; end
    tMin = t / 60;   % 가로축: 경과 시간 [min]

    allT = vertcat(results.tCross);

    %% Figure 1: 상대거리
    figure('Name', '상대거리', 'NumberTitle', 'off');
    plot(tMin, geo.range / 1000, 'b-', 'LineWidth', 1.2); hold on; grid on;
    if ~isempty(allT)
        plot(allT / 60, interp1(t, geo.range, allT) / 1000, 'ro', ...
            'MarkerFaceColor', 'r', 'MarkerSize', 7);
        legend('상대거리', '지정 방위 통과 시점', 'Location', 'best');
    end
    xlabel('시간 [min]'); ylabel('상대거리 [km]');
    title('두 지점 간 상대거리');

    %% Figure 2: 방위
    figure('Name', name, 'NumberTitle', 'off');
    b = geo.bearing;
    jump = [false; abs(diff(b)) > 180];   % 0/360 경계에서 선이 세로로 이어지지 않도록
    tPlot = tMin; tPlot(jump) = NaN; b(jump) = NaN;
    hb = plot(tPlot, b, 'b-', 'LineWidth', 1.2); hold on; grid on;
    ylim([0 360]); yticks(0:45:360);

    colors = lines(numel(results) + 1);   % 1번 색(파랑)은 방위 곡선용
    colors = colors(2:end, :);
    h = []; lbl = {};
    for k = 1:numel(results)
        r = results(k);
        hl = plot([tMin(1) tMin(end)], [r.target r.target], '--', ...
            'Color', colors(k, :), 'LineWidth', 1);
        if ~isempty(r.tCross)
            plot(r.tCross / 60, r.target * ones(size(r.tCross)), 'o', ...
                'Color', colors(k, :), 'MarkerFaceColor', colors(k, :), 'MarkerSize', 7);
            for i = 1:numel(r.tCross)
                text(r.tCross(i) / 60, r.target, sprintf('  %.1f s', r.tCross(i)), ...
                    'Color', colors(k, :), 'VerticalAlignment', 'bottom');
            end
        end
        h(end+1) = hl; lbl{end+1} = sprintf('지정 방위 %.1f°', r.target); %#ok<AGROW>
    end
    legend([hb, h], [{name}, lbl], 'Location', 'best');
    xlabel('시간 [min]'); ylabel([name ' [deg]']);
    title(['A 에서 본 B 의 ' name]);
end
