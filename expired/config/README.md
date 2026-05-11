# Legacy Config Files

These config files predate the V1 refactoring. They are not on the default MATLAB path.

## V1 Config System

V1 uses `cfg_formal()` with sweep parameters in `cfg.exp.formal.*_list`:

```matlab
cfg = cfg_formal();
cfg.exp.formal.sigma_list = [1 2 3 4 5 6];
cfg.exp.formal.anchor_list = [4 6 8 12 16];
cfg.exp.formal.target_list = [5 10 15 20];
cfg.exp.formal.comm_range_list = [20 30 40 50 60 70];
```

## Legacy Files (this directory)

| File | Replaced By |
|---|---|
| `sweep_sigma.m` | `cfg.exp.formal.sigma_list` in `cfg_formal.m` |
| `sweep_anchors.m` | `cfg.exp.formal.anchor_list` in `cfg_formal.m` |
| `sweep_network_scale.m` | `cfg.exp.formal.target_list` / `comm_range_list` in `cfg_formal.m` |
