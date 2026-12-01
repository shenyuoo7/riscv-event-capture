# NEORV32 CFS event timestamp queue

`event_fifo` is a second architecture of the upstream `neorv32_cfs` entity. The
test binds it explicitly and uses the real upstream bus ports. For SoC
integration, analyze this architecture into the `neorv32` library after the
upstream CFS file and select this architecture in the SoC CFS binding.

Use input `cfs_in_i(0)` in the same clock domain. A pulse must be sampled high
on at least one rising clock edge and separately sampled low between events.
The 32-bit timestamp counts cycles since reset, with wraparound. The queue
keeps four entries in arrival order, discards a new entry when full, and
increments a saturating lost counter. A simultaneous pop releases one slot
even at full occupancy. The interrupt is level-sensitive and reports a
nonempty queue when enabled.

| Byte offset | Operation | Data |
| --- | --- | --- |
| 0x0 | Read | Queue level in bits 2:0 |
| 0x4 | Read | Pop oldest timestamp, or return zero if empty |
| 0x8 | Read | Lost-event count |
| 0xc | Read / full-word write | Bit 0 enables IRQ. Write bit 1 to clear lost count |

Software should read the level before popping because timestamp zero is valid.
Reads use 32-bit aligned MMIO access. The GHDL test runs with
`sh portfolio/run.sh` from the clone. It checks the actual CFS interface,
with a testbench standing in for the processor. Processor execution,
firmware, asynchronous pin synchronization and synthesis need separate tests.
