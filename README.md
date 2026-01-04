# AVR Odd Byte Copier (ROM to RAM)

This program is written in AVR Assembly for the ATmega2560 microcontroller. It implements a data transfer protocol from Program Memory (Flash) to Data Memory (SRAM).

## Technical Overview
The primary objective of the firmware is to extract every second byte (located at odd addresses) from a predefined lookup table in ROM and store them into a 100-byte SRAM buffer.

### Key Features
* Input Standby: The copying process remains in a standby state until a logic high signal is detected on PORTA.
* Selective Byte Extraction: Utilizes the Z pointer (R31:R30) to target specific memory offsets, filtering out even-addressed bytes.
* Automatic Data Looping: If the source ROM table is smaller than the 100-byte destination buffer, the program resets the Z pointer to the start of the table upon encountering the 0x00, 0x00 end-of-table marker.
* Empty Table Protection: A guard logic check is performed before the main loop; if the ROM table is empty, the program bypasses the copying process.
* Real-time Visualization: Each successfully copied byte is output to PORTC for LED visualization.
* Timing Control: A software delay of approximately 500 ms is applied between iterations.
* Status Signaling: Upon completion of the 100-byte transfer, bit 6 of PORTB is set to high (Value 0x40), signaling the end of the operation.

## Hardware Specifications
* Microcontroller: ATmega2560.
* Clock Frequency: 16 MHz.
* SRAM Mapping: Destination buffer starts at address 0x0200.
* Stack Initialization: Stack Pointer is initialized at the end of available RAM (0x21FF).
