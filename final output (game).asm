.model large
.data

exit db 0
player_pos dw 3918d                         ;position of player

arrow_pos dw 160d                             ;position of arrow
arrow_status db 0d                          ;0 = arrow ready to go else not 
arrow_limit dw  22d     ;150d

loon_pos dw 1922d       ;3990d
loon_status db 0d
bird_wing_state db 0d                       ;0 = wings down (v), 1 = wings up (^)
         
                                            ;direction of player 
                                            ;left=4, right=6
direction db 0d

state_buf db '00:0:0:0:0:0:00:00$'          ;score veriable
hit_num db 0d
hits dw 0d
miss dw 0d  

game_over_str dw '  ',0ah,0dh
dw '                             |               |',0ah,0dh
dw '                             |---------------|',0ah,0dh
dw '                             | ^   Score   ^ |',0ah,0dh
dw '                             |_______________|',0ah,0dh
dw ' ',0ah,0dh 
dw ' ',0ah,0dh
dw ' ',0ah,0dh
dw ' ',0ah,0dh
dw ' ',0ah,0dh
dw ' ',0ah,0dh
dw '                                Game Over',0ah,0dh
dw '                        Press Enter to start again$',0ah,0dh 


game_start_str dw '  ',0ah,0dh

dw ' ',0ah,0dh
dw ' ',0ah,0dh
dw ' ',0ah,0dh
dw '                ====================================================',0ah,0dh
dw '               ||                                                  ||',0ah,0dh                                        
dw '               ||       *    Bird Shooting Game         *          ||',0ah,0dh
dw '               ||                                                  ||',0ah,0dh
dw '               ||--------------------------------------------------||',0ah,0dh
dw '               ||                                                  ||',0ah,0dh
dw '               ||                                                  ||',0ah,0dh
dw '               ||                                                  ||',0ah,0dh          
dw '               ||     Use left and right key to move slingshot     ||',0ah,0dh
dw '               ||          and space button to shoot               ||',0ah,0dh
dw '               ||                                                  ||',0ah,0dh
dw '               ||            Press Enter to start                  ||',0ah,0dh 
dw '               ||                                                  ||',0ah,0dh
dw '               ||                                                  ||',0ah,0dh
dw '                ====================================================',0ah,0dh
dw '$',0ah,0dh




.code
main proc
mov ax,@data
mov ds,ax

mov ax, 0B800h
mov es,ax 



jmp game_menu                              ;display main menu

                                                                   
main_loop:                                 ;update logic and display everything
                                           ;check any key is pressed
    mov ah,1h
    int 16h                                ;go if pressed
    jnz key_pressed
    jmp inside_loop                        ;or just continue
    
    inside_loop:                           ;checking every thing
        
        cmp miss,9                         ;if bird miss 9 times.go to game over section
        jge game_over
        
        mov dx,arrow_pos                   ;checking collitions
        cmp dx, loon_pos
        je hit
        
        cmp direction,4d                   ;update player position
        je player_left
        cmp direction,6d                   ;left or right based on direction veriable
        je player_right
        
        mov dx,arrow_limit                 ;hide arrow 
        cmp arrow_pos, dx
        jle hide_arrow
        
        cmp loon_pos, 2076d                   ;check missed bird
        jge miss_loon
        jmp render_loon 
    
        hit:                               ;play sound if hit
             mov cl, ' '                    ; erase bird
    mov ch, 1111b
    mov bx, loon_pos
    mov es:[bx], cx

    mov cl, ' '                    ; erase arrow
    mov ch, 1111b
    mov bx, arrow_pos
    mov es:[bx], cx

    mov arrow_status, 0d           ; reset arrow so can shoot again

    mov ah,2
    mov dx, 7d
    int 21h 
    
    inc hits                       ;update score
    
    lea bx,state_buf               ;display score
    call show_score 
    lea dx,state_buf
    mov ah,09h
    int 21h
    
    mov ah,2                       ;new line
    mov dl, 0dh
    int 21h    
    
    jmp fire_loon                      ;new bird pops up
    
        render_loon:                       ;draw bird
            mov cl, ' '                    ;hide old bird
            mov ch, 1111b
        
            mov bx,loon_pos 
            mov es:[bx], cx
                
            add loon_pos,4d              ;and draw new one in new position
            
            ;toggle bird wing state
            cmp bird_wing_state, 0d
            je bird_wings_up
            
            ;wings down - draw 'v'
            mov cl, 'v'
            mov bird_wing_state, 0d
            jmp bird_draw
            
            bird_wings_up:
            ;wings up - draw '^'
            mov cl, '^'
            mov bird_wing_state, 1d
            
            bird_draw:
            mov ch, 1101b
        
            mov bx,loon_pos 
            mov es:[bx], cx
            
            cmp arrow_status,1d            ;check any arrow to render
            je render_arrow
            jne inside_loop2 
        
        render_arrow:                      ;render arrow
        
            mov cl, ' '
            mov ch, 1111b
        
            mov bx,arrow_pos               ;hide old position
            mov es:[bx], cx
                
            sub arrow_pos,160d             ;draw new position
            mov cl, 24d
            mov ch, 1001b
        
            mov bx,arrow_pos 
            mov es:[bx], cx
        
        inside_loop2:
            
            mov cl, 30d                    ;draw player 
            mov ch, 1100b
            
            mov bx,player_pos 
            mov es:[bx], cx
            
                       
    cmp exit,0
    je main_loop                          ;end main loop
    jmp exit_game
 
jmp inside_loop2

;;====================================================================;;
;;                        PLAYER MOVEMENT SECTION                     ;;
;;====================================================================;;
    
