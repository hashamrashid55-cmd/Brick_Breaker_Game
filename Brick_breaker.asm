[org 0x0100]

jmp start


sliderPos: dw 35
ballPosX: dw 39
ballPosY: dw 8
ballDirX: dw 0 ; 0=Straight, 1=Right, -1=Left
ballDirY: dw 1 ; 1=Down, -1=Up
lives: dw 3      
score: dw 0
bars: dw 52 	 ; number of bars each level for level 3 =78
ballCounter: dw 0

;stored values of keys

LeftKey: db 4Bh
RightKey: db 4Dh

; Level Settings 

ballSpeed: dw 9 ; Level 1 Speed (Lower is faster) l2=6 l3=4
sliderSpeed: dw 0 
sliderStep: dw 2 ; Slider Speed high better 
sliderCounter: dw 0

currentLevel: dw 1
msgTimer: dw 0      

;  High Score Data

highScore: dw 0
filename: db 'hiscore.bin', 0
handle: dw 0

txtFilename: db 'score.txt', 0
txtHandle: dw 0
scoreBuf: db '00000' ; Buffer for ascii conversion saveReadableScore

scoreMsg: db 'SCORE: $'
livesMsg: db 'LIVES: $'
levelMsg: db 'LEVEL: $'
highScoreMsg: db 'BEST: $'       
gameOverMsg: db '=== GAME OVER ===$'
winMsg: db '*** VICTORY! ***$'
finalScoreMsg: db 'FINAL SCORE: $'
newHighMsg: db '!!! NEW RECORD !!!$' 
txtLevel2: db 'LEVEL 2: SPEED BOOST!$'
txtLevel3: db 'LEVEL 3: MAXIMUM VELOCITY!$'

msgTitle: db '===== BREAKING BRICK =====$'
msgDesc: db 'Smash every brick to advance!$'
msgRules: db '=== HOW TO PLAY ===$'
msgRule1: db '* Destroy all bricks to win$'
msgRule2: db '* Special bricks grant bonus points$'
msgRule3: db '* Survive with 3 lives$'
msgControls: db '=== CONTROLS ===$'
msgKeyLeft: db '[<-] Move Paddle Left$'
msgKeyRight: db '[->] Move Paddle Right$'
msgKeyEsc: db '[ESC] Quit Game$'
msgPromptStart: db '>>> Press ENTER to Begin <<<$'
msgPromptExit: db '>>> Press ESC to Exit <<<$'

logoLine1: db '  ____  ____  ___ ____ _  __$'
logoLine2: db ' | __ ||  _ \|_ _/ ___| |/ /$'
logoLine3: db ' |  _ \| |_| || | |   |   /$'
logoLine4: db ' | |_| |  _ < | | |___|   \ $'
logoLine5: db ' |____/|_| \_\___\____|_|\_\$'
logoLine6: db '  ____  ____  _____ _  __  ____  ____ $'
logoLine7: db ' | __ ||  _ \| ____| |/ /| ____| |  _ \ $'
logoLine8: db ' |  _ \| |_| |  _| |   / |  _| | |_| | | $'
logoLine9: db ' | |_| |  _ <| |___|   \ | |___  |  _ <$'
logoLine10:db ' |____/|_| \_\_____|_|\_\|_____| |_| \_\$'



clrscr:
    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov ax, 0x0720
    mov cx, 2000
    rep stosw
    ret


