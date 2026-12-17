/***************************************/
/*  Use MADS http://mads.atari8.info/  */
/*  Mode: DLI (char mode)              */
/***************************************/

	icl "ingame_logo_raw_v2.h"

	org $f0

fcnt	.ds 2
fadr	.ds 2
fhlp	.ds 2
cloc	.ds 1
regA	.ds 1
regX	.ds 1
regY	.ds 1

WIDTH	= 32
HEIGHT	= 30

; ---	BASIC switch OFF
	org $2000\ mva #$ff portb\ rts\ ini $2000

; ---	MAIN PROGRAM
	org $2000
ant	dta $44,a(scr)
	dta $04,$04,$04,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70
	dta $70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70,$70
	dta $41,a(ant)

scr	ins "ingame_logo_raw_v2.scr"

	.ds 26*40

	.ALIGN $0400
fnt	ins "ingame_logo_raw_v2.fnt"

	ift USESPRITES
	.ALIGN $0800
pmg	.ds $0300
	ift FADECHR = 0
	SPRITES
	els
	.ds $500
	eif
	eif

main
; ---	init PMG

	ift USESPRITES
	mva >pmg pmbase		;missiles and players data address
	mva #$03 pmcntl		;enable players and missiles
	eif

	ift CHANGES		;if label CHANGES defined
	jsr save_color		;then save all colors and set value 0 for all colors
	eif

	lda:cmp:req $14		;wait 1 frame

	sei			;stop IRQ interrupts
	mva #$00 nmien		;stop NMI interrupts
	sta dmactl
	mva #$fe portb		;switch off ROM to get 16k more ram

	mwa #NMI $fffa		;new NMI handler

	mva #$c0 nmien		;switch on NMI+DLI again

	ift CHANGES		;if label CHANGES defined

	jsr fade_in		;fade in colors

_lp	lda trig0		; FIRE #0
	beq stop

	lda trig1		; FIRE #1
	beq stop

	lda consol		; START
	and #1
	beq stop

	lda skctl
	and #$04
	bne _lp			;wait to press any key; here you can put any own routine

	jsr fade_out		;fade out colors

	els

null	jmp DLI.dli1		;CPU is busy here, so no more routines allowed

	eif


stop
	mva #$00 pmcntl		;PMG disabled
	tax
	sta:rne hposp0,x+

	mva #$ff portb		;ROM switch on
	mva #$40 nmien		;only NMI interrupts, DLI disabled
	cli			;IRQ enabled

	rts			;return to ... DOS

; ---	DLI PROGRAM

.local	DLI

	?old_dli = *

	ift !CHANGES

dli1	lda trig0		; FIRE #0
	beq stop

	lda trig1		; FIRE #1
	beq stop

	lda consol		; START
	and #1
	beq stop

	lda skctl
	and #$04
	beq stop

	lda vcount
	cmp #$02
	bne dli1

	:3 sta wsync

	sta wsync		;line=0
	sta wsync		;line=1
	sta wsync		;line=2
	sta wsync		;line=3
	sta wsync		;line=4
	sta wsync		;line=5
c5	lda #$68
c6	ldx #$6C
	sta wsync		;line=6
	sta color0
	stx color2
	sta wsync		;line=7
	sta wsync		;line=8
c7	lda #$78
c8	ldx #$7C
	sta wsync		;line=9
	sta color0
	stx color2
	sta wsync		;line=10
c9	lda #$7A
	sta wsync		;line=11
	sta color0
c10	lda #$8A
c11	ldx #$8E
	sta wsync		;line=12
	sta color0
	stx color2
	sta wsync		;line=13
c12	lda #$8C
	sta wsync		;line=14
	sta color2
c13	lda #$8C
c14	ldx #$9A
	sta wsync		;line=15
	sta color0
	stx color2
	sta wsync		;line=16
c15	lda #$8A
c16	ldx #$8C
	sta wsync		;line=17
	sta color0
	stx color2
c17	lda #$8E
	sta wsync		;line=18
	sta color2
	sta wsync		;line=19
c18	lda #$7A
c19	ldx #$7C
	sta wsync		;line=20
	sta color0
	stx color2
c20	lda #$78
	sta wsync		;line=21
	sta color0
	sta wsync		;line=22
c21	lda #$68
c22	ldx #$6C
	sta wsync		;line=23
	sta color0
	stx color2
	sta wsync		;line=24
c23	lda #$78
	sta wsync		;line=25
	sta color0
c24	lda #$9A
	sta wsync		;line=26
	sta color2
	mwa #null null+1
	jmp null

	eif

dli_start


.endl

; ---

CHANGES	= 0
FADECHR	= 0

SCHR	= 127

; ---

.proc	NMI

	bit nmist
	bpl VBL

	jmp DLI.dli1
dliv	equ *-2

VBL
	sta regA
	stx regX
	sty regY

	sta nmist		;reset NMI flag

	mwa #ant dlptr		;ANTIC address program

	mva #@dmactl(narrow|dma|lineX1|players|missiles) dmactl	;set new screen width

	inc cloc		;little timer

; Initial values

	lda >fnt+$400*$00
	sta chbase
c0	lda #$00
	sta colbak
c1	lda #$78
	sta color0
c2	lda #$50
	sta color1
c3	lda #$9A
	sta color2
c4	lda #$56
	sta color3
	lda #$02
	sta chrctl
	lda #$01
	sta gtictl
x0	lda #$00
	sta hposp0
	sta hposp1
	sta hposp2
	sta hposp3
	sta hposm0
	sta hposm1
	sta hposm2
	sta hposm3
	sta sizep0
	sta sizep1
	sta sizep2
	sta sizep3
	sta sizem
	sta colpm0
	sta colpm1
	sta colpm2
	sta colpm3

	mwa #DLI.dli1 null+1	;synchronization for the first screen line

;this area is for yours routines

quit
	lda regA
	ldx regX
	ldy regY
	rti

.endp

; ---
	ift CHANGES
		ift FADECHR = 0
		icl 'ingame_logo_raw_v2.fad'
		eif
	eif

	run main
; ---

	opt l-

.MACRO	SPRITES
missiles
	.ds $100
player0
	.ds $100
player1
	.ds $100
player2
	.ds $100
player3
	.ds $100
.ENDM

USESPRITES = 0

.MACRO	DLINEW
	mva <:1 NMI.dliv
	ift [>?old_dli]<>[>:1]
	mva >:1 NMI.dliv+1
	eif

	ift :2
	lda regA
	eif

	ift :3
	ldx regX
	eif

	ift :4
	ldy regY
	eif

	rti

	.def ?old_dli = *
.ENDM

