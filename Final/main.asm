.386
.model flat, stdcall
.stack 4096
ExitProcess PROTO, dwExitCode:DWORD
PlaySound PROTO, pszSound:PTR BYTE, hmod:DWORD, fdwSound:DWORD
Beep PROTO STDCALL :DWORD, :DWORD     ; 宣告 Beep API，frequency(ms), duration(ms)
INCLUDE Irvine32.inc
INCLUDE Macros.inc
includelib winmm.lib

BOARD_W        EQU 3              ; 棋盤寬度 = 3
BOARD_SIZE     EQU 9              ; 棋盤大小 = 3x3 = 9 格
CHAR_EMPTY     EQU '-'            ; 空格標記
CHAR_O         EQU 'O'            ; 玩家 O 使用的符號
CHAR_X         EQU 'X'            ; 玩家 X 使用的符號

SND_SYNC        equ 0000h
SND_ASYNC       equ 0001h
SND_NODEFAULT   equ 0002h
SND_LOOP        equ 0008h
SND_NOSTOP      equ 0010h
SND_FILENAME    equ 00020000h
SND_PURGE       equ 00000040h

COLOR_WHITE   = 15
COLOR_GRAY    = 8
COLOR_GREEN   = 10
COLOR_RED     = 12

.data

; ---- 主畫面輸出偵測 ----
userInput  BYTE ?

; ---- debug 每個副程式的輸出面板 ----
byeMsg BYTE "電腦關機，感謝使用！", 0

; ---- 主畫面輸出data區 ----

computer0 BYTE "███████████████████████████████████      ████████████", 0Dh, 0Ah,0
computer1 BYTE "█ app1 Goblin Together Strong     █      █          █", 0Dh, 0Ah,0
computer2 BYTE "█ app2 Whack-a-mole               █      █ █  █  █  █", 0Dh, 0Ah,0
computer3 BYTE "█ app3 Tic-Tac-Toe ooxx           █      █          █", 0Dh, 0Ah,0
computer4 BYTE "█ app4 Playing music              █      █          █", 0Dh, 0Ah,0
computer5 BYTE "█ app5 Typing to feed a pet       █      █          █", 0Dh, 0Ah,0
computer6 BYTE "█                                 █      █ ████  █  █", 0Dh, 0Ah,0
computer7 BYTE "█                                 █      █          █", 0Dh, 0Ah,0
computer8 BYTE "█                                 █      █          █", 0Dh, 0Ah,0
computer9 BYTE "████████████████ O ████████████████      █          █", 0Dh, 0Ah,0
computerA BYTE "              ███████                    █          █", 0Dh, 0Ah,0
computerB BYTE "           █████████████                 ████████████", 0Dh, 0Ah,0
computer_direction BYTE "按下數字前往功能，按下 e 關機電腦", 0Dh, 0Ah,0


; --- 副程式一：猜數字data區 ---
; 謎底
SecretNumber BYTE ?
SecretSymbol BYTE ?

; 玩家輸入
InputNumber BYTE ?
InputSymbol BYTE ?
InputLowerSymbol BYTE ?

; 提示文字
PromptGameStory1 BYTE "You've found the LOST TREASURE OF GOBLIN.",0
PromptGameStory2 BYTE "But there still have one mystery to solve......",0
PromptGameRule1  BYTE "First,  Please enter a number",0
PromptGameRule2  BYTE "Second, Please enter a symbol",0
PromptGameRule3  BYTE "After a second, you will see whether the key you found in the last round is correct",0
PromptLeave      BYTE "Press 'Q' or 'q' to leave",0

PromptInGame1    BYTE "Enter a number [1-6]",0
PromptInGame2    BYTE "Enter a Symbol [A-F]",0
	
PromptTempFail	 BYTE "Trade your life for a new chance",0
PromptFail		 BYTE "The one who wanna steal the LOST TREASURE OF GOBLIN must be punished",0
PromptOneSuccess BYTE "Something is Growling, you know you almost got it",0
PromptSuccess	 BYTE "You have been noticed...The door wiil be opened in 5 seconds...",0
PromptChecking	 BYTE "Waiting for the Goblin Ancient to see your effort...",0

Goblin BYTE \
"            /(.-""-.)\"		,0Dh,0Ah,\
"        |\  \/      \/  /|"	,0Dh,0Ah,\
"        | \ / =.  .= \ / |"	,0Dh,0Ah,\
"        \( \   o\/o   / )/"	,0Dh,0Ah,\
"         \_, '-/  \-' ,_/"		,0Dh,0Ah,\
"           /   \__/   \"		,0Dh,0Ah,\
"           \ \__/\__/ /"		,0Dh,0Ah,\
"         ___\ \|--|/ /___"		,0Dh,0Ah,\
"       /`    \      /    `\"	,0Dh,0Ah,\
"      /       '----'       \"	,0Dh,0Ah,\
"HAHA! you can't get away from the curse of GOBLIN NOW !"	,0Dh,0Ah,0

