# Prototype controller harness and commissioning

Use a NUCLEO-G474RE (MB1367) connected by a short harness to J7 of the actuator drive. The MCU board, encoder head, external power supplies, interlock, dump/sink and test fixture are bench equipment. The motor encoder measures rotor angle for commutation. A single-turn motor angle cannot establish the absolute output angle of a 120∶1 gearbox after a power cycle. A position-controlled arm also needs an output reference or output encoder.

## Controller harness

Pin numbers below are electrical contact numbers. The specified M20 J7 header is unshrouded. Provide mechanical polarization in the harness/fixture and permanent pin-1 marks on both mating halves, or qualify a keyed substitution before assembly. Use ST's top-view drawing and continuity from numbered contacts at **both** ends before applying power. No phase or DC-link current may pass through a controller return. J7-2 receives 3.3 V from the USB-powered MCU assembly. Verify the total board and encoder current against the USB and Nucleo regulator budgets. Keep all other 3.3 V injection disconnected. Confirm MB1367 configuration, including SB21 open (PA0 isolated from the user button), SWD enabled, and SWO trace disabled on PB3. ST lists its physical connections and the MCU's alternate functions separately. [ST UM2505, figures 18–19, tables 11, 16–17](https://www.st.com/resource/en/user_manual/um2505-stm32g4-nucleo64-boards-mb1367-stmicroelectronics.pdf) · [ST STM32G474 datasheet, pin and alternate-function tables](https://www.st.com/resource/en/datasheet/stm32g474re.pdf)

| J7 contact | Signal | Nucleo contact | MCU pin and purpose |
|---:|---|---|---|
| 1 | GND | CN10-9 | Digital return |
| 2 | 3V3 | CN7-16 | Logic and sensor supply |
| 3 | PWM_UH | CN10-23 | PA8 TIM1_CH1 AF6 |
| 4 | PWM_UL | CN10-30 | PB13 TIM1_CH1N AF6 |
| 5 | PWM_VH | CN10-21 | PA9 TIM1_CH2 AF6 |
| 6 | PWM_VL | CN10-28 | PB14 TIM1_CH2N AF6 |
| 7 | PWM_WH | CN10-33 | PA10 TIM1_CH3 AF6 |
| 8 | PWM_WL | CN10-26 | PB15 TIM1_CH3N **AF4** |
| 9 | GND | CN10-20 | Digital return |
| 10 | nFAULT | CN10-16 | PB12 TIM1_BKIN AF6, active low, latched break |
| 11 | SPI_CLK | CN10-31 | PB3 SPI1_SCK AF5 |
| 12 | GND | CN7-19 | Clock return |
| 13 | SPI_MISO | CN10-27 | PB4 SPI1_MISO AF5 |
| 14 | SPI_MOSI | CN10-29 | PB5 SPI1_MOSI AF5 |
| 15 | DRV_nCS | CN10-2 | PC8 GPIO output, idle high |
| 16 | ENC_nCS | CN10-1 | PC9 GPIO output, idle high |
| 17 | ARM_CMD | CN10-4 | PC6 GPIO output, idle low |
| 18 | GND | CN7-20 | Digital return |
| 19 | ADC_U | CN7-28 | PA0 ADC1_IN1 |
| 20 | AGND | CN10-32 via analog return fan-out | Paired with J7-19 |
| 21 | ADC_V | CN7-30 | PA1 ADC2_IN2 |
| 22 | AGND | Same fan-out | Paired with J7-21 |
| 23 | ADC_W | CN7-34 | PB0 ADC3_IN12 |
| 24 | AGND | Same fan-out | Paired with J7-23 |
| 25 | ADC_BUS | CN7-35 | PC2 ADC1_IN8 |
| 26 | AGND | Same fan-out | Paired with J7-25 |
| 27 | ADC_TPCB | CN7-37 | PC3 ADC1_IN9 |
| 28 | AGND | Same fan-out | Paired with J7-27 |
| 29 | ADC_TMOTOR | CN7-32 | PA4 ADC2_IN17 |
| 30 | AGND | Same fan-out | Paired with J7-29 |

J7 analog-return contacts connect to the common board ground. Make the return fan-out in a crimp/splice or a small adapter at the Nucleo end. Route the analog pairs away from phase conductors and gate signals. Check the sensor ground shift and actual SPI edge timing with the harness installed. Use local SPI only. A long articulated arm harness requires a suitable differential link and a different interface.

## Encoder head and motor temperature

Use an AS5047P 14-bit single-turn absolute rotor encoder and a centered, diametrically magnetized shaft-end magnet. Verify magnet field, eccentricity, air gap and retention across rotation. J8 contact order is **1 3V3, 2 GND, 3 SCK, 4 MOSI, 5 MISO, 6 nCS**. On a custom TSSOP-14 head these route to IC pins **11+12, 13, 2, 4, 3, 1**, respectively. Tie TEST pin 5 to GND, place the 100 nF local bypass specified for 3.3 V operation at the sensor, and hold nCS high during reset. Check header orientation on any purchased head against its own schematic. J9 accepts a passive two-wire resistive sensor on pins 1 and 2. Establish the exact motor's installed sensor and conversion curve before enabling closed-loop thermal protection. [AS5047P datasheet, figures 4, 10–18 and registers DIAAGC and ANGLECOM](https://www.infineon.com/assets/row/public/documents/30/49/infineon-as5047p-datasheet-en.pdf)

Both SPI slaves support mode 1 and 16-bit MSB-first framing. Give only one slave chip-select at a time. Leave at least 0.5 microseconds between frames and allow the encoder's 350 ns CS-to-first-clock setup. Using 2 MHz for the encoder is an initial bench target. Verify that the open-drain DRV SDO pull-up reaches the MCU input threshold in time; lower its register-access clock if needed. The encoder's response belongs to the preceding command. Prime that pipeline, verify parity and EF on each reply, check LF, COF, MAGH and MAGL during diagnostics, and time-stamp accepted angle samples. Latch off on a stale angle, a failed startup diagnostic, or persistent invalid data. [AS5047P SPI protocol and timing](https://www.infineon.com/assets/row/public/documents/30/49/infineon-as5047p-datasheet-en.pdf) · [TI DRV8353S datasheet, §§8.3–8.5](https://www.ti.com/lit/ds/symlink/drv8353.pdf)

## Energy and interlock wiring

- Feed the power bridge from a current-limited, fused DC source. Connect the separately protected 12 V gate-driver supply to J6-1 and ground to J6-2. Use a source capable of absorbing regenerative energy, or a separately verified dump load. Provide a DC-rated means to isolate the bridge and verify the link is discharged before handling.
- J10 interrupts ARM_CMD before DRV_ENABLE. Use the normally open **safety relay output** between J10-1 and J10-2, with an NC positive-opening E-stop loop driving a manually reset interlock relay. Use an independently interruptible DC power path. Verify that opening the loop forces enable low, and that restoring continuity or releasing the button cannot restart the drive. The manual-reset circuit must require a deliberate restart with ARM_CMD low before re-enabling. A loose wire must leave the drive disarmed. Do not treat a series button plus an MCU output as a safety-rated stop.
- With propulsion power isolated, confirm that power sequencing, an open cable and loss of USB cannot inject current into unpowered MCU protection diodes via PWM, monitor, or SPI pins. Keep logic powered before applying the bus and until after it is discharged until those conditions are validated.
- At each start require the physical interlock, a valid host command, current offsets within limits and all sensor self-checks. Hold the six PWM lines inactive while waking the gate driver. After wake, explicitly program and read back 6× PWM, configured dead time and drive strengths, shunt mode, reference divide by two, gain 5 V/V, and the intended latched overcurrent response. Read both fault registers. Keep TIM1 main output disabled until configuration and offsets are valid. Latch a break through TIM1, disable automatic output re-enable, and test the driver's own shutdown independently. [TI DRV8353S datasheet](https://www.ti.com/lit/ds/symlink/drv8353.pdf)

## Firmware and acceptance sequence

The RunMat control model is executable on the host. A real-time target image still has to configure clocks, GPIO, TIM1 and its break, ADC injected triggers, SPI, watchdog, nonvolatile calibration and fault handling on the STM32G474. The USB link serves programming, logging and supervisory commands. The current loop runs from the MCU timer and ADC, independently of USB timing. No flashed target image or hardware-in-the-loop result accompanies this interface.

1. With the drive bus disconnected, fit the ST-LINK USB cable to CN1. With the standard USB-supply configuration JP5 is on 1–2. SWD uses PA13/PA14, and the factory virtual serial port uses PA2/PA3 through ST-LINK. Reserve those pins. A target toolchain and ST-LINK programmer are required to build and load the bare-metal firmware; the installed RunMat native compiler targets the host here. Verify the target image identity, watchdog reset and all six inactive gate inputs at boot, reset, debugger halt and communication loss. [ST UM2505, §§7.3, 7.6.5 and 8.1](https://www.st.com/resource/en/user_manual/um2505-stm32g4-nucleo64-boards-mb1367-stmicroelectronics.pdf)
2. Use a restrained low-energy fixture with a current probe, differential voltage probe, current-limited supply and accessible E-stop. Spin the de-energized rotor by hand. Verify encoder direction, single-turn roll-over, parity and magnet diagnostics. Measure bridge supply scaling and current offsets with a reference meter. Calibrate winding/PCB sensors or inhibit powered motion.
3. Qualify complementary PWM and break with a dummy inductive load. Measure actual dead time, switching overshoot, settling at the ADC sample instant, shunt sign and gain in both directions. Use TIM1-synchronous samples in a valid low-side conduction interval. Do not infer current from a shunt whose low-side device is off. Hard-limit test energy until independently observed trip latency and overshoot are acceptable. Confirm reset and E-stop cannot restart PWM.
4. Perform one low-current commutation calibration without a payload in a restrained fixture that permits controlled small motion. Identify motor phase sequence and electrical zero versus the absolute sensor, using ten pole pairs. Save polarity and zero with a checksum; recheck after sensor/phase work. Under a small torque command verify correct torque sign in both directions. Do not auto-align a loaded arm at boot.
5. Increase the torque limit in measured stages. Hold a low first target and compare the torque transducer, phase currents and winding/bridge temperatures. Use an independently supported load for power-loss tests. Require hardware trip, link overvoltage behavior, E-stop, stalled encoder and sensor-disconnect tests before the rated trial. The 220 N·m test requires a qualified gearbox and restraint, calibrated output torque measurement, a locked-angle thermal soak at multiple angles, and controlled motion under load. Record switch-node waveforms and temperatures at actual cold and hot interfaces before clearing the board for extended operation.
