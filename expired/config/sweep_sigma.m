function cfg = sweep_sigma(cfg)
%SWEEP_SIGMA Configure noncooperative baseline sigma sweep settings.
%
% Inputs:
%   cfg : struct
%       Base configuration.
% Outputs:
%   cfg : struct
%       Updated configuration with sigma-grid controls.

if nargin < 1 || ~isstruct(cfg)
    cfg = cfg_default();
end

cfg.name = 'sweep_sigma';
cfg.exp.sweep = 'sigma';
cfg.sim.sigma_list = [1, 2, 3, 4, 5, 6];
end
