library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;  



entity rom16x8 is
	port(
		clk: in std_logic;
		address: in std_logic_vector(0 to 3);
		data: out std_ulogic_vector(0 to 7)
	);
end entity rom16x8;

architecture sevenseg of rom16x8 is
	type rom_array is array(natural range <>) of std_ulogic_vector(0 to 7);

	constant rom: rom_array := (
		"00111100",
		"01000010",
		"10100101",
		"10000001",
		"10100101",
		"10011001",
		"01000010",
		"00111100"
	);
	
	signal addr_reg: std_logic_vector(0 to 3);  
begin

	process(clk)
	variable j: integer;
	begin
		if(clk'event and clk='1') then
			addr_reg <= address;
		end if;
	end process;
	data<=ROM(to_integer(unsigned(addr_reg)));  
end architecture;


	
	
	
	
	
	
	