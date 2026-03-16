library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
--use ieee.std_ulogic.all;
use ieee.numeric_std.all;  

entity ramtest is

	port(
		q : out std_ulogic_vector(0 to 2);
		d : in std_ulogic_vector(0 to 2);
		addr : in std_ulogic_vector(0 to 11);
		we : in std_logic;
		clk : in std_logic
	);
end ramtest;

architecture rtl of ramtest is
type mem_type is array (0 to 4095) of std_ulogic_vector(0 to 2);
signal mem: mem_type;
begin
	--process(clk, we, addr)
	process(clk)
		begin
		if(clk'event and clk='1') then
			if(we ='1') then
				mem(to_integer(unsigned(addr))) <= d;
			end if;
		end if;
	end process;
	q <= mem(to_integer(unsigned(addr)));
end rtl;