STACK  SEGMENT  STACK
DW  200H  DUP(?)
STACK  ENDS

DATA  SEGMENT
BUF  DB  "SUN"
COUNT  DB  ?
TIMES  DB  0
DATA  ENDS

CODE  SEGMENT
	ASSUME  CS:CODE, SS:STACK, DS:DATA

START:
	MOV  AX, STACK
	MOV  SS, AX
	MOV  AX, DATA
	MOV  DS, AX
	MOV  AX, 0
	MOV  ES, AX
;保护原1CH中断
	MOV  AH, 35H
	MOV  AL, 1CH
	INT  21H;					利用INT21H的35H号功能读取1CH号中断的段地址和偏移地址至ES和BX
	PUSH  ES
	PUSH  BX;					堆栈保护ES\BX
	
	CLI;						关闭中断，进行中断向量的修改
	PUSH  DS;					保护当前DS值
;修改1CH中断向量
	MOV  AX, SEG TIMERINT
	MOV  DS, AX;              DS存放TIMERINT段地址
	MOV  DX, OFFSET  TIMERINT;   DX存放TIMERINT偏移地址
	MOV  AH, 25H
	MOV  AL, 1CH
	INT  21H;					利用INT21H的25H号功能将TIMEINT的段地址和偏移地址放入1CH号中断的位置

	POP  DS;					恢复DS值
	STI;						    开中断
	MOV  COUNT, 0;			设置初始计时中断计数为0

AGAIN:	
CALL  FAR PTR DISP1;		显示太阳
	CMP  COUNT, 9
	JB  AGAIN;					显示SUN未到9次，继续循环
CLOSE:	
CLI;						关中断
	POP  DX
	POP  DS;					将原来1CH号中断的段地址和偏移地址弹出至DS\DX中
	MOV  AH, 25H
	MOV  AL, 1CH
	INT 21H;					利用INT21H的25H号功能恢复1CH中断地址
	STI;						    打开中断
	MOV  AH, 4CH
	INT 21H;					返回DOS


DISP1  PROC  FAR;				太阳显示程序
	PUSH  AX
	PUSH  BX
	PUSH  CX
	PUSH  DX
	MOV  AH, 15
	INT  10H;					用INT 10H的15号功能读取显示状态
	MOV  AH, 0
	MOV  AL, 3
	INT  10H;					用INT 10H的0号功能设置显示状态（显示方式3：80*25彩色）
	
	MOV  DX, 0;               设置光标位置0,0
REPT:	
MOV  AH, 0
	MOV  AL, 3
	INT  10H;					用INT 10H的0号功能清屏
	MOV  AH, 2
	INT  10H;					用INT 10H的2号功能根据DX设置光标位置

	MOV  AL, 0FH
	MOV  AH, 09H
	MOV  BX, 07H;	
	MOV  CX, 1;					输出一个字符
	INT  10H;						输出小太阳

	CALL  FAR PTR DELAY;		延时1s
	MOV  CX, 1;				设置输出1个字符
	SUB  AL, AL;				AL清零，对应空格的ASCII码
	MOV  AH, 10
	INT 10H;					用INT 10H的10号功能输出空格
	INC  DH
	ADD  DL, 2;					光标位置行+1，列+2
	CMP  COUNT, 9
	JAE  REPTE;				COUNT大于等于9次，跳转至程序段结束
	CMP  DH, 25
	JNE  REPT;					中断都没到9次，没到25行，继续；到25行结束
REPTE:	
POP  DX
	POP  CX
	POP  BX
	POP  AX
	RET
DISP1  ENDP

DELAY  PROC  FAR;			延时程序
	PUSH  DX
	PUSH  CX
	PUSH  AX;					堆栈保护现场
	MOV  AH, 2CH
	INT  21H;					用INT 21H的2CH功能取时间
	MOV  AL, DH;				秒数存到AL中
GOON2:	
MOV  AH, 2CH
	INT  21H;					用INT 21H的2CH功能取时间
	CMP  DH, AL;				比较DH和AL
	JE  GOON2;				秒数未变则持续循环，秒数变化则跳出循环
	POP  AX
	POP  CX
	POP  DX
	RET;						返回
DELAY  ENDP

DELAY2  PROC  FAR
	PUSH   CX
	PUSH   DX
	MOV    DX, 1
DL500:
	MOV    CX, 0FFFFH
DL10MS:
	LOOP  DL10MS
	DEC    DX
	JNZ     DL500
	POP    DX
	POP    CX
	RET
DELAY2   ENDP


TIMERINT  PROC  FAR;		自定义定时中断
	STI
	INC  TIMES
	CMP  TIMES, 30
	JB  TME;					55ms中断次数小于30，跳出
	INC  COUNT;				55ms中断次数等于30，COUNT加一
	CMP  COUNT, 9
	JA  TME;					定时次数大于9，跳出
	CLI;                        关中断，保证字符串输出不被打断
	CALL  FAR  PTR  DISP2;	调用DISP3显示程序
	STI;                        开中断
	MOV  TIMES, 0;				显示结束，TIMES清零
TME:	
	IRET
TIMERINT  ENDP


DISP2  PROC  FAR;				定时中断显示程序
	PUSH  DX
	PUSH  CX
	PUSH  BX
	PUSH  AX

	MOV  CX, 3;				显示字符串长度为3
	MOV  SI, OFFSET  BUF;  读取偏移地址
NEXTC2:
	LODSB;						将DS:SI的内容传入AL，SI加一
	MOV  AH, 09H
	MOV  BX, 07H;				BH页号为0
	PUSH  CX;					保护CX
	MOV  CX, 1
	INT  10H;					用INT 10H的9号功能输出一个字符
	MOV   AH, 03H
	MOV  BH, 0
	INT  10H;					读当前光标位置
	INC  DL
	MOV  AH, 02H
	INT  10H;					使光标前进一格
	CALL  FAR PTR DELAY2;	靠循环延时
	POP  CX;					恢复CX
	LOOP  NEXTC2;			CX不为0，则循环输出；CX为0，则字符串显示结束

	POP  AX
	POP  BX
	POP  CX
	POP  DX
	RET
DISP2  ENDP

CODE ENDS
	END START

