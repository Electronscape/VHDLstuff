 -- Listing 13.1  
 -- ROM with synchonous read (inferring Block RAM)  
 -- character ROM  
 --  - 8-by-16 (8-by-2^4) font  
 --  - 128 (2^7) characters  
 --  - ROM size: 512-by-8 (2^11-by-8) bits  
 --        16K bits: 1 BRAM  
 
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;  

entity rom32x8 is
	port(
		address: in std_logic_vector(0 to 5);
		data: out std_ulogic_vector(0 to 7)
	);
end entity rom32x8;

architecture sevenseg of rom32x8 is
	type rom_array is array(natural range <>) of std_ulogic_vector(0 to 7);

	constant rom: rom_array := (
		
		"11111100",	-- P -----	
		"10000010", 
		"10000010",	
		"11111100", 
		"10000000", 
		"10000000",	
		"10000000",	
		"00000000",	
		
		"01111100",	-- O -----	
		"10000010", 
		"10000010",	
		"10000010",	
		"10000010",	
		"10000010",	
		"01111100",	
		"00000000",	
		
		"10000010",	-- N -----	
		"11000010", 
		"10100010",	
		"10010010",	
		"10001010",	
		"10000110", 
		"10000010",	
		"00000000", 
		
		"01111100", -- G -----
		"10000000",
		"10000000",
		"10011100",
		"10000010",
		"10000010",
		"01111100",
		"00000000"
	);
	
	
	--signal addr_reg: std_logic_vector(0 to 5);  
begin
	process(address)
	begin
		--addr_reg <= address;
		data<=ROM(to_integer(unsigned(address)));  
	end process;
end architecture;


	
	
	
	
	
	
	