drawLogo:
    push ax
    push si
    push di
    
    mov ax, 0xB800
    mov es, ax
    
    ; Logo Line 1 Row 2
    mov di, 320 + 24
    mov si, logoLine1
    mov ah, 0x0E  ; Yellow color
    call printColorString
    
    ; Logo Line 2
    mov di, 480 + 24
    mov si, logoLine2
    mov ah, 0x0E
    call printColorString
    
    ; Logo Line 3
    mov di, 640 + 24
    mov si, logoLine3
    mov ah, 0x0E
    call printColorString
    
    ; Logo Line 4
    mov di, 800 + 24
    mov si, logoLine4
    mov ah, 0x0E
    call printColorString
    
    ; Logo Line 5
    mov di, 960 + 24
    mov si, logoLine5
    mov ah, 0x0E
    call printColorString
    
    ; Logo Line 6 - "BREAKER" part
    mov di, 1120 + 20
    mov si, logoLine6
    mov ah, 0x0C  ; Light Red color
    call printColorString
    
    ; Logo Line 7
    mov di, 1280 + 20
    mov si, logoLine7
    mov ah, 0x0C
    call printColorString
    
    ; Logo Line 8
    mov di, 1440 + 20
    mov si, logoLine8
    mov ah, 0x0C
    call printColorString
    
    ; Logo Line 9
    mov di, 1600 + 20
    mov si, logoLine9
    mov ah, 0x0C
    call printColorString
    
    ; Logo Line 10
    mov di, 1760 + 20
    mov si, logoLine10
    mov ah, 0x0C
    call printColorString
    
    pop di
    pop si
    pop ax
    ret


printColorString:
.loop:
;color in AH
    lodsb
    cmp al, '$'
    je .done
    cmp al, 0
    je .done
    stosw
    jmp .loop
.done:
    ret

; Subroutine to display the Welcome Screen
showWelcomeScreen:
    call clrscr
    
    ; Draw Enhanced Logo at top
    call drawLogo
    
    mov di, 2080 + 28 
    mov si, msgDesc
    call printString

    mov di, 2400 + 20 
    mov si, msgRules
    call printString
    
    mov di, 2560 + 20 ; Row 16
    mov si, msgRule1
    call printString
    
    mov di, 2720 + 20 ; Row 17
    mov si, msgRule2
    call printString

    mov di, 2880 + 20 ; Row 18
    mov si, msgRule3
    call printString

    mov di, 3040 + 20 
    mov si, msgControls
    call printString

    mov di, 3200 + 20 ; Row 20
    mov si, msgKeyLeft
    call printString

    mov di, 3360 + 20 ; Row 21
    mov si, msgKeyRight
    call printString

    mov di, 3520 + 20 ; Row 22
    mov si, msgKeyEsc
    call printString

    mov di, 3680 + 24 
    mov si, msgPromptStart
    call printString

    mov di, 3840 + 28 ; Row 24
    mov si, msgPromptExit
    call printString

    ; Wait for Input
.wait_choice:
    mov ah, 0
    int 0x16 
    
    cmp al, 13 ;  ENTER 13
    je .start_game
    cmp al, 27 ;  ESC  27
    je .exit_app
    
    jmp .wait_choice

.exit_app:
    mov ax, 0x4C00
    int 0x21

.start_game:
    ret 

printBars:
    mov ax, 0xB800
    mov es, ax
    cmp word [currentLevel], 2
    je .layout2
    cmp word [currentLevel], 3
    je .layout3

mov di, 480 ; Row 3
mov ax, 0x2020
call draw_row
mov di, 800 ; Row 5
mov ax, 0x3020 
call draw_row
mov di, 1120 ; Row 7
mov ax, 0x2020 
call draw_row
mov di, 1440 ; Row 9
mov ax, 0x3020 
call draw_row
ret

.layout2:  ; for level 2 and 1

    mov di, 640  ; Row 4
    mov ax, 0x2020 ; Green
    call draw_row
    mov di, 800  ; Row 5
    mov ax, 0x2020 ; Green
    call draw_row
    
  
    
    mov di, 1280 ; Row 8
    mov ax, 0x6020 ; Brown
    call draw_row
    mov di, 1440 ; Row 9
    mov ax, 0x6020 ; Brown
    call draw_row
    ret

