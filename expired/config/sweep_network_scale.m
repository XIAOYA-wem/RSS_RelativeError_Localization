function cfg = sweep_network_scale(cfg)
%SWEEP_NETWORK_SCALE Configure network-scale sweep settings.
%
% Inputs:
%   cfg : struct
%       Base configuration.
% Outputs:
%   cfg : struct
%       Updated configuration with network-scale placeholders.
% TODO:
%   - Define network scale grid and experiment controls.

if nargin < 1
    cfg = cfg_default();
end
cfg.sweep_network_scale = [];
end
