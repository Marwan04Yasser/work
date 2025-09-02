module alsu_golden (
    input  clk, cin, rst, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in,
    input  [2:0] opcode,
    input  signed [2:0] A, B,
    output reg [15:0] leds,
    output reg signed [5:0] out
);

    parameter INPUT_PRIORITY = "A";
    parameter FULL_ADDER     = "ON";



    // Invalid opcode detection
    wire invalid_red_op, invalid_opcode, invalid;
    assign invalid_red_op = (red_op_A | red_op_B) & (opcode[1] | opcode[2]);
    assign invalid_opcode = opcode[1] & opcode[2];
    assign invalid        = invalid_red_op | invalid_opcode;

    // Sequential logic: update out/temp on clock
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            out  <= 0;
            leds <= 0;
        end else begin
            leds <= (invalid) ? 16'hFFFF : 16'h0000;

            if (bypass_A && bypass_B)
                out <= (INPUT_PRIORITY == "A") ? A : B;
            else if (bypass_A)
                out <= A;
            else if (bypass_B)
                out <= B;
            else if (invalid)
                out <= 0;
            else begin
                case (opcode)
                    3'h0: begin // Reduction OR / Bitwise OR
                        if (red_op_A && red_op_B)
                            out <= (INPUT_PRIORITY == "A") ? (|A) : (|B);
                        else if (red_op_A)
                            out <= |A;
                        else if (red_op_B)
                            out <= |B;
                        else
                            out <= A | B;
                    end

                    3'h1: begin // Reduction XOR / Bitwise XOR
                        if (red_op_A && red_op_B)
                            out <= (INPUT_PRIORITY == "A") ? (^A) : (^B);
                        else if (red_op_A)
                            out <= ^A;
                        else if (red_op_B)
                            out <= ^B;
                        else
                            out <= A ^ B;
                    end

                    3'h2: begin // ADD
                        if (FULL_ADDER == "ON")
                            out <= A + B + cin;
                        else
                            out <= A + B;
                    end

                    3'h3: out <= A * B; // Multiply

                    3'h4: begin // Shift with serial_in
                        if (direction)
                            out <= {out[4:0], serial_in};
                        else
                            out <= {serial_in, out[5:1]};
                    end

                    3'h5: begin // Rotate
                        if (direction)
                            out <= {out[4:0], out[5]};
                        else
                            out <= {out[0], out[5:1]};
                    end

                    default: out <= 0;
                endcase
            end
        end
    end

endmodule