.layout3:  ;for level 3

    mov di, 480 ; Row 3
    mov ax, 0x1020 ; Blue
    call draw_row
    mov di, 640 ; Row 4
    mov ax, 0x3020 ; Cyan
    call draw_row
    mov di, 800 ; Row 5
    mov ax, 0x1020 ; Blue
    call draw_row
    mov di, 960 ; Row 6
    mov ax, 0x3020 ; Cyan
    call draw_row
    mov di, 1120 ; Row 7
    mov ax, 0x1020 ; Blue
    call draw_row
    mov di, 1280 ; Row 8
    mov ax, 0x3020 ; Cyan
    call draw_row
    ret

;print a complete row of bricks 
;the starting position will be given by the calling function
;it assume that the attributes are aslread in AX

draw_row:

; cx=13 is the number of bricks
;each brick have 5 char brick+ 1 char separator
;13* 6=78 + 2 end separator

    mov cx, 13
.next_brick:
    push cx
    mov word [es:di], 0x7020 
    add di, 2
    mov cx, 5 ; Brick
    rep stosw
    pop cx
    loop .next_brick
    mov word [es:di], 0x7020 		;final separator
    ret

drawSlider:
    mov ax, 0xB800
    mov es, ax
    mov ax, 23          
    mov bx, 80
    mul bx
    add ax, [sliderPos]
    shl ax, 1
    mov di, ax
    
    ;  Paddle Color based on Level
    cmp word [currentLevel], 2
    je .padL2
    cmp word [currentLevel], 3
    je .padL3
    
    mov ax, 0x1020 
    jmp .drawPad

.padL2:
    mov ax, 0x2020
    jmp .drawPad

.padL3:
    mov ax, 0x4020

.drawPad:
    mov cx, 8
    rep stosw
    ret


;remove the slider before its printed on the new location 
;it will just print blank over the slidder position
eraseSlider:
    mov ax, 0xB800
    mov es, ax
    mov ax, 23
    mov bx, 80
    mul bx
    add ax, [sliderPos]
    shl ax, 1
    mov di, ax
    mov ax, 0x0720
    mov cx, 8
    rep stosw
    ret

drawBall:
    call getBallOffset
    mov word [es:di], 0x0F07 ; White dot
    ret

eraseBall:
    call getBallOffset
    mov word [es:di], 0x0720 ; Black space
    ret

getBallOffset:
    mov ax, 0xB800
    mov es, ax
    mov ax, [ballPosY]
    mov bx, 80
    mul bx				;ax will have the address of the start if the row 
    add ax, [ballPosX]	
    shl ax, 1
    mov di, ax
    ret


;pit clock have fixed frequency of 1.19hz
;divisor is passed 
;smaller divisor = high frequency

beep:
	;set frequncey
    push ax
    push dx
    mov al, 0xB6
    out 0x43, al	;expects a 16 bit divisor now
    mov ax, di
    out 0x42, al
    mov al, ah
    out 0x42, al

	;turn on speaker 
    in al, 0x61
	
	;set the 2 sig bit 0 turn output on bit 1 connect output to speaker
    or al, 3

    out 0x61, al

.sound_delay:
    nop		; add proccessing delay to each iteration
    nop
    loop .sound_delay

	;turn of the speaker by clearing 2 sig bits using and 
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    pop dx
    pop ax
    ret

; di is the divisor 
;cx is the duration 

sound_paddle:
    mov di, 4000    
    mov cx, 3000    
    call beep
    ret

sound_brick:
    mov di, 1500    
    mov cx, 2000    
    call beep
    ret

sound_wall:
    mov di, 1000    
    mov cx, 1000    
    call beep
    ret

sound_loss:
    mov di, 9000    
    mov cx, 0xFFFF  
    call beep
    ret

sound_highscore:
    mov di, 2000
    mov cx, 3000
    call beep
    mov di, 1000
    mov cx, 3000
    call beep
    ret



