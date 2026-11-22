# IM800 BIOS

A basic input/output system for the IM800 fantasy PC

## Definitions

Byte-sized parameters and return values are documented as:
- `X.lo` to refer to the low byte of a 16-bit word
- `X.hi` to refer to the high byte of a 16-bit word

Boolean (bool) types refer to a byte-sized value. A zero value is false, a
non-zero value is true.

## Calling Services

Services are called by:
1. Placing the call number in A
2. Placing parameters in their documented registers
3. Running the `RST n` instruction for the corresponding service group

The following registers are caller-saved and may be destroyed: `AF, HL`

The following registers are callee-saved and will not be destroyed: `BC, DE, IX, IY, SP`

All services require at least 64 bytes of free stack space from the caller.
Some services may require more as documented.

Services use the carry `C` flag in the F register to indicate error:
- On error, the carry flag is set and a word-sized error number is returned in `A`.
- On success, the carry flag is cleared and the return values are as described.

## Including Definitions in User Programs

The file `external.inc` includes definitions for structs and enums that are
externally visible from services. This file and its contents may be copied and
used freely with no attribution.

## Service List

### Core Services (`RST 0x80`)

#### 1. Get BIOS Version
- Service Number: `0x0000`
- Gets the BIOS version
- Parameters: None
- Returns:
  - `A.lo`: (byte) Major version number
  - `A.hi`: (byte) Minor version number
  
#### 2. Get Error String
- Service Number: `0x0001`
- Returns a printable string for a given service error number
- Parameters:
  - `L`: (word) Error number
- Returns:
  - `HL`: (dword) Pointer to null-terminated string

### Keyboard Services (`RST 0x81`)

#### 1. Set Keyboard Enabled
- Service Number: `0x0000`
- Enables or disables the keyboard, including keyboard interrupts
- Parameters:
  - `L.lo`: (bool) Enabled
- Returns: None

#### 2. Is Key Available
- Service Number: `0x0001`
- Returns whether a key is available to read. Enables interrupts.
- Parameters: None
- Returns:
  - `A.lo`: (bool) Key available

#### 3. Get Key
- Service Number: `0x0002`
- Returns the next key event in the queue. Will block until one is available.
  Enables interrupts.
- Parameters: None
- Returns:
  - `A.lo`: (byte) Keycode
  - `A.hi`: (byte) Flags

#### 4. Get Char
- Service Number: `0x0003`
- Returns the next key pressed that is a printable ASCII character. Will block
  until one is available. Enables interrupts.
- Parameters: None
- Returns:
  - `A.lo`: (byte) ASCII character

#### 5. Key Event to ASCII
- Service Number: `0x0004`
- Converts a key event to a printable ASCII character, or 0 `'\0'` if not
  printable.
- Parameters:
  - `L.lo`: (byte) Keycode
  - `L.hi`: (byte) Flags
- Returns:
  - `A.lo`: (byte) ASCII character

#### 6. Get Current Key Flags
- Service Number: `0x0005`
- Gets the current keyboard flags. These flags are only updated when Get Key is
  called.
- Parameters: None
- Returns:
  - `A`: (word) Flags

7. Clear Key Buffer
- Service Number: `0x0006`
- Clears the key buffer and keyboard flags.
- Parameters: None
- Returns: None
