# IM800 BIOS

A basic input/output system for the IM800 fantasy PC.

This PC uses the IM800 ISA, which is a 16-bit architecture heavily inspired by
the real Z80, 8086, and 68000 processors.

## Definitions

Byte-sized parameters and return values are documented as:
- `X.lo` to refer to the low byte of a 16-bit word
- `X.hi` to refer to the high byte of a 16-bit word

Boolean (bool) types refer to a byte-sized value. A zero value is false, a
non-zero value is true.

## Calling Services

Services are called by:
1. Placing the call number in `A.lo`
2. Placing parameters in their documented registers
3. Running the `RST n` instruction for the corresponding service group

The following registers are caller-saved and may be destroyed: `AF, HL`

The following registers are callee-saved and will not be destroyed: `BC, DE, IX, IY, SP`

The stack should have at least 128 bytes free at all times for interrupts.

Service calls reserve an additional 128 bytes of stack space.

Services use the carry `C` flag in the F register to indicate error:
- On error, the carry flag is set and a word-sized error number is returned in `A`.
- On success, the carry flag is cleared and the return values are as described.

## Including Definitions in User Programs

The file `external.inc` includes definitions for structs and enums that are
externally visible from services. This file and its contents may be copied and
used freely with no attribution.

## Service List

### Core Services (`RST 0x80`)

#### Get BIOS Version
- Service Number: `0x00`
- Gets the BIOS version
- Parameters: None
- Returns:
  - `A.lo`: (byte) Major version number
  - `A.hi`: (byte) Minor version number

#### Get System Information
- Service Number: `0x01`
- Gets basic system information
- Parameters: None
- Returns:
  - `A`: (word) CPU type
  - `L`: (word) Installed system memory in KiB
  - `H`: (word) CPU speed in KHz
  - `DE`: (dword) Reserved. 0.
  - `BC`: (dword) Reserved. 0.

#### Get Error String
- Service Number: `0x02`
- Returns a printable string for a given service error number
- Parameters:
  - `L`: (word) Error number
- Returns:
  - `HL`: (dword) Pointer to null-terminated string

#### Set Service Handler
- Service Number: `0x03`
- Sets a service handler address for a given interrupt number
- Parameters:
  - `L.lo`: (byte) Interrupt number to register
  - `DE`: (dword) Address to service handler
- Returns: None

#### Get Service Handler
- Service Number: `0x04`
- Gets a service handler address for a given interrupt number
- Parameters:
  - `L.lo`: (byte) Interrupt number to register
- Returns:
  - `HL`: (dword) Address to service handler, or 0 if not installed

#### Restore Service Handler
- Service Number: `0x05`
- Restores a service handler to its default address
- Parameters:
  - `L.lo`: (byte) Interrupt number to restore
- Returns: None

### Keyboard Services (`RST 0x81`)

#### Get Keyboard Version
- Service Number: `0x00`
- Gets the Keyboard Service version
- Parameters: None
- Returns:
  - `A.lo`: (byte) Major version number
  - `A.hi`: (byte) Minor version number

#### Set Keyboard Enabled
- Service Number: `0x01`
- Enables or disables the keyboard, including keyboard interrupts
- Parameters:
  - `L.lo`: (bool) Enabled
- Returns: None

#### 2. Is Key Available
- Service Number: `0x02`
- Returns whether a key is available to read.
- Parameters: None
- Returns:
  - `A.lo`: (bool) Key available

#### 3. Get Key
- Service Number: `0x03`
- Returns the next key event in the queue. Will block until one is available.
  Enables interrupts.
- Parameters: None
- Returns:
  - `A.lo`: (byte) Keycode
  - `A.hi`: (byte) Flags

#### 4. Get Char
- Service Number: `0x04`
- Returns the next key pressed that is a printable ASCII character. Will block
  until one is available. Enables interrupts.
- Parameters: None
- Returns:
  - `A.lo`: (byte) ASCII character

#### 5. Key Event to ASCII
- Service Number: `0x05`
- Converts a key event to a printable ASCII character, or 0 `'\0'` if not
  printable.
- Parameters:
  - `L.lo`: (byte) Keycode
  - `L.hi`: (byte) Flags
- Returns:
  - `A.lo`: (byte) ASCII character

#### 6. Get Current Key Flags
- Service Number: `0x06`
- Gets the current keyboard flags. These flags are only updated when Get Key is
  called.
- Parameters: None
- Returns:
  - `A`: (word) Flags

#### 7. Clear Key Buffer
- Service Number: `0x07`
- Clears the key buffer and keyboard flags.
- Parameters: None
- Returns: None

### Video Services (`RST 0x82`)