getHighScore:
    ; Try to open existing binary file
    mov ah, 3Dh
    mov al, 0       ; access mode= read only     
    mov dx, filename  	;hiscore.bin
    int 21h
					;carry flag will tel file open ya nahi
    jc .load_fail ; If file doesnt exist high score is 0

    mov [handle], ax

    ; Read 2 bytes
    mov ah, 3Fh
    mov bx, [handle]
    mov cx, 2           ;number of bytes to read
    mov dx, highScore   ;address of the buffer where hiscire is stored
    int 21h

    ; Close
    mov ah, 3Eh
    mov bx, [handle]
    int 21h
    ret

.load_fail:
    mov word [highScore], 0
    ret


;binaryfile is for the game internal use and we dont convert form ascii to number becouse program will use it
;score file is for the user reading need to convert to human readable 

saveHighScore:
    ; Check if current score is higher than high score
    mov ax, [score]
    cmp ax, [highScore]
    jle .no_save        

    ; Update memory
    mov [highScore], ax
    
    mov ah, 3Ch ; Create File
    mov cx, 0           
    mov dx, filename
    int 21h
    jc .save_fail       

    mov [handle], ax

    mov ah, 40h
    mov bx, [handle]
    mov cx, 2
    mov dx, highScore
    int 21h

    mov ah, 3Eh
    mov bx, [handle]
    int 21h

    call saveReadableScore

  
    call sound_highscore
    mov ax, 0xB800
    mov es, ax
    mov di, 2310
    mov si, newHighMsg
    call printString

.no_save:
    ret
.save_fail:
    ret

;vonvert binary to char string for storing in score

saveReadableScore:
 
    mov ax, [highScore]
    mov di, scoreBuf + 4	 ; point to end to write backward
    mov cx, 5					;counter
    mov bx, 10
.convertLoop:
    xor dx, dx
    div bx ; AX / 10
    add dl, '0' 
    mov [di], dl
    dec di
    loop .convertLoop

    
    mov ah, 3Ch			 ;create if not exist else override 
    mov cx, 0
    mov dx, txtFilename
    int 21h
    jc .txt_fail

    mov [txtHandle], ax

    ; Write Buffer
    mov ah, 40h
    mov bx, [txtHandle]
    mov cx, 5
    mov dx, scoreBuf
    int 21h

    ; Close
    mov ah, 3Eh
    mov bx, [txtHandle]
    int 21h

.txt_fail:
    ret


updateBall:

	;ball will move when counter = speed to control speed
	;inc each loop

    inc word [ballCounter]
    mov ax, [ballCounter]
    cmp ax, [ballSpeed]
    jnb .do_update
    ret 
    
	;balls x position is checked and if collision change direction
	;call sound

.do_update:
    mov word [ballCounter], 0
    call eraseBall
    
    mov ax, [ballPosX]
    add ax, [ballDirX]
    mov [ballPosX], ax
    
    ; Check Side Walls
    cmp word [ballPosX], 0
    jg .checkRight
    
    call sound_wall 
    mov word [ballDirX], 1
    mov word [ballPosX], 1        
    jmp .checkBrickX

.checkRight:
    cmp word [ballPosX], 79
    jl .checkBrickX
    
    call sound_wall 
    mov word [ballDirX], -1
    mov word [ballPosX], 78       

;check takar with the bricks and also specual brick
;x dir collision

.checkBrickX:
    call checkSpecialCollision
    cmp ax, 1
    je .hitSpecialX

    call checkBrickCollision
    cmp ax, 1                     
    jne .phaseY                   
    
    neg word [ballDirX]
    mov ax, [ballPosX]
    add ax, [ballDirX]
    mov [ballPosX], ax
    jmp .phaseY

.hitSpecialX:
    neg word [ballDirX]
    mov ax, [ballPosX]
    add ax, [ballDirX]
    mov [ballPosX], ax
    
;update y position
;check for coliison on upper and lower Wall
;agar ball is in row 22 and in the range of slider deflection will apply
;

