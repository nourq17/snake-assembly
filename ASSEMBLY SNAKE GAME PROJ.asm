.MODEL SMALL
.STACK 100h

.DATA
    ;borders aka asciii
    b_tl    DB 0DAh ; top leftcorner 
    b_tr    DB 0BFh ; top right 
    b_bl    DB 0C0h ; bottom left 
    b_br    DB 0D9h ; bottomright 
    b_v     DB 0B3h ; vertical line 
    b_h     DB 0C4h ; horizontal line 

    ; DRAWING CHARS aka icons
    head    DB '@'
    body    DB 'O'
    fruit   DB '*'
    blank   DB ' '

    ; SNAKE DATA 
    ; we store the row and column of every snake part in these arrays
    ; snakeRow[0] is the head y coordinate snakeCol[0] is the head x.
    s_y      DB 12, 12, 12, 12, 100 DUP(?) 
    s_x      DB 40, 39, 38, 37, 100 DUP(?) 
    slen     DB 4
    s_dir    DB 1    ; 0=Up, 1=Right, 2=Down, 3=Left
    f_x      DB ?
    f_y      DB ?
    score    DW 0
    
    ; TEXT STRINGS 
msg_s  DB 'SCORE: $'
msg_g  DB 'GAMEOVER!$'
msg_f  DB 'FINAL SCORE: $'
msg_r  DB 'PRESS R TO RESTART OR ESC TO EXIT$'

.CODE
START:
    ; initializing  data segment to allow access to  vars
MOV AX, @DATA
mov DS, AX

setup_game:
    ; set video mode
MOV AH, 00h
MOV AL, 03h
INT 10h

CALL make_box
CALL spawn_food

; main game loop
game_L:
    ; KEYBOARD CHECK
MOV AH, 01h
INT 16h
JZ do_move ; no key? it's ok just keep moving in current direction

    ; READ KEY
MOV AH, 00h
INT 16h

    ; chracters users will input for left and right left is a/A right is s/S
CMP AL, 'a'
JE turn_L
CMP AL, 'A'
JE turn_L
CMP AL, 's'
JE turn_R
CMP AL, 'S'
JE turn_R
    
CMP AL, 27      
jne do_move
jmp end_prog
             
             

             
turn_L:   ; turning left = counter clockwise
; i subtract 1 and handle wraparound  

DEC s_dir ; counter clockwise: right(1)->up(0)->left(3)   90 degreer angle
CMP s_dir, 255 
JNE do_move
MOV s_dir, 3
JMP do_move
         

         
         
turn_R:  ; turning right = clockwise
; add 1 and reset if it goes out of range

INC s_dir ;cClockwise: up(0)->right(1)->down(2)->left(3)
CMP s_dir, 4   
JNE do_move
MOV s_dir, 0
         
         
         
         
         
do_move:
    ; ERASE TAIL
    ; b4 moving erase the last segment of the snake from the screen. 
   

XOR CH, CH
MOV CL, slen
MOV SI, CX
DEC SI          
MOV DL, s_x[SI]
MOV DH, s_y[SI]
CALL move_cursor
MOV AL, blank
MOV AH, 0Eh     
INT 10h

    ; SHIFT ARRAY movement logic
    ; how is it moving ? whats the logic behind the movement process?: 
    ;every body part takes the position of the part in front of it

    ;  start from the back and work toward the head [0]
    
MOV CL, slen  ; slen-1 because the head is updated separately
; body only follows the previous part

DEC CL
MOV SI, CX
update_body:
MOV AL, s_x[SI-1]
MOV s_x[SI], AL
MOV AL, s_y[SI-1]
MOV s_y[SI], AL
DEC SI
JNZ update_body  

; i move the snake starting from the tail
; if i start from the head i will overwrite values i still need
; so every segment just copies the one before it


    ; UPDATE HEAD POSITION  
    
    ; direction is stored as a number to keep comparisons simple
; instead of checking keys every time movement depends only on s_dir

CMP s_dir, 0 ;uop
JE  up_move
CMP s_dir, 1 ; riggt
JE  right_move
CMP s_dir, 2 ; down
JE  down_move
CMP s_dir, 3 ; left
JE  left_move
JMP hit_check

up_move:    DEC BYTE PTR s_y[0] 
            JMP hit_check
right_move: INC BYTE PTR s_x[0] 
            JMP hit_check
down_move:  INC BYTE PTR s_y[0] 
            JMP hit_check
left_move:  DEC BYTE PTR s_x[0]

hit_check:
   
   
   
   
    ; WALL COLLISIONS
    
    CMP BYTE PTR s_x[0], 0
JE is_dead
CMP BYTE PTR s_x[0], 79
JE is_dead
CMP BYTE PTR s_y[0], 0
JE is_dead
CMP BYTE PTR s_y[0], 24
JE is_dead

   
   
   
    ; SELF COLLISION
MOV CL, slen
DEC CL
MOV SI, 1
body_loop:
MOV AL, s_x[0]
CMP AL, s_x[SI]
JNE next_p
MOV AL, s_y[0]
CMP AL, s_y[SI]
JE  is_dead   
    
next_p:
INC SI
LOOP body_loop
   
   
   
   
   
   
;FOOD COLLISION
MOV AL, s_x[0]
CMP AL, f_x
JNE render
MOV AL, s_y[0]
CMP AL, f_y
JNE render
INC score
INC slen
CALL spawn_food
         
         
         
         
         
         
render:
    ;RENDER SNAKE
