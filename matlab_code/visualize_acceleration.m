function visualize_acceleration(dataFolder, saveFolder)
% VISUALIZE_ACCELERATION 读取转换后的CSV，计算加速度并绘制时域/FFT图
%
% 用法：
%   visualize_acceleration();                      % 默认读取当前目录下的 real_data
%   visualize_acceleration('real_data');           % 指定数据目录
%   visualize_acceleration('real_data', 'figures'); % 指定数据目录和图片保存目录
%
% 说明：
%   1. 自动读取形如 normal_50_1.csv / fault_100_3.csv 的文件
%   2. 对位移信号做数值微分计算加速度 (nm/s^2)
%   3. 正常/异常样本分别绘制 2x2 时域图与 2x2 FFT 图
%   4. 字体统一为 Times New Roman，采样率 5 kHz
%   5. 同一子图内若信号长度不一致，自动按最短长度截断

    if nargin < 1 || isempty(dataFolder)
        scriptDir = fileparts(mfilename('fullpath'));
        dataFolder = fullfile(scriptDir, 'real_data');
    end
    
    if nargin < 2 || isempty(saveFolder)
        scriptDir = fileparts(mfilename('fullpath'));
        saveFolder = fullfile(scriptDir, 'figures');
    end
    
    if ~isfolder(dataFolder)
        error('数据文件夹不存在: %s', dataFolder);
    end
    
    if ~isfolder(saveFolder)
        mkdir(saveFolder);
        fprintf('已创建图片保存文件夹: %s\n', saveFolder);
    end
    
    % 设置全局字体
    set(groot, 'defaultAxesFontName', 'Times New Roman');
    set(groot, 'defaultTextFontName', 'Times New Roman');
    set(groot, 'defaultLegendFontName', 'Times New Roman');
    
    fs = 5000; % 采样率 5 kHz
    
    % 读取并解析文件名
    files = dir(fullfile(dataFolder, '*.csv'));
    files = files(~ismember({files.name}, {'batch_convert_summary.csv'}));
    
    if isempty(files)
        error('在文件夹中未找到CSV数据文件: %s', dataFolder);
    end
    
    % 解析文件名：期望格式为 type_speed_load.csv
    fileInfo = struct('name', {}, 'type', {}, 'speed', {}, 'load', {}, 'time', {}, 'acc', {});
    for i = 1:numel(files)
        [~, name, ~] = fileparts(files(i).name);
        parts = split(name, '_');
        if numel(parts) < 3
            warning('跳过不符合命名规则的文件: %s', files(i).name);
            continue;
        end
        
        fileInfo(end+1) = struct( ...
            'name', files(i).name, ...
            'type', char(lower(parts(1))), ...
            'speed', char(parts(2)), ...
            'load', char(parts(3)), ...
            'time', [], ...
            'acc', []); %#ok<AGROW>
    end
    
    if isempty(fileInfo)
        error('未找到符合命名规则的CSV文件，请确认文件名为 type_speed_load.csv 格式');
    end
    
    % 读取数据并计算加速度
    types = unique({fileInfo.type});
    speeds = unique({fileInfo.speed});
    loads = unique({fileInfo.load});
    
    % 尝试按数值排序车速
    speedNums = str2double(speeds);
    [~, idx] = sort(speedNums);
    speeds = speeds(idx);
    
    for i = 1:numel(fileInfo)
        T = readtable(fullfile(dataFolder, fileInfo(i).name));
        time = T.Time_s;
        disp_nm = T.Displacement_nm;
        
        dt = diff(time);
        dt = dt(dt > 0);
        if isempty(dt)
            error('文件 %s 的时间向量无效', fileInfo(i).name);
        end
        dt = median(dt); % 用中值作为时间步长，减少异常点影响
        
        % 二阶中心差分计算加速度
        acc = zeros(size(disp_nm));
        if numel(disp_nm) >= 3
            acc(1) = (disp_nm(3) - 2*disp_nm(2) + disp_nm(1)) / dt^2;
            acc(end) = (disp_nm(end) - 2*disp_nm(end-1) + disp_nm(end-2)) / dt^2;
            if numel(disp_nm) > 3
                acc(2:end-1) = (disp_nm(3:end) - 2*disp_nm(2:end-1) + disp_nm(1:end-2)) / dt^2;
            end
        end
        
        fileInfo(i).time = time;
        fileInfo(i).acc = acc;
    end
    
    % 绘图颜色
    colors = lines(numel(loads));
    
    % 为每种类型分别绘图
    for t = 1:numel(types)
        typeStr = types{t};
        if strcmpi(typeStr, 'normal')
            typeLabel = 'Normal';
        elseif strcmpi(typeStr, 'fault')
            typeLabel = 'Fault';
        else
            typeLabel = typeStr;
        end
        
        figTime = figure('Name', [typeLabel ' Acceleration Time'], 'Color', 'w', 'Position', [100 100 1200 900]);
        sgtitle(sprintf('%s - Acceleration (nm/s^2)', typeLabel), 'FontSize', 14, 'FontWeight', 'bold');
        
        figFFT = figure('Name', [typeLabel ' FFT'], 'Color', 'w', 'Position', [150 150 1200 900]);
        sgtitle(sprintf('%s - Acceleration FFT', typeLabel), 'FontSize', 14, 'FontWeight', 'bold');
        
        for s = 1:numel(speeds)
            speedStr = speeds{s};
            idx = find(strcmpi({fileInfo.type}, typeStr) & strcmp({fileInfo.speed}, speedStr));
            
            if isempty(idx)
                continue;
            end
            
            minLen = min(cellfun(@numel, {fileInfo(idx).time}));
            
            figure(figTime);
            axTime = subplot(2, 2, s);
            applyAxisFont(axTime);
            hold on;
            legStr = {};
            for j = 1:numel(idx)
                info = fileInfo(idx(j));
                tVec = info.time(1:minLen);
                accVec = info.acc(1:minLen);
                plot(tVec, accVec, 'Color', colors(j, :), 'LineWidth', 1.2);
                legStr{end+1} = sprintf('Load%s', info.load); %#ok<AGROW>
            end
            hold off;
            xlabel('Time (s)', 'FontSize', 12);
            ylabel('Acceleration (nm/s^2)', 'FontSize', 12);
            title(sprintf('Speed %s r/min', speedStr), 'FontSize', 12, 'FontWeight', 'bold');
            legend(legStr, 'Location', 'best', 'Box', 'off');
            grid on;
            
            figure(figFFT);
            axFFT = subplot(2, 2, s);
            applyAxisFont(axFFT);
            hold on;
            legStr = {};
            for j = 1:numel(idx)
                info = fileInfo(idx(j));
                accVec = info.acc(1:minLen);
                accVec = accVec - mean(accVec);
                N = numel(accVec);
                X = fft(accVec);
                A = abs(X(1:floor(N/2)+1)) * 2 / N;
                A(1) = A(1) / 2;
                if mod(N, 2) == 0
                    A(end) = A(end) / 2;
                end
                f = (0:floor(N/2)) * (fs / N);
                plot(f, A, 'Color', colors(j, :), 'LineWidth', 1.2);
                legStr{end+1} = sprintf('Load%s', info.load); %#ok<AGROW>
            end
            hold off;
            xlabel('Frequency (Hz)', 'FontSize', 12);
            ylabel('Amplitude (nm/s^2)', 'FontSize', 12);
            title(sprintf('Speed %s r/min - FFT', speedStr), 'FontSize', 12, 'FontWeight', 'bold');
            legend(legStr, 'Location', 'best', 'Box', 'off');
            grid on;
            xlim([0 500]);
        end
        
        timeFile = fullfile(saveFolder, sprintf('%s_acceleration_time.png', typeStr));
        fftFile = fullfile(saveFolder, sprintf('%s_acceleration_fft.png', typeStr));
        saveas(figTime, timeFile);
        saveas(figFFT, fftFile);
        fprintf('已保存: %s\n', timeFile);
        fprintf('已保存: %s\n', fftFile);
    end
    
    fprintf('\n绘图完成！\n');
end

function applyAxisFont(ax)
    if nargin < 1 || isempty(ax)
        ax = gca;
    end
    set(ax, 'FontName', 'Times New Roman', 'FontSize', 11);
    set(get(ax, 'XLabel'), 'FontName', 'Times New Roman', 'FontSize', 12);
    set(get(ax, 'YLabel'), 'FontName', 'Times New Roman', 'FontSize', 12);
    set(get(ax, 'Title'), 'FontName', 'Times New Roman', 'FontSize', 12, 'FontWeight', 'bold');
    leg = findobj(ax, 'Type', 'legend');
    if ~isempty(leg)
        set(leg, 'FontName', 'Times New Roman', 'FontSize', 11);
    end
end
