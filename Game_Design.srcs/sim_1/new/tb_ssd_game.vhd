-- tb_ssd_game.vhd

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ssd_game is
end tb_ssd_game;

architecture Behavioral of tb_ssd_game is

    signal clk  : std_logic := '0';
    signal stop : std_logic := '0';
    signal dout : std_logic_vector(6 downto 0);
    signal next_state_encoding : std_logic_vector(6 downto 0);

begin

 
    uut: entity work.ssd_game
        port map(
            clk  => clk,
            stop => stop,
            dout => dout,
            next_state_encoding => next_state_encoding
        );

    -- Clock Process
    -- Within simulation, we are using a 100Mhz clock to fit the 1000ns Simulation time
    -- An Implementation to match the 
    clk_process : process
    begin
        clk <= '0';
        wait for 10 ns;
        clk <= '1';
        wait for 10 ns;
    end process;

    stim_proc : process
    begin
        -- Apply reset
        stop <= '0';
        wait for 50 ns;
   

        -- Let FSM run for some time
        wait for 500 ns;

        -- Test stop signal: force FSM to S_a
        stop <= '1';
        wait for 100 ns;
        stop <= '0';

        wait;
    end process;

end Behavioral;
