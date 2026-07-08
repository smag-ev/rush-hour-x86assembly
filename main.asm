INCLUDE Irvine32.inc
INCLUDELIB Winmm.lib

mciSendStringA PROTO, lpstrCommand:PTR BYTE, lpstrReturnString:PTR BYTE, uReturnLength:DWORD, hwndCallback:DWORD
.stack 4096

.data
board DWORD 1800 DUP (0) ;0 for empty, 1 for car, 2 for buildings, 3 for passenger, 4 for npc car, 5 for destination, 6 for bonus, 7 for trees
currentInput BYTE ?
taxiColor BYTE ?
gameMode BYTE ?
difficultyMode BYTE ?
playerName BYTE 20 DUP (?)
score DWORD ?
timeleft DWORD ?
timecounter DWORD ?

;Sounds Commands
openBgmCmd BYTE "open bgmusic.mp3 type mpegvideo alias theme", 0
playBgmCmd  BYTE "play theme repeat", 0
opencarCmd BYTE "open carsound.mp3 type mpegvideo alias car", 0
playcarCmd  BYTE "play car", 0
closecarCmd BYTE "close car", 0
opencrashCmd BYTE "open crashsound.mp3 type mpegvideo alias crash", 0
playcrashCmd  BYTE "play crash", 0
closecrashCmd BYTE "close crash", 0
openpointsCmd BYTE "open pointssound.mp3 type mpegvideo alias points", 0
playpointsCmd  BYTE "play points", 0
closepointsCmd BYTE "close points", 0
opendoorCmd BYTE "open doorsound.mp3 type mpegvideo alias door", 0
playdoorCmd  BYTE "play door", 0
closedoorCmd BYTE "close door", 0
opencashCmd BYTE "open cashsound.mp3 type mpegvideo alias cash", 0
playcashCmd  BYTE "play cash", 0
closecashCmd BYTE "close cash", 0
decreaseVolCmd BYTE "setaudio theme volume to 400", 0
;Sounds Commands

filename BYTE "leaderboard.txt", 0
fileHandle DWORD ?
buffer BYTE 500 DUP(?)
bufferSize DWORD ?
bgMusic BYTE "bgmusic.wav", 0
carSound BYTE "carsound.wav", 0

startingX = 30
rows = 30
columns = 60
carX BYTE ?
carY BYTE ?
passengerPicked? BYTE ?
paused? DWORD 0

nameMsg BYTE "Enter your name champ: ", 0
taxicolorMsg BYTE "Select the color of your taxi (R for red, any other key for yellow)", 0
gameModeMsg BYTE "Select the game mode (T for TimeMode, any other key for Endless)", 0
difficultyMsg BYTE "Select the difficulty (H for high, any other key for low)", 0
menuScreenMsg1 BYTE "1. Start a New Game", 0
menuScreenMsg2 BYTE "2. Continue Game", 0
menuScreenMsg3 BYTE "3. Read instructions", 0
menuScreenMsg4 BYTE "4. View Leaderboard", 0
instructionMsg1 BYTE "1. Move the car with WASD", 0
instructionMsg2 BYTE "2. Avoid obstacles and other cars (negative points deployed)!", 0
instructionMsg3 BYTE "3. Score as much as you can in the allocated time frame", 0
instructionMsg4 BYTE "Press M to return to main menu", 0
endScreenMsg1 BYTE "Game Over!", 0
endScreenMsg2 BYTE "Your Score: ", 0
playerMsg BYTE "Player: ", 0
scoreMsg BYTE "Score: ", 0
timeleftMsg BYTE "TimeLeft: ", 0
pausedMsg BYTE "Paused", 0
exitMsg BYTE "Press M to go to main menu", 0
leaderboardMsg BYTE "LeaderBoard", 0
cannotProceedMsg BYTE "Please start a game once to continue!", 0

.code
;--------------------
CreateBackGround PROC
;--------------------
    PUSH cyan * 16
    PUSH columns * 2
    PUSH rows
    PUSH 0
    PUSH 0 
    call FillColor  ;-------------
    ADD esp, 20

    MOV ecx, 800
L1:
    MOV eax, 120
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]

    PUSH ecx

    MOV eax, magenta + cyan * 16
    call SetTextColor
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, '.'
    call WriteChar

    POP ecx
    LOOP L1

    ret
CreateBackGround ENDP

;--------------
CreateMenu PROC
;--------------
    call CreateBackGround   ;-------------

    MOV eax, yellow + 16*red
    call SetTextColor
    MOV dl, 5
    MOV dh, 8
    call GotoXY
    MOV edx, OFFSET menuScreenMsg1
    call WriteString
    MOV dl, 5
    MOV dh, 11
    call GotoXY
    MOV edx, OFFSET menuScreenMsg2
    call WriteString
    MOV dl, 5
    MOV dh, 14
    call GotoXY
    MOV edx, OFFSET menuScreenMsg3
    call WriteString
    MOV dl, 5
    MOV dh, 17
    call GotoXY
    MOV edx, OFFSET menuScreenMsg4
    call WriteString

    ret
