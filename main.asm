//////////////////////////////////////////////////////////////////////////////
// Laboratory AVR Microcontrollers - Task: Copy Odd Bytes ROM -> RAM
// Target: ATmega2560 | Quartz: 4MHz
// Author: £ukasz Wolf
//////////////////////////////////////////////////////////////////////////////
.nolist 
.include "m2560def.inc"
.list

.equ xlength = 100          ; Define RAM buffer size (100 bytes)

.DSEG 
.ORG 0x200
TAB_RAM: .BYTE xlength      ; Reserve 100 bytes in SRAM starting at 0x0200

.CSEG  
.org 0x0000 
jmp RESET                   ; Reset Vector

.org 0x0100                 ; Offset code to avoid interrupt vector table
RESET:
    cli                     ; Disable global interrupts during initialization

    ; Stack Pointer Initialization
    ldi r16, HIGH(RAMEND)   ; Load high byte of RAM end address
    out SPH, r16
    ldi r16, LOW(RAMEND)    ; Load low byte of RAM end address
    out SPL, r16

    ; I/O Port Configuration
    clr r16
    out DDRA, r16           ; Configure Port A as input (buttons)
    ser r16
    out DDRC, r16           ; Configure Port C as output (LEDs)
    out DDRB, r16           ; Configure Port B as output (Status LED)

    ; Initial Port State
    clr r16
    out PORTC, r16          ; Turn off all LEDs on Port C
    out PORTB, r16          ; Turn off all LEDs on Port B

;//////////////////////////////////////////////////////////////////////////////
; 2. Wait for Button Press
;//////////////////////////////////////////////////////////////////////////////
WAIT_FOR_BUTTON:
    in r16, PINA            ; Read input state from Port A
    tst r16                 ; Check if any bit is high (button pressed)
    breq WAIT_FOR_BUTTON    ; Loop while Port A is zero (no button pressed)

;//////////////////////////////////////////////////////////////////////////////
; 3. Index Register Setup & Empty Table Check
;//////////////////////////////////////////////////////////////////////////////
    ldi XL, low(TAB_RAM)    ; Load start address of RAM buffer into X
    ldi XH, high(TAB_RAM)
    ldi r21, xlength        ; Initialize loop counter for 100 iterations

RESET_Z_POINTER:
    ldi ZL, low(TAB_ROM << 1)  ; Point Z to ROM table (byte addressing)
    ldi ZH, high(TAB_ROM << 1)

    ; Guard Logic: Check if table starts with 0x00, 0x00
    lpm r16, Z              ; Load first byte (even address)
    adiw ZL, 1
    lpm r17, Z              ; Load second byte (odd address)
    sbiw ZL, 1              ; Restore Z to start of word

    or r17, r16             ; Logical OR to check if both bytes are zero
    breq FINISH_PROGRAM     ; If 0x00, 0x00 detected, exit immediately

;//////////////////////////////////////////////////////////////////////////////
; 4. Main Copy Loop
;//////////////////////////////////////////////////////////////////////////////
COPY_LOOP:
    adiw ZL, 1              ; Move Z to the odd address (1, 3, 5...)
    lpm r16, Z              ; Fetch odd byte from Flash
    
    ; End-of-Table Detection (Looping Mechanism)
    tst r16                 ; Check if current odd byte is 0x00
    brne CONTINUE_COPY      ; If not zero, proceed to copy

    sbiw ZL, 1              ; If zero, check the preceding even byte
    lpm r17, Z              
    tst r17                 
    breq RESET_Z_POINTER    ; If both are zero, reset Z to start of ROM
    adiw ZL, 1              ; If not a marker, return to odd address

CONTINUE_COPY:
    st X+, r16              ; Store fetched byte to RAM and increment X
    out PORTC, r16          ; Display the current byte on Port C LEDs
    
    rcall Delay500ms        ; Execute 500ms delay (approx. 2M cycles)

    adiw ZL, 1              ; Prepare Z for the even byte of the next word
    
    dec r21                 ; Decrement SRAM buffer counter
    brne COPY_LOOP          ; Continue until 100 bytes are written

;//////////////////////////////////////////////////////////////////////////////
; 5. Program Termination
;//////////////////////////////////////////////////////////////////////////////
FINISH_PROGRAM:
    sbi PORTB, 6            ; Set Port B bit 6 high (Status LED on)

End_Loop:
    rjmp End_Loop           ; Infinite loop to end execution

; Subroutine: Delay ~500ms for 4MHz Clock
Delay500ms:
    push r18
    push r19
    push r20
    ldi  r18, 21            ; Outer loop
D1: ldi  r19, 150           ; Middle loop
D2: ldi  r20, 210           ; Inner loop
D3: dec  r20
    brne D3
    dec  r19
    brne D2
    dec  r18
    brne D1
    pop  r20
    pop  r19
    pop  r18
    ret

; Source Data in ROM (Flash) 
TAB_ROM: 
    .db 0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x1F
    .db 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19, 0x1A, 0x1B, 0x1C, 0x1D, 0x1F, 0x1F
    .db 0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x29, 0x2A, 0x2B, 0x2C, 0x2D, 0x2E, 0x2F
    .db 0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3A, 0x3B, 0x3C, 0x3D, 0x3E, 0x3F
    .db 0x40, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, 0x4B, 0x4C, 0x4D, 0x4E, 0x4F
    .db 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5A, 0x5B, 0x5C, 0x5D, 0x5E, 0x5F
    .db 0x60, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6A, 0x6B, 0x6C, 0x6D, 0x6E, 0x6F
    .db 0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7A, 0x7B, 0x7C, 0x7D, 0x7E, 0x7F
    .db 0x80, 0x81, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x8A, 0x8B, 0x8C, 0x8D, 0x8E, 0x8F
    .db 0x90, 0x91, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9A, 0x9B, 0x9C, 0x9D, 0x9E, 0x9F
    .db 0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaA, 0xaB, 0xaC, 0xaD, 0xAE, 0xAF
    .db 0xB0, 0xB1, 0xB2, 0xB3, 0xB4, 0xB5, 0xB6, 0xB7, 0xB8, 0xB9, 0xBA, 0xBB, 0xBC, 0xBD, 0xBE, 0xBF
    .db 0xC0, 0xC1, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6, 0xC7, 0xC8, 0xC9, 0xCA, 0xCB, 0xCC, 0xCD, 0xCE, 0xCF
    .db 0xE0, 0xE1, 0xE2, 0xE3, 0xE4, 0xE5, 0xE6, 0xE7, 0xE8, 0xE9, 0xEA, 0xEB, 0xEC, 0xED, 0xEE, 0xEF
    .db 0xFF, 0xFE, 0xFD, 0xFC, 0xFB, 0xFA, 0xF9, 0xF8, 0xF7, 0xF6, 0xF5, 0xF4, 0xF3, 0xF2, 0xF1, 0xF0  
    .db 0x00, 0x00          ; End of table marker