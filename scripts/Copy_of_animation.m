matlab
% Самый простой вариант для переменных x и phi
cart_width = 0.4;
cart_height = 0.2;
x=out.x;

% Расчет (предполагаем, что x и phi уже загружены)
xp = x + l * sin(phi);
yp = cart_height/2 + l * cos(phi);

% Создание анимации
figure;
hold on; grid on; axis equal;

% Автоматические границы
margin = 1;
axis([min(x)-margin max(x)+margin -0.5 max(yp)+0.5]);

% Рельсы
plot([-100 100], [0 0], 'k-', 'LineWidth', 3);

% Создание объектов
cart_rect = rectangle('Position', [x(1)-cart_width/2 0 cart_width cart_height], ...
                      'FaceColor', 'blue');
pendulum_line = plot([x(1), xp(1)], [cart_height/2, yp(1)], 'r-', 'LineWidth', 2);
pendulum_mass = plot(xp(1), yp(1), 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');

% Быстрая анимация (каждый 10-й кадр)
for k = 1:10:length(x)
    set(cart_rect, 'Position', [x(k)-cart_width/2 0 cart_width cart_height]);
    set(pendulum_line, 'XData', [x(k), xp(k)], 'YData', [cart_height/2, yp(k)]);
    set(pendulum_mass, 'XData', xp(k), 'YData', yp(k));
    drawnow;
end