`timescale 1ns/1ps
module adder1bit (carry_out, carry_in, out, first_input, second_input);
    input first_input, second_input, carry_in;
    output out, carry_out;
    wire [4:0] w;
    //output of full adder
    and G1 (w[0], first_input, second_input);
    and G2 (w[1], second_input, carry_in);
    and G3 (w[2], first_input, carry_in);
    or G4 (w[3], w[0], w[1]);
    or G5 (carry_out, w[3], w[2]); 
    //carry out of full adder
    xor G6 (w[4], first_input, second_input);
    xor G7 (out, w[4], carry_in);
endmodule

module adder4bit (carry_out, carry_in, out, first_input, second_input);
    input [3:0] first_input, second_input;
    input carry_in;
    output [3:0] out;
    output carry_out;
    wire [2:0] w;

    adder1bit A4 (w[0], carry_in, out[0], first_input[0], second_input[0]);
    adder1bit A5 (w[1], w[0], out[1], first_input[1], second_input[1]);
    adder1bit A6 (w[2], w[1], out[2], first_input[2], second_input[2]);
    adder1bit A7 (carry_out, w[2], out[3], first_input[3], second_input[3]);
endmodule

module Adder16bit (final_carry, carry_in, out, sign, overflow, zero, parity,
    first_input, second_input);
    input [15:0] first_input, second_input;
    input carry_in;
    output [15:0] out;
    output final_carry, sign, overflow, zero, parity;
    wire [3:0] w;

    adder4bit A0 (w[0], carry_in, out[3:0], first_input[3:0], second_input[3:0]);
    adder4bit A1 (w[1], w[0], out[7:4], first_input[7:4], second_input[7:4]);
    adder4bit A2 (w[2], w[1], out[11:8], first_input[11:8], second_input[11:8]);
    adder4bit A3 (w[3], w[2], out[15:12], first_input[15:12], second_input[15:12]);

    assign final_carry = w[3];
    assign sign = out[15];
    assign zero = ~|out;
    assign parity = ~^out;
    assign overflow = (first_input[15] & second_input[15] & ~out[15])
                    | (~first_input[15] & ~second_input[15] & out[15]);
endmodule


