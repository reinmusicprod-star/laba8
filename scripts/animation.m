% Загрузка данных из Simulink
out = sim('Try_another');

% ===== ИЗВЛЕЧЕНИЕ ДАННЫХ =====
if isa(out.x, 'timeseries')
    xc = out.x.Data
    phi = out.phi.Data;
    t = out.x.Time;
else
    xc = out.x;
    phi = out.phi;
    
    if size(xc, 2) > 1
        t = xc(:, 1);
        xc = xc(:, 2);
        phi = phi(:, 2);
    else
        % Если нет времени - создаем с шагом 0.01 сек
        t = (0:length(xc)-1)' * 0.01;
    end
end

% ===== ПАРАМЕТРЫ =====
cart_width = 0.4;
cart_height = 0.2;


% ===== РЕАЛЬНОЕ ВРЕМЯ АНИМАЦИИ =====
% Определяем реальную длительность симуляции
if length(t) > 1
    sim_duration = t(end) - t(1);
else   
    sim_duration = length(xc) * 0.01; % оценка, если нет времени
end

disp(['=== РЕАЛЬНОЕ ВРЕМЯ ===']);
disp(['Длительность симуляции: ', num2str(sim_duration), ' сек']);
disp(['Количество кадров: ', num2str(length(t))]);

% ===== РАСЧЕТ ТОЧЕК МАЯТНИКА =====
xp = xc + l * sin(phi);
yp = cart_height/2 + l * cos(phi);

% ===== НАСТРОЙКА ГРАФИКИ =====
figure('Position', [100 100 800 500]);
axis equal;
hold on;
grid on;
xlabel('x, м'); 
ylabel('y, м');
title(['Анимация в реальном времени: ', num2str(sim_duration), ' сек']);

% Фон
plot([-2 2], [0 0], 'k', 'LineWidth', 3);
rectangle('Position', [-2 -0.5 4 0.1], 'FaceColor', [0.4 0.4 0.4]);

% Подвижные объекты
cart_rect = rectangle('Position', [xc(1)-cart_width/2 0 cart_width cart_height], ...
                     'FaceColor', [0.2 0.6 1], 'EdgeColor', 'k', 'LineWidth', 2);
pendulum_line = line([xc(1), xp(1)], [cart_height/2, yp(1)], ...
                    'LineWidth', 4, 'Color', [1 0.3 0.3]);
pendulum_circle_h = viscircles([xp(1), yp(1)], 0.07, ...
                              'Color', [0.9 0.1 0.1], 'LineWidth', 3);

axis([min(xc)-1 max(xc)+1 -0.5 max(yp)+0.3]);

% ===== ОСНОВНОЙ ЦИКЛ С РЕАЛЬНЫМ ВРЕМЕНЕМ =====
start_time = tic;  % Запускаем таймер

for k = 1:length(t)
    % Ждем, пока не наступит время для этого кадра
    if k > 1
        time_to_wait = t(k) - t(k-1);
        while toc(start_time) < t(k)
            pause(0.001);  % Короткие паузы для отзывчивости
        end
    end
    
    % Обновляем позицию каретки
    x_left = xc(k) - cart_width/2;
    set(cart_rect, 'Position', [x_left 0 cart_width cart_height]);
    
    % Обновляем маятник
    set(pendulum_line, 'XData', [xc(k), xp(k)], ...
                       'YData', [cart_height/2, yp(k)]);
    
    % Обновляем круг (удаляем старый, рисуем новый)
    delete(pendulum_circle_h);
    pendulum_circle_h = viscircles([xp(k), yp(k)], 0.07, ...
                                   'Color', [0.9 0.1 0.1], 'LineWidth', 3);
    
    % Обновляем отображение
    drawnow limitrate;
    
    % Индикация прогресса (опционально)
    if mod(k, 50) == 0
        elapsed = toc(start_time);
        remaining = sim_duration - elapsed;
        disp(['Прошло: ', num2str(elapsed, '%.1f'), ...
              ' сек | Осталось: ', num2str(remaining, '%.1f'), ' сек']);
    end
end

total_elapsed = toc(start_time);
disp(['=== ЗАВЕРШЕНО ===']);
disp(['Фактическое время анимации: ', num2str(total_elapsed, '%.2f'), ' сек']);
disp(['Время симуляции: ', num2str(sim_duration, '%.2f'), ' сек']);
disp(['Разница: ', num2str(total_elapsed - sim_duration, '%.2f'), ' сек']);

% Финальное сообщение
text(0, -0.3, ['Синхронизация: ', ...
               num2str(abs(total_elapsed - sim_duration), '%.3f'), ' сек'], ...
     'HorizontalAlignment', 'center', 'FontSize', 12, 'BackgroundColor', 'w');