MOV DL, s_x[0]
MOV DH, s_y[0]
CALL move_cursor
MOV AL, head
MOV AH, 0Eh
INT 10h
          
          
          
          
          
          
     ;draw the segment behind the head as 0  aka THE BODY
MOV DL, s_x[1]
MOV DH, s_y[1]
CALL move_cursor
MOV AL, body
MOV AH, 0Eh
INT 10h
CALL show_score

    ;delay
MOV AH, 86h
MOV CX, 0001h
MOV DX, 6000h 
INT 15h

JMP game_L

is_dead: JMP game_over
       
       
       
       
       
;procedures

make_box PROC
MOV DL, 0
MOV DH, 0
CALL move_cursor
MOV AL, b_tl
MOV AH, 0Eh
INT 10h
MOV CX, 78
top_line: MOV AL, b_h
INT 10h
LOOP top_line
MOV AL, b_tr
INT 10h
MOV CX, 23
MOV DH, 1
sides: MOV DL, 0
CALL move_cursor
MOV AL, b_v
MOV AH, 0Eh
INT 10h
MOV DL, 79
CALL move_cursor
MOV AL, b_v
MOV AH, 0Eh
INT 10h
INC DH
LOOP sides
MOV DL, 0
MOV DH, 24
CALL move_cursor
MOV AL, b_bl
MOV AH, 0Eh
INT 10h
MOV CX, 78
bot_line: MOV AL, b_h
INT 10h
LOOP bot_line
MOV AL, b_br
INT 10h
RET
make_box ENDP

spawn_food PROC
  
  
  
  
    ; random x
 MOV AH, 00h
INT 1Ah 
MOV AX, DX     
XOR DX, DX     
MOV BX, 77     
DIV BX       ; division keeps the value inside the box limits
  
INC DL         
MOV f_x, DL

   
   
    ; random y
MOV AH, 00h
INT 1Ah
MOV AX, DX
XOR DX, DX
MOV BX, 22     
DIV BX
INC DL
MOV f_y, DL

MOV DL, f_x
MOV DH, f_y
CALL move_cursor
MOV AL, fruit
MOV AH, 0Eh
INT 10h
RET
spawn_food ENDP

move_cursor PROC
MOV AH, 02h
MOV BH, 00h
INT 10h
RET
move_cursor ENDP

show_score PROC
MOV DL, 1
MOV DH, 0
CALL move_cursor
MOV DX, OFFSET msg_s
MOV AH, 09h     
INT 21h
MOV AX, score
CALL print_num
RET
show_score ENDP
      
      
      
      
      
print_num PROC
    ; logic: 25/10 = 2(quotiet)goes into al & 5 (remainder) goes into ah
MOV BL, 10
DIV BL          
MOV DX, AX      
ADD DL, 48      
MOV AH, 02h     
INT 21h
MOV DL, DH
ADD DL, 48
MOV AH, 02h
INT 21h
RET
print_num ENDP
     
     
     
     
game_over:
MOV AH, 00h
MOV AL, 03h
INT 10h
    
MOV DL, 35
MOV DH, 10
CALL move_cursor
MOV DX, OFFSET msg_g
MOV AH, 09h
INT 21h
    
MOV DL, 32
MOV DH, 12
CALL move_cursor
MOV DX, OFFSET msg_f
MOV AH, 09h
INT 21h
 MOV AX, score
CALL print_num
    
 MOV DL, 22
 MOV DH, 15
CALL move_cursor
MOV DX, OFFSET msg_r
MOV AH, 09h
INT 21h
        
        
        
wait_restart:
 MOV AH, 00h
INT 16h
CMP AL, 'r'
JE reset
CMP AL, 'R'
JE reset
CMP AL, 27
JE end_prog
JMP wait_restart
       
       
       
       
       
reset:     
    ;refreshing the vars to their og state
MOV score, 0
MOV slen, 4
MOV s_dir, 1
MOV s_y[0], 12
MOV s_y[1], 12
MOV s_y[2], 12
MOV s_y[3], 12
 MOV s_x[0], 40
MOV s_x[1], 39
MOV s_x[2], 38
MOV s_x[3], 37
JMP setup_game

end_prog:
MOV AH, 4Ch
INT 21h

END START                   







; INTERRUPTS I USED:


  ;Video interrupts(INT 10h) 

; INT 10h / AH=00h:sets the video mode to 03h (80x25 text)AND CLEARS SCREEN

;INT 10h / AH=02h:moves the cursor to a specific row DH and column DL to draw exactly where i want

;INT 10h / AH=0Eh:prints a single character [like the snake head or food) to the screen 
;   



   ;keyboard interrupts (INT 16h)  

;INT 16h / AH=01h:checks if a key is waiting in the buffer--> lets the game keep running even ifnothing is pressed/being pressed

;INT 16h / AH=00h:reads the specific key you pressed s and a (left and right) so  snake can change direction
                                                                                                             
                                                                                                             
                                                                                                             
   ;system & timing interrupts (INT 15h & 1Ah)    

;INT 15h / AH=86h:creates a tiny pause/delay in the code so the snake moves at a playable speed instead of teleporting

;INT 1Ah / AH=00h:generates random by reading system clock                                                                                                          
                                                           
                                                           
                                                           
   
  ;dos service interrupts(INT 21h)   
  
;INT 21h / AH=09h:prints a whole string of text to the screenand stops whenever it hits a $ 

;INT 21h / AH=02h:prints a single character to the screen used it in print_num to show my score

;INT 21h / AH=4Ch:shuts down the program and goes  back to the os 
                                                          


