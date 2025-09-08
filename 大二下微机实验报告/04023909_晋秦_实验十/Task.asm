STACK  SEGMENT  STACK
DW  200H  DUP(?)
STACK  ENDS

DATA  SEGMENT
KEY  DB  ?
BUF  DB  "OK!"
KEY2  DB  2 DUP (?)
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

CLI;关中断，准备读中断向量表
MOV  AX, 0
MOV  ES, AX;ES指向中断向量表
MOV  BX, [ES:24H];取9号中断的偏移地址
MOV  CX, [ES:26H];取9号中断的段地址
PUSH CX;保存原段地址
PUSH BX;保存原偏移地址
STI;开中断

;替换9号中断向量
CLI;关中断
PUSH DS;保存当前DS
MOV  AX, SEG KEYINT
MOV  DS, AX;DS=KEYINT的段地址
MOV  DX, OFFSET KEYINT;DX=KEYINT的偏移地址
MOV  AX, 0
MOV  ES, AX;ES=0，指向中断向量表
MOV  [ES:24H], DX;写新的偏移地址
MOV  [ES:26H], DS;写新的段地址
POP  DS;恢复原DS
STI;开中断

MOV  KEY, 0;计数器清零

AGAIN:	
CALL  FAR PTR DISP1;调用显示小太阳子程序
CMP  KEY, 10
JB   AGAIN;如果KEY<10，继续循环

;恢复原来的9号中断向量
CLI;关中断
MOV  AX, 0
MOV  ES, AX;ES指向中断向量表
POP  DX;取回原偏移
POP  DS;取回原段地址
MOV  [ES:24H], DX;恢复偏移地址
MOV  [ES:26H], DS;恢复段地址
STI;开中断

MOV  AH, 4CH
INT  21H;返回DOS

DISP1  PROC  FAR;太阳显示程序
PUSH  AX
PUSH  BX
PUSH  CX
PUSH  DX
MOV  AH, 15
INT  10H;用INT10H的15号功能读取显示状态

MOV  AH, 0
MOV  AL, 3
INT  10H;用INT10H的0号功能设置显示状态
MOV  DX, 0;设置光标初始行列号为0,0

REPT:	
MOV  AH, 0
MOV  AL, 3
INT  10H;每次显示之前用INT10H的0号功能进行清屏

MOV  AH, 2
INT  10H;用INT10H的2号功能根据DX设置光标位置

MOV  AL, 0FH
MOV  AH, 0AH
MOV  BH, 00H
MOV  CX, 1;字符输出数目为1
INT 10H;输出小太阳
CALL  FAR PTR DELAY;延时一秒钟
MOV  CX, 1;设置输出1个字符
SUB  AL, AL;AL清零，为空格的ASCII码
MOV  AH, 10
INT 10H;用INT10H的10号功能输出空格

INC  DH
ADD  DL, 2;光标位置行+1，列+2
CMP  DH, 25
JNE  REPT;没到25行，跳转至REPT继续，到25行结束

REPTE:	
POP  DX
POP  CX
POP  BX
POP  AX
RET;程序段返回
DISP1  ENDP

DELAY  PROC  FAR;延时一秒钟
PUSH  DX
PUSH  CX
PUSH  AX;堆栈保护现场
MOV  AH, 2CH
INT  21H;用INT 21H的2CH功能取时间

MOV  AL, DH;秒数存到AL中
GOON2:
MOV  AH, 2CH
INT  21H;用INT 21H的2CH功能取时间

CMP  DH, AL;比较DH（当前秒数）和AL（起始秒数）
JE  GOON2;秒数未变则持续循环，秒数变化则跳出循环
POP  AX
POP  CX
POP  DX
RET;返回
DELAY  ENDP

KEYINT  PROC  FAR;自定义键盘中断程序
PUSH  AX
PUSH  SI

STI;打开中断，允许中断嵌套

IN  AL, 60H;通过8255A的PA口（地址为60H）读取键盘扫描码
MOV  AH, AL;键盘扫描码存到AH中
IN  AL, 61H;读取8255A的PB口（地址为61H）的信息
OR  AL, 80H;PB7置一
OUT  61H, AL;输出高电平
AND  AL, 7FH;PB7清零
OUT  61H, AL;输出低电平（即从PB7输出一个正脉冲）
TEST  AH, 80H;测试键盘扫描码最高位（按下最高位为0，释放最高位为1）
JNE  GO;如果结果不为零，说明最高位为1，即按键释放，则跳转至结束

STI

INC  KEY;按键按下，计数加1
CMP  KEY, 0AH;比较KEY和10的大小
JA  GO;大于10，则跳转至结束
MOV  SI, OFFSET  BUF;初始化SI
CALL  FAR PTR DISP2;显示中断提示

GO:
MOV  AL, 20H
OUT  20H, AL;指示8259的OCW1（端口号20H）进行EOI（中断结束，控制字为20H）
POP  SI
POP  AX
IRET;中断返回
KEYINT  ENDP

DISP2  PROC  FAR;显示中断提示
PUSH  DX
PUSH  CX
PUSH  BX
PUSH  AX

LEA SI, BUF
MOV CX,3
NEXTC:
LODSB;将DS:SI的内容传入AL，SI加一
MOV  AH, 0AH
MOV  BX, 00H
PUSH  CX;保护CX
MOV  CX, 1
INT  10H;输出”OK!” 
MOV   AH, 03H
MOV  BH, 0
INT  10H;读当前光标位置
INC  DL
MOV  AH, 02H
INT  10H;前进一格光标
CALL FAR PTR DELAY;延时一秒
POP  CX;恢复CX
LOOP  NEXTC;循环方式显示字符串
MOV  AH, 09H
MOV  AL, 00H
MOV  BX, 00H
MOV  CX, 1
INT  10H;按给定属性输出空格
MOV  AH, 03H
MOV  BH, 0
INT  10H;读光标位置
INC  DL
MOV  AH, 02H
INT  10H;前进一格光标
POP  AX
POP  BX
POP  CX
POP  DX;恢复现场
RET;程序段返回
DISP2  ENDP

CODE  ENDS
END  START
