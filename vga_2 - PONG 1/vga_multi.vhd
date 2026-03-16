library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mult_a is
   port
   (
		clk : in std_logic;
      Nibble1: in std_logic_vector(8 downto 0);
		Nibble2: in std_logic_vector(8 downto 0);
      Result: out std_logic_vector(17 downto 0)
   );
end entity mult_a;

architecture Behavioral of mult_a is
begin

	process(clk, Nibble1, Nibble2)
	begin
		if(clk'event and clk='1') then
			Result <= std_logic_vector(unsigned(Nibble1) * unsigned(Nibble2));
		end if;
	end process;

end architecture Behavioral;