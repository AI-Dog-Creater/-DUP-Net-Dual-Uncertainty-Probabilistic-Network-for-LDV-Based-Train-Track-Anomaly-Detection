function batch_plot_vib_data(folder_path, varargin)
% BATCH_PLOT_VIB_DATA 批量读取并绘制文件夹中的所有振动数据文件
% 
% 输入参数:
%   folder_path - 包含.bin文件的文件夹路径
%   varargin - 可选参数（传递给plot_vib_data函数）
%
% 示例:
%   batch_plot_vib_data('C:\Data\Vibration');
%   batch_plot_vib_data('C:\Data\Vibration', 'ShowStats', true);

    % 检查文件夹是否存在
    if ~exist(folder_path, 'dir')
        error('文件夹不存在: %s', folder_path);
    end
    
    % 查找所有.bin文件
    file_pattern = fullfile(folder_path, '*.bin');
    files = dir(file_pattern);
    
    if isempty(files)
        warning('文件夹中没有找到.bin文件: %s', folder_path);
        return;
    end
    
    fprintf('找到 %d 个.bin文件\n', length(files));
    
    % 创建新图形窗口
    fig = figure('Position', [100, 100, 1200, 800]);
    
    % 计算子图布局（尽量接近正方形）
    num_files = length(files);
    cols = ceil(sqrt(num_files));
    rows = ceil(num_files / cols);
    
    % 逐个读取和绘制
    for i = 1:num_files
        file_path = fullfile(folder_path, files(i).name);
        fprintf('处理文件 %d/%d: %s\n', i, num_files, files(i).name);
        
        try
            plot_vib_data(file_path, ...
                         'FigureHandle', fig, ...
                         'Subplot', [rows, cols, i], ...
                         'Title', files(i).name, ...
                         varargin{:});
        catch ME
            warning('处理文件失败: %s\n错误: %s', file_path, ME.message);
        end
    end
    
    % 调整子图间距
    sgtitle('批量振动数据', 'FontSize', 14, 'FontWeight', 'bold');
end