CreateMenu ENDP

;---------------------
CreateLeaderBoard PROC
;---------------------
    call CreateBackGround   ;----------------

    MOV eax, yellow + 16*red
    call SetTextColor
    MOV dl, 54
    MOV dh, 1
    call GotoXY
    MOV edx, OFFSET leaderboardMsg
    call WriteString
    
    MOV edx, OFFSET filename
    call OpenInputFile      
    CMP eax, INVALID_HANDLE_VALUE
    JE OKDONE

    MOV fileHandle, eax
    MOV edx, OFFSET buffer
    MOV ecx, SIZEOF buffer        
    call ReadFromFile       
    MOV [buffer + eax], 0

    MOV eax, fileHandle
    call CloseFile

    MOV esi, OFFSET buffer
    MOV ebx, 0              ; Players counter set to 0
    MOV dl, 50
    MOV dh, 5
    call GotoXY
L1:
    CMP ebx, 10
    JAE OKDONE
    MOV al, [esi]
    CMP al, 0
    JE OKDONE
    CMP al, 13              ; CR
    JE NextIteration
    CMP al, 10              ; LF
    JE PrintNewline
    CMP al, ','
    JNE PrintChar
    MOV al, 9 
    call WriteChar
    JMP NextIteration
    
PrintChar:
    call WriteChar
    JMP NextIteration

PrintNewline:
    ADD dh, 2
    MOV dl, 50
    INC ebx                 ; Players counter, stop when displayed 10
    call GotoXY
    
NextIteration:
    INC esi
    JMP L1

OKDONE:
    MOV dl, 45
    MOV dh, 24
    call GotoXY
    MOV edx, OFFSET instructionMsg4
    call WriteString

InputMust:
    MOV eax, 2
    call Delay
    call TakeInput
    CMP currentInput, 'm'

    JNE InputMust
    ret
CreateLeaderBoard ENDP

;-------------------------
CreateInstructionMenu PROC
;-------------------------
    call CreateBackGround   ;-------------

    MOV eax, yellow + 16*red
    call SetTextColor
    MOV dl, 5
    MOV dh, 8
    call GotoXY
    MOV edx, OFFSET instructionMsg1
    call WriteString
    MOV dl, 5
    MOV dh, 12
    call GotoXY
    MOV edx, OFFSET instructionMsg2
    call WriteString
    MOV dl, 5
    MOV dh, 16
    call GotoXY
    MOV edx, OFFSET instructionMsg3
    call WriteString
    MOV dl, 45
    MOV dh, 24
    call GotoXY
    MOV edx, OFFSET instructionMsg4
    call WriteString

InputMust:
    MOV eax, 2
    call Delay
    call TakeInput
    CMP currentInput, 'm'

    JNE InputMust

    ret
CreateInstructionMenu ENDP

;-----------------
CreateEndPage PROC
;-----------------
    call CreateBackGround   ;-------------

    MOV eax, yellow + 16*red
    call SetTextColor
    MOV dl, 50
    MOV dh, 11
    call GotoXY
    MOV edx, OFFSET endScreenMsg1
    call WriteString
    MOV dl, 48
    MOV dh, 14
    call GotoXY
    MOV edx, OFFSET endScreenMsg2
    call WriteString
    MOV eax, score
    call WriteDec

    call SaveScore  ;-------------

    INVOKE mciSendStringA, ADDR closecarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR closecrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR closepointsCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR closedoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR closecashCmd, 0, 0, 0

HOTAREH:
    MOV eax, 5
    call Delay
    JMP HOTAREH

    ret
CreateEndPage ENDP

;---------------
CreateBoard PROC
;---------------
    ;Background Drawing
    PUSH magenta * 16
    PUSH 30
    PUSH rows
    PUSH 0
    PUSH 0
    call FillColor ;-------------
    ADD esp, 20
    PUSH magenta * 16
    PUSH 30
    PUSH rows
    PUSH 90
    PUSH 0
    call FillColor ;-------------
    ADD esp, 20
    PUSH white * 16
    PUSH 60
    PUSH rows
    PUSH 30
    PUSH 0
    call FillColor ;-------------
    ADD esp, 20

    MOV ecx, 200
L1:
    MOV eax, 30
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    PUSH ecx
    MOV eax, white + magenta * 16
    call SetTextColor
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, '.'
    call WriteChar
    POP ecx
    LOOP L1

    MOV ecx, 200
