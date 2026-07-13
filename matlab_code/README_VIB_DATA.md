# 振动数据读取工具 - MATLAB

这个工具集用于读取、可视化以及格式转换扫描式激光多普勒测振仪保存的二进制振动数据。

## 文件格式

数据文件采用二进制格式（.bin），结构如下：

- **文件头（16字节）**：
  - 前8字节：采样率（double，小端序）
  - 后8字节：数据点总数（quint64，小端序）

- **数据部分**：
  - double数组（每个值8字节，小端序）
  - 存储的是振动位移值（单位：nm）

## 函数说明

### 1. `read_vib_data(filename)`
读取二进制振动数据文件。

**输入参数：**
- `filename`: 文件路径（字符串）

**输出参数：**
- `data`: 振动位移数据（nm）
- `time`: 时间序列（s）
- `sampleRate`: 采样率（Hz）
- `totalSamples`: 数据点总数

**示例：**
```matlab
[data, time, fs, N] = read_vib_data('data.bin');
plot(time, data);
```

### 2. `plot_vib_data(filename, ...)`
读取并绘制振动数据。

**输入参数：**
- `filename`: 文件路径
- 可选参数：
  - `'Title', str`: 图形标题
  - `'ShowStats', true/false`: 是否显示统计信息
  - `'TimeRange', [t_start, t_end]`: 时间范围（秒）
  - `'Downsample', N`: 降采样因子
  - `'Color', c`: 线条颜色
  - `'LineWidth', w`: 线宽

**示例：**
```matlab
plot_vib_data('data.bin', 'ShowStats', true);
plot_vib_data('data.bin', 'TimeRange', [0, 1], 'Downsample', 10);
```

### 3. `analyze_vib_data(filename, ...)`
分析振动数据并返回统计信息。

**输入参数：**
- `filename`: 文件路径
- 可选参数：
  - `'TimeRange', [t_start, t_end]`: 分析的时间范围
  - `'RemoveDC', true/false`: 是否去除直流分量
  - `'Filter', type`: 滤波类型（'lowpass', 'highpass', 'bandpass', 'none'）
  - `'CutoffFreq', fc`: 截止频率（Hz）

**输出参数：**
- `stats`: 结构体，包含统计信息（平均值、标准差、RMS、峰峰值、主频率等）

**示例：**
```matlab
stats = analyze_vib_data('data.bin');
stats = analyze_vib_data('data.bin', 'TimeRange', [0, 1], 'RemoveDC', true);
```

### 4. `batch_plot_vib_data(folder_path, ...)`
批量读取并绘制文件夹中的所有.bin文件。

**输入参数：**
- `folder_path`: 文件夹路径
- 可选参数：传递给`plot_vib_data`的参数

**示例：**
```matlab
batch_plot_vib_data('C:\Data\Vibration', 'ShowStats', true);
```

### 5. `convert_bin_to_csv(bin_filename, ...)`
将二进制振动数据文件（.bin）提取并转换为标准的CSV文件，包含时间和位移两列。

**输入参数：**
- `bin_filename`: 二进制文件路径（.bin文件）
- 可选参数：
  - `'OutputFile', filepath`: 指定输出的CSV文件路径（如果不指定，默认在原数据同目录下生成同名的 .csv 文件）

**输出参数：**
- `csv_filename`: 生成的CSV文件完整路径

**示例：**
```matlab
convert_bin_to_csv('data.bin');
convert_bin_to_csv('data.bin', 'OutputFile', 'export_data.csv');
```

## 使用示例

### 基本使用
```matlab
% 读取并绘制单个文件
plot_vib_data('data.bin');

% 读取数据并自定义绘制
[data, time, fs, N] = read_vib_data('data.bin');
figure;
plot(time, data);
xlabel('时间 (s)');
ylabel('位移 (nm)');
title('振动信号');
```

### 格式转换 (新)
```matlab
% 将单个 .bin 文件转换为同名的 .csv 文件
convert_bin_to_csv('data.bin');

% 将文件转换并保存到指定路径
convert_bin_to_csv('data.bin', 'OutputFile', 'D:\Export\vib_signal.csv');
```

### 高级使用
```matlab
% 显示特定时间范围，带统计信息
plot_vib_data('data.bin', 'TimeRange', [0, 1], 'ShowStats', true);

% 分析数据
stats = analyze_vib_data('data.bin', 'RemoveDC', true);
fprintf('RMS值: %.4f nm\n', stats.rms);
fprintf('主频率: %.2f Hz\n', stats.frequency);

% 批量处理
batch_plot_vib_data('C:\Data\Vibration');
```

### 多文件对比
```matlab
files = {'data1.bin', 'data2.bin', 'data3.bin'};
figure;
for i = 1:length(files)
    subplot(length(files), 1, i);
    plot_vib_data(files{i}, 'Title', files{i});
end
```

## 注意事项

1. **文件格式**：确保文件是使用新版本软件保存的二进制格式（.bin），不是旧的CSV格式。
2. **内存使用**：对于非常大的文件（>1GB），建议使用`'Downsample'`参数进行降采样显示，或使用`'TimeRange'`只读取部分数据。转换 CSV 时也请注意硬盘空间。
3. **采样率**：如果文件头中的采样率为0或无效，时间序列将无法计算。
4. **数据单位**：数据单位为纳米（nm），时间单位为秒（s）。

## 故障排除

**问题：读取文件时出错**
- 检查文件路径是否正确
- 确认文件是二进制格式（.bin），不是CSV格式
- 检查文件是否完整（没有被截断）

**问题：时间序列为空**
- 检查文件头中的采样率是否有效（>0）
- 确认文件格式是否正确

**问题：显示速度慢**
- 使用`'Downsample'`参数降低显示点数
- 使用`'TimeRange'`只显示部分数据

## 版本历史

- v1.1: 新增 `convert_bin_to_csv` 函数，支持将二进制数据导出为 CSV 格式。
- v1.0: 初始版本，支持二进制格式读取和基本绘图功能
```