player_left:                              ;hide player old position
    mov cl, ' '
    mov ch, 1111b
        
    mov bx,player_pos 
    mov es:[bx], cx
    
    sub player_pos, 2d                 ;set new postion of player (move left on screen)
    mov direction, 0    

    jmp inside_loop2                      ;it will draw in main loop
    
player_right:
    mov cl, ' '                           ;same as player left
    mov ch, 1111b                         ;hide old one and set new postion
                                          
    mov bx,player_pos 
    mov es:[bx], cx
    
    add player_pos,2d                  ;move right on screen
    mov direction, 0
    
    jmp inside_loop2

;;====================================================================;;
;;                        INPUT HANDLING SECTION                      ;;
;;====================================================================;;

key_pressed:                              ;input hanaling section
    mov ah,0
    int 16h

    cmp ah,4Bh                            ;go leftKey if left button is pressed
    je leftKey
    cmp ah, 4Dh
    je rightKey
    
    cmp ah,39h                            ;go spaceKey if space button is pressed
    je spaceKey
     
                                          ;if no key is pressed go to inside of loop
    jmp inside_loop

leftKey:                                  ;set player direction to left
    mov direction, 4d
    jmp inside_loop

rightKey:
    mov direction, 6d                     ;set player direction to right
    jmp inside_loop
    
spaceKey:                                 ;shoot a arrow
    cmp arrow_status,0
    je  fire_arrow
    jmp inside_loop

fire_arrow:                               ;set arrow postion in player position
    mov dx, player_pos                    ;so arrow fire from player postion
    mov arrow_pos, dx
    
    mov dx,player_pos                     ;when fire an arrow it also set limit
    mov arrow_limit, dx                   ;of arrow. where it should be hide
    mov arrow_limit, 320d
    
    mov arrow_status, 1d                  ;set arrow status.It prevents multiple 
    jmp inside_loop                       ;shooting 

;;====================================================================;;
;;                        BIRD MANAGEMENT SECTION                     ;;
;;====================================================================;;

miss_loon:
    add miss,1                            ;update score

    lea bx,state_buf                      ;display score
    call show_score 
    lea dx,state_buf
    mov ah,09h
    int 21h
                                          ;new line
    mov ah,2
    mov dl, 0dh
    int 21h
jmp fire_loon
    
fire_loon:  
    mov cl, ' '                           ; erase old bird
    mov ch, 1111b
    mov bx, loon_pos
    mov es:[bx], cx  
                              ;fire new bird
    mov loon_status, 1d
    mov loon_pos, 1922d
    mov bird_wing_state, 0d               ;reset to wings down
    jmp render_loon
    
hide_arrow:
    mov arrow_status, 0                   ;hide arrow
    
    mov cl, ' '
    mov ch, 1111b
    
    mov bx,arrow_pos 
    mov es:[bx], cx
    
    cmp loon_pos, 2076d 
    jge miss_loon
    jne render_loon 
    
    jmp inside_loop2

;;====================================================================;;
;;                        GAME STATE SECTION                          ;;
;;====================================================================;;

game_over:
    mov ah,09h
    mov dx, offset game_over_str
    int 21h
    
    mov cl, ' '                           ;hide last of screen bird
    mov ch, 1111b 
    mov bx,arrow_pos                      
    
    mov cl, ' '                           ;hide player
    mov ch, 1111b 
    mov bx,player_pos  
 
    
    ;reset value                          ;update veriable for start again
    mov miss, 0d
    mov hits,0d
    
    mov player_pos, 3918d
    mov arrow_pos, 0d
    mov arrow_status, 0d 
    mov arrow_limit, 320d

    mov loon_pos, 1922d
    mov loon_status, 0d
    mov bird_wing_state, 0d               ;reset bird wings
         
    mov direction, 0d
                                           ;wait for input
    input:
        mov ah,1
        int 21h
        cmp al,13d
        jne input
        call clear_screen
        jmp main_loop
    

game_menu:
                                           ;game menu screen
    mov ah,09h
    mov dh,0
    mov dx, offset game_start_str
    int 21h
                                           ;wait for input
    input2:
        mov ah,1
        int 21h
        cmp al,13d
        jne input2
        call clear_screen
        
        lea bx,state_buf                   ;display score
        call show_score 
        lea dx,state_buf
        mov ah,09h
        int 21h
    
        mov ah,2
        mov dl, 0dh
        int 21h
        
        jmp main_loop

exit_game:                                  ;end of our sweet game :)
mov exit,10d

main endp



;;====================================================================;;
;;                        UTILITY PROCEDURES                          ;;
;;====================================================================;;

;;--------------------------------------------------------------------;;
;;  show score in same postion on screen                              ;;
;;  using base pointer to get segment of veriable                     ;;
;;--------------------------------------------------------------------;;

show_score proc
    lea bx,state_buf
    
    mov dx, hits
    add dx,48d 
    
    mov [bx], 9d
    mov [bx+1], 9d
    mov [bx+2], 9d
    mov [bx+3], 9d
    mov [bx+4], 'H'
    mov [bx+5], 'i'                                        
    mov [bx+6], 't'
    mov [bx+7], 's'
    mov [bx+8], ':'
    mov [bx+9], dx
    
    mov dx, miss
    add dx,48d
    mov [bx+10], ' '
    mov [bx+11], 'M'
    mov [bx+12], 'i'
    mov [bx+13], 's'
    mov [bx+14], 's'
    mov [bx+15], ':'
    mov [bx+16], dx
ret    
show_score endp 


;;--------------------------------------------------------------------;;
;;  Clear the screen - set new text mode                              ;;
;;--------------------------------------------------------------------;;

clear_screen proc near
        mov ah,0
        mov al,3
        int 10h        
        ret
clear_screen endp

end main