L2:
    MOV eax, 30
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    PUSH ecx
    MOV eax, white + magenta * 16
    call SetTextColor
    ADD ebx, 90
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, '.'
    call WriteChar
    POP ecx
    LOOP L2

    ;Left Boundary for board
    PUSH black * 16
    PUSH 2
    PUSH rows
    PUSH startingX - 2
    PUSH 0
    call FillColor ;-------------
    ADD esp, 20

    ;Right Boundary for board
    PUSH black * 16
    PUSH 2
    PUSH rows
    PUSH columns + 30
    PUSH 0
    call FillColor ;-------------
    ADD esp, 20

    ;Reaload or not?
    CMP paused?, 1
    JE LoadOldOne

    ;Obstacles and Cars
    call GenerateBuildings  ;-------------
    call GenerateTrees  ;-------------
    MOV DWORD PTR [board], 1
    call DrawCar ;-------------

    MOV eax, 3
    call RandomRange
    ADD eax, 3
    PUSH eax
    call GeneratePassenger
    POP eax

    MOV eax, 3
    call RandomRange
    ADD eax, 2
    PUSH eax
    call GenerateNPCCars
    POP eax

    PUSH 3
    call GenerateBonusPoints
    POP eax
    JMP gameLoop

    ;LoadOldGame
LoadOldOne:
    call ReloadBoard

gameLoop:
    call TakeInput

    ;Draw Game Stats
    MOV eax, black + 16*cyan
    call SetTextColor
    MOV dl, 2
    MOV dh, 8
    call GotoXY
    MOV edx, OFFSET playerMsg
    call WriteString
    MOV edx, OFFSET playername
    call WriteString

    MOV dl, 2
    MOV dh, 12
    call GotoXY
    MOV edx, OFFSET scoreMsg
    call WriteString
    MOV dl, 9
    MOV dh, 12
    call GotoXY
    MOV al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    MOV dl, 9
    MOV dh, 12
    call GotoXY
    MOV eax, score
    call WriteDec

    MOV dl, 2
    MOV dh, 16
    call GotoXY
    MOV edx, OFFSET timeleftMsg
    call WriteString
    MOV dl, 12
    MOV dh, 16
    call GotoXY
    MOV al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    MOV dl, 12
    MOV dh, 16
    call GotoXY
    MOV eax, timeleft
    call WriteDec
    
    call MoveCar  ;-------------
    call CheckPassenger  ;-------------
    call CheckDestination   ;-------------
    call CheckBonusPoints
    CMP gameMode, 't'
    JNE SkipUpdateTime
    call UpdateTime  ;-------------

SkipUpdateTime:
    CMP currentInput, 'p'
    JE PauseGame
    JMP NEXT1
PauseGame:
    MOV paused?, 1
    JMP NEXT1

NEXT1:
    CMP paused?, 1
    JE ShowPauseMenu

    CMP timeleft, 0
    JE DoneAndDusted

    MOV eax, 10
    call Delay
    JMP gameLoop

ShowPauseMenu:
    MOV eax, black + 16*cyan
    call SetTextColor
    MOV dl, 102
    MOV dh, 12
    call GotoXY
    MOV edx, OFFSET pausedMsg
    call WriteString

    MOV dl, 93
    MOV dh, 15
    call GotoXY
    MOV edx, OFFSET exitMsg
    call WriteString

InputMust:
    call TakeInput
    CMP currentInput, 'p'
    JE RESTART
    CMP currentInput, 'm'
    JE GOBACK
    JMP NEXT2
RESTART:
    MOV paused?, 0

    MOV eax, magenta + 16*magenta
    call SetTextColor
    MOV dl, 102
    MOV dh, 12
    call GotoXY
    MOV al, ' '
    MOV ecx, 6
CLEAR1:
    call WriteChar
    LOOP CLEAR1

    MOV dl, 93
    MOV dh, 15
    call GotoXY
    MOV al, ' '
    MOV ecx, 26
CLEAR2:
    call WriteChar
    LOOP CLEAR2

    JMP gameLoop

NEXT2:
    MOV eax, 5
    call Delay
    JMP InputMust

GOBACK:
    JMP TheMain

DoneAndDusted:
    ret
CreateBoard ENDP

;---------------
ReloadBoard PROC
;---------------
    mov esi, OFFSET board
    mov ecx, 1800
    mov dh, 0
    mov dl, 0

L1:
    mov eax, [esi]
    cmp eax, 0
    JE SKIP

    PUSH edx
    ADD dl, startingX
    call GotoXY
    
    CMP eax, 2          ; Buildings
    JE DrawBuild
    CMP eax, 3          ; Passenger
    JE DrawPass
    CMP eax, 4          ; NPC Car
    JE DrawNPC
    CMP eax, 5          ; Destination
    JE DrawDest
    CMP eax, 6          ; Bonus
    JE DrawBonus
    CMP eax, 7          ; Trees
    JE DrawTree
    JMP SkipDraw

DrawBuild:
    MOV eax, gray * 16
    call SetTextColor
    MOV al, ' '
    call WriteChar
    jmp SkipDraw
DrawPass:
    MOV eax, black + lightcyan * 16
    call SetTextColor
    MOV al, 'P'
    call WriteChar
    jmp SkipDraw
DrawNPC:
    MOV eax, white + lightmagenta * 16
    call SetTextColor
    MOV al, 'N'
    call WriteChar
    jmp SkipDraw
