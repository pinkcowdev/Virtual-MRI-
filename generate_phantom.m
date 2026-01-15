function phantom = generate_phantom(type, matrix_size, structure_size)
    % type: which phantom to generate ('phantom1' or 'phantom2')
    % matrix_size: output image size (N x N)
    % structure_size: controls size of inserted shapes

    % Generates a base circular phantom and adds shapes depending on type.

    % Base background (circle with intensity 0.5)
    big_radius = matrix_size/2 - 10;
    phantom = draw_circle(matrix_size, big_radius, [], 0.5);

    switch lower(type)
        case 'phantom1'
            % rectangle
            width = structure_size;
            height = 5 * structure_size;
            rect = draw_rectangle(matrix_size, [width, height], [], 1.0);
            phantom(rect > 0) = 1.0;


        case 'phantom2'
            % 5 circles 
            num_circles = 5;                  
            max_radius = structure_size;      
            radii = linspace(max_radius/num_circles, max_radius, num_circles); 
            center_y = matrix_size / 2;       

            spacing = big_radius * 0.15; 

            % Leftmost circle x-position
            cx = -big_radius + spacing + radii(1);  

            % Draw circles left to right
            for i = 1:num_circles
                circle = draw_circle(matrix_size, radii(i), [cx + big_radius, center_y], 1.0);
                phantom(circle > 0) = 1.0;  
                cx = cx + 2*radii(i) + spacing;
            end


        otherwise
            error('Unknown phantom type. Use ''phantom1'' or ''phantom2''.');
    end
end
