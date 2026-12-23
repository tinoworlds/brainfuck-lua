# Brainfuck Interpreter

A small Brainfuck interpreter I made one day.

It supports all 8 standard Brainfuck instructions, along with a few extra ones:

## Additional Instructions

| Instruction | Description |
|---|---|
| `:` | Prints the literal numeric value stored in the current cell, without ASCII conversion. |
| `;` | Sets the current cell to the given numeric value, without converting it to ASCII first. |
| `!` | like , but with a message that's setable in config. (After spending way too long thinking one of my loops was stuck... XD) |

## Usage

To run the interpreter, simply execute the Lua file and pass the path to your `.bf` file as an argument.

```bash
lua brainfuck.lua main.bf
```

For simplicity, it's recommended to keep everything in the same directory so that `config.lua` can be loaded correctly.

### Config & Limitations

The interpreter's behavior can be customized through `config.lua`.
For example, you can change the initial cell, instruction limits,
and whether custom instructions are enabled.

Some notable configuration options:

| Option | Description |
|---|---|
| `Max_Instructions` | Maximum number of instructions executed before stopping. |
| `Possible_Infinite_Loop_Warn` | Number of instructions executed before warning that the program might be stuck. |
| `Tape_Init_Size` | Number of cells initialized at startup. The tape can dynamically expand as needed. |
| `Allow_<Sign>_Instruction` | Enables or disables individual custom instructions. |
| `Allow_Negative_Cell_Values` | Determines whether cells can contain negative values. Otherwise, values are constrained to 0–255. |

### Debug Mode

Optionally, you can pass `debug` as a second argument to enable a basic debug mode.

```bash
lua brainfuck.lua main.bf debug
```

This displays a representation of:
- The instruction pointer
- The data pointer
- The current cell values
- The instruction trace
- The output stack

### Example Debug Output

Here's what the debug output looks like when running the example `main.bf`:

```text
Debug info:
Instruction Pointer: 3
Pointer: 1
Instructions executed: 8
Tape:
9, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
   ^
! [ > + + < - ] > :
    ^
output stack:
Labels:
Values:
0 values in output stack
Debug info printed.
Press enter to continue...
```

### Compatability
It is compatible with any standalone lua version after 5.2 due to the use of lables,
it is also compatible with lua GIT which has backported lables to 5.1,