.phaseY:
    mov ax, [ballPosY]
    add ax, [ballDirY]
    mov [ballPosY], ax
    
    ; Check Top Wall
    cmp word [ballPosY], 0
    jg .checkBottom
    
    call sound_wall 
    mov word [ballDirY], 1
    jmp .checkBrickY

.checkBottom:
    cmp word [ballPosY], 24
    jl .checkPaddle
    call loseLife
    ret

.checkPaddle:
    cmp word [ballPosY], 22
    jne .checkBrickY

    mov ax, [ballPosX]
    mov bx, [sliderPos]
    
    dec bx
    
    cmp ax, bx
    jl .checkBrickY
    
    add bx, 9 
    
    cmp ax, bx
    jg .checkBrickY
    
    ; Hit Paddle
    call sound_paddle       
    mov word [ballDirY], -1
    
    ; Deflection
    mov ax, [ballPosX]
    sub ax, [sliderPos]
    cmp ax, 3
    jl .goLeft
    cmp ax, 5
    jg .goRight
    mov word [ballDirX], 0
    jmp .checkBrickY

.goLeft:
    mov word [ballDirX], -1
    jmp .checkBrickY
.goRight:
    mov word [ballDirX], 1

.checkBrickY:
    call checkSpecialCollision
    cmp ax, 1
    je .hitSpecialY

    call checkBrickCollision
    cmp ax, 1                     
    jne .finish
    
    ; HIT IN Y PHASE
    neg word [ballDirY]
    mov ax, [ballPosY]
    add ax, [ballDirY]
    mov [ballPosY], ax
    jmp .finish

.hitSpecialY:
    neg word [ballDirY]
    mov ax, [ballPosY]
    add ax, [ballDirY]
    mov [ballPosY], ax

.finish:
    call drawBall
    ret


checkBrickCollision:
    mov ax, [ballPosY]
    cmp ax, 3
    jl .no_hit
    cmp ax, 15
    jg .no_hit

	;will get the ball position offset 
	;then will compare it with black if Black that measn no brick
	;else brick 

    call getBallOffset
    mov ax, [es:di]
    cmp ax, 0x0720        
    je .no_hit
    
	;brick is 5+1 char and separator at 6
	;if ax/6 is 0
	;then its a separator

    mov ax, [ballPosX]
    xor dx, dx
    mov cx, 6
    div cx                
    
    cmp ax, 13            
    jge .no_hit
    
    cmp dx, 0             
    je .hit_sep
    
	;how to find start of the brick
	;ball pos/6= qoutient
	;qoutient will tell after how many bricks the collision occured
	;mul Q*6 +1 = start of the brick hit but it have separator so add 1
	;

    call sound_brick    
    push ax
    mov bx, 6
    mul bx
    inc ax
    
    mov bx, ax            
    mov ax, [ballPosY]
    mov cx, 80
    mul cx
    add ax, bx
    shl ax, 1
    mov di, ax
    
    pop ax
    
    mov cx, 5
    mov ax, 0x0720
    rep stosw
    
    dec word [bars]
    call applyRowScore
    call checkLevelUp
    
    mov ax, 1             
    ret

.hit_sep:
    call sound_brick    
    call getBallOffset
    mov word [es:di], 0x0720
    call applyRowScore
    mov ax, 1             
    ret

.no_hit:
    mov ax, 0
    ret

;the points of a brick based on position
;hight brick hight score


applyRowScore:
    push bx             
    mov bx, [ballPosY]  
    cmp bx, 3           
    je .score_40
    cmp bx, 4           
    je .score_30
    cmp bx, 5           
    je .score_20
    add word [score], 10
    jmp .score_done
.score_40:
    add word [score], 40
    jmp .score_done
.score_30:
    add word [score], 30
    jmp .score_done
.score_20:
    add word [score], 20
.score_done:
    pop bx
    ret

;not completed

checkLevelUp:
    ret

