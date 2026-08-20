function setup_paths()
%SETUP_PATHS Add every folder of this repository to the MATLAB path.
%   The lab scripts load their data with bare file names, e.g.
%   load('temp_pow.txt') or imread('monety.jpg'), so the data folders have
%   to be visible on the path. Run this once per MATLAB session:
%
%       >> setup_paths
%
%   Required toolboxes: Signal Processing Toolbox, Image Processing Toolbox.

here = fileparts(mfilename('fullpath'));
addpath(genpath(here));
fprintf('Added to the MATLAB path: %s\n', here);
end
