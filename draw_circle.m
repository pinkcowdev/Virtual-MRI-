function img = draw_circle(matrix_size, radius, center, intensity)
    % matrix_size: output image size (N x N)
    % radius: circle radius in pixels
    % center: [x,y] center position
    % intensity: pixel value inside circle

    % Draws a filled circle.

    if nargin < 4, intensity = 1.0; end  % default intensity 
    if nargin < 3 || isempty(center)  % default center 
        center = [matrix_size/2, matrix_size/2];
    end
    [X, Y] = meshgrid(1:matrix_size, 1:matrix_size);  % pixel grid
    dist = sqrt((X - center(1)).^2 + (Y - center(2)).^2);  % distance map
    img = zeros(matrix_size);  % blank image
    img(dist <= radius) = intensity;  % fill inside circle 
end