clearMsgArea:
    mov ax, 0xB800
    mov es, ax
    mov di, 1988
    mov ax, 0x0720
    mov cx, 24        
    rep stosw
    ret


;


loseLife:
    call sound_loss     
    dec word [lives]
    cmp word [lives], 0
    jle gameOver
    
	;resetting the game 
	;paddle in centre adn ball
	;ball moving down

    mov word [ballPosX], 39
    mov word [ballPosY], 8
    mov word [ballDirX], 0
    mov word [ballDirY], 1
    
    call drawBall
    call eraseSlider
    mov word [sliderPos], 35
    call drawSlider
    
    mov cx, 0
    mov ah, 0x86
    mov dx, 0x8000 
    int 0x15
    ret

gameOver:
    call clrscr
    
    call drawLogo
    
    call saveHighScore

    mov di, 3200
    mov si, gameOverMsg
    call printString
    
    mov di, 3360
    mov si, finalScoreMsg
    call printString
    
    mov ax, [score]
    mov di, 3390        
    mov cx, 4           
    call printNumber

    mov di, 3560
    mov si, highScoreMsg
    call printString
    mov ax, [highScore]
    mov di, 3570
    mov cx, 4
    call printNumber
    
    jmp waitExit

gameWin:

	;if 3 levels comepleted 

    cmp word [currentLevel], 3
    je .showWinScreen
    
    inc word [currentLevel]
    call clrscr
    
    cmp word [currentLevel], 2
    je .setupL2
    
    ; Level 3 Setup
    mov word [bars], 78 ; Updated for Level 3 (6 rows * 13)
    mov word [ballSpeed], 4
    mov word [sliderStep], 4
    mov word [lives], 4
    jmp .commonSetup
    
.setupL2:
    ; Level 2 Setup
    mov word [bars], 52 ; Updated for Level 2
    mov word [ballSpeed], 6
    mov word [sliderStep], 3
    mov word [lives], 4
    
.commonSetup:
    call printBars
    call drawSlider
    mov word [ballPosX], 39
    mov word [ballPosY], 8
    mov word [ballDirX], 0
    mov word [ballDirY], 1
    call drawBall
    call drawSpec1
    jmp gameLoop

.showWinScreen:
    call clrscr

    call drawLogo

    call saveHighScore
    
    mov di, 3200
    mov si, winMsg
    call printString
    
    mov di, 3360
    mov si, finalScoreMsg
    call printString
    
    mov ax, [score]
    mov di, 3390        
    mov cx, 4           
    call printNumber

    mov di, 3560
    mov si, highScoreMsg
    call printString
    mov ax, [highScore]
    mov di, 3570
    mov cx, 4
    call printNumber
    
    jmp waitExit

waitExit:
    mov ah, 0
    int 0x16
    jmp exitProgram

displayScore:
    mov ax, 0xB800
    mov es, ax
    mov di, 0
    mov si, scoreMsg
    call printString
    
    ; Print Score
    mov ax, [score]
    mov di, 18          
    mov cx, 4           
    call printNumber
    
    mov di, 140
    mov si, livesMsg
    call printString
    
    ; Print Lives
    mov ax, [lives]
    mov di, 154
    mov cx, 2
    call printNumber
    
    mov di, 70
    mov si, levelMsg
    call printString
    
    ; Print Level
    mov ax, [currentLevel]
    mov di, 80          
    mov cx, 2
    call printNumber

    ; Print High Score Label
    mov di, 120
    mov si, highScoreMsg
    call printString

    ; Print High Score Value
    mov ax, [highScore]
    mov di, 130
    mov cx, 4
    call printNumber

    ret

printString:
    mov ah, 0x04
.loop:
    lodsb
    cmp al, '$'

    je .done
    cmp al, 0
    je .done
    stosw
    jmp .loop
.done:
    ret

printNumber:
    mov bx, 10
