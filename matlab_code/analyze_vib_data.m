function stats = analyze_vib_data(filename, varargin)
% ANALYZE_VIB_DATA 分析振动数据并返回统计信息
% 
% 输入参数:
%   filename - 二进制文件路径（.bin文件）
%   varargin - 可选参数对:
%     'TimeRange', [t_start, t_end] - 分析的时间范围（秒）
%     'RemoveDC', true/false - 是否去除直流分量（默认true）
%     'Filter', 'lowpass'/'highpass'/'bandpass'/'none' - 滤波类型（默认'none'）
%     'CutoffFreq', fc - 截止频率（Hz），用于滤波
%
% 输出参数:
%   stats - 结构体，包含以下字段:
%     .mean - 平均值
%     .std - 标准差
%     .rms - 均方根值
%     .max - 最大值
%     .min - 最小值
%     .peak_to_peak - 峰峰值
%     .sampleRate - 采样率
%     .totalSamples - 总数据点数
%     .duration - 数据时长（秒）
%     .frequency - 频率（如果检测到周期性信号）
%
% 示例:
%   stats = analyze_vib_data('data.bin');
%   stats = analyze_vib_data('data.bin', 'RemoveDC', true, 'TimeRange', [0, 1]);

    % 解析可选参数
    p = inputParser;
    addParameter(p, 'TimeRange', [], @(x) isempty(x) || (isvector(x) && length(x)==2));
    addParameter(p, 'RemoveDC', true, @islogical);
    addParameter(p, 'Filter', 'none', @(x) ismember(x, {'lowpass', 'highpass', 'bandpass', 'none'}));
    addParameter(p, 'CutoffFreq', [], @isnumeric);
    parse(p, varargin{:});
    
    % 读取数据
    [data, time, sampleRate, totalSamples] = read_vib_data(filename);
    
    % 时间范围筛选
    if ~isempty(p.Results.TimeRange)
        t_start = p.Results.TimeRange(1);
        t_end = p.Results.TimeRange(2);
        idx = time >= t_start & time <= t_end;
        time = time(idx);
        data = data(idx);
    end
    
    % 去除直流分量
    if p.Results.RemoveDC
        data = data - mean(data);
    end
    
    % 滤波（如果需要）
    if ~strcmp(p.Results.Filter, 'none') && ~isempty(p.Results.CutoffFreq)
        % 设计滤波器
        nyquist = sampleRate / 2;
        if strcmp(p.Results.Filter, 'lowpass')
            [b, a] = butter(4, p.Results.CutoffFreq / nyquist, 'low');
        elseif strcmp(p.Results.Filter, 'highpass')
            [b, a] = butter(4, p.Results.CutoffFreq / nyquist, 'high');
        elseif strcmp(p.Results.Filter, 'bandpass')
            if length(p.Results.CutoffFreq) == 2
                [b, a] = butter(4, p.Results.CutoffFreq / nyquist, 'bandpass');
            else
                warning('带通滤波需要两个截止频率，使用默认值');
                [b, a] = butter(4, [0.1, 0.9], 'bandpass');
            end
        end
        data = filtfilt(b, a, data);
    end
    
    % 计算统计量
    stats.mean = mean(data);
    stats.std = std(data);
    stats.rms = rms(data);
    stats.max = max(data);
    stats.min = min(data);
    stats.peak_to_peak = stats.max - stats.min;
    stats.sampleRate = sampleRate;
    stats.totalSamples = length(data);
    stats.duration = length(data) / sampleRate;
    
    % 尝试检测主频率（使用FFT）
    if length(data) > 100
        N = length(data);
        Y = fft(data);
        P = abs(Y/N);
        P = P(1:N/2+1);
        P(2:end-1) = 2*P(2:end-1);
        f = sampleRate*(0:(N/2))/N;
        
        % 找到最大幅值对应的频率（排除DC分量）
        [~, idx] = max(P(2:end));
        stats.frequency = f(idx+1);
        stats.fft_amplitude = P(idx+1);
    else
        stats.frequency = NaN;
        stats.fft_amplitude = NaN;
    end
    
    % 显示结果
    fprintf('\n=== 振动数据分析结果 ===\n');
    fprintf('平均值: %.4f nm\n', stats.mean);
    fprintf('标准差: %.4f nm\n', stats.std);
    fprintf('RMS: %.4f nm\n', stats.rms);
    fprintf('最大值: %.4f nm\n', stats.max);
    fprintf('最小值: %.4f nm\n', stats.min);
    fprintf('峰峰值: %.4f nm\n', stats.peak_to_peak);
    if ~isnan(stats.frequency)
        fprintf('主频率: %.2f Hz\n', stats.frequency);
    end
    fprintf('采样率: %.2f Hz\n', stats.sampleRate);
    fprintf('数据点数: %d\n', stats.totalSamples);
    fprintf('数据时长: %.4f 秒\n', stats.duration);
    fprintf('========================\n\n');
end

