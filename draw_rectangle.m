function img = draw_rectangle(matrix_size, rect_size, center, intensity)
    % matrix_size: output image size (N x N)
    % rect_size: [width, height] of rectangle
    % center: [x,y] center of rectangle
    % intensity: pixel value inside rectangle

    % Draws a filled rectangle.

    if nargin < 4, intensity = 1.0; end  % default intensity 
    if nargin < 3 || isempty(center)  % default center 
        center = [matrix_size/2, matrix_size/2];
    end

    img = zeros(matrix_size);  % blank image 
    half_w = round(rect_size(1)/2);  % half width
    half_h = round(rect_size(2)/2);  % half height 

    % Clamp rectangle bounds to image 
    x1 = max(center(1) - half_w, 1);
    x2 = min(center(1) + half_w, matrix_size);
    y1 = max(center(2) - half_h, 1);
    y2 = min(center(2) + half_h, matrix_size);

    img(y1:y2, x1:x2) = intensity;  % fill rectangle 
end