Treasure BYTE \
"         __________", 0Dh, 0Ah, \
"        /\____;;___\", 0Dh, 0Ah, \
"        /\____;;___\", 0Dh, 0Ah, \
"       | /         /", 0Dh, 0Ah, \
"       `. ())oo() .", 0Dh, 0Ah, \
"        |\(%()*^^()^\ ", 0Dh, 0Ah, \
"       %| |-%-------|", 0Dh, 0Ah, \
"      % \ | %  ))   |", 0Dh, 0Ah, \
"      %  \|%________|", 0Dh, 0Ah, \
"You've found the LOST TREASURE OF GOBLIN.", 0Dh, 0Ah, 0

DebugNumber BYTE "Debug Number: ", 0
DebugSymbol BYTE "Debug Symbol: ", 0

correct BYTE ? 


; --- 副程式二：打地鼠data區 ---
    ; -----地洞-----
    burrow BYTE "O O O", 0Dh, 0Ah, \
                "O O O", 0Dh, 0Ah, \
                "O O O", 0Dh, 0Ah, 0

    ;-----地鼠-----
    mouse BYTE ?

    ; -----在burrow中可能出現mouse的位置-----
    mousePos DWORD 0, 2, 4, 7, 9, 11, 14, 16, 18   ; [esi],[esi+4],[esi+8]

    ; -----對應數字鍵盤順序  7 8 9 -----
    ;                        4 5 6
    ;                        1 2 3
    keyPos DWORD 7, 8, 9, 4, 5, 6, 1, 2, 3

    ; ----- 訊息msg -----
    msgEnter BYTE "按下 Enter 後開始打地鼠吧！(限時10秒)",0
    msgRule  BYTE "按 q 離開，使用數字鍵 1~9 打地鼠", 0Dh, 0Ah, 0

    msgHit BYTE "HAHA! GOT IT!", 0
    msgMiss BYTE "What the...?", 0

    msgGameOver BYTE "Time's up! Game Over! HEY,What are you doing? Is the game too hard for you? ",0
    msgGameOverHistory BYTE "Time's up! Game Over! You beat 100% of people, including yourself!",0
    msgRestart BYTE "Wanna play again ? (Press 1 to restart)",0

    msgScore BYTE "Score: ", 0
    msgFinalScore BYTE "Final Score: ",0
    msgHighestScore BYTE "Highest Score: ",0

    msgTime   BYTE "Time left: ", 0

    ; -----時間相關-----
    timeLimit DWORD 10000       ; 設定遊戲時間10秒
    startTime DWORD ?           
    nowTime DWORD ?             
    remaining DWORD ?
    lastSec DWORD -1

    ; -----分數相關-----
    score DWORD 0
    highestScore DWORD 0
    input BYTE ?

    ; -----背景音效相關-----
    wavFileName BYTE "sound.wav", 0
    soundFreq DWORD 1500
    soundDur  DWORD 200

; --- 副程式三：圈圈叉叉data區 ---

board      BYTE BOARD_SIZE DUP('-') ; 棋盤初始全部為 '-'
player     BYTE 1                   ; 玩家 1 = O, 玩家 2 = X
moveCount  BYTE 0                   ; 目前下棋次數（最多 9 次）

oWins      DWORD 0                  ; 玩家 O 勝場
xWins      DWORD 0                  ; 玩家 X 勝場
drawCnt    DWORD 0                  ; 平手次數

; 顯示用文字訊息
msgTitle   BYTE "==== Tic-Tac-Toe ====",0
msgTurnO   BYTE "Player O turn",0
msgTurnX   BYTE "Player X turn",0
msgWinO    BYTE "Player O wins!",0
msgWinX    BYTE "Player X wins!",0
msgDraw    BYTE "Draw game!",0

msgScoreH  BYTE "Score  O: ",0
msgScoreM  BYTE "  X: ",0
msgScoreT  BYTE "  Draw: ",0

msgAgain   BYTE "Play again? (Y/N): ",0
prompt     BYTE "Enter row/col (11-33) or Q/q to leave: ",0
SPACE      BYTE " ",0
COL_LABELS BYTE "  1 2 3",0
inputBuf   BYTE 10 DUP(0)           ; 暫存玩家輸入的 row/col

RED     = 0Ch   ; 紅色
BLUE    = 09h   ; 藍色
WHITE   = 0Fh   ; 白色（預設)



; --- 副程式四：撥放音樂data區 ---
    song_welcomeMsg   BYTE "歡迎使用 Music Player！", 0
    song_menuMsg1     BYTE "請選擇歌曲：", 0
    song_menu1        BYTE "1. 小星星", 0
    song_menu2        BYTE "2. 全家", 0
    song_menu3        BYTE "3. 卡農", 0
    song_menu4        BYTE "4. 全聯", 0
    song_menu5        BYTE "5. 給艾莉絲", 0
    song_inputPrompt  BYTE "請輸入 1~5：", 0
    song_playMsg      BYTE "播放中...", 0
    song_doneMsg      BYTE "播放完畢！", 0
    song_invalidMsg   BYTE "無效的選擇！", 0
    song_returnMsg    BYTE "請問要播放下一首歌嗎?(Y/N)", 0
    song_goodbyeMsg   BYTE "謝謝使用，再見!", 0

    song_userChoice   BYTE ?

    ; === 歌曲 1：小星星 ===
    song1Freq DWORD 262, 262, 392, 392, 440, 440, 392, 349, 349, 330, 330, 294, 294, 262
    song1Dur  DWORD 400, 400, 400, 400, 400, 400, 800, 400, 400, 400, 400, 400, 400, 800

    ; === 歌曲 2：全家鈴聲 ===
    song2Freq DWORD 587, 587, 494, 554, 587, 554, 554, 587, 665, 740, 587, 587, 554, 587, 587, 554, 494, 440
                    
    song2Dur  DWORD 600, 600, 300, 150, 450, 300, 300, 300, 150, 1150, 300, 300, 150, 450, 450, 450, 300, 1200
             

    ; === 歌曲 3：卡農 ===
    song3Freq DWORD 587, 523, 784, 659, 698, 784, 659, 698, 784, 392, 440, 494, 523, 587, 659, 698, 659, 523, 587, 659, 
                    330, 349, 392, 440, 392, 349, 392, 523, 494, 523, 440

    song3Dur  DWORD 200, 200, 400, 200, 200, 400, 200, 200, 200, 400, 200, 200, 200, 200, 200, 200, 400, 200, 200, 400,
                    200, 200, 200, 200, 200, 200, 200, 200, 200, 200, 600

    ; === 歌曲 4：全聯 ===
    song4Freq DWORD 554, 554, 554, 587, 554, 440, 440, 494, 554, 494, 440

    song4Dur  DWORD 400, 400, 400, 200, 600, 400, 400, 400, 600, 600, 600

    ; === 歌曲 5：給艾莉絲 ===
    song5Freq DWORD 659, 622, 659, 622, 659, 494, 587, 523, 440, 330, 440, 494, 330, 103, 494, 523
                                                               
    song5Dur  DWORD 200, 200, 200, 200, 200, 200, 200, 200, 600, 200, 200, 600, 200, 200, 200, 600


; --- 副程式五：打字孵寵物蛋data區 ---

; 詩句
poem_line1  BYTE "From you have I been absent in the spring,", 0
poem_line2  BYTE "When proud-pied April dressed in all his trim", 0
poem_line3  BYTE "Hath put a spirit of youth in every thing,", 0
poem_line4  BYTE "That heavy Saturn laughed and leaped with him.", 0
poem_line5  BYTE "Yet nor the lays of birds nor the sweet smell", 0
poem_line6  BYTE "Of different flowers in odour and in hue", 0
poem_line7  BYTE "Could make me any summers story tell,", 0
poem_line8  BYTE "Or from their proud lap pluck them where they grew;", 0
poem_line9  BYTE "Nor did I wonder at the lilys white,", 0
poem_line10 BYTE "Nor praise the deep vermilion in the rose;", 0
poem_line11 BYTE "They were but sweet, but figures of delight,", 0
poem_line12 BYTE "Drawn after you, you pattern of all those.", 0
poem_line13 BYTE "Yet seemed it winter still, and, you away,", 0
poem_line14 BYTE "As with your shadow I with these did play.", 0

; 寵物型態
pet_stage1 BYTE \
"  ____  ", 0Dh, 0Ah,\
" /    \ ", 0Dh, 0Ah,\
"|      |", 0Dh, 0Ah,\
"|      |", 0Dh, 0Ah,\
"\      /", 0Dh, 0Ah,\
"  一一  ", 0Dh, 0Ah,0

pet_stage2 BYTE \
"  ____  ", 0Dh, 0Ah,\
" /    \ ", 0Dh, 0Ah,\
"|^^^   |", 0Dh, 0Ah,\
"|    ^^|", 0Dh, 0Ah,\
"\      /", 0Dh, 0Ah,\
"  一一  ", 0Dh, 0Ah,0

pet_stage3 BYTE \
"  A----A ", 0Dh, 0Ah,\
" | .   .|", 0Dh, 0Ah,\
" /      \", 0Dh, 0Ah,\
"|^^ U^ U|", 0Dh, 0Ah,\
"\      /", 0Dh, 0Ah,\
"  一一", 0Dh, 0Ah,0

pet_stage4 BYTE \
"  A----A  ", 0Dh, 0Ah,\
" | .   .| ", 0Dh, 0Ah,\
" /      \ ", 0Dh, 0Ah,\
"|        |", 0Dh, 0Ah,\
" \  U U  /", 0Dh, 0Ah,\
"_/一一一  ", 0Dh, 0Ah,0

; 提示詞
poem_countMsg BYTE \
" ",0Dh,0Ah,\
"Typing Shakespeare's Sonnet 98 to feed this egg",0Dh,0Ah,\
"Correct words you had typed: ",0

poem_tipStart BYTE "Press any key to start Typing Practice",0Dh,0Ah ,0

; 偵錯
poem_is_wrong BYTE 0

; 拆字用
poem_oneChar BYTE 2 DUP(0)

; 指標
poem_start_ptr DWORD ?
poem_now_ptr DWORD ?

; 計算用
poem_correct_count DWORD 0
poem_line_count DWORD 0

.code
main PROC

; ====== 主程式功能區 ======
; = 功能：輸出畫面並等指令  =
; = 要求：輸入 e 離開主程式 =
; =========================

startLoop:
    ; ---- 刷新螢幕 -----
    call Clrscr
    mov edx, OFFSET computer0
    call WriteString
    mov edx, OFFSET computer1
    call WriteString
    mov edx, OFFSET computer2
    call WriteString
    mov edx, OFFSET computer3
    call WriteString
    mov edx, OFFSET computer4
    call WriteString
    mov edx, OFFSET computer5
    call WriteString
    mov edx, OFFSET computer6
    call WriteString
    mov edx, OFFSET computer7
    call WriteString
    mov edx, OFFSET computer8
    call WriteString
    mov edx, OFFSET computer9
    call WriteString
    mov edx, OFFSET computerA
    call WriteString
    mov edx, OFFSET computerB
    call WriteString
    call Crlf
    mov edx, OFFSET computer_direction
    call WriteString


    ; ---- 讀取用戶指令 ----
    call ReadChar
    mov userInput, al

    ; ---- 讀入的指令&傳送到召喚區 ----
    cmp al, '1'
    je call_proc1
    cmp al, '2'
    je call_proc2
    cmp al, '3'
    je call_proc3
    cmp al, '4'
    je call_proc4
    cmp al, '5'
    je call_proc5
    cmp al, 'e'
    je endProgram

    jmp startLoop         ; 無效輸入，回主畫面

; ====== 副程式功能區 ======
; = 功能：每個小功能的執行  =
; = 要求：輸入 q 離開副程式 =
; =========================

; --- 副程式召喚區(讓程式碼能回到 main 畫面) ---
call_proc1:
    call procedure_1
    jmp startLoop

call_proc2:
    call procedure_2
    jmp startLoop

call_proc3:
    call procedure_3
    jmp startLoop

call_proc4:
    call procedure_4
    jmp startLoop

call_proc5:
    call procedure_5
    jmp startLoop

; === 副程式一：哥布林一起強壯 ===
procedure_1 PROC
call Clrscr
                                        ; 初始化random seed (ch5 p.55)
	call Randomize						; (同srand(time(NULL)))
								
MakeSecretNumber:                       ; -----產生數字謎底-----
	mov eax, 6							; 隨機產生的上限放在eax中 0~(n-1)
	call RandomRange					; (ch5 p.55) 出來的隨機數在eax中
	add al, '1'							; 轉成字元 1-6 , add '1'表示 add '1'的ASCII數字	
	mov SecretNumber, al		
										
MakeSecretSymbol:                       ; -----產生符號謎底-----
	mov eax, 6
	call RandomRange
	add al, 'A'
	mov SecretSymbol, al
										
	mov edx, OFFSET DebugNumber         ; -----debug用-----
    call WriteString
PrintSecretNumbers:                     ; 印出謎底數字
    mov al, SecretNumber
    call WriteChar
    call Crlf

    mov edx, OFFSET DebugSymbol         ; -----debug用-----
    call WriteString
PrintSecretSymbols:                     ; 印出謎底符號
    mov al, SecretSymbol
    call WriteChar
    call Crlf

	mov al,8                            ; 變成灰色
	call SetTextColor
										
	mov edx, OFFSET PromptGameStory1    ; 輸出文字故事
	call WriteString
	call Crlf
	mov edx, OFFSET PromptGameStory2
	call WriteString
	call Crlf
	mov edx, OFFSET PromptGameRule1     ; 輸出遊戲規則
	call WriteString
	call Crlf
	mov edx, OFFSET PromptGameRule2
	call WriteString
	call Crlf
	mov edx, OFFSET PromptGameRule3
	call WriteString
	call Crlf

	mov al,15                           ; 顏色還原
	call SetTextColor

										
	mov ecx, 1							; 嘗試次數設為5
GameLoop:                               ; -----可以開始猜了-----
    mov correct, 0                      ; correct重置
	call Crlf

	mov edx, OFFSET PromptInGame1       ; 提示文字：輸入數字
	call WriteString
	call Crlf
    
	call ReadChar                       ; 輸入數字並讀取
	call WriteChar
	call Crlf			
										
	cmp al, 'Q'                         ; 離開判斷
	je GameOver
	cmp al, 'q'
	je GameOver

	mov inputNumber, al                 ; 把輸入移到inputNumber

	mov edx, OFFSET PromptInGame2       ; 提示文字：輸入符號
	call WriteString
	call Crlf
	
	call ReadChar                       ; 輸入符號並讀取
	call WriteChar
	call Crlf
										
	cmp al, 'Q'                         ; 離開判斷
	je GameOver
	cmp al, 'q'
	je GameOver

	mov InputSymbol, al                 ; 把輸入移到inputSymbol
    and al, 11011111b                   ; 轉成小寫 (ASCII) (ch6的and方法)
                                        ; 也可以用sub al,20h(32d)
    mov InputLowerSymbol, al

									
	mov al,3                            ; -----準備進入match 改成藍色-----
	call SetTextColor
	mov edx, OFFSET PromptChecking      ; 提示文字：比對中
	call WriteString
	call Crlf
	mov eax, 2000						; 2000ms
	call Delay
	mov al,3                            ; 顏色還原
	call SetTextColor
										
MatchNumber:                            ; --比對數字--
	mov bl, InputNumber					
	cmp bl, SecretNumber				
	jne MatchSymbol					    ; Number錯的話直接跳去Match Symbol
    inc correct                         ; 否則correct數量+1
										
MatchSymbol:                            ; --比對符號--
	mov bl, InputSymbol
	cmp bl, SecretSymbol
	jne MatchLowerSymbol                ; Symbol錯的話直接跳去比對小寫版本

	inc correct                         ; 否則correct數量+1
    jmp Sorf                            ; 並跳到下面的Success or Fail

MatchLowerSymbol:
    mov bl, InputLowerSymbol
    cmp bl, SecretSymbol
    jne SorF                            ; 不對的話直接跳去判斷Success or Fail
    inc correct                         ; 否則correct數量+1 直接進到下面的Success or Fail

SorF:                                   ; -----判斷對幾個-----
    cmp correct, 2                      ; if
    je  Success                         ; correct=2 jmp到Success
    cmp correct, 1                      ; if
    je  OneSuccess                      ; correct=1 jmp到OneSuccess
    jmp Fail                            ; 若沒有提早jmp 表示correct=0 jmp到Fail

Success:                                ; -----全對-----
	mov al,6                            ; 改成黃色
	call SetTextColor

	mov edx, OFFSET PromptSuccess       ; 提示文字：成功
	call WriteString
	call Crlf

	mov eax, 5000						; 5000ms
	call Delay
	
	mov edx, OFFSET Treasure            ; --印出寶相--
	call WriteString
	call Crlf

    mov eax, 5000						; 5000ms
	call Delay
	mov eax, 15                         ; 還原顏色
	call SetTextColor
	jmp GameOver                        ; GameOver 跳出遊戲

OneSuccess:								; -----對一個-----
	mov al,4                            ; 改成紅色
	call SetTextColor
	mov edx, OFFSET PromptOneSuccess    ; 提示文字：成功一個
	call WriteString
	call Crlf

	mov eax, 15                         ; 還原顏色                 
	call SetTextColor
										
Fail:                                   ; -----失敗-----

	cmp ecx, 0                          ; 先檢查有沒有次數
	jne Chance							; 有次數的話跳到chance
	
	mov al,2                            ; 改成綠色
	call SetTextColor
	mov edx, OFFSET PromptFail          ; 否則沒有次數了的話 提示文字：失敗
	call WriteString
	call Crlf
	mov eax, 3000						; 3000ms
	call Delay

	mov edx, OFFSET Goblin              ; --印出哥布林-
	call WriteString
	call Crlf

    mov eax, 5000						; 5000ms
	call Delay
	mov eax, 15                         ; 還原顏色
	call SetTextColor
	jmp GameOver                        ; GameOver 跳出遊戲

Chance:									; -----再來一次-----
	mov al,14                           ; 改成黃色
	call SetTextColor
	mov edx, OFFSET PromptTempFail      ; 提示文字：失敗但還有次數
	call WriteString
	call Crlf
	mov eax, 15                         ; 還原顏色
	call SetTextColor
	
	dec ecx                             ; ecx(loop)次數--
	jmp GameLoop                        ; jmp回去gameLoop

GameOver:                               ; GameOver的話就return
    ret
procedure_1 ENDP

; === 副程式二：打地鼠小遊戲 ===
procedure_2 PROC
    call Clrscr
    call Randomize              ; 設定隨機種子

    mov edx, OFFSET msgEnter
    call WriteString
    call Crlf
    mov edx, OFFSET msgRule     ; 顯示說明
    call WriteString
    call Crlf

    call WaitMsg                ; 等待使用者按下enter
    
MouseGameRestart:
    ; 播放 WAV 音樂（非同步播放）
    INVOKE PlaySound, ADDR wavFileName, NULL, (SND_FILENAME OR SND_ASYNC OR SND_NODEFAULT)

    mov score,0
    call GetMseconds
    mov startTime, eax          ; 記下開始時間

MouseGameStart:
    ; 初始化地洞
    mov burrow[0],  'O'
    mov burrow[2],  'O'
    mov burrow[4],  'O'
    mov burrow[7],  'O'
    mov burrow[9],  'O'
    mov burrow[11], 'O'
    mov burrow[14], 'O'
    mov burrow[16], 'O'
    mov burrow[18], 'O'

    call ClrScr
     
    call GetMseconds        ; 取得目前時間
    mov nowTime, eax        ; 移入nowTime

    sub eax, startTime      ; remaining = now - start
    mov ecx, timeLimit      ; 把timeLimit移入ecx
    mov remaining, ecx      
    sub remaining, eax      ; 剩下的時間

    ; 判斷是否時間到了
    cmp remaining, 0
    jle MouseGameEnd

    ; 隨機選一格放地鼠
    mov eax, 9                      ; 隨機數的上限
    call RandomRange                ; eax = 0~8

    mov ecx, mousePos [eax*4]        ; 取得要出現老鼠位置的index (ecx)
    mov burrow[ecx], '@'            ; burrow[index]='@'
    mov ecx, keyPos [eax*4]         ; 取得該位置應該要輸入的正確數值 (ecx)
    add cl, '0'                     ; 把int轉為char
    mov mouse, cl                   ; mouse是待會要cmp的正確答案

    ; 顯示畫面
    call Clrscr                 ; 畫面清除
    mov al,6
    call SetTextColor
    mov edx, OFFSET burrow
    call WriteString            ; 印出地洞
    call Crlf
    mov al,15
    call SetTextColor

    mov edx, OFFSET msgScore        ; 印出分數提示
    call WriteString
    mov eax, score                  ; 印出分數
    call WriteDec
    call Crlf

    mov edx, OFFSET msgRule         ; 顯示說明
    call WriteString
    call Crlf

    mov edx, OFFSET msgTime         ; 顯示剩餘時間（毫秒轉秒）
    call WriteString
    mov eax, remaining
    mov ebx, 1000
    mov edx, 0
    div  ebx                        ; eax = 秒數
    call WriteDec
    call Crlf

MouseGameHit:
    call ReadChar               ; 等待輸入

    ; -----加入按鍵特效音-----
    pushad                     ; <─ 備份全部 8 個 GPR
    push ecx             ; arg#2 = Duration (ms)
    push edx             ; arg#1 = Frequency (Hz)
    call Beep                  ; __stdcall → callee 自行清 8 bytes
    popad
    
    
    

    call WriteChar
    mov input, al

    cmp al, 'q'                 ; 離開鍵
    je MouseGameEnd
    and al, 11011111b           ; 不等於的話轉成大寫Q看看
    cmp al, 'Q'
    je MouseGameEnd

    ; 比對是否打中（直接比字元）
    mov al, input
    cmp mouse, al               
    jne Miss                    ; 不等於就沒打中 進miss
    ;call Crlf
    ;mov edx, OFFSET msgHit
    ;call WriteString
    inc score                   ; 否則分數增加
    ;mov eax, 500
    ;call delay
    jmp MouseGameStart

Miss:
    ;call Crlf
    ;mov edx, OFFSET msgMiss
    ;call WriteString
    ;mov eax, 500
    ;call delay
    jmp MouseGameStart

MouseGameEnd:                       ; 結束 印出結算畫面
    ; 停止播放音樂
    INVOKE PlaySound, NULL, NULL, SND_PURGE


    call Clrscr
    mov ecx, highestScore
    cmp score, ecx
    ja History                     ; 如果score>ecx(highest score) jump到History:
    mov edx, OFFSET msgGameOver     ; 否則輸入普通gameOver
    call WriteString
    call Crlf
    jmp PrintScore

    History:
        mov edx, OFFSET msgGameOverHistory
        call WriteString
        call Crlf
        mov eax, score
        mov highestScore, eax

PrintScore:
    mov edx, OFFSET msgFinalScore   ; 印出最終分數
    call WriteString
    mov eax, score
    call WriteDec
    call Crlf           

    mov edx, OFFSET msgHighestScore ; 印出歷史最高
    call WriteString
    mov eax, highestScore
    call WriteDec
    call Crlf
    
    mov edx, OFFSET msgRestart      ; 印出是否重新開始
    call WriteString
    call Crlf

    call ReadChar
    call WriteChar
    cmp al , '1'
    je MouseGameRestart

    ret
procedure_2 ENDP

; === 副程式三：ooxx ===
procedure_3 PROC
; ============ 主流程 main ============
gameLoop:
    call ClearBoard               ; 清空棋盤
    mov  player,1                 ; 從玩家 O 開始
    mov  moveCount,0              ; 歸零下棋計數

turnLoop:
    call Clrscr                  ; 清空畫面
    call DrawBoard               ; 畫出目前棋盤
    movzx eax,player
    .if eax==1
        mov edx,OFFSET msgTurnO  ; 顯示 O 的回合
    .else
        mov edx,OFFSET msgTurnX  ; 顯示 X 的回合
    .endif
    call WriteString
    call Crlf

    ; 顯示提示字串並取得輸入
    mov edx,OFFSET prompt
    call WriteString
    mov edx,OFFSET inputBuf
    mov ecx,4
    call ReadString

    ; 取得輸入的 row
    ; 判斷是否要離開
    mov al,inputBuf[0]
    cmp al,'q'
    je  quitGame
    cmp al,'Q'
    je  quitGame

    ; 取得輸入的 col
    mov bl,inputBuf[1]
    cmp bl,0
    je  turnLoop              ; 如果沒輸入第二個字元，就重來

    sub al,'1'                ; 轉為 0-based row，因為輸入是 1 ~ 3，要讓它變 0 ~ 2
    sub bl,'1'                ; 轉為 0-based col
    
    ; 驗證 row col 是否在合法範圍內（0~2）
    cmp al,0
    jl  turnLoop
    cmp al,2
    jg  turnLoop
    cmp bl,0
    jl  turnLoop
    cmp bl,2
    jg  turnLoop

    ; 計算對應的棋盤索引
    ; 例如輸入 "23" → row 1, col 2 → index = 1*3 + 2 = 5
    movzx eax,al
    imul eax,BOARD_W
    movzx ebx,bl
    add  eax,ebx

    ; 判斷該位置是否為空
    ; 從 board 陣列讀取第 eax 格子的內容（是 'O'、'X' 還是 '-'）
    mov dl,board[eax]
    cmp dl,CHAR_EMPTY
    jne turnLoop              ; 若已下過，重來

    ; 下棋
    movzx ecx,player
    .if ecx==1
        mov board[eax],CHAR_O
    .else
        mov board[eax],CHAR_X
    .endif

    inc moveCount             ; 記錄下了一步

    ; 檢查勝負
    call checkWin             ; 有人贏回傳 eax = 1。若無，eax = 0
    test eax,eax              ; 相當於 cmp eax, 0
    jnz  winner               ; 如果 eax ≠ 0，表示有人贏了，跳到 winner 區段

    ; 檢查是否平手
    mov al, moveCount
    cmp al, BOARD_SIZE        ; 是否下了9步（棋盤滿了）
    jne noDraw                ; 若沒滿則繼續遊戲

    ; 若滿 9 步還沒人贏，就判定為平手
    inc drawCnt              ; 平手次數 +1
    call Clrscr              ; 清畫面
    call DrawBoard           ; 顯示最終棋盤
    mov edx,OFFSET msgDraw   ; 顯示 Draw game!
    call WriteString
    call Crlf
    call ShowScore           ; 顯示 O:X:Draw 比分
    jmp askAgain             ; 詢問是否再來一局

; 若沒贏也沒平手，換人
noDraw:
    xor player,3              ; 玩家輪替（1 <-> 2）
    jmp turnLoop              ; 回到主要迴圈，進入下一輪

; 有人獲勝的情況
winner:
    call Clrscr
    call DrawBoard
    movzx eax,player
    .if eax==1
        inc oWins
        mov edx,OFFSET msgWinO
    .else
        inc xWins
        mov edx,OFFSET msgWinX
    .endif
    call WriteString
    call Crlf
    call ShowScore

; 詢問是否再玩一次
askAgain:
    mov edx,OFFSET msgAgain
    call WriteString
    call ReadChar
    call WriteChar
    cmp al,'y'
    je  gameLoop
    cmp al,'Y'
    je  gameLoop
    cmp al,'q'
    je  quitGame
    cmp al,'Q'
    je  quitGame
    cmp al,'n'
    je  quitGame
    cmp al,'N'
    je  quitGame
    jmp askAgain              ; 其他字元重問

quitGame:
    ret

; ============ 顯示累積的勝負紀錄 O:X:Draw ============
ShowScore PROC
    ; 顯示 Player O 的比數（紅色）
    mov eax, RED
    call SetTextColor
    mov edx,OFFSET msgScoreH
    call WriteString
    mov eax,oWins
    call WriteInt

    ; 顯示 Player X 的比數（藍色）
    mov eax, BLUE
    call SetTextColor
    mov edx,OFFSET msgScoreM
    call WriteString
    mov eax,xWins
    call WriteInt

    ; 顯示平手次數（白色）
    mov eax, WHITE
    call SetTextColor
    mov edx,OFFSET msgScoreT
    call WriteString
    mov eax,drawCnt
    call WriteInt
    call Crlf
    ret
ShowScore ENDP


; ============ 清除棋盤 ============
; 將 board[0~8] 全部設為 '-'
ClearBoard PROC
    mov ecx,BOARD_SIZE
    mov edi,OFFSET board
    mov al,CHAR_EMPTY
    rep stosb                 ; 使用 REP STOSB 填滿棋盤
    ret
ClearBoard ENDP


; ============ 畫出棋盤 ============
DrawBoard PROC
    mov edx, OFFSET msgTitle      ; 顯示標題文字
    call WriteString              ; ==== Tic-Tac-Toe ====
    call Crlf
    call Crlf                     ; 空兩行

    mov edx, OFFSET COL_LABELS    ; 顯示欄位標籤： "  1 2 3"
    call WriteString
    call Crlf

    mov esi, 0                    ; board 陣列索引（0 ~ 8）
    mov ecx, 0                    ; row index（0 ~ 2）

rowLoop:
    mov al, cl
    add al, '1'               ; 將 0 ~ 2 轉為 1 ~ 3
    call WriteChar            ; 印出列編號（1~3）

    mov edx, OFFSET SPACE
    call WriteString          ; 印一個空白分隔

    mov edi, 0                ; column index（0 ~ 2）
colLoop:
    movzx eax, board[esi]     ; 取出第 esi 格的內容
    cmp al, CHAR_O            ; 是 O 嗎？
    je drawRedO               ; 用紅色印 O

    cmp al, CHAR_X            ; 是 X 嗎？
    je drawBlueX              ; 用藍色印 X

    jmp drawDefault           ; 否則用白色，印 '-'

; 紅色 O
drawRedO:
    mov eax, RED
    call SetTextColor
    mov al, CHAR_O
    call WriteChar
    jmp drawDone

; 藍色 X
drawBlueX:
    mov eax, BLUE
    call SetTextColor
    mov al, CHAR_X
    call WriteChar
    jmp drawDone

; 白色，印 '-'
drawDefault:
    mov eax, WHITE
    call SetTextColor
    mov al, CHAR_EMPTY
    call WriteChar

; 畫完一格後處理換色與間格
drawDone:
    mov eax, WHITE
    call SetTextColor
    mov edx, OFFSET SPACE
    call WriteString          ; 格子之間加空白

    inc esi                   ; 下一個 board[] 索引
    inc edi                   ; 欄位指標 +1
    cmp edi, BOARD_W
    jl colLoop                ; 若還沒畫完一列就繼續

    call Crlf                 ; 畫完一列換行
    inc ecx                   ; row index +1
    cmp ecx, BOARD_W
    jl rowLoop                ; 總共畫 3 列

    call Crlf
    ret
DrawBoard ENDP


; ============ 勝利條件檢查（8條線） ============
checkWin PROC
    ; 取得當前玩家的符號
    movzx edx, player       ; 將 player 擴展為 32-bit → edx
    mov   bl, CHAR_O        ; 預設使用 'O'
    cmp   edx, 1
    je    setDone           ; 若是玩家 1，保留 'O'
    mov   bl, CHAR_X        ; 否則換成 'X'

; |
setDone:
    movzx eax,board[0]
    cmp   al,bl
    jne   r2
    cmp   bl,board[1]
    jne   r2
    cmp   bl,board[2]
    jne   r2
    mov   eax,1
    ret

; |
r2:
    movzx eax,board[3]
    cmp   al,bl
    jne   r3
    cmp   bl,board[4]
    jne   r3
    cmp   bl,board[5]
    jne   r3
    mov   eax,1
    ret

; |
r3:
    movzx eax,board[6]
    cmp   al,bl
    jne   c1
    cmp   bl,board[7]
    jne   c1
    cmp   bl,board[8]
    jne   c1
    mov   eax,1
    ret

; ---
c1:
    movzx eax,board[0]
    cmp   al,bl
    jne   c2
    cmp   bl,board[3]
    jne   c2
    cmp   bl,board[6]
    jne   c2
    mov   eax,1
    ret

; ---
c2:
    movzx eax,board[1]
    cmp   al,bl
    jne   c3
    cmp   bl,board[4]
    jne   c3
    cmp   bl,board[7]
    jne   c3
    mov   eax,1
    ret

; ---
c3:
    movzx eax,board[2]
    cmp   al,bl
    jne   d1
    cmp   bl,board[5]
    jne   d1
    cmp   bl,board[8]
    jne   d1
    mov   eax,1
    ret

; \
d1:
    cmp bl,board[0]
    jne d2
    cmp bl,board[4]
    jne d2
    cmp bl,board[8]
    jne d2
    mov eax,1
    ret

; /
d2:
    cmp bl,board[2]
    jne noWin
    cmp bl,board[4]
    jne noWin
    cmp bl,board[6]
    jne noWin
    mov eax,1
    ret
noWin:
    xor eax,eax
    ret
checkWin ENDP

procedure_3 ENDP

; === 副程式四：撥放音樂 ===
procedure_4 PROC
    call Clrscr

    ; 顯示選單
    mov edx, OFFSET song_welcomeMsg
    call WriteString
    call Crlf
    call Crlf

    mov edx, OFFSET song_menuMsg1
    call WriteString
    call Crlf

    mov edx, OFFSET song_menu1
    call WriteString
    call Crlf

    mov edx, OFFSET song_menu2
    call WriteString
    call Crlf

    mov edx, OFFSET song_menu3
    call WriteString
    call Crlf

    mov edx, OFFSET song_menu4
    call WriteString
    call Crlf

    mov edx, OFFSET song_menu5
    call WriteString
    call Crlf

play:
    mov edx, OFFSET song_inputPrompt
    call WriteString

    call ReadChar
    mov song_userChoice, al
    call Crlf


    ; 播放對應歌曲
    mov al, song_userChoice
    cmp al, '1'
    je play_song1
    cmp al, '2'
    je play_song2
    cmp al, '3'
    je play_song3
    cmp al, '4'
    je play_song4
    cmp al, '5'
    je play_song5

    ; 如果輸入Q/q，離開
    cmp al, 'q'
    je exitProgram
    cmp al, 'Q'
    je exitProgram


    ; 錯誤輸入
    mov edx, OFFSET song_invalidMsg
    call WriteString
    call Crlf
    call Crlf
    jmp play

; =========================
play_song1:
    mov edx, OFFSET song_playMsg
    call WriteString
    call Crlf

    mov esi, 0
    mov ecx, LENGTHOF song1Freq
play_loop1:
    mov eax, song1Freq[esi*4]
    push ecx
    push song1Dur[esi*4]
    push eax
    call Beep
    invoke Sleep, 1
    inc esi
    pop ecx
    loop play_loop1
    jmp done

play_song2:
    mov edx, OFFSET song_playMsg
    call WriteString
    call Crlf

    mov esi, 0
    mov ecx, LENGTHOF song2Freq
play_loop2:
    mov eax, song2Freq[esi*4]
    push ecx
    push song2Dur[esi*4]
    push eax
    call Beep
    invoke Sleep, 100
    inc esi
    pop ecx
    loop play_loop2
    jmp done

play_song3:
    mov edx, OFFSET song_playMsg
    call WriteString
    call Crlf

    mov esi, 0
    mov ecx, LENGTHOF song3Freq
play_loop3:
    mov eax, song3Freq[esi*4]
    push ecx
    push song3Dur[esi*4]
    push eax
    call Beep
    invoke Sleep, 100
    inc esi
    pop ecx
    loop play_loop3
    jmp done

play_song4:
    mov edx, OFFSET song_playMsg
    call WriteString
    call Crlf

    mov esi, 0
    mov ecx, LENGTHOF song4Freq
play_loop4:
    mov eax, song4Freq[esi*4]
    push ecx
    push song4Dur[esi*4]
    push eax
    call Beep
    invoke Sleep, 100
    inc esi
    pop ecx
    loop play_loop4
    jmp done

play_song5:
    mov edx, OFFSET song_playMsg
    call WriteString
    call Crlf

    mov esi, 0
    mov ecx, LENGTHOF song5Freq
play_loop5:
    mov eax, song5Freq[esi*4]
    push ecx
    push song5Dur[esi*4]
    push eax
    call Beep
    invoke Sleep, 100
    inc esi
    pop ecx
    loop play_loop5
    jmp done

done:
    mov edx, OFFSET song_doneMsg
    call WriteString
    call Crlf

    mov edx, OFFSET song_returnMsg
    call WriteString
    call Crlf
    call ReadChar
    mov song_userChoice, al
    call Crlf

    cmp song_userChoice, 'Y'
    je play
    cmp song_userChoice, 'y'
    je play
    mov edx, OFFSET song_goodbyeMsg
    call WriteString
    call Crlf

exitProgram:
    ret
procedure_4 ENDP


; === 副程式五：打字孵寵物蛋 ===
procedure_5 PROC

    call Clrscr
    mov edx, OFFSET poem_tipStart
    call WriteString
    call Crlf

    handleNow:

    ; 指定到下一個句子的程式， if 現在是line1，跳到line2...
        cmp poem_line_count, 0
        je go_line1

        cmp poem_line_count, 1
        je go_line2

        cmp poem_line_count, 2
        je go_line3

        cmp poem_line_count, 3
        je go_line4

        cmp poem_line_count, 4
        je go_line5

        cmp poem_line_count, 5
        je go_line6

        cmp poem_line_count, 6
        je go_line7

        cmp poem_line_count, 7
        je go_line8

        cmp poem_line_count, 8
        je go_line9

        cmp poem_line_count, 9
        je go_line10

        cmp poem_line_count, 10
        je go_line11

        cmp poem_line_count, 11
        je go_line12

        cmp poem_line_count, 12
        je go_line13

        cmp poem_line_count, 13
        je go_line14
        
        ; 最後一句結束打完的話，重置整首詩
        mov poem_line_count, 0
        je go_line1


    ; 把句子開頭放到 esi 內
    go_line1:
        mov esi, OFFSET poem_line1
        inc poem_line_count
        jmp startTyping

    go_line2:
        mov esi, OFFSET poem_line2
        inc poem_line_count
        jmp startTyping

    go_line3:
        mov esi, OFFSET poem_line3
        inc poem_line_count
        jmp startTyping

    go_line4:
        mov esi, OFFSET poem_line4
        inc poem_line_count
        jmp startTyping

    go_line5:
        mov esi, OFFSET poem_line5
        inc poem_line_count
        jmp startTyping

    go_line6:
        mov esi, OFFSET poem_line6
        inc poem_line_count
        jmp startTyping

    go_line7:
        mov esi, OFFSET poem_line7
        inc poem_line_count
        jmp startTyping

    go_line8:
        mov esi, OFFSET poem_line8
        inc poem_line_count
        jmp startTyping

    go_line9:
        mov esi, OFFSET poem_line9
        inc poem_line_count
        jmp startTyping

    go_line10:
        mov esi, OFFSET poem_line10
        inc poem_line_count
        jmp startTyping

    go_line11:
        mov esi, OFFSET poem_line11
        inc poem_line_count
        jmp startTyping

    go_line12:
        mov esi, OFFSET poem_line12
        inc poem_line_count
        jmp startTyping

    go_line13:
        mov esi, OFFSET poem_line13
        inc poem_line_count
        jmp startTyping

    go_line14:
        mov esi, OFFSET poem_line14
        inc poem_line_count
        jmp startTyping

        
        startTyping:

        mov poem_start_ptr, esi       ; 當前句子開頭
        mov poem_now_ptr, esi         ; 一開始該輸入的字元也是開頭
        
        poem_in_line:
            call Clrscr

            ; 白色區段
            call TypedWord_White

            ; 根據是否錯誤顯示紅/綠
            mov al, poem_is_wrong
            cmp al, 1
            je show_red

            ; 顯示綠
            call TypedWord_Green
            jmp show_gray

            ; 顯示紅
            show_red:
                call TypedWord_Red

            show_gray:
                call TypedWord_Gray
                call Crlf

            ; 顯示分數與提示
            mov edx, OFFSET poem_countMsg
            call WriteString
            mov eax, poem_correct_count
            call WriteInt
            call Crlf

            ; 顯示寵物型態
                mov eax, poem_correct_count
                cmp eax, 598
                jae stage4
                cmp eax, 300
                jae stage3
                cmp eax, 150
                jae stage2
                cmp eax, 80
                jmp stage1

            stage1:
                call Crlf
                mov edx, OFFSET pet_stage1
                call WriteString
                call Crlf

                jmp pet_end_print

            stage2:
                call Crlf
                mov edx, OFFSET pet_stage2
                call WriteString
                call Crlf

                jmp pet_end_print

            stage3:
                call Crlf
                mov edx, OFFSET pet_stage3
                call WriteString
                call Crlf

                jmp pet_end_print

            stage4:
                call Crlf
                mov edx, OFFSET pet_stage4
                call WriteString
                call Crlf
                


            pet_end_print:

            ; 檢查是否換詩
            mov esi, poem_now_ptr
            cmp byte ptr [esi], 0
            je handleNow

            ; 偵測輸入
            call ReadChar

            ; debug
            movzx eax, al

            ; 檢查是否離開
            cmp al, 'q'
            je exitTyping
            cmp al, 'Q'
            je exitTyping

            ; 檢查是否正確
            cmp al, [esi]
            je correct_word
            jmp wrong_word

exitTyping:
    mov al, COLOR_WHITE
    call SetTextColor
    ret


correct_word:
    mov poem_is_wrong, 0     ; 清除錯誤狀態

    mov esi, poem_now_ptr
    inc esi
    mov poem_now_ptr, esi

    inc poem_correct_count
    jmp poem_in_line

wrong_word:
    mov poem_is_wrong, 1     ; 記錄錯誤狀態
    jmp poem_in_line

procedure_5 ENDP


TypedWord_White PROC
    mov esi, poem_start_ptr
; 白色字
white_loop:
    cmp esi, poem_now_ptr
    jge end_white

    ; 改為白色
    mov al, COLOR_WHITE
    call SetTextColor

    ; 放字元並印出
    mov al, [esi]
    mov poem_oneChar, al
    mov poem_oneChar+1, 0

    mov edx, OFFSET poem_oneChar
    call WriteString

    inc esi
    jmp white_loop

end_white:
    mov al, COLOR_WHITE
    call SetTextColor
    ret
TypedWord_White ENDP


TypedWord_Gray PROC
    mov esi, poem_now_ptr
inc esi                      ; 從當前的下一個字元開始印
; 灰色字
gray_loop:
    mov al, [esi]
    cmp al, 0
    je end_gray

    ; 設定灰色
    mov al, COLOR_GRAY
    call SetTextColor

    ; 放字元並印出
    mov al, [esi]
    mov poem_oneChar, al
    mov poem_oneChar+1, 0

    mov edx, OFFSET poem_oneChar
    call WriteString

    inc esi
    jmp gray_loop

end_gray:
    mov al, COLOR_WHITE
    call SetTextColor
    ret
TypedWord_Gray ENDP

TypedWord_Red PROC

    ; 紅色字
    mov al, COLOR_RED
    call SetTextColor
    mov esi, poem_now_ptr

    ; 放字元並印出
    mov al, [esi]
    mov poem_oneChar, al
    mov poem_oneChar+1, 0

    mov edx, OFFSET poem_oneChar
    call WriteString
    
    ; 設回白色
    mov al, COLOR_WHITE
    call SetTextColor
    ret
TypedWord_Red ENDP

TypedWord_Green PROC
    
    ; 綠色字
    mov al, COLOR_GREEN
    call SetTextColor
    mov esi, poem_now_ptr

    ; 放字元並印出
    mov al, [esi]
    mov poem_oneChar, al
    mov poem_oneChar+1, 0

    mov edx, OFFSET poem_oneChar
    call WriteString

    ; 設回白色
    mov al, COLOR_WHITE
    call SetTextColor
    ret
TypedWord_Green ENDP

; ==== 零碎副程式 ====

; --- 結束整個程式的小功能(一定要放在最後!) ---
endProgram:
    call Clrscr
    mov edx, OFFSET byeMsg
    call WriteString
    call Crlf
    INVOKE ExitProcess, 0

main ENDP
END main