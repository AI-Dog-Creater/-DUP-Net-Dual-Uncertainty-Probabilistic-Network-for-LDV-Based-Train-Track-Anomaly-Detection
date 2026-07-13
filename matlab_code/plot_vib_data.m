function plot_vib_data(filename, varargin)
% PLOT_VIB_DATA 读取并绘制振动数据
% 
% 输入参数:
%   filename - 二进制文件路径（.bin文件）
%   varargin - 可选参数对:
%     'FigureHandle', h - 指定图形窗口句柄
%     'Subplot', [m, n, p] - 在子图中绘制 [行数, 列数, 位置]
%     'Title', str - 图形标题
%     'XLabel', str - X轴标签
%     'YLabel', str - Y轴标签
%     'LineWidth', w - 线宽（默认1.5）
%     'Color', c - 线条颜色（默认'b'）
%     'ShowStats', true/false - 是否显示统计信息（默认false）
%     'TimeRange', [t_start, t_end] - 时间范围（秒）
%     'Downsample', N - 降采样因子（用于大数据量时加速显示）
%
% 示例:
%   plot_vib_data('data.bin');
%   plot_vib_data('data.bin', 'Title', '振动信号', 'ShowStats', true);
%   plot_vib_data('data.bin', 'TimeRange', [0, 1], 'Downsample', 10);

    % 解析可选参数
    p = inputParser;
    addParameter(p, 'FigureHandle', [], @(x) isempty(x) || isgraphics(x, 'figure'));
    addParameter(p, 'Subplot', [], @(x) isempty(x) || (isvector(x) && length(x)==3));
    addParameter(p, 'Title', '振动位移信号', @ischar);
    addParameter(p, 'XLabel', '时间 (s)', @ischar);
    addParameter(p, 'YLabel', '位移 (nm)', @ischar);
    addParameter(p, 'LineWidth', 1.5, @isnumeric);
    addParameter(p, 'Color', 'b', @(x) ischar(x) || (isvector(x) && length(x)==3));
    addParameter(p, 'ShowStats', false, @islogical);
    addParameter(p, 'TimeRange', [], @(x) isempty(x) || (isvector(x) && length(x)==2));
    addParameter(p, 'Downsample', 1, @(x) isnumeric(x) && x >= 1);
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
    
    % 降采样（用于大数据量时加速显示）
    downsample_factor = round(p.Results.Downsample);
    if downsample_factor > 1
        time = time(1:downsample_factor:end);
        data = data(1:downsample_factor:end);
        fprintf('降采样因子: %d，显示点数: %d\n', downsample_factor, length(data));
    end
    
    % 创建或选择图形窗口
    if isempty(p.Results.FigureHandle)
        fig = figure;
    else
        fig = p.Results.FigureHandle;
        figure(fig);
    end
    
    % 子图设置
    if ~isempty(p.Results.Subplot)
        subplot(p.Results.Subplot(1), p.Results.Subplot(2), p.Results.Subplot(3));
    end
    
    % 绘制信号
    plot(time, data, 'Color', p.Results.Color, 'LineWidth', p.Results.LineWidth);
    grid on;
    title(p.Results.Title);
    xlabel(p.Results.XLabel);
    ylabel(p.Results.YLabel);
    
    % 显示统计信息
    if p.Results.ShowStats
        mean_val = mean(data);
        std_val = std(data);
        max_val = max(data);
        min_val = min(data);
        rms_val = rms(data);
        
        stats_text = sprintf(['统计信息:\n' ...
                              '平均值: %.4f nm\n' ...
                              '标准差: %.4f nm\n' ...
                              '最大值: %.4f nm\n' ...
                              '最小值: %.4f nm\n' ...
                              'RMS: %.4f nm\n' ...
                              '采样率: %.2f Hz\n' ...
                              '数据点数: %d'], ...
                             mean_val, std_val, max_val, min_val, rms_val, ...
                             sampleRate, totalSamples);
        
        % 在图上添加文本框
        text(0.02, 0.98, stats_text, 'Units', 'normalized', ...
             'VerticalAlignment', 'top', 'FontSize', 9, ...
             'BackgroundColor', 'white', 'EdgeColor', 'black');
    end
    
    % 调整图形
    xlim([min(time), max(time)]);
end

