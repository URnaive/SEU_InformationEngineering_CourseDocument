STACK  SEGMENT  STACK
DW  200H  DUP(?)
STACK  ENDS

DATA  SEGMENT
KEY  DB  ?
BUF  DB  "KEYINT"
KEY2  DB  2 DUP (?)
BUF2  DB  "TIMEINT"
COUNT  DB  ?
COUNT2  DB  2 DUP(?)
TIMES  DB  0
DATA  ENDS

CODE  SEGMENT
	ASSUME  CS:CODE, SS:STACK, DS:DATA

START:	MOV  AX, STACK
	MOV  SS, AX
	MOV  AX, DATA
	MOV  DS, AX
	MOV  AX, 0
	MOV  ES, AX
;保护09H	
	MOV  AH, 35H
	MOV  AL, 09H
	INT  21H;						利用INT21H的35H号功能读取9号中断的段地址和偏移地址至ES和BX
	PUSH  ES
	PUSH  BX;					堆栈保护ES\BX
;保护1CH
	MOV  AH, 35H
	MOV  AL, 1CH
	INT  21H;						利用INT21H的35H号功能读取1CH号中断的段地址和偏移地址至ES和BX
	PUSH  ES
	PUSH  BX;					堆栈保护ES\BX
	
	CLI;						关闭中断，进行中断向量的修改
	

	PUSH  DS;					保护当前DS值

;修改09H
	MOV  AX, SEG KEYINT
	MOV  DS, AX
	MOV  DX, OFFSET  KEYINT
	MOV  AH, 25H
	MOV  AL, 09H
	INT  21H;						利用INT21H的25H号功能将KEYINT的段地址和偏移地址放入9号中断的位置
;修改1CH
	MOV  AX, SEG TIMERINT
	MOV  DS, AX
	MOV  DX, OFFSET  TIMERINT
	MOV  AH, 25H
	MOV  AL, 1CH
	INT  21H;						利用INT21H的25H号功能将KEYINT的段地址和偏移地址放入1CH号中断的位置

	POP  DS;						恢复DS值


	STI;						开中断
	MOV  KEY, 0;					设置初始键盘中断计数为0
	MOV  COUNT, 0;					设置初始计时中断计数为0

AGAIN:	CALL  FAR PTR DISP1;				显示太阳
	CMP  KEY, 11
	JAE  CLOSE;					键盘中断大于等于11次，结束
	CMP  COUNT, 11
	JB  AGAIN;					计时中断未到11次，继续循环
CLOSE:	CLI;						其中一个中断达到11次后，关中断
	POP  DX
	POP  DS;						将原来1CH号中断的段地址和偏移地址弹出至DS\DX中
	MOV  AH, 25H
	MOV  AL, 1CH
	INT 21H;						利用INT21H的25H号功能恢复1CH中断地址
	
	POP  DX
	POP  DS;						将原来09H号中断的段地址和偏移地址弹出至DS\DX中
	MOV  AH, 25H
	MOV  AL, 09H
	INT 21H;						利用INT21H的25H号功能恢复09H中断地址
	STI;						打开中断
	MOV  AH, 4CH
	INT 21H;						返回DOS



DISP1  PROC  FAR;						太阳显示程序
	PUSH  AX
	PUSH  BX
	PUSH  CX
	PUSH  DX
	MOV  AH, 15
	INT  10H;						读取显示状态
	MOV  AH, 0
	MOV  AL, 3
	INT  10H;						根据读取信息设置显示状态（显示方式3：80*25彩色）
	
	MOV  DX, 0
REPT:	MOV  AH, 0
	MOV  AL, 3
	INT  10H;						清屏
	MOV  AH, 2
	INT  10H;						根据DX设置光标位置

	MOV  AL, 0FH
	MOV  AH, 09H
	MOV  BX, 02H;					设置显示属性黑底绿字
	MOV  CX, 1;					输出一个字符
	INT  10H;						输出小太阳

	CALL  FAR PTR DELAY;				延时1s
	MOV  CX, 1;					设置输出1个字符
	SUB  AL, AL;					AL清零
	MOV  AH, 10
	INT 10H;						输出空格
	INC  DH
	ADD  DL, 2;					光标位置行+1，列+2
	CMP  KEY, 11
	JAE  REPTE;					键盘中断大于等于11次，跳转至程序段结束
	CMP  COUNT, 11
	JAE  REPTE;					计时中断大于等于11次，跳转至程序段结束
	CMP  DH, 25
	JNE  REPT;					没到25行，继续；到25行结束
