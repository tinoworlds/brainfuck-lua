return {
    Spaces_Count_Instruction = false,
    Use_Explicit_Comment_Lines = true,
    Tape_Init_Size = 20,

    Allow_Collon_Instruction = true,
    Allow_Semicolon_Instruction = true,
    Allow_Negative_Cell_Values = false,
    Allow_Exclamation_Instruction = true,

    Direct_Output = true,
    Final_Output = false,
    Print_Final_Info = false,
    Starting_Cell = 0,
    Base_Cell_Value = 0,
    Starting_Instruction = 1,

    Max_Instructions = 1000000,
    Possible_Infinite_Loop_Warn = 1000,

    Exclamation_Instruction_Message = "waiting for input",

    Warnings = {
        Collon_Usage = true,
        Explicit_Comment_Lines = true,
        EOF = false
    }
}
