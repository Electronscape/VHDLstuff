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

	

begin
	C1: pll port map (CLOCK_50, VGACLK);
	--C2: rom16x8 port map(address, data);
	C3: SYNC port map (VGACLK, VGA_HS, VGA_VS, VGA_R, VGA_G, VGA_B, BTN, AUTOBATT, AUTOBATT2, BEEPER, BEEPON);
		
	
end MAIN;