DrawDest:
    MOV eax, white + lightgreen * 16
    call SetTextColor
    MOV al, ' '
    call WriteChar
    jmp SkipDraw
DrawBonus:
    MOV eax, white + blue * 16
    call SetTextColor
    MOV al, 'B'
    call WriteChar
    jmp SkipDraw
DrawTree:
    MOV eax, black + brown * 16
    call SetTextColor
    MOV al, 'T'
    call WriteChar

SkipDraw:
    POP edx

SKIP:
    ADD esi, 4
    INC dl 
    CMP dl, 60
    JNE NoRowSwitch
    MOV dl, 0
    INC dh

NoRowSwitch:
    DEC ecx
    CMP ecx, 0
    JNE L1

    ret
ReloadBoard ENDP

TheMain:
;--------
main PROC
;--------
    MOV eax, 0
    MOV ebx, 0
    MOV ecx, 0
    MOV edx, 0
    call Randomize  ;-------------

    INVOKE mciSendStringA, ADDR openBgmCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR decreaseVolCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playBgmCmd, 0, 0, 0

mainLoop:
    call CreateMenu         ; Create the welcome menu

InputMust:
    call TakeInput  ;-------------
    
    CMP currentInput, '1'
    JE CreateBoardPage
    CMP currentInput, '2'
    JE CreateBoardContinuePage
    CMP currentInput, '3'
    JE CreateInstructionPage
    CMP currentInput, '4'
    JE CreateLeaderBoardPage

    MOV eax, 5
    call Delay
    JMP InputMust

CreateInstructionPage:
    call CreateInstructionMenu  ;-------------
    JMP mainLoop
    JMP endGame
CreateBoardPage:
    call InputInfo
    MOV esi, OFFSET board
    MOV ecx, 1800
    L1:
        MOV DWORD PTR [esi], 0
        ADD esi, 4
        LOOP L1
    MOV paused?, 0
    MOV carX, 0
    MOV carY, 0
    MOV score, 0
    CMP gameMode, 't'
    JNE StoreNoTime
    CMP difficultyMode, 'h'
    JE StoreLessTime
    MOV timeLeft, 150
    JMP SkipStoreNoTime
StoreNoTime:
    MOV timeLeft, 99999
    JMP SkipStoreNoTime
StoreLessTime:
    MOV timeLeft, 120
SkipStoreNoTime:
    MOV timeCounter, 0
    MOV passengerPicked?, 0

    call CreateBoard
    JMP endGame
CreateBoardContinuePage:
    CMP paused?, 0
    JNE SKIP
    MOV dl, 30
    MOV dh, 11
    call GotoXY
    MOV edx, OFFSET cannotProceedMsg
    call WriteString

    JMP InputMust
SKIP:
    call CreateBoard
    JMP endGame
CreateLeaderBoardPage:
    call CreateLeaderBoard ;-------------
    JMP mainLoop
    JMP endGame

endGame:
    call CreateEndPage

    EXIT
main ENDP

;-------------
TakeInput PROC
;-------------
    PUSH ebx
    PUSH edx
    PUSH eax
   
    call ReadKey
    MOV currentInput, al

    POP eax
    POP edx
    POP ebx
    ret
TakeInput ENDP

;-------------
InputInfo PROC
;-------------
    PUSH cyan * 16
    PUSH columns * 2
    PUSH rows
    PUSH 0
    PUSH 0
    call FillColor ;-------------
    ADD esp, 20

    call CreateBackGround

    MOV eax, yellow + red * 16
    call SetTextColor
    MOV dl, 10
    MOV dh, 10
    call GotoXY
    MOV edx, OFFSET nameMsg
    call WriteString
    MOV edx, OFFSET playername
    MOV ecx, SIZEOF playername
    call ReadString

    MOV dl, 10
    MOV dh, 12
    call GotoXY
    MOV edx, OFFSET gameModeMsg
    call WriteString
    call ReadChar
    MOV gameMode, al

    MOV dl, 10
    MOV dh, 14
    call GotoXY
    MOV edx, OFFSET difficultyMsg
    call WriteString
    call ReadChar
    MOV difficultyMode, al

    MOV dl, 10
    MOV dh, 16
    call GotoXY
    MOV edx, OFFSET taxicolorMsg
    call WriteString
    call ReadChar
    MOV taxiColor, al

    ret
InputInfo ENDP

;--------------
UpdateTime PROC
;--------------
    ADD timeCounter, 15

    CMP timeCounter, 1000
    JB StillMore

    MOV timeCounter, 0
    DEC timeLeft

StillMore:
    ret
UpdateTime ENDP

;-------------
SaveScore PROC
;-------------
    INVOKE CreateFile, ADDR filename, GENERIC_WRITE, 0, 0, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0                       

    MOV fileHandle, eax       
    CMP eax, INVALID_HANDLE_VALUE
    JE OKDONE               

    INVOKE SetFilePointer, fileHandle, 0, 0, FILE_END

    ;Write name
    MOV edx, OFFSET playerName
    call StrLength
    MOV ecx, eax
    MOV eax, fileHandle
    call WriteToFile

    ;write seperator ','
    MOV edx, OFFSET buffer
    MOV BYTE PTR [edx], ','
    MOV ecx, 1
    MOV eax, fileHandle
    call WriteToFile

    ;convert score to string
    MOV eax, score
    MOV ebx, 10
    MOV ecx, 0
