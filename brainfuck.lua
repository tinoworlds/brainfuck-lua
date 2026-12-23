local file_path = assert(arg[1], "No path provided")
local debug = arg[2] == "debug" and true or false
local conf = file_path and file_path:match("config%.lua$") and require(file_path:gsub("%.lua$", "")) or require("config")

print("config loaded: ", conf)

local __Warn_Indicator = "\n^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\n(warnings can be disabled in config.lua)\n^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^\n"

local function warn(what)
    print("\n" .. tostring(what) .. __Warn_Indicator)
end

local file = assert(io.open(file_path, "r"), "invalid path to fil")


local pointer = conf and conf.Starting_Cell or 0

local output_stack = {}
local Tape = {}

local instruction_pointer = conf and conf.Starting_Instruction or 0
local instructions_counter = 0
local instructions = {}

local loop_depth = 0

local loop_depth_register = {}

local function get_at_pointer()
    if Tape[pointer] == nil or Tape[pointer] == 0 then
        return 0
    else
        return Tape[pointer]
    end
end

local function inc_at_pointer()
    if conf and conf.Allow_Negative_Cell_Values then
        Tape[pointer] = (Tape[pointer] and Tape[pointer] + 1 or 1)
        if Tape[pointer] == 255 then
            Tape[pointer] = -255
        end
        return
    end
    Tape[pointer] = Tape[pointer] and ((Tape[pointer] +1) % 256) or (conf.Base_Cell_Value + 1)
end

local function dec_at_pointer()
    Tape[pointer] = Tape[pointer] and (Tape[pointer] - 1) or (conf.Base_Cell_Value -1)
    if conf and conf.Allow_Negative_Cell_Values then
        if Tape[pointer] < -255 then
            Tape[pointer] = 255
        end
        return
    end
    Tape[pointer] = Tape[pointer] % 256
end

local function verify_pointer()
    return pointer >= 0
end

local __debug = {
    lines_printed = 0,
}

local function debug_print(str)
    io.write(tostring(str), "\n")
    io.flush()
    __debug.lines_printed = __debug.lines_printed + 1
end

