# NEORV32 外部事件时间戳采集与中断通知系统

为处理器外设设计事件采集通路，在检测到输入上升沿时记录时间戳，由软件经寄存器接口读取。突发事件可排队，队满时仍保留丢失计数，便于软件判断采集记录是否完整。

## 仿真事件队列写满后的读写

运行环境为 GHDL（VHDL-2008）。

```sh
cd project-extensions/riscv-event-capture
sh run.sh
```

GHDL 接口仿真中，前四个事件填满队列，第五个被丢弃，丢失数增至 1。随后同拍读写既返回首项又收下新事件，余下四项按序读出后中断撤销。

## 实现与文档

- [查看核心源码 · cfs_event_fifo.vhd](project-extensions/riscv-event-capture/cfs_event_fifo.vhd)
- [处理器和片上外设](rtl) · [软件工具链与示例](sw) · [仿真](sim)
- [接口、输入格式与示例](project-extensions/riscv-event-capture/IMPLEMENTATION.md)

## 开源组件与许可

NEORV32 提供RISC-V 处理器与自定义外设接口。 [NEORV32 固定版本](https://github.com/stnolting/neorv32/tree/cae866608c89e65bb417379e63b53f12b842d3a3) · [构建文档](README.upstream.md) · [许可说明](LICENSE)
