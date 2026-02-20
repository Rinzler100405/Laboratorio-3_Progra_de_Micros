;
; Prelaboratorio_3.asm
;
; Created: 2/15/2026 1:43:14 PM
; Author : obreg
;


/****************************************/
// Encabezado (Definición de Registros, Variables y Constantes)
.include "M328PDEF.inc"     // Include definitions specific to ATMega328P
.dseg
.org    SRAM_START
//variable_name:     .byte   1   // Memory alocation for variable_name:     .byte   (byte size)

.cseg
.org 0x0000
RJMP	SETUP

// Vector de interrupcion
.org	PCI0addr
RJMP	PCINT0_ISR

 /****************************************/
// Configuración de la pila
LDI     R16, LOW(RAMEND)
OUT     SPL, R16
LDI     R16, HIGH(RAMEND)
OUT     SPH, R16
/****************************************/
// Configuracion MCU
SETUP:

	// Configuramos nuestro contador para que inicie en 0, para el contador de LEDs
	LDI		R18, 0
    
	// Deshabilitamos la comunicación serial de los pines D0 y D1
	LDI		R16, 0x00
	STS		UCSR0B, R16

	// Configuramos todos los pines del PORTD (D0-D6) como salidas para los displays de 7 segmentos conectados en paralelo
	SBI		DDRD, PD0
	SBI		DDRD, PD1
	SBI		DDRD, PD2
	SBI		DDRD, PD3
	SBI		DDRD, PD4
	SBI		DDRD, PD5
	SBI		DDRD, PD6

	// Configuramos los pines A0-A3 como salidas para el contador de LEDs
	SBI		DDRC, PC0
	SBI		DDRC, PC1
	SBI		DDRC, PC2
	SBI		DDRC, PC3

	// Iniciamos el programa con los LEDs apagados
	LDI		R16, 0x00
	OUT		PORTC, R16

	// Configuramos los pines D8 y D9 como entradas para los pulsadores del contador de LEDs
	CBI		DDRB, PB0
	CBI		DDRB, PB1

	// Activamos el Pull-Up interno de los pines de los pulsadores
	SBI		PORTB, PB0
	SBI		PORTB, PB1

	// Habilitamos las interrupciones para el PORTB
	LDI		R16, (1 << PCIE0)
	STS		PCICR, R16

	// Habilitamos PCINT0 y PCINT1
	LDI		R16, (1 << PCINT0) | (1 << PCINT1)
	STS		PCMSK0, R16

	// Habilitamos interrupciones globales
	SEI


/****************************************/
// Loop Infinito
MAIN_LOOP:
    RJMP    MAIN_LOOP

/****************************************/
// NON-Interrupt subroutines

/****************************************/
// Interrupt routines

PCINT0_ISR:
	PUSH	R16
	PUSH	R20
	PUSH	R21
	IN		R16, SREG
	PUSH	R16

	// Pulsador PB0 presionado?
	SBIC	PINB, PB0
	RJMP	CHECK_DEC

	// Antirrebote
	CALL	DELAY

	// Revisar nuevamente el pulsador
	SBIC	PINB, PB0
	RJMP	END_ISR
	
	// Incrementar
	INC		R18
	ANDI	R18, 0x0F
	OUT		PORTC, R18
	RJMP	END_ISR

CHECK_DEC:
	
	// Pulsador PB1 presionado?
	SBIC	PINB, PB1
	RJMP	END_ISR

	// Antirebote
	CALL	DELAY

	// Revisar nuevamente el pulsador
	SBIC	PINB, PB1
	RJMP	END_ISR

	// Decrementar
	DEC		R18
	ANDI	R18, 0x0F
	OUT		PORTC, R18

END_ISR:
	POP		R16
	OUT		SREG, R16
	POP		R21
	POP		R20
	POP		R16
	RETI

DELAY:
	LDI		R20, 100
D1:
	LDI		R21, 200
D2:
	DEC		R21
	BRNE	D2
	DEC		R20
	BRNE	D1
	RET
	
/****************************************/