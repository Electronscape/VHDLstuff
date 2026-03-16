library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;
--use ieee.std_logic_arith.all;
use work.my.all;



entity SYNC is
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
	
end SYNC;


architecture MAIN of SYNC is
	signal HPOS: integer range 0 to 800 :=0; -- horz full period
	signal VPOS: integer range 0 to 524 :=0;  -- 1px [480px] 38px 3px
	
	-- BALL --
	signal BALLS_X: std_logic :='0';
	signal BALLS_Y: std_logic :='1';
	signal BALL_X:  integer range 0 to 800 :=480;
	signal BALL_Y:  integer range 0 to 524 :=388;
	signal DRAW, Rd, Gd, Bd: std_logic;	-- BALL
	
	
	signal DRAWF1, Rd1, Gd1, Bd1: std_logic; -- FIELD 1
	signal VAR_F1: integer range 0 to 525 :=144;
	
	
	signal DRAWF2, Rd2, Gd2, Bd2: std_logic; -- FIELD 2
	signal VAR_F2: integer range 0 to 525 :=515;
	
	
	signal BATT1_X: integer range 0 to 800 :=190;
	signal BATT1_Y: integer range 0 to 525 :=300;
	signal DRAWB1, Rb1, Gb1, Bb1: std_logic; -- BATT 1
	
	signal BATT2_X: integer range 0 to 800 :=760;
	signal BATT2_Y: integer range 0 to 525 :=300;
	signal DRAWB2, Rb2, Gb2, Bb2: std_logic; -- BATT 1
	
	
	-- TEXT STUFF -- -- MORE A 7 SEGMENT NUMBER REALLY ---
	signal TEXT1_LEFT : integer := 400;
	signal TEXT1_TOP : integer := 50;
	signal SCORE_DRW1: std_logic;
	signal SCORE_1: integer range 0 to 9 :=0;
	signal SCORE_R1, SCORE_G1, SCORE_B1: std_logic;
	
	signal TEXT2_LEFT : integer := 520;
	signal TEXT2_TOP : integer := 50;
	signal SCORE_DRW2: std_logic;
	signal SCORE_2: integer range 0 to 9 :=0;
	signal SCORE_R2, SCORE_G2, SCORE_B2: std_logic;
	
	
	signal ICON_LEFT: integer:= 470;
	signal ICON_TOP: integer:=70;
	signal ICON_R, ICON_G, ICON_B: std_logic;
	signal ICON_R1, ICON_G1, ICON_B1: std_logic;
	signal ICON_R2, ICON_G2, ICON_B2: std_logic;
	signal ICON_R3, ICON_G3, ICON_B3: std_logic;
	
	
	signal ICON_DRAW: std_logic;
	signal ICON_DRAW1: std_logic;
	signal ICON_DRAW2: std_logic;
	signal ICON_DRAW3: std_logic;
	
	signal ICON_C1: integer :=0;
	
	signal TICKER: integer:=0;
	
	
	signal FLIP: std_logic;

	type vs is array(0 to 17) of integer;
	type vsd is array(0 to 17) of std_logic;
	signal TXT_DRA: vsd;
	signal TXT_DRR: vsd;
	signal TXT_DRG: vsd;
	signal TXT_DRB: vsd;
	signal TXT_X: vs;
	signal TXT_Y: vs;
	
	signal blip_snder: integer range 0 to 5;
	
	type textorderarr is array(0 to 17) of integer;
	signal txtord: textorderarr := (
		0,1,2,3,		 				-- FPGA  
		4,5,6,7,8,6,10,5,1,9,	-- MICROCHIPS
		1,1,1,1
	);
	
	
	signal spr_R, spr_G, spr_B, spr_D: std_logic;
	
	-- MODE 1: 640 x 480 @ 60hz
	signal targR, targG, targB : std_logic;
	
	signal rom_addr: std_logic_vector(0 to 5);  
   signal font_word: std_ulogic_vector(0 to 7);  
	
	signal Drom_addr: std_logic_vector(0 to 5);  
   signal Dfont_word: std_ulogic_vector(0 to 7);  
	
	signal we: std_logic:='0';
	signal addr: std_ulogic_vector(0 to 11);
	signal dataIn: std_ulogic_vector(0 to 2);
	signal dataOut : std_ulogic_vector(0 to 2);
	signal theData: std_ulogic_vector(0 to 2);
	
	component ramtest is
		port(
			q : out std_ulogic_vector(0 to 2);
			d : in std_ulogic_vector(0 to 2);
			addr : in std_ulogic_vector(0 to 11);
			we : in std_logic;
			clk : in std_logic
		);
	end component ramtest;
	

	signal memoffsetRot: integer range 0 to 4095;
	
	signal memOffsetX: integer range 0 to 127;
	signal memOffsetY: integer range 0 to 31;
	
	signal addrin : integer range 0 to 12;
	
	signal rgb : std_ulogic_vector(0 to 2);
	signal rgb2 : std_ulogic_vector(0 to 2);
	signal rgbRotator : integer range 0 to 7;
	signal vtime: integer range 0 to 6;
	
