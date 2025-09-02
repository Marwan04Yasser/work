import alsu_package::*;

module ALSU_tb();

    parameter INPUT_PRIORITY = "A";
    parameter FULL_ADDER = "ON";
    bit clk, cin, rst, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
    bit [2:0] opcode;
    bit signed [2:0] A, B;
     logic  [15:0] leds;
     logic  [15:0] leds_exp;
     logic  signed [5:0] out;
     logic  signed [5:0] out_exp; 
     integer error_count=0 , correct_count=0;

        ALSU #(INPUT_PRIORITY,FULL_ADDER) ALSU_DUT(.clk(clk),.rst(rst),.A(A),.B(B),.cin(cin),.serial_in(serial_in),
            .red_op_A(red_op_A),.red_op_B(red_op_B),.opcode(opcode),
            .bypass_A(bypass_A),.bypass_B(bypass_B),.direction(direction),.leds(leds),.out(out));

                  // Golden model instance
                alsu_golden #(.INPUT_PRIORITY("A"),.FULL_ADDER("ON")  ) 
                ALSU_golden_ref(.clk(clk),.rst(rst),.A(A),.B(B),.cin(cin),.serial_in(serial_in),
                .red_op_A(red_op_A),.red_op_B(red_op_B),.opcode(opcode),
                .bypass_A(bypass_A),.bypass_B(bypass_B),.direction(direction),.leds(leds_exp),.out(out_exp));

     initial begin 
        clk=0;
        forever begin
           #5; clk=~clk;
        end
    end

    class_inputs alsu_inputs=new();                                                    
    initial begin
        A=0;B=0;
         cin=0;red_op_A=0;red_op_B=0;opcode=0;bypass_A=0; bypass_B=0;direction=0;serial_in=0;
        
         assert_reset();
        repeat(100)begin 
         assert(alsu_inputs.randomize());
         A=alsu_inputs.A;
         B=alsu_inputs.B;
         opcode=alsu_inputs.opcode;
         rst=alsu_inputs.rst;
         cin=alsu_inputs.cin;
         red_op_A=alsu_inputs.red_op_A;
         red_op_B=alsu_inputs.red_op_B;
         bypass_A=alsu_inputs.bypass_A;
         bypass_B=alsu_inputs.bypass_B;
         direction=alsu_inputs.direction;
         serial_in=alsu_inputs.serial_in;
            @(negedge clk);
            @(negedge clk);
         check_result(out_exp,leds_exp);  
        end
         assert_reset();
       $stop; 
    end  

    task check_result(input logic signed [5:0] out_exp,input  logic  [15:0] leds_exp);
            if((out_exp==out)&&(leds_exp==leds))begin
                $display("correct_result");
                    correct_count=correct_count+1;
            end
            else begin
                $display(" incorrect rsult");
                $display(" A=%d, B=%d, opcode=%d, cin=%b, red_op_A=%b, red_op_B=%b, bypass_A=%b, bypass_B=%b, direction=%b, serial_in=%b, \
                          out_exp=%d, out_dut=%d, leds_exp=%d, leds=%d, error_count=%d",
                          A, B, opcode, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in,
                          out_exp, out, leds_exp, leds, error_count);


                             error_count=error_count+1;
            end    
    endtask

    task assert_reset();
    rst=1;
    check_result(0,0);
    rst=0;
    endtask
       

endmodule

     