REPTE:	POP  DX
	POP  CX
	POP  BX
	POP  AX
	RET
DISP1  ENDP

DELAY  PROC  FAR;						延时程序
	PUSH  DX
	PUSH  CX
	PUSH  AX;					堆栈保护现场
	MOV  AH, 2CH
	INT  21H;						取时间
	MOV  AL, DH;					秒数存到AL中
GOON2:	MOV  AH, 2CH
	INT  21H;						取时间
	CMP  DH, AL;					比较DH和AL
	JE  GOON2;					秒数未变则持续循环，秒数变化则跳出循环
	POP  AX
	POP  CX
	POP  DX
	RET;						返回
DELAY  ENDP

DELAY2  PROC  FAR;					靠循环延时
	PUSH  CX
	PUSH  AX
	MOV  CX, 0FFFFH
GOON:	DEC  CX
	JNE  GOON
	POP  AX
	POP  CX
	RET;						返回
DELAY2  ENDP


KEYINT  PROC  FAR;					自定义键盘中断程序
	PUSH  AX
	PUSH  SI
	STI;						打开中断，允许中断嵌套
	IN  AL, 60H;					通过8255A的PA口（地址为60H）读取键盘扫描码
	MOV  AH, AL;					键盘扫描码存到AH中
	IN  AL, 61H;					读取8255A的PB口（地址为61H）的信息
	OR  AL, 80H;					PB7置一
	OUT  61H, AL;					输出高电平
	AND  AL, 7FH;					PB7清零
	OUT  61H, AL;					输出低电平（即从PB7输出一个正脉冲）
	TEST  AH, 80H;					测试键盘扫描码最高位（按下最高位为0，释放最高位为1）
	JNE  GO;						如果结果不为零，说明最高位为1，即按键释放，则跳转至结束
	STI
	INC  KEY;						按键按下，计数加1
	CMP  KEY, 11;					比较KEY和11的大小
	JA  GO;						大于11，则跳转至结束
	CMP  COUNT, 11;
	JAE  GO;
	CLI;
	MOV  SI, OFFSET  BUF;				初始化SI
	CALL  FAR PTR DISP2;				显示中断提示
	STI;
GO:	MOV  AL, 20H
	OUT  20H, AL;					指示8259的OCW1（端口号20H）进行EOI（中断结束，控制字为20H）
	POP  SI
	POP  AX
	IRET;						中断返回
KEYINT  ENDP

DISP2  PROC  FAR;						显示中断提示
	PUSH  DX
	PUSH  CX
	PUSH  BX
	PUSH  AX

;将KEY转换为非压缩BCD再转换为ASCII码之后显示

	MOV  AL, KEY
	AAM
	OR  AH, 30H
	MOV  KEY2, AH;					将KEY高位转换为ASCII码存储至KEY2
	OR  AL, 30H
	MOV  KEY2[1], AL;					将KEY低位转换为ASCII码存储至KEY2[1]
	
	MOV  AL, KEY2
	MOV  AH, 09H
	MOV  BX, 71H;					设置显示属性白底蓝字
	MOV  CX, 1;					输出一个字符
	INT  10H;						高位显示
	MOV   AH, 03H
	MOV  BH, 0
	INT  10H;						读取当前光标位置
	INC  DL;						光标列+1
	MOV  AH, 02H
	INT  10H;						设置光标位置

	MOV  AL, KEY2[1]
	MOV  AH, 09H
	MOV  BX, 71H;					设置显示属性白底蓝字
	MOV  CX, 1;					输出一个字符
	INT  10H;						低位显示
	MOV   AH, 03H
	MOV  BH, 0
	INT  10H;						读取当前光标位置
	INC  DL;						光标列+1
	MOV  AH, 02H
	INT  10H;						设置光标位置

	MOV  CX, 6;					显示字符串长度为6
