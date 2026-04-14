option casemap:none
INCLUDE Irvine32.inc

.386
.stack 4096
ExitProcess PROTO,dwExitCode:DWORD

BOARD_W        EQU 3              ; 棋盤寬度 = 3
BOARD_SIZE     EQU 9              ; 棋盤大小 = 3x3 = 9 格
CHAR_EMPTY     EQU '-'            ; 空格標記
CHAR_O         EQU 'O'            ; 玩家 O 使用的符號
CHAR_X         EQU 'X'            ; 玩家 X 使用的符號

.data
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

.code
; ============ 主流程 main ============
main PROC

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
    invoke ExitProcess,0
main ENDP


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

END main