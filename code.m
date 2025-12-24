% importing images
images = {'cancer_image_1.png', 'cancer_image_2.png'};
thresholds = [117, 105]; % using thresholds
for i = 1:length(images)
    % using imread for loading images
    image = imread(images{i});
    figure('Units', 'normalized', 'Position', [0.1, 0.1, 0.8, 0.8]);
    imshow(image, 'InitialMagnification', 'fit');
    title(['Original Image: ', images{i}], 'Interpreter', 'none');    
    % converting image to grayscale
    gray_image = rgb2gray(image);    
    % inverting grayscale images
    inverted_image = imcomplement(gray_image);    
    % using threshold on inverted image to segment dark regions
    dark_mask = inverted_image > thresholds(i);    
    % using mask for morphological operations
    se = strel('disk', 3);
    dark_mask = imclose(dark_mask, se);
    dark_mask = imopen(dark_mask, se);    
    % Labelling
    [labels, num_labels] = bwlabel(dark_mask);    
    % Identifying the largest clustered area
    stats = regionprops(labels, 'Area', 'BoundingBox');
    if num_labels > 0
        areas = [stats.Area];
        [~, max_area_index] = max(areas);
        clustered_region = (labels == max_area_index);
    else
        clustered_region = false(size(dark_mask)); % Empty mask if no regions found
    end    
    % Creating binary mask
    binary_mask = uint8(clustered_region);    
    % saving and displaying binary mask
    output_filename = ['binary_mask_', num2str(i), '.png'];
    imwrite(binary_mask, output_filename);
    figure('Units', 'normalized', 'Position', [0.1, 0.1, 0.8, 0.8]);
    imshow(binary_mask, [], 'InitialMagnification', 'fit');
    title(['Binary Mask of Clustered Cancer Region: ', images{i}], 'Interpreter', 'none');
end