library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library neorv32;

entity tb_cfs_event_fifo is
end entity;

architecture sim of tb_cfs_event_fifo is
  signal clk : std_ulogic := '0';
  signal rstn : std_ulogic := '0';
  signal pin_in : std_ulogic_vector(255 downto 0) := (others => '0');
  signal addr : std_ulogic_vector(15 downto 0) := (others => '0');
  signal wrdata, rsp : std_ulogic_vector(31 downto 0) := (others => '0');
  signal ben : std_ulogic_vector(3 downto 0) := "1111";
  signal stb, rw, ack, irq : std_ulogic := '0';
begin
  clk <= not clk after 5 ns;
  dut : entity neorv32.neorv32_cfs(event_fifo)
    port map(clk, rstn, addr, wrdata, ben, stb, rw, rsp, ack, irq, pin_in, open);

  stimulus : process
    variable cycle : natural := 0;
    type expected_t is array (0 to 4) of natural;
    variable expected : expected_t;
    procedure tick is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
      if rstn = '1' then
        cycle := cycle + 1;
      else
        cycle := 0;
      end if;
    end procedure;
    procedure read_word(offset, value : natural) is
    begin
      addr <= std_ulogic_vector(to_unsigned(offset, 16));
      rw <= '0';
      stb <= '1';
      tick;
      assert ack = '1' and unsigned(rsp) = value
        report "bad read at offset " & natural'image(offset) severity failure;
      stb <= '0';
      tick;
      assert ack = '0' and rsp = x"00000000" severity failure;
    end procedure;
    procedure write_control(value : natural; mask : std_ulogic_vector := "1111") is
    begin
      addr <= x"000C";
      rw <= '1';
      ben <= mask;
      wrdata <= std_ulogic_vector(to_unsigned(value, 32));
      stb <= '1';
      tick;
      assert ack = '1' and rsp = x"00000000" severity failure;
      stb <= '0';
      tick;
    end procedure;
    procedure event_pulse(variable timestamp : out natural) is
    begin
      timestamp := cycle;
      pin_in(0) <= '1';
      tick;
      tick; -- Additional high cycle must not create a second entry.
      pin_in(0) <= '0';
      tick;
    end procedure;
    variable discarded : natural;
  begin
    tick;
    rstn <= '1';
    tick;
    read_word(0, 0);
    read_word(4, 0);
    write_control(1, "0001");
    assert irq = '0' severity failure;
    read_word(12, 0);
    write_control(1);
    read_word(12, 1);
    for i in 0 to 3 loop
      event_pulse(expected(i));
    end loop;
    event_pulse(discarded);
    read_word(0, 4);
    read_word(8, 1);
    assert irq = '1' severity failure;

    -- A full queue can pop its oldest timestamp and take a new one on the same edge.
    expected(4) := cycle;
    pin_in(0) <= '1';
    addr <= x"0004";
    stb <= '1';
    rw <= '0';
    tick;
    assert ack = '1' and unsigned(rsp) = expected(0) severity failure;
    stb <= '0';
    pin_in(0) <= '0';
    tick;
    read_word(0, 4);
    read_word(8, 1);
    for i in 1 to 4 loop
      read_word(4, expected(i));
    end loop;
    read_word(0, 0);
    assert irq = '0' severity failure;
    write_control(3);
    read_word(8, 0);
    event_pulse(discarded);
    assert irq = '1' severity failure;
    rstn <= '0';
    tick;
    assert irq = '0' and ack = '0' severity failure;
    rstn <= '1';
    tick;
    read_word(0, 0);
    read_word(12, 0);
    report "PASS: CFS register handshake, FIFO order, IRQ, overflow and reset" severity note;
    std.env.finish;
  end process;
end architecture;