L1:
    MOV edx, 0
    DIV ebx
    ADD dl, '0'
    PUSH edx
    INC ecx
    CMP eax, 0
    JNE L1

    MOV edx, OFFSET buffer
L2:
    POP eax
    MOV BYTE PTR [edx], al
    INC edx
    LOOP L2
    MOV BYTE PTR [edx], 0

    ;write score
    MOV edx, OFFSET buffer
    call StrLength
    MOV ecx, eax
    MOV eax, fileHandle
    call WriteToFile

    ;write newline
    MOV edx, OFFSET buffer
    MOV BYTE PTR [edx], 0Dh
    MOV BYTE PTR [edx+1], 0Ah
    MOV ecx, 2
    MOV eax, fileHandle
    call WriteToFile
    
    call CloseFile

OKDONE:
    ret
SaveScore ENDP

;-----------
DrawCar PROC
;-----------
    MOV dl, carX
    ADD dl, startingX
    MOV dh, carY
    call GotoXY
    CMP taxiColor, 'r'
    JE STORERED
    JMP STOREYELLOW
STORERED:
    MOV eax, black + red*16
    JMP NEXT1
STOREYELLOW:
    MOV eax, black + yellow*16
NEXT1:
    call SetTextColor
    MOV al, 'C'
    call WriteChar

    ret
DrawCar ENDP

;-----------
MoveCar PROC
;-----------
    CMP currentInput, 'w'
    JE MOVEUP
    CMP currentInput, 'a'
    JE MOVELEFT
    CMP currentInput, 's'
    JE MOVEDOWN
    CMP currentInput, 'd'
    JE MOVERIGHT
    JMP NEXT1

MOVEUP:
    PUSH 1
    call CheckObstacle
    ADD ESP, 4
    JMP NEXT1
MOVELEFT:
    PUSH 2
    call CheckObstacle
    ADD ESP, 4
    JMP NEXT1
MOVEDOWN:
    PUSH 3
    call CheckObstacle
    ADD ESP, 4
    JMP NEXT1
MOVERIGHT:
    PUSH 4
    call CheckObstacle
    ADD ESP, 4

NEXT1:
    call DrawCar

    ret
MoveCar ENDP

;-----------------
CheckObstacle PROC
;-----------------
    PUSH ebp
    MOV ebp, esp
    MOV ebx, [ebp + 8]

    MOV esi, OFFSET board
    MOV eax, white*16
    call SetTextColor
    MOV eax, 0  ;Obstacle hit checker

    CMP ebx, 1
    JE CHECKUP
    CMP ebx, 2
    JE CHECKLEFT
    CMP ebx, 3
    JE CHECKDOWN
    CMP ebx, 4
    JE CHECKRIGHT

CHECKUP:
    CMP carY, 0
    JE NEXT1

    MOVZX edx, carY
    DEC edx
    IMUL edx, columns
    MOVZX ecx, carX
    ADD edx, ecx
    SHL edx, 2
    MOV edi, [esi + edx]
    CMP edi, 0
    JE NOPROBLEM1
    CMP edi, 5
    JE NOPROBLEM1
    CMP edi, 6
    JE NOPROBLEM1
    INVOKE mciSendStringA, ADDR closecrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcrashCmd, 0, 0, 0
    MOV eax, 1
    JMP NEXT1

NOPROBLEM1:
    MOV dl, carX
    ADD dl, startingX
    MOV dh, carY
    call GotoXy
    MOV al, ' '
    call WriteChar

    MOVZX edx, carY
    IMUL edx, columns
    MOVZX ecx, carX
    ADD edx, ecx
    SHL edx, 2
    MOV DWORD PTR [board + edx], 0
    DEC CarY
    INVOKE mciSendStringA, ADDR closecarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcarCmd, 0, 0, 0
    JMP NEXT1

CHECKLEFT:
    CMP carX, 0
    JE NEXT1

    MOVZX edx, carY
    IMUL edx, columns
    MOVZX ecx, carX
    DEC ecx
    ADD edx, ecx
    SHL edx, 2
    MOV edi, [esi + edx]
    CMP edi, 0
    JE NOPROBLEM2
    CMP edi, 5
    JE NOPROBLEM2
    CMP edi, 6
    JE NOPROBLEM2
    INVOKE mciSendStringA, ADDR closecrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcrashCmd, 0, 0, 0
    MOV eax, 1
    JMP NEXT1

