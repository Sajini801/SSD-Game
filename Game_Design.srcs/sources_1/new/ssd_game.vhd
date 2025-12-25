-- team members: Sajini, Tooba, Taye

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ssd_game is
    Port (
        clk  : in  STD_LOGIC;
        stop : in  STD_LOGIC;
        dout : out std_logic_vector(6 downto 0);
        next_state_encoding : out std_logic_vector(6 downto 0)
    );
end ssd_game;


architecture rtl of ssd_game is

    type state_type is (S_a, S_ab, S_b, S_bc, S_c, S_cd, S_d, S_de, S_e, S_ef, S_f, S_fa);
    signal state      : state_type := S_a;
    signal next_state : state_type := S_a;
    signal seg_out    : STD_LOGIC_VECTOR(6 downto 0) := (others => '0');

    -- Counters
    signal counter    : std_logic := '0'; -- 1-bit counter
    constant MAIN_STATE_CYCLES      : integer := 2;  -- main states last 2 cycles
    constant INBETWEEN_STATE_CYCLES : integer := 1;  -- in-between states last 1 cycle

begin





proc_state : process(clk)
begin
    if rising_edge(clk) then
     if stop = '1' then
     -- force to S_a and held while the stop is 1
         state <= S_a;
         counter <= '1';  
     else
         if counter = '0' then
             state <= next_state;
            if (next_state = S_a) or (next_state = S_b) or (next_state = S_c)
                 or (next_state = S_d) or (next_state = S_e) or (next_state = S_f) then
                 counter <= '1';  -- Main_state_cycles = 2 → 1-bit counter
              else
                   counter <= '0';  -- inbetween_state_cycles = 1 → 0 cycles
               end if;
          else
               -- still inside current state, decrement
               counter <= '0';
          end if;
       end if;
    end if;
end process;






 
 -- Next state logic
    proc_next : process(state)
begin
    case state is
        when S_a  =>
            next_state <= S_ab;
            next_state_encoding <= "1100000";  -- S_ab
        when S_ab =>
            next_state <= S_b;
            next_state_encoding <= "0100000";  -- S_b
        when S_b  =>
            next_state <= S_bc;
            next_state_encoding <= "0110000";  -- S_bc
        when S_bc =>
            next_state <= S_c;
            next_state_encoding <= "0010000";  -- S_c
        when S_c  =>
            next_state <= S_cd;
            next_state_encoding <= "0011000";  -- S_cd
        when S_cd =>
            next_state <= S_d;
            next_state_encoding <= "0001000";  -- S_d
        when S_d  =>
            next_state <= S_de;
            next_state_encoding <= "0001100";  -- S_de
        when S_de =>
            next_state <= S_e;
            next_state_encoding <= "0000100";  -- S_e
        when S_e  =>
            next_state <= S_ef;
            next_state_encoding <= "0000110";  -- S_ef
        when S_ef =>
            next_state <= S_f;
            next_state_encoding <= "0000010";  -- S_f
        when S_f  =>
            next_state <= S_fa;
            next_state_encoding <= "1000010";  -- S_fa
        when S_fa =>
            next_state <= S_a;
            next_state_encoding <= "1000000";  -- wrap-around to S_a
    end case;
end process proc_next;









    -- Segment output logic based on state
    seg_out_proc: process(state)
    begin
        seg_out <= (others => '0');
        case state is
            when S_a  => seg_out <= "1000000"; -- a
            when S_ab => seg_out <= "1100000"; -- a,b
            when S_b  => seg_out <= "0100000"; -- b
            when S_bc => seg_out <= "0110000"; -- b,c
            when S_c  => seg_out <= "0010000"; -- c
            when S_cd => seg_out <= "0011000"; -- c,d
            when S_d  => seg_out <= "0001000"; -- d
            when S_de => seg_out <= "0001100"; -- d,e
            when S_e  => seg_out <= "0000100"; -- e
            when S_ef => seg_out <= "0000110"; -- e,f
            when S_f  => seg_out <= "0000010"; -- f
            when S_fa => seg_out <= "1000010"; -- f,a
        end case;
    end process seg_out_proc;
    dout <= seg_out;




end rtl;
