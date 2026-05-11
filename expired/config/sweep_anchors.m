function cfg = sweep_anchors(cfg)
%SWEEP_ANCHORS Configure anchor-count sweep settings.
%
% Inputs:
%   cfg : struct
%       Base configuration.
% Outputs:
%   cfg : struct
%       Updated configuration with anchor sweep placeholders.
% TODO:
%   - Define anchor-count grid and experiment controls.

if nargin < 1
    cfg = cfg_default();
end
cfg.sweep_anchors = [];
end