NOPROBLEM2:
    MOV dl, carX
    ADD dl, startingX
    MOV dh, carY
    call GotoXy
    MOV al, ' '
    call WriteChar

    MOVZX edx, carY
    IMUL edx, columns
    MOVZX ecx, carX
    ADD edx, ecx
    SHL edx, 2
    MOV DWORD PTR [board + edx], 0
    DEC CarX
    INVOKE mciSendStringA, ADDR closecarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcarCmd, 0, 0, 0
    JMP NEXT1

CHECKDOWN:
    CMP carY, 29
    JE NEXT1

    MOVZX edx, carY
    INC edx
    IMUL edx, columns
    MOVZX ecx, carX
    ADD edx, ecx
    SHL edx, 2
    MOV edi, [esi + edx]
    CMP edi, 0
    JE NOPROBLEM3
    CMP edi, 5
    JE NOPROBLEM3
    CMP edi, 6
    JE NOPROBLEM3
    INVOKE mciSendStringA, ADDR closecrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcrashCmd, 0, 0, 0
    MOV eax, 1
    JMP NEXT1

NOPROBLEM3:
    MOV dl, carX
    ADD dl, startingX
    MOV dh, carY
    call GotoXy
    MOV al, ' '
    call WriteChar

    MOVZX edx, carY
    IMUL edx, columns
    MOVZX ecx, carX
    ADD edx, ecx
    SHL edx, 2
    MOV DWORD PTR [board + edx], 0
    INC CarY
    INVOKE mciSendStringA, ADDR closecarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcarCmd, 0, 0, 0
    JMP NEXT1

CHECKRIGHT:
    CMP carX, 59
    JE NEXT1

    MOVZX edx, carY
    IMUL edx, columns
    MOVZX ecx, carX
    INC ecx
    ADD edx, ecx
    SHL edx, 2
    MOV edi, [esi + edx]
    CMP edi, 0
    JE NOPROBLEM4
    CMP edi, 5
    JE NOPROBLEM4
    CMP edi, 6
    JE NOPROBLEM4
    INVOKE mciSendStringA, ADDR closecrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencrashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcrashCmd, 0, 0, 0
    MOV eax, 1
    JMP NEXT1

NOPROBLEM4:
    MOV dl, carX
    ADD dl, startingX
    MOV dh, carY
    call GotoXy
    MOV al, ' '
    call WriteChar

    MOVZX edx, carY
    IMUL edx, columns
    MOVZX ecx, carX
    ADD edx, ecx
    SHL edx, 2
    MOV DWORD PTR [board + edx], 0
    INC CarX
    INVOKE mciSendStringA, ADDR closecarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencarCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcarCmd, 0, 0, 0

    ;Time for some points deduction
NEXT1:
    CMP eax, 1
    JNE NEXT2
    CMP taxiColor, 'r'
    JE DeductForRed

DeductForYellow:
    CMP edi, 3
    JE HitPassenger
    CMP edi, 4
    JE HitNPC1

    HitObstacle1:
        CMP score, 4
        JA Deduct4Obs1
        MOV score, 0
        JMP NEXT2
    Deduct4Obs1:
        SUB score, 4
        JMP NEXT2

    HitNPC1:
        CMP score, 2
        JA Deduct4NPC1
        MOV score, 0
        JMP NEXT2
    Deduct4NPC1:
        SUB score, 2
        JMP NEXT2

DeductForRed:
    CMP edi, 3
    JE HitPassenger
    CMP edi, 4
    JE HitNPC

    HitObstacle:
        CMP score, 2
        JA Deduct4Obs
        MOV score, 0
        JMP NEXT2
    Deduct4Obs:
        SUB score, 2
        JMP NEXT2

    HitNPC:
        CMP score, 3
        JA Deduct4NPC
        MOV score, 0
        JMP NEXT2
    Deduct4NPC:
        SUB score, 3
        JMP NEXT2

    HitPassenger:
        CMP score, 5
        JA Deduct4Pass
        MOV score, 0
        JMP NEXT2
    Deduct4Pass:
        SUB score, 5
        JMP NEXT2

NEXT2:
    MOV esp, ebp
    POP ebp
    ret
CheckObstacle ENDP

;------------------
CheckPassenger PROC
;------------------
    CMP currentInput, ' '
    JNE OKDONE
    CMP passengerPicked?, 1
    JE OKDONE
    MOV esi, OFFSET board

    MOVZX eax, carY
    DEC eax
    IMUL eax, columns
    MOVZX ebx, carX
    ADD eax, ebx
    SHL eax, 2
    MOV edi, [esi + eax]
    CMP edi, 3
    JE PickFromUp
    JMP NEXT1

PickFromUp:
    MOV passengerPicked?, 1
    MOV dh, carY
    DEC dh
    MOV dl, carX
    ADD dl, startingX
    call GotoXy
    PUSH eax
    MOV eax, white * 16
    call SetTextColor
    MOV al, ' '
    call WriteChar
    POP eax
    MOV DWORD PTR [esi + eax], 0
    PUSH eax
    call GenerateDestination
    INVOKE mciSendStringA, ADDR closedoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opendoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playdoorCmd, 0, 0, 0
    POP eax
    JMP OKDONE