NEXTC:	LODSB;						将DS:SI的内容传入AL，SI加一
	MOV  AH, 09H
	MOV  BX, 57H;					BH页号为0，BL为紫底白字
	PUSH  CX;					保护CX
	MOV  CX, 1
	INT  10H;						输出一个字符
	MOV   AH, 03H
	MOV  BH, 0
	INT  10H;						读当前光标位置
	INC  DL
	MOV  AH, 02H
	INT  10H;						使光标前进一格
	CALL  FAR PTR DELAY2;				靠循环延时
	POP  CX;						恢复CX
	LOOP  NEXTC;					CX不为0，则循环输出
	MOV  AH, 09H
	MOV  AL, 00H
	MOV  BX, 00H
	MOV  CX, 1
	INT  10H;						输出空格
	MOV  AH, 03H
	MOV  BH, 0
	INT  10H;						读光标位置
	INC  DL
	MOV  AH, 02H
	INT  10H;						使光标前进一格
	POP  AX
	POP  BX
	POP  CX
	POP  DX
	RET
DISP2  ENDP


TIMERINT  PROC  FAR;					自定义定时中断
	STI
	INC  TIMES
	CMP  TIMES, 36
	JB  TME;						中断次数小于36（约为2s），跳出
	INC  COUNT;					中断次数等于36，COUNT加一
	CMP  COUNT, 11
	JA  TME;						定时次数大于11，跳出
	CMP  KEY, 11
	JAE  TME;						键盘中断次数大于等于11，跳出
	CLI;
	CALL  FAR  PTR  DISP3;				调用DISP3显示程序
	STI;
	MOV  TIMES, 0;					显示结束，TIMES清零
TME:	IRET
TIMERINT  ENDP


DISP3  PROC  FAR;						定时中断显示程序
	PUSH  DX
	PUSH  CX
	PUSH  BX
	PUSH  AX


;将COUNT转换为非压缩BCD再转换为ASCII码之后显示

	MOV  AL, COUNT
	AAM
	OR  AH, 30H
	MOV  COUNT2, AH;					将KEY高位转换为ASCII码存储至COUNT2
	OR  AL, 30H
	MOV  COUNT2[1], AL;					将KEY低位转换为ASCII码存储至COUNT2[1]
	
	MOV  AL, COUNT2
	MOV  AH, 09H
	MOV  BX, 74H;					设置显示属性白底红字
	MOV  CX, 1;					输出一个字符
	INT  10H;						高位显示
	MOV   AH, 03H
	MOV  BH, 0
	INT  10H;						读取当前光标位置
	INC  DL;						光标列+1
	MOV  AH, 02H
	INT  10H;						设置光标位置

	MOV  AL, COUNT2[1]
	MOV  AH, 09H
	MOV  BX, 74H;					设置显示属性白底红字
	MOV  CX, 1;					输出一个字符
	INT  10H;						低位显示
	MOV   AH, 03H
	MOV  BH, 0
	INT  10H;						读取当前光标位置
	INC  DL;						光标列+1
	MOV  AH, 02H
	INT  10H;						设置光标位置

	MOV  CX, 7;					显示字符串长度为7
	MOV  SI, OFFSET  BUF2
NEXTC2:	LODSB;						将DS:SI的内容传入AL，SI加一
	MOV  AH, 09H
	MOV  BX, 35H;					BH页号为0，BL为浅蓝底紫字
	PUSH  CX;					保护CX
	MOV  CX, 1
	INT  10H;						输出一个字符
	MOV   AH, 03H
	MOV  BH, 0
	INT  10H;						读当前光标位置
	INC  DL
	MOV  AH, 02H
	INT  10H;						使光标前进一格
	CALL  FAR PTR DELAY2;				靠循环延时
	POP  CX;						恢复CX
	LOOP  NEXTC2;					CX不为0，则循环输出
	MOV  AH, 09H
	MOV  AL, 00H
	MOV  BX, 00H
	MOV  CX, 1
	INT  10H;						输出空格
	MOV  AH, 03H
	MOV  BH, 0
	INT  10H;						读光标位置
	INC  DL
	MOV  AH, 02H
	INT  10H;						使光标前进一格
	POP  AX
	POP  BX
	POP  CX
	POP  DX
	RET
DISP3  ENDP


CODE  ENDS
	END  START
