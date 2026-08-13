# COMPE470L – Digital Logic Laboratory  
## Lab 5 – UART Receiver

## Overview
This lab is a continuation of Lab 4. The objective is to design and implement a Universal Asynchronous Receiver Transmitter (UART) receiver in Verilog and demonstrate communication between the UART transmitter from Lab 4 and the newly implemented UART receiver.

The design must be implemented on an FPGA board and verified through a hardware demonstration.

---

# Project Requirements

## 1. UART Receiver Implementation
You must implement a UART receiver using Verilog.

The receiver must:
- Work with the UART transmitter designed in Lab 4
- Use the same baud rate as the transmitter
- Receive serial data transmitted from the UART transmitter
- Convert the received serial data into parallel data

---

## 2. UART Data Sampling Requirement
When a transmitter sends a frame, the receiver must sample each bit at the **middle of the bit period** to ensure stable data reading.

Definitions:

```
clks_per_bit = number of system clock cycles corresponding to one transmitted bit
```

Sampling rule:

```
Sample each received bit at clks_per_bit / 2
```

This ensures the receiver samples at the center of the bit pulse where the signal is most stable.

---

# UART Frame Structure

A UART data frame typically contains:

```
Start Bit (logic 0)
Data Bits (D0–D7)
Optional Parity Bit
Stop Bit (logic 1)
```

The receiver must detect the start bit transition from:

```
logic 1 → logic 0
```

Then begin sampling the data bits.

---

# UART Receiver Finite State Machine (FSM)

The UART receiver should be implemented using a Finite State Machine.

The FSM contains four states:

```
Idle
Start
Data
Stop
```

## Idle State
The receiver continuously monitors the incoming serial data line.

If the data line transitions to:

```
data_bit = 0
```

the FSM moves to the **Start state**.

---

## Start State
The receiver waits for:

```
clks_per_bit / 2 clock cycles
```

This corresponds to the middle of the start bit.

Then the receiver checks the data line again.

If the input is still:

```
0
```

the FSM moves to the **Data state**.

Otherwise, the FSM returns to **Idle**.

---

## Data State
The receiver reads each data bit at the **middle of the bit transmission cycle**.

Steps:
1. Wait `clks_per_bit` cycles for each bit
2. Sample each bit in the center
3. Store the received data

After all transmitted bits are received, the FSM moves to the **Stop state**.

---

## Stop State
The receiver checks that the received input is:

```
1
```

This confirms the stop bit.

Once verified, the FSM returns to the **Idle state** and waits for the next transmission.

---

# Deliverables

You must:

1. Write a **Verilog description of the UART receiver**
2. Demonstrate **UART communication between transmitter and receiver on FPGA hardware**

The exact demo procedure depends on the FPGA board used.

---

# Demo Requirements

## MiniZed Board Demo

If using the **MiniZed board**:

### Hardware Connection
Connect the UART transmitter to the UART receiver using:

- Pmod interface  
OR  
- Arduino-compatible shield interface

### Data Transmission
Transmit **one byte of data** from the transmitter to the receiver.

The transmitted byte must correspond to:

```
ASCII code of the first letter of your last name
```

### Baud Rate

```
9600 bits per second
```

### Output Verification

After receiving the byte:

1. Convert serial data to parallel
2. Display the received byte using **8 LEDs on a breadboard**

Each LED represents one bit of the received byte.

---

# Basys 3 Board Demo

If using the **Basys 3 board**:

Communication will be done using **Putty on a PC**.

### Step 1 – Connect Hardware
Connect the **Basys 3 FPGA board to your PC** using USB.

---

### Step 2 – Send Data
Open the **Putty terminal**.

Type:

```
ALL letters of your last name
```

Each typed letter is converted to its ASCII value and transmitted to the UART receiver.

Transmission baud rate:

```
9600 bits per second
```

---

### Step 3 – Echo Data Back
The UART receiver must:

1. Receive the serial ASCII character
2. Pass it to the UART transmitter
3. Send the data back to the PC

---

### Step 4 – Display Result

The returned characters must appear again on the **Putty terminal**.

This confirms successful bidirectional UART communication.

---

# Reference

Example UART implementation:

```
https://www.nandland.com/vhdl/modules/module-uart-serial-port-rs232.html
```

---

# Summary

This lab requires you to:

- Design a UART receiver in Verilog
- Implement an FSM with states:
  - Idle
  - Start
  - Data
  - Stop
- Sample incoming bits at the center of each bit period
- Use a baud rate of 9600
- Demonstrate communication between UART transmitter and receiver
- Verify operation through LEDs (MiniZed) or Putty terminal echo (Basys 3)
