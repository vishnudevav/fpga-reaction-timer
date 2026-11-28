% pic_2_hex.m - convert an image into a Quartus .mif ROM file (RGB233)
%
% Usage: set IN_FILE / OUT_FILE below and run in MATLAB.
% Output: one byte per pixel, RRGGGBBB, row-major (left-to-right, top-to-bottom).
% Example: a 320x240 image gives DEPTH = 76800.

IN_FILE  = 'ready.jpg';
OUT_FILE = 'ready.mif';

img = imread(IN_FILE);
[height, width, ~] = size(img);
total_pixels = height * width;

% Keep the top bits of each channel: R = 2 bits, G = 3 bits, B = 3 bits
r = bitshift(img(:,:,1), -6);
g = bitshift(img(:,:,2), -5);
b = bitshift(img(:,:,3), -5);
rgb233 = bitor(bitshift(r, 6), bitor(bitshift(g, 3), b));

% Row-major order to match the display scan
data_vector = reshape(rgb233', [], 1);

% Write the MIF file
fid = fopen(OUT_FILE, 'w');
fprintf(fid, 'WIDTH=8;\n');
fprintf(fid, 'DEPTH=%d;\n\n', total_pixels);
fprintf(fid, 'ADDRESS_RADIX=UNS;\n');
fprintf(fid, 'DATA_RADIX=HEX;\n\n');
fprintf(fid, 'CONTENT BEGIN\n');
fprintf(fid, '  %d : %02X;\n', [0:total_pixels-1; double(data_vector')]);
fprintf(fid, 'END;\n');
fclose(fid);

fprintf('Wrote %s (%d x %d = %d pixels)\n', OUT_FILE, width, height, total_pixels);