#### Get Video Version
- Service Number: `0x00`
- Gets the Video Service version
- Parameters: None
- Returns:
  - `A.lo`: (byte) Major version number
  - `A.hi`: (byte) Minor version number

#### Set Video Enabled
- Service Number: `0x01`
- Enables or disables video output and cursor
- Parameters:
  - `L.lo`: Bitfield
    - `b0`: Video Enabled
    - `b1`: Cursor Enabled
    - `b2-b7`: 0
- Returns: None

#### Set Video Mode
- Service Number: `0x02`
- Sets the current video mode
- Parameters:
  - `L.lo`: (byte) Mode
- Returns: None

#### Set Character Attribute
- Service Number: `0x03`
- Sets the attribute byte used by text mode printing
- Parameters:
  - `L.lo`: (byte) Attribute
- Returns: None

#### Get Character Attribute
- Service Number: `0x04`
- Gets the attribute byte used by text mode printing
- Parameters: None
- Returns:
  - `A.lo`: (byte) Attribute

#### Set Cursor Position
- Service Number: `0x05`
- Sets the cursor position (0-based)
- Parameters:
  - `L.lo`: (byte) Cursor Column
  - `L.hi`: (byte) Cursor Row
- Returns: None

#### Get Cursor Position
- Service Number: `0x06`
- Gets the cursor position (0-based)
- Parameters: None
- Returns:
  - `A.lo`: (byte) Cursor Column
  - `A.hi`: (byte) Cursor Row

#### Draw Char
- Service Number: `0x07`
- Draws a character to the screen with the cursor and attribute state, then
  advances the cursor. Does not handle special characters like tab, newline, or
  backspace. Does not scroll the screen.
- Parameters:
  - `L.lo`: (byte) Character
- Returns: None

#### Draw String
- Service Number: `0x08`
- Draws a null-terminated string of characters to screen starting at the cursor
  and with the attribute state, then advances the cursor. Does not handle
  special characters like tab, newline, or backspace. Does not scroll the screen.
- Parameters:
  - `HL`: (dword) Pointer to string
- Returns: None

#### Draw Cell
- Service Number: `0x09`
- Draws a character and attribute to the screen at the cursor, then advances the
  cursor. Does not handle special characters like tab, newline, or backspace.
  Does not scroll the screen.
- Parameters:
  - `L.lo`: (byte) Character
  - `L.hi`: (byte) Attribute
- Returns: None

#### Draw Cell String
- Service Number: `0x0A`
- Draws a null-terminated string of characters and attributes to the screen
  starting at the cursor, then advances the cursor. Does not handle characters
  like tab, newline, or backspace. Does not scroll the screen.
  - A null terminator is a `0` in the character and attribute.
  - Cells are read as the character first, followed by the attribute.
- Parameters:
  - `HL`: (dword) Pointer to string
- Returns: None

#### Draw Char Advanced
- Service Number: `0x0B`
- Draws a character to the screen with the cursor and attribute state, then
  advances the cursor. Handles special characters like tab, newline, and
  backspace. Scrolls the screen if at the end of the last row.
  - Control characters and non-printable characters do not affect the attribute
    of cells
- Parameters:
  - `L.lo`: (byte) Character
- Returns: None

#### Draw String Advanced
- Service Number: `0x0C`
- Draws a null-terminated string of characters to the screen starting at the
  cursor and with the attribute state, then advances the cursor. Handles special
  characters like tab, newline, or backspace. Scrolls the screen if at the end
  of the last row.
  - Control characters and non-printable characters do not affect the attribute
    of cells
- Parameters:
  - `HL`: (dword) Pointer to string
- Returns: None

#### Scroll Up
- Service Number: `0x0D`
- Scrolls the screen up by N rows, then clears the bottom N lines. Does not
  move cursor.
- Parameters:
  - `L`: (word) Number of lines to scroll
- Returns: None

#### Scroll Down
- Service Number: `0x0E`
- Scrolls the screen down by N rows, then clears the top N lines. Does not move
  cursor.
- Parameters:
  - `L`: (word) Number of lines to scroll
- Returns: None

#### Set Cell
- Service Number: `0x0F`
- Draws a cell at the given cursor position
- Parameters:
  - `L.lo`: (byte) Cursor Column
  - `L.hi`: (byte) Cursor Row
  - `E.lo`: (byte) Character
  - `E.hi`: (byte) Attribute
- Returns: None

#### Get Cell
- Service Number: `0x10`
- Gets the cell at the given cursor position
- Parameters:
  - `L.lo`: (byte) Cursor Column
  - `L.hi`: (byte) Cursor Row
- Returns:
  - `A.lo`: (byte) Character
  - `A.hi`: (byte) Attribute
