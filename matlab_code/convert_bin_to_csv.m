function csv_filename = convert_bin_to_csv(bin_filename, varargin)
% CONVERT_BIN_TO_CSV 将二进制振动数据文件(.bin)转换为CSV文件
% 
% 输入参数:
%   bin_filename - 二进制文件路径（.bin文件）
%   varargin - 可选参数对:
%     'OutputFile' - 指定输出CSV的文件路径。如果不指定，默认与原文件同名但扩展名为.csv
%
% 输出参数:
%   csv_filename - 生成的CSV文件路径
%
% 示例:
%   convert_bin_to_csv('data.bin');
%   convert_bin_to_csv('data.bin', 'OutputFile', 'my_exported_data.csv');

    % 1. 检查输入文件是否存在
    if ~exist(bin_filename, 'file')
        error('找不到输入文件: %s', bin_filename);
    end
    
    % 2. 解析可选参数
    p = inputParser;
    addParameter(p, 'OutputFile', '', @ischar);
    parse(p, varargin{:});
    
    % 3. 确定输出的 CSV 文件名
    csv_filename = p.Results.OutputFile;
    if isempty(csv_filename)
        [filepath, name, ~] = fileparts(bin_filename);
        csv_filename = fullfile(filepath, [name, '.csv']);
    else
        [fpath, fname, fext] = fileparts(csv_filename);
        if ~strcmpi(fext, '.csv')
            csv_filename = fullfile(fpath, [fname, '.csv']);
        end
    end
    
    % 4. 读取二进制数据
    fprintf('正在读取二进制文件: %s...\n', bin_filename);
    try
        [data, time, sampleRate, totalSamples] = read_vib_data(bin_filename);
    catch ME
        error('读取 .bin 文件失败: %s', ME.message);
    end
    
    % 5. 检查读取的数据是否有效
    if isempty(data) || isempty(time)
        error('读取的数据或时间序列为空，无法执行转换。');
    end
    
    % 6. 组合数据并写入 CSV
    fprintf('正在写入 CSV 文件: %s...\n', csv_filename);
    
    % 使用 table 可以方便地添加列名 (表头)
    % 确保 time 和 data 是列向量 (通过 (:) 转换)
    T = table(time(:), data(:), 'VariableNames', {'Time_s', 'Displacement_nm'});
    
    try
        writetable(T, csv_filename);
        fprintf('转换成功！共写入 %d 行数据。\n', totalSamples);
    catch ME
        error('写入 CSV 文件失败: %s', ME.message);
    end
end