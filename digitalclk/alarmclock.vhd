LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY alarmclock IS
    PORT
	(inclk   		: IN	STD_LOGIC;---oneHz
	 addsubhour,addsubmin        : in  std_logic;---add or sub alarmclock;
	 alarmclkcon       : in  std_logic;---alarm clock signal
	 enablehour        : in std_logic;---enable hour alarmclkcon
	outputdatahour     : out INTEGER RANGE 0 to 59;---alarm clock hour
	outputdataminute		: OUT 	INTEGER RANGE 0 to 59);	---alarm clock minute
END ;

ARCHITECTURE a OF alarmclock IS
	SIGNAL	countbufferhour,countbufferminute	: INTEGER RANGE 0 to 59:=20;---Counting buffer 
   signal  countlogic,enalarmclkcon: std_logic;---Output clock driving signal	
BEGIN
enalarmclkcon<=alarmclkcon or enablehour;

PROCESS (inclk,addsubhour,enalarmclkcon)---set alarm clock hour
BEGIN	
if enalarmclkcon='0'  then
   if inclk'event and 	inclk='1' then
       if addsubhour='1' then
		     if countbufferhour<23 then
			     countbufferhour<=countbufferhour+1;
				else
				  countbufferhour<=0;
				end if;
		 else
		     if countbufferhour>0 then
			     countbufferhour<=countbufferhour-1;
				else
				  countbufferhour<=23;
				end if;
		 end if;
	end if;	 
end if;		
END PROCESS;

PROCESS (inclk,addsubmin,enalarmclkcon)---set alarm clock minute
BEGIN	
if alarmclkcon='0' and enablehour='1' then
   if inclk'event and 	inclk='1' then
       if addsubmin='1' then
		     if countbufferminute<59 then
			     countbufferminute<=countbufferminute+1;
				else
				  countbufferminute<=0;
				end if;
		 else
		     if countbufferminute>0 then
			     countbufferminute<=countbufferminute-1;
				else
				  countbufferminute<=59;
				end if;
		 end if;
	end if;	 
end if;		
END PROCESS;
outputdatahour<=countbufferhour;  
outputdataminute<=countbufferminute;	
END a;