NEXT1:
    MOVZX eax, carY
    IMUL eax, columns
    MOVZX ebx, carX
    DEC ebx
    ADD eax, ebx
    SHL eax, 2
    MOV edi, [esi + eax]
    CMP edi, 3
    JE PickFromLeft
    JMP NEXT2

PickFromLeft:
    MOV passengerPicked?, 1
    MOV dh, carY
    MOV dl, carX
    DEC dl
    ADD dl, startingX
    call GotoXy
    PUSH eax
    MOV eax, white * 16
    call SetTextColor
    MOV al, ' '
    call WriteChar
    POP eax
    MOV DWORD PTR [esi + eax], 0
    PUSH eax
    call GenerateDestination
    INVOKE mciSendStringA, ADDR closedoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opendoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playdoorCmd, 0, 0, 0
    POP eax
    JMP OKDONE

NEXT2:
    MOVZX eax, carY
    INC eax
    IMUL eax, columns
    MOVZX ebx, carX
    ADD eax, ebx
    SHL eax, 2
    MOV edi, [esi + eax]
    CMP edi, 3
    JE PickFromDown
    JMP NEXT3

PickFromDown:
    MOV passengerPicked?, 1
    MOV dh, carY
    INC dh
    MOV dl, carX
    ADD dl, startingX
    call GotoXy
    PUSH eax
    MOV eax, white * 16
    call SetTextColor
    MOV al, ' '
    call WriteChar
    POP eax
    MOV DWORD PTR [esi + eax], 0
    PUSH eax
    call GenerateDestination
    INVOKE mciSendStringA, ADDR closedoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opendoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playdoorCmd, 0, 0, 0
    POP eax
    JMP OKDONE

NEXT3:
    MOVZX eax, carY
    IMUL eax, columns
    MOVZX ebx, carX
    INC ebx
    ADD eax, ebx
    SHL eax, 2
    MOV edi, [esi + eax]
    CMP edi, 3
    JE PickFromRight
    JMP OKDONE

PickFromRight:
    MOV passengerPicked?, 1
    MOV dh, carY
    MOV dl, carX
    INC dl
    ADD dl, startingX
    call GotoXy
    PUSH eax
    MOV eax, white * 16
    call SetTextColor
    MOV al, ' '
    call WriteChar
    POP eax
    MOV DWORD PTR [esi + eax], 0
    PUSH eax
    call GenerateDestination
    INVOKE mciSendStringA, ADDR closedoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opendoorCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playdoorCmd, 0, 0, 0
    POP eax

OKDONE:  
    ret
CheckPassenger ENDP

;--------------------
CheckDestination PROC
;--------------------
    MOV esi, OFFSET board
    MOVZX eax, carY
    IMUL eax, columns
    MOVZX ebx, carX
    ADD eax, ebx
    SHL eax, 2
    MOV edi, [esi + eax]
    CMP edi, 5
    JNE OKDONE
    PUSH eax
    INVOKE mciSendStringA, ADDR closecashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR opencashCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playcashCmd, 0, 0, 0
    POP eax
    MOV passengerPicked?, 0
    MOV DWORD PTR [esi + eax], 0
    ADD score, 10
    PUSH 1
    call GeneratePassenger
    POP eax
OKDONE:
    ret
CheckDestination ENDP

;--------------------
CheckBonusPoints PROC
;--------------------
    MOV esi, OFFSET board
    MOVZX eax, carY
    IMUL eax, columns
    MOVZX ebx, carX
    ADD eax, ebx
    SHL eax, 2
    MOV edi, [esi + eax]
    CMP edi, 6
    JNE OKDONE
    PUSH eax
    INVOKE mciSendStringA, ADDR closepointsCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR openpointsCmd, 0, 0, 0
    INVOKE mciSendStringA, ADDR playpointsCmd, 0, 0, 0
    POP eax
    MOV DWORD PTR [esi + eax], 0
    ADD score, 10
    PUSH 1
    call GenerateBonusPoints
    POP eax
OKDONE:
    ret
CheckbonusPoints ENDP

;---------------------
GenerateBuildings PROC
;---------------------
    CMP difficultyMode, 'h'
    JE StoreMore
    MOV ecx, 300
    JMP L1
StoreMore:
    MOV ecx, 400

L1:
    MOV eax, 60
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    CMP eax, 0
    JE L1
    CMP eax, 1
    JE L1
    CMP eax, 60
    JE L1
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    CMP edi, 0
    JE OKDONE
    JMP L1

OKDONE:
    ADD ebx, startingX
    PUSH eax
    PUSH ecx
    PUSH gray * 16
    PUSH 1
    PUSH 1
    PUSH ebx
    PUSH edx
    call FillColor ;-------------
    ADD esp, 20
    POP ecx
    POP eax

    MOV ebx, 2
    MOV [esi + eax], ebx
    LOOP L1

    ret
GenerateBuildings ENDP

