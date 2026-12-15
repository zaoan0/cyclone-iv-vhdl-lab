# Cyclone IV 数字电路实验

各子目录包含独立的 Quartus 工程。分别打开对应的 qpf 文件，核对器件型号、时钟与板级管脚，再执行编译。工程来自 Quartus II 13.1 环境。

| 目录 | 设计 | 建议先看 |
| --- | --- | --- |
| adc0809 | 八通道采集、手动与自动采样、数码管显示 | adc0809_top.vhd、adc0809_ctrl.vhd、adc0809_tb.vhd |
| signalgen | 波形选择、幅度和偏置控制 | signalgen_top.vhd、wave_selector.vhd |
| digitalclk | 数字钟与闹钟 | digitalclk.bdf、alarmclock.vhd |
| counter | 分频与计数显示 | count.bdf、counter.vhd |

## 原工程记录

EP4CE10F17C8 上，ADC 项目编译报告记录 327 个逻辑单元、94 个寄存器，波形发生器为 617 个逻辑单元、178 个寄存器。两份报告均显示编译成功。原 ADC NativeLink 记录显示未找到 ModelSim 可执行程序，仿真仍待复核。没有随附本机缓存、课程报告或编程文件。
