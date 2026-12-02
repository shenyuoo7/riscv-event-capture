library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

architecture event_fifo of neorv32_cfs is
  constant depth_c : natural := 4;
  type fifo_t is array (0 to depth_c - 1) of unsigned(31 downto 0);
  signal fifo : fifo_t;
  signal wr_idx, rd_idx : natural range 0 to depth_c - 1;
  signal level : natural range 0 to depth_c;
  signal cycle_count, lost_count : unsigned(31 downto 0);
  signal previous_input, irq_enabled : std_ulogic;
begin
  cfs_out_o <= (others => '0');
  irq_o <= '1' when irq_enabled = '1' and level /= 0 else '0';

  process(clk_i, rstn_i)
    variable pop, push, clear_lost : boolean;
  begin
    if rstn_i = '0' then
      wr_idx <= 0;
      rd_idx <= 0;
      level <= 0;
      cycle_count <= (others => '0');
      lost_count <= (others => '0');
      previous_input <= '0';
      irq_enabled <= '0';
      rsp_ack_o <= '0';
      rsp_data_o <= (others => '0');
    elsif rising_edge(clk_i) then
      rsp_ack_o <= req_stb_i;
      rsp_data_o <= (others => '0');
      cycle_count <= cycle_count + 1;
      previous_input <= cfs_in_i(0);
      pop := false;
      clear_lost := false;

      if req_stb_i = '1' then
        if req_rw_i = '0' then
          case req_addr_i(15 downto 2) is
            when "00000000000000" =>
              rsp_data_o(2 downto 0) <= std_ulogic_vector(to_unsigned(level, 3));
            when "00000000000001" =>
              if level /= 0 then
                rsp_data_o <= std_ulogic_vector(fifo(rd_idx));
                pop := true;
              end if;
            when "00000000000010" =>
              rsp_data_o <= std_ulogic_vector(lost_count);
            when "00000000000011" =>
              rsp_data_o(0) <= irq_enabled;
            when others => null;
          end case;
        elsif req_ben_i = "1111" and req_addr_i(15 downto 2) = "00000000000011" then
          irq_enabled <= req_data_i(0);
          clear_lost := req_data_i(1) = '1';
        end if;
      end if;

      push := cfs_in_i(0) = '1' and previous_input = '0';
      if clear_lost then
        lost_count <= (others => '0');
      end if;
      if push then
        if level < depth_c or pop then
          fifo(wr_idx) <= cycle_count;
          wr_idx <= (wr_idx + 1) mod depth_c;
        else
          push := false;
          if clear_lost then
            lost_count <= to_unsigned(1, lost_count'length);
          elsif lost_count /= x"FFFFFFFF" then
            lost_count <= lost_count + 1;
          end if;
        end if;
      end if;
      if pop then
        rd_idx <= (rd_idx + 1) mod depth_c;
      end if;
      if push and not pop then
        level <= level + 1;
      elsif pop and not push then
        level <= level - 1;
      end if;
    end if;
  end process;
end architecture;