;-----------------
GenerateTrees PROC
;-----------------
    CMP difficultyMode, 'h'
    JE StoreMore
    MOV ecx, 10
    JMP L1
StoreMore:
    MOV ecx, 20

L1:
    MOV eax, 60
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    CMP eax, 0
    JE L1
    CMP eax, 1
    JE L1
    CMP eax, 60
    JE L1
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    CMP edi, 0
    JE OKDONE
    JMP L1

OKDONE:
    ADD ebx, startingX
    PUSH eax
    PUSH ecx
 
    MOV eax, black + brown * 16
    call SetTextColor
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, 'T'
    call WriteChar

    POP ecx
    POP eax
    MOV ebx, 7
    MOV [esi + eax], ebx
    LOOP L1

    ret
GenerateTrees ENDP

;---------------------
GeneratePassenger PROC
;---------------------
    PUSH ebp
    MOV ebp, esp
    MOV ecx, [ebp+8]

L1:
    MOV eax, 60
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    CMP eax, 0
    JE L1
    CMP eax, 1
    JE L1
    CMP eax, 60
    JE L1
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    CMP edi, 0
    JE OKDONE
    JMP L1

OKDONE:
    ADD ebx, startingX
    PUSH eax
    PUSH ecx
 
    MOV eax, black + lightcyan * 16
    call SetTextColor
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, 'P'
    call WriteChar

    POP ecx
    POP eax
    MOV ebx, 3
    MOV [esi + eax], ebx
    LOOP L1

    MOV esp, ebp
    POP ebp
    ret
GeneratePassenger ENDP

;-----------------------
GenerateDestination PROC
;-----------------------
    PUSH ebp
    MOV ebp, esp
    MOV ecx, [ebp + 8]
L1:
    MOV eax, 60
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, 60
    ADD eax, ebx
    SHL eax, 2
    CMP eax, ecx
    JE L1
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    CMP edi, 0
    JE OKDONE
    JMP L1

OKDONE:
    ADD ebx, startingX
    PUSH eax
 
    MOV eax, white + lightgreen * 16
    call SetTextColor
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, ' '
    call WriteChar

    POP eax
    MOV ebx, 5
    MOV [esi + eax], ebx
 
    MOV esp, ebp
    POP ebp
    ret
GenerateDestination ENDP

;---------------------
GenerateBonusPoints PROC
;---------------------
    PUSH ebp
    MOV ebp, esp
    MOV ecx, [ebp+8]

L1:
    MOV eax, 60
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    CMP eax, 0
    JE L1
    CMP eax, 1
    JE L1
    CMP eax, 60
    JE L1
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    CMP edi, 0
    JE OKDONE
    JMP L1

OKDONE:
    ADD ebx, startingX
    PUSH eax
    PUSH ecx
 
    MOV eax, white + blue * 16
    call SetTextColor
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, 'B'
    call WriteChar

    POP ecx
    POP eax
    MOV ebx, 6
    MOV [esi + eax], ebx
    LOOP L1

    MOV esp, ebp
    POP ebp
    ret
GenerateBonusPoints ENDP

;-------------------
GenerateNPCCars PROC
;--------------------
    PUSH ebp
    MOV ebp, esp
    MOV ecx, [ebp+8]

L1:
    MOV eax, 60
    call RandomRange
    MOV ebx, eax
    MOV eax, 30
    call RandomRange
    MOV edx, eax
    IMUL eax, columns
    ADD eax, ebx
    CMP eax, 0
    JE L1
    CMP eax, 1
    JE L1
    CMP eax, 60
    JE L1
    SHL eax, 2
    MOV esi, OFFSET board
    MOV edi, [esi + eax]
    CMP edi, 0
    JE OKDONE
    JMP L1

OKDONE:
    ADD ebx, startingX
    PUSH eax
    PUSH ecx
 
    MOV eax, white + lightmagenta * 16
    call SetTextColor
    MOV ecx, edx
    MOV dl, bl
    MOV dh, cl
    Call GotoXY
    MOV al, 'N'
    call WriteChar

    POP ecx
    POP eax
    MOV ebx, 4
    MOV [esi + eax], ebx
    LOOP L1

    MOV esp, ebp
    POP ebp
    ret
GenerateNPCCars ENDP

;-------------
FillColor PROC      ;Takes starting row, col and total blocks to fill and color as argument and fill that block
;-------------
    PUSH ebp
    MOV ebp, esp

    MOV dl, [ebp + 12]
    MOV dh, [ebp + 8]
    call GotoXY
    MOV eax, [ebp + 24]
    call SetTextColor

    MOV ecx, [ebp + 16]
OUTER_LOOP:
    MOV ebx, [ebp + 20]
    MOV dl, [ebp + 12]
    call GotoXY

INNER_LOOP:   
    MOV al, ' '
    call WriteChar

    INC dl

    DEC ebx
    CMP ebx, 0
    JA INNER_LOOP
    INC dh
    LOOP OUTER_LOOP

    MOV esp, ebp
    POP ebp
    ret
FillColor ENDP

END main