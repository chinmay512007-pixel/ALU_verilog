
`timescale 1ns/1ps

module ALU_tb;

    reg [5:0] code;
    reg [15:0] first_input;
    reg [15:0] second_input;

    wire [15:0] out;
    wire carry_out;
    wire zero;
    wire negative;
    wire overflow;
    wire parity;

    // Instantiate the ALU
    ALU uut (
        .code(code),
        .first_input(first_input),
        .second_input(second_input),
        .out(out),
        .carry_out(carry_out),
        .zero(zero),
        .negative(negative),
        .overflow(overflow),
        .parity(parity)
    );
    task check_result;
        input [15:0] expected_out;
        input expected_carry;
        input expected_zero;
        input expected_negative;
        input expected_overflow;
        input expected_parity;

        begin
            #10;

            if (out !== expected_out ||
                carry_out !== expected_carry ||
                zero !== expected_zero ||
                negative !== expected_negative ||
                overflow !== expected_overflow ||
                parity !== expected_parity) begin

                $display("FAIL: code=%b", code);
                $display("Expected: out=%h C=%b Z=%b N=%b V=%b P=%b",
                    expected_out, expected_carry, expected_zero,
                    expected_negative, expected_overflow, expected_parity);

                $display("Actual:   out=%h C=%b Z=%b N=%b V=%b P=%b",
                        out, carry_out, zero, negative, overflow, parity);
            end
            else begin
                $display("PASS: code=%b out=%h", code, out);
            end
        end
        endtask
    initial begin

    $dumpfile("ALU.vcd");
    $dumpvars(0, ALU_tb);

    // Test 1: ADD (5 + 3 = 8)
    code = 6'b000000;
    first_input = 16'h0005;
    second_input = 16'h0003;
    check_result(16'h0008, 0, 0, 0, 0, 0);

    // Test 2: SUBTRACT (5 - 3 = 2)
    code = 6'b000001;
    first_input = 16'h0005;
    second_input = 16'h0003;
    check_result(16'h0002, 1, 0, 0, 0, 0);

    // Test 3: INCREMENT (5 + 1 = 6)
    code = 6'b000010;
    first_input = 16'h0005;
    second_input = 16'h0000;
    check_result(16'h0006, 0, 0, 0, 0, 1);

    // Test 4: DECREMENT (5 - 1 = 4)
    code = 6'b000011;
    first_input = 16'h0005;
    second_input = 16'h0000;
    check_result(16'h0004, 1, 0, 0, 0, 0);

    // Test 5: NEGATION (-5)
    code = 6'b000100;
    first_input = 16'h0005;
    second_input = 16'h0000;
    check_result(16'hFFFB, 1, 0, 1, 0, 0);

    //Carry generation
    code = 6'b000000; 
    first_input = 16'hFFFF;
    second_input = 16'h0001;
    check_result(16'h0000, 1, 1, 0, 0, 1);
    
        // Test 2: Signed overflow (32767 + 1 = -32768)
    code = 6'b000000;
    first_input = 16'h7FFF;
    second_input = 16'h0001;
    check_result(16'h8000, 0, 0, 1, 1, 0);


    // Test 3: Negative subtraction (3 - 5 = -2)
    code = 6'b000001;
    first_input = 16'h0003;
    second_input = 16'h0005;
    check_result(16'hFFFE, 0, 0, 1, 0, 0);


    // Test 4: Increment overflow (7FFF + 1 = 8000)
    code = 6'b000010;
    first_input = 16'h7FFF;
    second_input = 16'h0000;
    check_result(16'h8000, 0, 0, 1, 1, 0);


    // Test 5: Decrement overflow (8000 - 1 = 7FFF)
    code = 6'b000011;
    first_input = 16'h8000;
    second_input = 16'h0000;
    check_result(16'h7FFF, 1, 0, 0, 1, 0);


    // Test 6: Negation of most negative number (-32768)
    code = 6'b000100;
    first_input = 16'h8000;
    second_input = 16'h0000;
    check_result(16'h8000, 1, 0, 1, 1, 0);

        // AND
    code = 6'b000101;
    first_input = 16'hAAAA;
    second_input = 16'h0F0F;
    check_result(16'h0A0A, 0, 0, 0, 0, 1);

    // OR
    code = 6'b000110;
    first_input = 16'hAAAA;
    second_input = 16'h0F0F;
    check_result(16'hAFAF, 0, 0, 1, 0, 1);

    // NOT
    code = 6'b000111;
    first_input = 16'h00F0;
    second_input = 16'h0000;
    check_result(16'hFF0F, 0, 0, 1, 0, 1);

    // NAND
    code = 6'b001000;
    first_input = 16'hAAAA;
    second_input = 16'h0F0F;
    check_result(16'hF5F5, 0, 0, 1, 0, 1);

    // NOR
    code = 6'b001001;
    first_input = 16'hAAAA;
    second_input = 16'h0F0F;
    check_result(16'h5050, 0, 0, 0, 0, 1);

    // XOR
    code = 6'b001010;
    first_input = 16'hAAAA;
    second_input = 16'h0F0F;
    check_result(16'hA5A5, 0, 0, 1, 0, 1);

    // XNOR
    code = 6'b001011;
    first_input = 16'hAAAA;
    second_input = 16'h0F0F;
    check_result(16'h5A5A, 0, 0, 0, 0, 1);

        // Logical shift left by 4
    code = 6'b001100;
    first_input = 16'h1234;
    second_input = 16'h0004;
    check_result(16'h2340, 0, 0, 0, 0, 1);

    // Logical shift right by 4
    code = 6'b001101;
    first_input = 16'h1234;
    second_input = 16'h0004;
    check_result(16'h0123, 0, 0, 0, 0, 1);

    // Arithmetic shift right by 4
    code = 6'b001110;
    first_input = 16'hF234;
    second_input = 16'h0004;
    check_result(16'hFF23, 0, 0, 1, 0, 0);

    // Rotate left by 4
    code = 6'b001111;
    first_input = 16'h1234;
    second_input = 16'h0004;
    check_result(16'h2341, 0, 0, 0, 0, 0);

    // Rotate right by 4
    code = 6'b010000;
    first_input = 16'h1234;
    second_input = 16'h0004;
    check_result(16'h4123, 0, 0, 0, 0, 0);

        // Equal
    code = 6'b010001;
    first_input = 16'h1234;
    second_input = 16'h1234;
    check_result(16'h0001, 0, 0, 0, 0, 0);

    // Not equal
    code = 6'b010010;
    first_input = 16'h1234;
    second_input = 16'h5678;
    check_result(16'h0001, 0, 0, 0, 0, 0);

    // Greater than
    code = 6'b010011;
    first_input = 16'h000A;
    second_input = 16'h0005;
    check_result(16'h0001, 0, 0, 0, 0, 0);

    // Less than
    code = 6'b010100;
    first_input = 16'h0003;
    second_input = 16'h0008;
    check_result(16'h0001, 0, 0, 0, 0, 0);

    // Greater than or equal
    code = 6'b010101;
    first_input = 16'h0005;
    second_input = 16'h0005;
    check_result(16'h0001, 0, 0, 0, 0, 0);

    // Less than or equal
    code = 6'b010110;
    first_input = 16'h0004;
    second_input = 16'h0005;
    check_result(16'h0001, 0, 0, 0, 0, 0);

        // Pass A
    code = 6'b010111;
    first_input = 16'hABCD;
    second_input = 16'h1234;
    check_result(16'hABCD, 0, 0, 1, 0, 1);

    // Pass B
    code = 6'b011000;
    first_input = 16'hABCD;
    second_input = 16'h1234;
    check_result(16'h1234, 0, 0, 0, 0, 0);

    // Minimum (signed)
    code = 6'b011001;
    first_input = 16'hFFFB;  // -5
    second_input = 16'h0003; // +3
    check_result(16'hFFFB, 0, 0, 1, 0, 0);

    // Maximum (signed)
    code = 6'b011010;
    first_input = 16'hFFFB;  // -5
    second_input = 16'h0003; // +3
    check_result(16'h0003, 0, 0, 0, 0, 1);
    $finish;
    end

endmodule
