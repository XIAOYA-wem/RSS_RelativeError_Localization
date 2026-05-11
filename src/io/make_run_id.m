function run_id = make_run_id(cfg)
%MAKE_RUN_ID 生成简洁、人类可读的运行标识符。
%
%   格式：YYYYMMDD_HHMMSS_{实验名}_s{种子}
%   示例：20260510_153045_formal_s7
%
%   文件名安全：仅保留字母、数字、下划线、连字符。
%
%   输入：
%     cfg — 配置结构体（可选，含 .name 和 .seed）
%
%   输出：
%     run_id — 运行标识字符串
%
%   用法：run_id = make_run_id(cfg);

if nargin < 1 || ~isstruct(cfg)
    cfg = struct();
end

stamp = datestr(now, 'yyyymmdd_HHMMSS');   % 时间戳
name = 'run';   % 默认名称
seed = [];

if isfield(cfg, 'name') && ~isempty(cfg.name)
    name = char(string(cfg.name));
end
if isfield(cfg, 'seed') && isnumeric(cfg.seed) && isscalar(cfg.seed)
    seed = cfg.seed;
end

%% 清理名称：仅保留文件名安全字符
name = lower(regexprep(name, '[^a-zA-Z0-9_-]', '-'));
name = regexprep(name, '-+', '-');

%% 拼接 run_id
if isempty(seed)
    run_id = sprintf('%s_%s', stamp, name);
else
    run_id = sprintf('%s_%s_s%d', stamp, name, round(seed));
end
end