local function print_debug_info()
    if __debug.lines_printed > 0 then
        io.write("\27[", __debug.lines_printed, "A")
        io.write("\27[0J")
        io.flush()
    end

    __debug.lines_printed = 2

    local function dprint(...)
        local args = {...}
        local parts = {}

        for i, v in ipairs(args) do
            parts[i] = tostring(v)
        end

        debug_print(table.concat(parts))
    end

    dprint("Debug info:")
    dprint("Instruction Pointer: " .. instruction_pointer)
    dprint("Pointer: " .. pointer)
    dprint("Instructions executed: " .. instructions_counter)

    local instructions_string = table.concat(instructions, " ")

    dprint("Tape:")
    dprint(table.concat(Tape, ", ", 0 , #Tape))
    dprint(string.rep("   ", pointer ) .. "^")
    dprint(instructions_string)
    dprint(string.rep("  ", instruction_pointer - 1) .. "^")

    print("output stack:")
    local ol1 = ""
    for i, v in ipairs(output_stack) do
        ol1 = ol1  .. tostring(i) .. " , "
    end

    local ol2 = ""
    for i, v in ipairs(output_stack) do
        ol2 = ol2  .. tostring(v) .. " , "
    end
    dprint("Lables:", ol1)
    dprint("Values:", ol2)

    dprint(#output_stack, "values in output stack")

    dprint("Debug info printed.")


end

local valid_instructions = {
    ["+"] = true,
    ["-"] = true,
    [">"] = true,
    ["<"] = true,
    ["."] = true,
    [","] = true,
    ["["] = true,
    ["]"] = true,
    [" "] = true,
    ["\t"] = true,
    ["\n"] = true,
    [":"] = conf.Allow_Collon_Instruction,
    [";"] = conf.Allow_Semicolon_Instruction,
    ["!"] = conf.Allow_Exclamation_Instruction,
}

for i = 1, conf.Tape_Init_Size do
    Tape[i - 1] = conf.Base_Cell_Value
end

while true do
    local line = file:read("*l")
    if not line then break end


    for char in line:gmatch(".") do

        if char == "#" then
            if conf.Use_Explicit_Comment_Lines then
                break
            else
                if conf.Warnings.Explicit_Comment_Lines then
                    warn(" >>Warning: Explicit comment lines are not active. Please enable 'Use_Explicit_Comment_Lines' in config.lua to use '#' for comments.")
                end
            end
        end

        if not valid_instructions[char] then
            if char == ";" then
                if conf.Warnings.Collon_Usage then
                    warn(" >>Warning: ';' instruction is not active. Please enable 'Allow_Collon_Instruction' in config.lua to use ';' as an instruction.\n")
                end
            end
            goto continue
        end
        if not conf.Spaces_Count_Instruction and (char == " " or char == "\t" or char == "\n") then
            goto continue
        end

        table.insert(instructions, char)
        ::continue::
    end
end

print("Instructions loaded: ", #instructions)

local __depth_init = 0

for i, char in ipairs(instructions) do
    if char == "[" then
        loop_depth_register[i] = __depth_init
        __depth_init = __depth_init + 1
    elseif char == "]" then
        __depth_init = __depth_init - 1
        loop_depth_register[i] = __depth_init
    end
end


while true do
    local char = instructions[instruction_pointer]
    if char == nil then
        if conf.Warnings.EOF then
            print("\nEOF reached at instruction index: ", instruction_pointer)
        end
        break
    end

    if char == "+" then
        inc_at_pointer()
        goto continue
    end

    if char == "-" then
        dec_at_pointer()
        goto continue
    end

    if char == ">" then
        pointer = pointer + 1
        goto continue
    end
    if char == "<" then
        pointer = pointer - 1
        goto continue
    end

    if char == "." then
        table.insert(output_stack, string.char(get_at_pointer()))
        if conf.Direct_Output and not debug then
            io.write(string.char(get_at_pointer()))
        end
        goto continue
    end

    if char == ":" then
        table.insert(output_stack, get_at_pointer())
        if conf.Direct_Output and not debug then
            io.write(tostring(get_at_pointer()))
        end
        goto continue
    end

    if char == "," then
        local input = io.read(1)
        io.write("\n")
        if input == nil then
            Tape[pointer] = conf.Base_Cell_Value
        else
            Tape[pointer] = string.byte(input)
        end
        goto continue
    end

    

    if char == ";" then
        local input = io.read("*n")
        io.write("\n")
        if input == nil then
            Tape[pointer] = conf.Base_Cell_Value
        else
            Tape[pointer] = tonumber(input)
        end
        goto continue
    end

    if char == "!" then
        io.write(conf.Exclamation_Instruction_Message)
        local input = io.read("n*")
        if input == nil then
            Tape[pointer] = conf.Base_Cell_Value
        else
            Tape[pointer] = tonumber(input)
        end
        goto continue
    end
    
    
    if char == "[" then
        if get_at_pointer() == 0 then
            local searcher_depth = 0
            repeat
                instruction_pointer = instruction_pointer + 1
                char = instructions[instruction_pointer]
                if char == "[" then
                    searcher_depth = searcher_depth + 1
                end
            until (char == "]" or char == nil) and searcher_depth == 0
            if char == nil then
                print("\n EOF reached while searching for matching ']' for instruction index: ", instruction_pointer)
                break
            end
            goto continue
        end
        loop_depth = loop_depth + 1
    end
    
    if char == "]" then
        if get_at_pointer() ~= 0 then
            local start_instruction_pointer = instruction_pointer
            local found_match = false
            repeat
                instruction_pointer = instruction_pointer - 1
                char = instructions[instruction_pointer]
                found_match = (char == "[" and (loop_depth_register[instruction_pointer] == loop_depth_register[start_instruction_pointer]))
            until found_match
            if char == nil then
                print("\n ']' missing paired '[' in file SOF reached while searching for matching '[' for instruction index: ", start_instruction_pointer)
                break
            end
            goto continue
        else
            loop_depth = loop_depth - 1
        end
    end

    
    ::continue::
    if not verify_pointer() then
        print("Pointer has exited valid range with instruction: ", instructions[instruction_pointer], "at Instruction index: ", instruction_pointer, "pointer: ", pointer )
        break
    end

    if debug then
        print_debug_info()
        repeat
            io.write("press enter to continue...")
        until io.read()
    end

    instructions_counter = instructions_counter + 1
    instruction_pointer = instruction_pointer + 1

    if conf.Possible_Infinite_Loop_Warn and instructions_counter % conf.Possible_Infinite_Loop_Warn == 0 then
        print("It seems your loop doesn't have an exit condition. Please check your code. (instructions reached as of now: ", instructions_counter, ")")
    end

    if conf.Max_Instructions and (instructions_counter > conf.Max_Instructions) then
        print("\n Instructions executed exceeded ", conf.Max_Instructions, ". Please check your code for infinite loops.")
        break
    end

    
end

if conf.Final_Output then
    print("output stack:")
    local ol1 = ""
    for i, v in ipairs(output_stack) do
        ol1 = ol1  .. tostring(i) .. " , "
    end

    local ol2 = ""
    for i, v in ipairs(output_stack) do
        ol2 = ol2  .. tostring(v) .. " , "
    end
    print("Lables:", ol1)
    print("Values:", ol2)
end

if conf.Print_Final_Info then
    print("Instructions executed: ", instructions_counter)
    print("Final Pointer: ", pointer)
    print(#output_stack, "values in output stack")
end