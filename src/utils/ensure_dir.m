function ensure_dir(dirpath)
%ENSURE_DIR 确保目录存在 — 如果不存在则自动创建。
%
%   输入：
%     dirpath — 目录路径（字符串）
%
%   用法：ensure_dir('results/raw');

if ~exist(dirpath, 'dir')
    mkdir(dirpath);
end
end
