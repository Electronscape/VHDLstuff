library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


package MY is
	procedure DRAWSPRITE(signal HPOS, VPOS : in integer; constant Xpos, Ypos: in integer; signal R,G,B, D : out std_logic; signal Drom_addr: out std_logic_vector(0 to 3); signal Dfont_word: in std_ulogic_vector(0 to 7));
	procedure DRAWICON(signal HPOS, VPOS, Xpos, Ypos: in integer; signal R,G,B: out std_logic; signal DRAW: out std_logic; constant charoff: in integer);	
	procedure NUMBERTXT(signal HPOS, VPOS, XPos, Ypos: in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic; signal SCORE1: in integer range 0 to 9);
	procedure GFXBALL(signal XCur, Ycur, Xpos, Ypos: in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic);
	procedure GFXWALL(signal HPOS, VPOS, Ypos: 		 in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic);
	procedure GFXBATT(signal HPOS, VPOS, XPos, Ypos: in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic);	
end MY;

package body MY is
	procedure DRAWSPRITE(signal HPOS, VPOS : in integer; constant Xpos, Ypos: in integer; signal R,G,B, D : out std_logic; signal Drom_addr: out std_logic_vector(0 to 5); signal Dfont_word: in std_ulogic_vector(0 to 7)) is
	variable TMPX, TMPY: integer;
	variable TMPS: integer;
	variable rgb : std_logic_vector(0 to 2);
	begin	
		if((HPOS>Xpos-1) and (HPOS<Xpos+32) and (VPOS>Ypos-1) and (VPOS<Ypos+8)) then
			rgb := std_logic_vector(to_unsigned(VPOS+1, rgb'length));
			R<=rgb(0);
			G<=rgb(1);
			B<=rgb(2);  
			TMPY := VPOS - (Ypos);
			TMPX := HPOS - (Xpos);
			TMPS := ((TMPX / 8) * 8) + TMPY;
			Drom_addr <= std_logic_vector(to_unsigned(TMPS, Drom_addr'length));
			D <= Dfont_word(TMPX mod 8);
		else
			D<='0';
		end if;
	end DRAWSPRITE;

	procedure DRAWICON(signal HPOS, VPOS, Xpos, Ypos: in integer; signal R,G,B: out std_logic; signal DRAW: out std_logic; constant charoff: in integer) is
	type ICONARR is array(0 to ((8 * 13)-1)) of std_logic_vector(0 to 7);
	variable ICON: ICONARR := (
		"11111110",	--F 0
		"10000000",
		"10000000",
		"11111110",
		"10000000",
		"10000000",
		"10000000",
		"00000000",

		"01111100",	--P 1
		"10000010",
		"10000010",
		"11111100",
		"10000000",
		"10000000",
		"10000000",
		"00000000",

		"01111100",	--G 2
		"10000000",
		"10000000",
		"10011100",
		"10000010",
		"10000010",
		"01111100",
		"00000000",

		"01111100",	-- A 3
		"10000010",
		"10000010",
		"11111110",
		"10000010",
		"10000010",
		"10000010",
		"00000000",
		
		"11000110", -- M 4
		"11000110",
		"10101010",
		"10010010",
		"10000010",
		"10000010",
		"10000010",
		"00000000",
		
		"00111000",	-- I 5
		"00010000",
		"00010000",
		"00010000",
		"00010000",
		"00010000",
		"00111000",
		"00000000",
		
		"01111110",	-- C 6
		"10000000",
		"10000000",
		"10000000",
		"10000000",
		"10000000",
		"01111110",
		"00000000",
		
		"11111100",	-- R 7
		"10000010",
		"10000010",
		"11111100",
		"10010000",
		"10001000",
		"10000110",
		"00000000",
		
		"01111100",	-- O 8
		"10000010",
		"10000010",
		"10000010",
		"10000010",
		"10000010",
		"01111100",
		"00000000",
		
		"01111110",	-- S 9
		"10000000",
		"10000000",
		"01111100",
		"00000010",
		"00000010",
		"11111100",
		"00000000",
		
		"10000010",	-- H 10
		"10000010",
		"10000010",
		"11111110",
		"10000010",
		"10000010",
		"10000010",
		"00000000",
		
		"11111110",	-- F 11
		"10000000",
		"10000000",
		"11111100",
		"10000000",
		"10000000",
		"10000000",
		"00000000",
		
		"10000010",	-- X 12
		"01000100",
		"00101000",
		"00010000",
		"00101000",
		"01000100",
		"10000010",
		"00000000"
		
	);
	variable DICON: std_logic_vector(0 to 7);
	variable TMPX, TMPY: integer;
	begin
		if((HPOS>Xpos) and (HPOS<Xpos+9) and (VPOS>Ypos) and (VPOS<Ypos+9)) then
			
			R<='1';
			G<='0';
			B<='1';
			DRAW <= '0';
			
			TMPY := VPOS - (Ypos+1);
			TMPX := HPOS - (Xpos+1);
			DICON := ICON(TMPY + (charoff * 8));
			
			if(DICON(TMPX)='1') then
				DRAW <= '1';
			end if;
		else
			DRAW<='0';
		end if;
	
	end DRAWICON;

	
	procedure NUMBERTXT(signal HPOS, VPOS, XPos, Ypos: in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic; signal SCORE1: in integer range 0 to 9) is
	type ACHARBITS is array(0 to 9) of std_logic_vector(0 to 6); -- create the array
	variable charbits: ACHARBITS := (	-- set the array
		"1111110",
		"0110000",
		"1101101",
		"1111001",
		"0110011",
		"1011011",
		"0011111",
		"1110000",
		"1111111",
		"1110011"
	);
	
	variable char: std_logic_vector(0 to 6);	
	begin	
		if((HPOS>Xpos) and (HPOS<Xpos+32) and (VPOS>Ypos) and (VPOS<Ypos+44)) then
			R<='1';
			G<='1';
			B<='1';
			
			DRAW<='0';
			char := charbits(SCORE1);
			
			if((char(0)='1') and (VPOS<Ypos+8)) then
				DRAW<='1';
			end if;
			
			if((char(1)='1') and (HPOS>Xpos+24) and (VPOS<Ypos+23)) then
				DRAW<='1';
			end if;
			
			if((char(2)='1') and (HPOS>Xpos+24) and (VPOS>Ypos+22)) then
				DRAW<='1';
			end if;
			
			if((char(3)='1') and (VPOS>Ypos+36)) then
				DRAW<='1';
			end if;
			
			if((char(4)='1') and (HPOS<Xpos+8) and (VPOS>Ypos+22)) then
				DRAW<='1';
			end if;
			
			if((char(5)='1') and (HPOS<Xpos+8) and (VPOS<Ypos+23)) then
				DRAW<='1';
			end if;
			
			if((char(6)='1') and (VPOS>Ypos+18) and (VPOS<Ypos+26)) then
				DRAW<='1';
			end if;
			
			
			
		else
			DRAW<='0';
		end if;
	
	end NUMBERTXT;

	procedure GFXBALL(signal XCur, Ycur, Xpos, Ypos: in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic) is
	type BALLGFXARR is array(0 to 9) of std_logic_vector(0 to 9); -- create the array
	variable ballbits: BALLGFXARR := (	-- set the array
		"0000110000",
		"0011111000",
		"0111111110",
		"0111111110",
		"1111001111",
		"1111001111",
		"0111111110",
		"0111111110",
		"0011111100",
		"0000110000"
	);
	
	variable BALLSPRITE: std_logic_vector(0 to 9);
	variable TMPX, TMPY: integer;
	begin
		if((Xcur>Xpos and Xcur<Xpos+11) and (Ycur>Ypos and Ycur<Ypos+11)) then
			R<='0';
			G<='1';
			B<='0';
			DRAW<='0';
			
			TMPY := YCur - (Ypos+1);
			TMPX := Xcur - (Xpos+1);
			BALLSPRITE := ballbits(TMPY);
			
			if(BALLSPRITE(TMPX)='1') then
				DRAW <= '1';
			end if;
			
		else
			DRAW<='0';
		
		end if;
		
	end GFXBALL;
	
	procedure GFXWALL(signal HPOS, VPOS, Ypos: in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic) is
	begin
		if((HPOS>160 and HPOS<800) and (VPOS>Ypos and VPOS<Ypos+10))then
			R<='1';
			G<='1';
			B<='1';
			DRAW<='1';
		else
			DRAW<='0';
		end if;
	end GFXWALL;
	
	procedure GFXBATT(signal HPOS, VPOS, Xpos, Ypos: in integer; signal R, G, B: out std_logic; signal DRAW: out std_logic) is
	begin
		if((HPOS>Xpos and HPOS<Xpos+10) and (VPOS>Ypos and VPOS<Ypos+40)) then
			R<='1';
			G<='1';
			B<='0';
			DRAW<='1';
		else
			DRAW<='0';
		end if;
	end GFXBATT;
	
end MY;
