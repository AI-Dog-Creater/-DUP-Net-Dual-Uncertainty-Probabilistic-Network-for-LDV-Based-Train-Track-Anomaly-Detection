function [data, time, sampleRate, totalSamples] = read_vib_data(filename)
% READ_VIB_DATA 读取振动数据的二进制文件
% 
% 输入参数:
%   filename - 二进制文件路径（.bin文件）
% 
% 输出参数:
%   data - 振动位移数据（nm）
%   time - 时间序列（s）
%   sampleRate - 采样率（Hz）
%   totalSamples - 数据点总数
%
% 文件格式:
%   文件头（16字节）:
%     - 前8字节: 采样率（double，小端序）
%     - 后8字节: 数据点总数（quint64，小端序）
%   数据部分: double数组（每个值8字节，小端序）
%
% 示例:
%   [data, time, fs, N] = read_vib_data('data.bin');
%   plot(time, data);
%   xlabel('时间 (s)');
%   ylabel('位移 (nm)');

    % 检查文件是否存在
    if ~exist(filename, 'file')
        error('文件不存在: %s', filename);
    end
    
    % 打开文件（二进制读取模式，小端序）
    fid = fopen(filename, 'rb', 'l');
    if fid == -1
        error('无法打开文件: %s', filename);
    end
    
    try
        % 读取文件头（16字节）
        % 前8字节：采样率（double）
        sampleRate = fread(fid, 1, 'double', 0, 'l');
        
        % 后8字节：数据点总数（uint64）
        totalSamples = fread(fid, 1, 'uint64', 0, 'l');
        
        % 读取数据部分（double数组）
        data = fread(fid, totalSamples, 'double', 0, 'l');
        
        % 检查读取的数据量是否正确
        if length(data) ~= totalSamples
            warning('读取的数据点数 (%d) 与文件头中的总数 (%d) 不匹配', ...
                    length(data), totalSamples);
        end
        
        % 根据采样率计算时间序列
        if sampleRate > 0
            dt = 1 / sampleRate;  % 采样间隔
            time = (0:length(data)-1) * dt;
        else
            warning('采样率为0或无效，无法计算时间序列');
            time = [];
        end
        
    catch ME
        fclose(fid);
        rethrow(ME);
    end
    
    % 关闭文件
    fclose(fid);
    
    % 输出信息
    fprintf('成功读取文件: %s\n', filename);
    fprintf('采样率: %.2f Hz\n', sampleRate);
    fprintf('数据点数: %d\n', length(data));
    fprintf('数据长度: %.4f 秒\n', length(data) / sampleRate);
    fprintf('数据范围: [%.4f, %.4f] nm\n', min(data), max(data));
end

