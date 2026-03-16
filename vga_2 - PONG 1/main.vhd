
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_pong is
	port (
		CLOCK_50: in std_logic;
		VGA_HS, VGA_VS: out std_logic;
		VGA_R, VGA_G, VGA_B: out std_logic;
		BTN: in std_logic_vector(3 downto 0);
		AUTOBATT: in std_logic;
		AUTOBATT2: in std_logic;
		BEEPER: out std_logic;
		BEEPON: in std_logic
	);
end vga_pong;



ARCHITECTURE MAIN of vga_pong is
	SIGNAL VGACLK: STD_LOGIC:='0';
-------------------------------------------------
	COMPONENT pll
	PORT (
		inclk0	: IN 	STD_LOGIC  := '0';
		c0			: OUT STD_LOGIC 
	);
	END COMPONENT;

	component SYNC is
		port(
			CLK: in std_logic;
			hsync, vsync: out std_logic;
			R,G,B : out std_logic;
			BTN: in std_logic_vector(3 downto 0);
			AUTOBATT: in std_logic;
			AUTOBATT2: in std_logic;
			BEEPER: out std_logic;
			BEEPON: in std_logic
		);
	end component SYNC;
	signal we: std_logic:='0';
	signal addr: std_ulogic_vector(0 to 11);
	signal dataIn: std_ulogic_vector(0 to 2);
	signal dataOut : std_ulogic_vector(0 to 2);
	signal theData: std_ulogic_vector(0 to 2);
	
	signal setA: std_logic_vector(8 downto 0);
	signal setB: std_logic_vector(8 downto 0);
	signal resM: std_logic_vector(17 downto 0);
	
	signal mA, mB, mR: integer;
	
	component ramtest is
		port(
			q : out std_ulogic_vector(0 to 2);
			d : in std_ulogic_vector(0 to 2);
			addr : in std_ulogic_vector(0 to 11);
			we : in std_logic;
			clk : in std_logic
		);
	end component ramtest;
	
	component mult_a is
		port(
			clk : in std_logic;
			Nibble1: in std_logic_vector(8 downto 0);
			Nibble2: in std_logic_vector(8 downto 0);
			Result: out std_logic_vector(17 downto 0)
		);
	end component mult_a;

begin

	C1: pll port map (CLOCK_50, VGACLK);
	C3: SYNC port map (VGACLK, VGA_HS, VGA_VS, VGA_R, VGA_G, VGA_B, BTN, AUTOBATT, AUTOBATT2, BEEPER, BEEPON);
	RAM: ramtest port map(dataOut, dataIn, addr, we, CLOCK_50);
	
	MULTa: mult_a port map(CLOCK_50, setA, setB, resM);
	
	process(CLOCK_50)
	begin
		if(CLOCK_50'event and CLOCK_50='1') then
			we <='1';
			
			addr <= "010000011010";
			dataIn <="111";
			
			
			setA <= "011111110";
			setB <= "001001010";
		
			mA <= 201923;
			mB <= 201923;
		
			mR <= mA * mB;
			
		end if;
		
		
		
		
	end process;
	
end MAIN;