.digitLoop:
    xor dx, dx
    div bx
    add dl, '0'
    mov dh, 0x0E
    mov [es:di], dx
    sub di, 2
    loop .digitLoop
    ret

exitProgram:
    mov ax, 0x4C00
    int 0x21

;special bricks

;large brixk
drawSpec1:
    mov ax, 0xB800
    mov es, ax
    mov di, 1630 ; Pos 1
    mov ax, 0xF020 ; White Brick 
    mov cx, 8 ; Size 1.5
    rep stosw
    ret

;medium
drawSpec2:
    mov ax, 0xB800
    mov es, ax
    mov di, 1730 ; Pos 2
    mov ax, 0xF020 ; White Brick
    mov cx, 5 ; Size 1x 
    rep stosw
    ret

;small
drawSpec3:
    mov ax, 0xB800
    mov es, ax
    mov di, 1518 ; Pos 3
    mov ax, 0xF020 ; White Brick
    mov cx, 3 ; Size 0.5x
    rep stosw
    ret


;100 points
;row 9 have the smallest White
;row 10 will have 2 
;8 char largest on left of Row10
;5 char meduim at right row 10
;3 char small with 250 points on row 9


checkSpecialCollision:
    call getBallOffset
    mov ax, [es:di]
    cmp ax, 0xF020 ; Check if hit White Special Brick
    jne .no_spec_hit
    
    call sound_brick
    
    mov ax, [ballPosY]
    cmp ax, 10
    je .checkRow10
    cmp ax, 9
    je .hitSpec3 
    jmp .erase_generic 

.checkRow10:
    mov ax, [ballPosX]
    cmp ax, 40
    jl .hitSpec1  
    jg .hitSpec2  
    jmp .erase_generic

.hitSpec1:
    mov di, 1630
    mov cx, 8       
    mov ax, 0x0720
    rep stosw
    add word [score], 100
    jmp .spec_hit_confirm

.hitSpec2:
    mov di, 1730
    mov cx, 5       
    mov ax, 0x0720
    rep stosw
    add word [ballSpeed], 2
    jmp .spec_hit_confirm

.hitSpec3:
    mov di, 1518
    mov cx, 3       
    mov ax, 0x0720
    rep stosw
    add word [ballSpeed], 2
    add word [score], 250
    jmp .spec_hit_confirm

.erase_generic:
    mov word [es:di], 0x0720
    jmp .spec_hit_confirm

.spec_hit_confirm:
    mov ax, 1
    ret

.no_spec_hit:
    mov ax, 0
    ret

;will run at start of game to set up game 
start:
    call getHighScore
    call saveReadableScore

    call showWelcomeScreen


    call clrscr
    call printBars
    call drawSlider
    call drawSpec1 
    call drawBall
    
gameLoop:

	;refresh things
	;check collison update pos check bounce 
	;lifes
	;scoring

    call displayScore
    call updateBall
    
	;display temp messqages 
	
    cmp word [msgTimer], 0
    je .checkWin
    dec word [msgTimer]
    cmp word [msgTimer], 0
    jne .checkWin
    call clearMsgArea         
    
.checkWin:
    cmp word [bars], 0
    je gameWin
    
    mov cx, 0x8000

	;control the game speed before checking user inputs

.delay:
    loop .delay
    
    mov ah, 1
    int 0x16
    jz gameLoop
    
    mov ah, 0
    int 0x16
    
    cmp al, 27        
    je exitProgram

	;left 

    cmp ah,byte [LeftKey]
    jne .tryRight
    cmp word [sliderPos],1
    jle gameLoop 
    call eraseSlider
    mov bx,[sliderStep]
    sub [sliderPos],bx
    call drawSlider 
    jmp gameLoop
    
.tryRight:
    cmp ah,[RightKey]
    jne gameLoop 
    cmp word [sliderPos],70 
    jge gameLoop
    call eraseSlider 
    mov bx,[sliderStep]
    add [sliderPos],bx 
    call drawSlider 
    jmp gameLoop