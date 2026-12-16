`timescale 1ns/1ps
module ALU (input [5:0] code, input [15:0] first_input, input [15:0] second_input, 
    output reg [15:0] out, output reg carry_out, output reg zero, output reg negative, 
    output reg overflow, output reg parity );
    // code definitions

    //Arithmetic operations
    localparam ADD = 6'b000000 ;
    localparam SUBTRACT = 6'b000001 ;
    localparam INCREMENT = 6'b000010 ;
    localparam DECREMENT = 6'b000011 ;
    localparam NEGATION = 6'b000100 ;

    //Logical operations
    localparam AND = 6'b000101 ;
    localparam OR = 6'b000110 ;
    localparam NOT = 6'b000111 ;
    localparam NAND = 6'b001000 ;
    localparam NOR = 6'b001001 ;
    localparam XOR = 6'b001010 ;
    localparam XNOR = 6'b001011 ;

    //Shift and rotate operations
    localparam ShiftLeftLogical = 6'b001100 ;
    localparam ShiftRightLogical = 6'b001101 ;
    localparam ShiftRightArithmetic = 6'b001110 ;
    localparam RotateLeft = 6'b001111 ;
    localparam RotateRight = 6'b010000 ;

    //Comparison operations
    localparam EqualTo = 6'b010001 ;
    localparam NotEqualTo = 6'b010010 ;
    localparam GreaterThan = 6'b010011 ;
    localparam LessThan = 6'b010100 ;
    localparam GreaterThanEqualTo = 6'b010101 ;
    localparam LessThanEqualTo = 6'b010110 ;

    //Data Manipulation
    localparam passA = 6'b010111 ;
    localparam passB = 6'b011000 ;
    localparam MINIMUM = 6'b011001 ;
    localparam MAXIMUM = 6'b011010 ;
    
    //Connections
    reg [15:0] arith_A;
    reg [15:0] arith_B;
    reg arith_carry_in;

    wire [15:0] arith_out;
    wire arith_carry_out;
    wire arith_sign;
    wire arith_overflow;
    wire arith_zero;
    wire arith_parity;
    reg arithmetic_carry_out;
    reg arithmetic_overflow;
    reg [15:0] logical_result;
    reg [15:0] shift_result;
    reg [15:0] rotate_result;
    reg [15:0] compare_result;
    reg [15:0] pass_result;

    Adder16bit arithmetic_adder (.final_carry(arith_carry_out), 
        .carry_in(arith_carry_in), .out(arith_out), .sign(arith_sign), 
        .overflow(arith_overflow), .zero(arith_zero), .parity(arith_parity),
        .first_input(arith_A), .second_input(arith_B));
    
    // Arithmatic Input Control
    always @(*) begin
        //Default values
        arith_A= 16'h0000;
        arith_B= 16'h0000;
        arith_carry_in= 1'b0;

        case(code)
            //Addition
            ADD: begin
                arith_A =first_input;
                arith_B =second_input;
                arith_carry_in= 1'b0;
            end

            SUBTRACT: begin
                arith_A = first_input;
                arith_B = ~second_input;
                arith_carry_in = 1'b1;
            end

            INCREMENT: begin
                arith_A = first_input;
                arith_B = 16'h0000;
                arith_carry_in = 1'b1;
            end

            DECREMENT: begin
                arith_A = first_input;
                arith_B = 16'hffff;
                arith_carry_in= 1'b0;
            end

            NEGATION: begin
                arith_A = ~first_input;
                arith_B= 16'h0000;
                arith_carry_in = 1'b1;
            end

            default: begin
                arith_A=16'h0000;
                arith_B=16'h0000;
                arith_carry_in= 1'b0;
            end
        endcase
    end

    always @(*) begin

        arithmetic_carry_out = 1'b0;
        arithmetic_overflow = 1'b0;

        case(code)

            ADD: begin
                arithmetic_carry_out = arith_carry_out;
                arithmetic_overflow = arith_overflow;
            end

            SUBTRACT: begin
                arithmetic_carry_out = arith_carry_out;
                arithmetic_overflow =
                    (first_input[15] ^ second_input[15]) &
                    (arith_out[15] ^ first_input[15]);
            end

            INCREMENT: begin
                arithmetic_carry_out = arith_carry_out;
                arithmetic_overflow = (first_input == 16'h7FFF);
            end

            DECREMENT: begin
                arithmetic_carry_out = arith_carry_out;
                arithmetic_overflow = (first_input == 16'h8000);
            end

            NEGATION: begin
                arithmetic_carry_out = (first_input != 16'h0000);
                arithmetic_overflow = (first_input == 16'h8000);
            end

            default: begin
                arithmetic_carry_out = 1'b0;
                arithmetic_overflow = 1'b0;
            end

        endcase
    end

    //Logical Section
    always @(*) begin
        logical_result= 16'h0000;
        case(code)
            AND: logical_result= first_input& second_input;
            OR: logical_result= first_input | second_input;
            NOT: logical_result= ~first_input;
            NAND: logical_result= ~(first_input& second_input);
            NOR: logical_result= ~(first_input | second_input);
            XOR: logical_result= first_input ^ second_input;
            XNOR: logical_result= ~(first_input ^ second_input);
            default: logical_result= 16'h0000;
        endcase
    end

    //Shift Section
    always @(*) begin

        shift_result = 16'h0000;

        case(code)

            ShiftLeftLogical:
                shift_result = first_input << second_input[3:0];

            ShiftRightLogical:
                shift_result = first_input >> second_input[3:0];

            ShiftRightArithmetic:
                shift_result = $signed(first_input) >>> second_input[3:0];

            default:
                shift_result = 16'h0000;

        endcase
    end

    // Rotate Operations
    always @(*) begin
        rotate_result = 16'h0000;

        case(code)

            RotateLeft: begin
                if (second_input[3:0] == 0)
                    rotate_result = first_input;
                else
                    rotate_result = (first_input << second_input[3:0]) |
                                    (first_input >> (16 - second_input[3:0]));
            end

            RotateRight: begin
                if (second_input[3:0] == 0)
                    rotate_result = first_input;
                else
                    rotate_result = (first_input >> second_input[3:0]) |
                                    (first_input << (16 - second_input[3:0]));
            end

            default: rotate_result = 16'h0000;

        endcase
    end

    // Comparison Operations
    always @(*) begin
        compare_result = 16'h0000;

        case(code)

            EqualTo:
                compare_result = (first_input == second_input) ? 16'h0001 : 16'h0000;

            NotEqualTo:
                compare_result = (first_input != second_input) ? 16'h0001 : 16'h0000;

            GreaterThan:
                compare_result = ($signed(first_input) > $signed(second_input)) ? 16'h0001 : 16'h0000;

            LessThan:
                compare_result = ($signed(first_input) < $signed(second_input)) ? 16'h0001 : 16'h0000;

            GreaterThanEqualTo:
                compare_result = ($signed(first_input) >= $signed(second_input)) ? 16'h0001 : 16'h0000;

            LessThanEqualTo:
                compare_result = ($signed(first_input) <= $signed(second_input)) ? 16'h0001 : 16'h0000;

            default:
                compare_result = 16'h0000;

        endcase
    end

    //Data Manipulation
    always @(*) begin
        pass_result= 16'h0000;
        case (code)
            passA: pass_result= first_input;
            passB: pass_result= second_input;
            MINIMUM: begin
                if ($signed(first_input) > $signed(second_input))
                    pass_result= second_input;
                else 
                    pass_result= first_input;
            end 
            MAXIMUM: begin
                if ($signed(first_input) > $signed(second_input))
                    pass_result= first_input;
                else 
                    pass_result= second_input;
            end 
            default: pass_result= 16'h0000;
        endcase 
        
    end

    //Final Result Selector
    always @(*) begin
        out= 16'hffff;
        case (code)
            //Arithmetic section
            ADD, SUBTRACT, INCREMENT, DECREMENT, NEGATION:
                out= arith_out;
            //Logical Section
            AND, OR, NOT, NAND, NOR, XOR, XNOR:
                out= logical_result;
            //Shifting Section
            ShiftLeftLogical, ShiftRightLogical, ShiftRightArithmetic:
                out= shift_result;
            //Rotation Section
            RotateLeft, RotateRight:
                out= rotate_result;
            //Comparison Section
            EqualTo, NotEqualTo, GreaterThan, LessThan, GreaterThanEqualTo, LessThanEqualTo:
                out= compare_result;
            //Data Manipulation Section
            passA, passB, MINIMUM, MAXIMUM:
                out= pass_result;
        endcase
    end

    //Final Flag generation
    always @(*) begin

        // Zero Flag
        if (out == 16'h0000)
            zero = 1'b1;
        else
            zero = 1'b0;

        // Negative Flag
        if (out[15] == 1'b1)
            negative = 1'b1;
        else
            negative = 1'b0;

        // Parity Flag
        if ((^out) == 1'b0)
            parity = 1'b1;
        else
            parity = 1'b0;

        // Carry and Overflow Flags
        carry_out = 1'b0;
        overflow = 1'b0;

        case(code)
            ADD, SUBTRACT, INCREMENT, DECREMENT, NEGATION: begin
                carry_out = arithmetic_carry_out;
                overflow = arithmetic_overflow;
            end

            default: begin
                carry_out = 1'b0;
                overflow = 1'b0;
            end
        endcase

    end
endmodule

