# NEORV32 外部事件时间戳采集与中断通知系统

为处理器外设设计事件采集通路，在检测到输入上升沿时记录时间戳，由软件经寄存器接口读取。突发事件可排队，队满时仍保留丢失计数，便于软件判断采集记录是否完整。

## 系统源码

系统采用 [neorv32](https://github.com/stnolting/neorv32/tree/cae866608c89e65bb417379e63b53f12b842d3a3) 的源码快照，点击下列目录或文件即可查看实现。

- [处理器和片上外设](rtl)
- [软件工具链与示例](sw)
- [仿真](sim)

[原工程构建与运行说明](README.upstream.md)

## 本仓库扩展

**[查看核心源码 · `cfs_event_fifo.vhd`](project-extensions/riscv-event-capture/cfs_event_fifo.vhd)**

[扩展说明、输入样例及运行步骤](project-extensions/riscv-event-capture/README.md)。运行其中命令前，将当前目录切换到 `project-extensions/riscv-event-capture`。

板级库或第三方依赖按原工程的 `.gitmodules` 固定版本，按构建说明初始化相应子模块。

原工程的 GitHub Actions 配置保存在 `.github/upstream-workflows/`，可在本地查阅。