begin
	theFontRom: entity work.rom32x8
		port map(address=>rom_addr, data=>font_word);
	
	
	RAM: ramtest port map(dataOut, dataIn, addr, we, CLK);
	
	GFXBALL(HPOS, VPOS, BALL_X, BALL_Y, Rd, Gd, Bd, DRAW);
	
	GFXWALL(HPOS, VPOS, VAR_F1, Rd1, Gd1, Bd1, DRAWF1);
	GFXWALL(HPOS, VPOS, VAR_F2, Rd2, Gd2, Bd2, DRAWF2);
	
	GFXBATT(HPOS, VPOS, BATT1_X, BATT1_Y, Rb1, Gb1, Bb1, DRAWB1);
	GFXBATT(HPOS, VPOS, BATT2_X, BATT2_Y, Rb2, Gb2, Bb2, DRAWB2);
	
	
	NUMBERTXT(HPOS, VPOS, TEXT1_LEFT, TEXT1_TOP, SCORE_R1, SCORE_G1, SCORE_B1, SCORE_DRW1, SCORE_1);
	NUMBERTXT(HPOS, VPOS, TEXT2_LEFT, TEXT2_TOP, SCORE_R2, SCORE_G2, SCORE_B2, SCORE_DRW2, SCORE_2);
	
	process(CLK)
	begin
		-- thhis function needs to be here as the rom has a clock in to make the change to rom address
		DRAWSPRITE(HPOS, VPOS, 470, 120, spr_R, spr_G, spr_B, spr_D, Drom_addr, Dfont_word);	-- this is the PONG word :)
		Dfont_word <= font_word;
		rom_addr <= Drom_addr;
		
		if(CLK'EVENT and CLK='1') then
		
			for RANZEE_INDEX in 0 to 3 loop
				TXT_X(RANZEE_INDEX) <= 180  + (RANZEE_INDEX * 8);
				TXT_Y(RANZEE_INDEX) <= 130;
			end loop;
			
			for NIGHTFOX_INDEX in 4 to 13 loop
				TXT_X(NIGHTFOX_INDEX) <= 670  + (NIGHTFOX_INDEX * 8);
				TXT_Y(NIGHTFOX_INDEX) <= 130;
			end loop;
		
			for txt_tina_go in 0 to 17 loop
				DRAWICON(HPOS, VPOS, TXT_X(txt_tina_go), 
					TXT_Y(txt_tina_go), 
					TXT_DRR(txt_tina_go), 
					TXT_DRG(txt_tina_go), 
					TXT_DRB(txt_tina_go), 
					TXT_DRA(txt_tina_go), txtord(txt_tina_go));
			end loop;
			
			----------------- GRAPHICS ---------------------------
			-- box graphics draw time
			FLIP <= not FLIP;
			
			targR<='0';
			targG<='0';
			targB<='0';
			
			if(VPOS<VAR_F1)then
				targR<='0';
				targG<='0';
				targB<='0';
			end if;
			
			if(((HPOS > 460 and HPOS<510) and (VPOS = 115 or VPOS = 131)) or ((HPOS = 460 or HPOS=510) and (VPOS>115 and VPOS<131))) then
				rgb2 <= std_ulogic_vector(to_unsigned(rgbRotator, rgb2'length));
				targR<=rgb2(0);
				targG<=rgb2(1);
				targB<=rgb2(2);
			end if;
			
			if((HPOS> 200 and HPOS < (200+128)) and (VPOS = 70 or VPOS= (70+32))) then
				targR<='0';
				targG<='0';
				targB<='1';
			end if;
			
			if((HPOS= 200 or HPOS = (200+128)) and (VPOS > 70 and VPOS< (70+32))) then
				targR<='0';
				targG<='0';
				targB<='1';
			end if;
			
			if((HPOS> 200 and HPOS < (200+128)) and (VPOS > 70 and VPOS< (70+32))) then
				we <='0';
				
				memoffsetRot <= ( HPOS-201 ) + (( VPOS-71) * 128);
				addr <= std_ulogic_vector(to_unsigned(memoffsetRot+3, addr'length));
				
				--if(HPOS < 203) then
				--	targR <= '1';
				--	targG <= '0';
				--	targB <= '0';
				--else
					targR <= dataOut(0);
					targG <= dataOut(1);
					targB <= dataOut(2);	
				--end if;
			end if;
			
			if((HPOS = 1 or HPOS = 2) and VPOS = 480) then
				rgb <= AUTOBATT & AUTOBATT2 & BEEPON;
				memoffsetRot <= memOffsetX + (memOffsetY * 128);
				we <='1';
				
				addr <= std_ulogic_vector(to_unsigned(memoffsetRot, addr'length));
				
				dataIn <= rgb;
			end if;
			
			if(HPOS =160 or HPOS =799 or VPOS=44 or VPOS=684)then
				targR<='1';
				targG<='1';
				targB<='1';
			end if;
			
			-- back ground --
			if(HPOS > 160 and HPOS < 800 and VPOS> VAR_F1 and FLIP='1') then
				targR<='0';
				targG<='0';
				targB<='1';
			end if;
			
			-- the net --
			if(HPOS > 480 and HPOS < 490 and VPOS> VAR_F1 and FLIP='1') then
				targR<='1';
				targG<='1';
				targB<='0';
			end if;
			
			-- DRAW SILLY SPRITE --
			if(spr_D='1') then
				targR <= spr_R;
				targG <= spr_G;
				targB <= spr_B;
			end if;
			
			-- TEXT -----------------------
			for DINDEX in 0 to 17 loop
				if(TXT_DRA(DINDEX)='1')then
					targR<=TXT_DRR(DINDEX);
					targG<=TXT_DRG(DINDEX);
					targB<=TXT_DRB(DINDEX);
				end if;
			end loop;
			
			
			if(ICON_DRAW='1')then
				targR<=ICON_R;
				targG<=ICON_G;
				targB<=ICON_B;
			end if;
			if(ICON_DRAW1='1')then
				targR<=ICON_R1;
				targG<=ICON_G1;
				targB<=ICON_B1;
			end if;
			if(ICON_DRAW2='1')then
				targR<=ICON_R2;
				targG<=ICON_G2;
				targB<=ICON_B2;
			end if;
			if(ICON_DRAW3='1')then
				targR<=ICON_R3;
				targG<=ICON_G3;
				targB<=ICON_B3;
			end if;
			
			-- text -----------------------

			if(SCORE_DRW1='1')then
				targR<=SCORE_R1;
				targG<=SCORE_G1;
				targB<=SCORE_B1;
			end if;
			
			if(SCORE_DRW2='1')then
				targR<=SCORE_R2;
				targG<=SCORE_G2;
				targB<=SCORE_B2;
			end if;
			
			if(DRAW='1')then
				targR<=Rd;
				targG<=Gd;
				targB<=Bd;
			end if;
			
			if(DRAWF1='1')then
				targR<=Rd1;
				targG<=Gd1;
				targB<=Bd1;
			end if;
			
			if(DRAWF2='1')then
				targR<=Rd2;
				targG<=Gd2;
				targB<=Bd2;
			end if;
			
			if(DRAWB1='1')then
				targR<=Rb1;
				targG<=Gb1;
				targB<=Bb1;
			end if;
			
			if(DRAWB2='1')then
				targR<=Rb2;
				targG<=Gb2;
				targB<=Bb2;
			end if;
			
			R<=targR;
			G<=targG;
			B<=targB;
			
			-- the vsync at the top (should be at the end of the screen draw right?)
			--VSYNC::
			if(VPOS=1 and HPOS=1) then
				FLIP <='0';
				vtime <= vtime +1;
				if(vtime = 3) then
					rgbRotator <= rgbRotator +1;
				end if;
				/*
				TICKER <= TICKER + 1;
				if(TICKER = 10) then
					TICKER <=0;
					SCORE_2 <= SCORE_2 + 1;
					if(SCORE_2=9) then
						SCORE_2<=0;
					end if;
				end if;
				*/
				if(blip_snder>0) then
					blip_snder <= blip_snder -1;
				end if;
				if(blip_snder=3)then
					BEEPER <= '0';
				end if;
				if(blip_snder=4)then
					BEEPER <= BEEPON;
				end if;
				
				-------- GAME LOGIC HERE ----------
				if(AUTOBATT='1' and BALLS_X='0')then
					if(BALL_Y < BATT2_Y)then
						if(BATT2_Y>(VAR_F1+20))then
							BATT2_Y <= BATT2_Y - 9;
						end if;
					end if;
					if(BALL_Y > (BATT2_Y + 40))then
						if(BATT2_Y<476)then
							BATT2_Y <= BATT2_Y + 9;
						end if;
						
					end if;
					
				else
					if(BTN(0)='0')then
						if(BATT2_Y<476)then
							BATT2_Y <= BATT2_Y + 11;
						end if;
					end if;
					if(BTN(1)='0')then
						if(BATT2_Y>(VAR_F1+20))then
							BATT2_Y <= BATT2_Y - 11;
						end if;
					end if;
				
				end if;
				
				if(AUTOBATT2='1' and BALLS_X='1')then
					if(BALL_Y < BATT1_Y)then
						if(BATT1_Y>(VAR_F1+20))then
							BATT1_Y <= BATT1_Y - 9;
						end if;
					end if;
					if(BALL_Y > (BATT1_Y + 40))then
						if(BATT1_Y<476)then
							BATT1_Y <= BATT1_Y + 9;
						end if;
						
					end if;
				else
					if(BTN(2)='0')then
						if(BATT1_Y<476)then
							BATT1_Y <= BATT1_Y + 11;
						end if;
					end if;
					if(BTN(3)='0')then
						if(BATT1_Y>(VAR_F1+20))then
							BATT1_Y <= BATT1_Y - 11;
						end if;
					end if;
				end if;
				
				if(BTN(2)='0') then
					memOffsetX <= memOffsetX+1;
				end if;
				if(BTN(3)='0') then
					memOffsetX <= memOffsetX-1;
				end if;
				
				if(BTN(0)='0') then
					memOffsetY <= memOffsetY+1;
				end if;
				if(BTN(1)='0') then
					memOffsetY <= memOffsetY-1;
				end if;
				
				
				if(BALLS_X='0')then
					BALL_X <= BALL_X + 6;
				else
					BALL_X <= BALL_X - 6;
				end if;
				
				if(BALLS_Y='0')then
					BALL_Y <= BALL_Y + 6;
				else
					BALL_Y <= BALL_Y - 6;
				end if;
			
				if(BALL_X<162)then 
					
					BALL_X <= 480;
					BALLS_X <='1'; 
					SCORE_2 <= SCORE_2 +1;
					if(SCORE_2=9)then
						SCORE_2 <=0;
					end if;
				end if;
				if(BALL_X>190 and BALL_X<210 and BALL_Y>BATT1_Y and BALL_Y<(BATT1_Y+40))then
					BALL_X <= 210;
					BALLS_X <='0'; 
					blip_snder <=5;
				end if;
				if(BALL_X>740 and BALL_X<760 and BALL_Y>BATT2_Y and BALL_Y<(BATT2_Y+40))then
					BALL_X <= 740;
					BALLS_X <='1'; 
					blip_snder <=5;
				end if;
				
				if(BALL_X>786)then 
					BALL_X <= 480;
					BALLS_X <='0'; 
					SCORE_1 <= SCORE_1 +1;
					if(SCORE_1=9)then
						SCORE_1 <=0;
					end if;
				end if;
				
				if(BALL_Y<162)then 
					BALLS_Y <='0'; 
					blip_snder <=5;
				end if;
				if(BALL_Y>500)then 
					BALLS_Y <='1'; 
					blip_snder <=5;
				end if;
				
			end if;
			
			------------------------------------------------------
			----------- VGA SIGNAL CONTROL -----------------------
			------------------------------------------------------
			-- From left to right --
			if(HPOS < 800)then	-- beam from left to right
				HPOS <= HPOS +1;
				
			else
				HPOS <= 0;			-- beam back to left
				
				if(VPOS < 600)then	-- next line down
					VPOS <= VPOS +1;
				else
					VPOS <= 0;		-- back to top line
				
				end if;
			end if;

			if(HPOS>15 and HPOS<113) then -- 160 / 48 + 112px sync
				HSYNC <= '0';
			else 
				HSYNC <= '1';
			end if;
		
			if(VPOS>10 and VPOS<13) then	-- VSYNC
				VSYNC <= '0';
			else 
				VSYNC <= '1';
			end if;
				
			-- starting X on the screen is 160
			-- starting Y on the screen is 44
			if((HPOS>0 and HPOS<160) or (VPOS>0 and VPOS<44))then --28 / 48
				R<='0';
				G<='0';
				B<='0';
			end if;
		end if;
		
	end process;
end MAIN;			
			
			
			
			
			
			
			
			
			
			
			
			
			
			
			
			