package  alsu_package;
   
    parameter MAXPOS=7 ;
    parameter MAXNEG=-8;

    typedef enum bit [2:0] {OR=3'b000,XOR=3'b001,ADD=3'b010,MULT=3'b011,SHIFT=3'b100,ROTATE=3'b101,INVALID_6=3'b110,INVALID_7=3'b111} opcode_e;
    
   class class_inputs;

        rand bit clk, cin, rst, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
        rand opcode_e opcode;
        rand bit  signed  [2:0] A, B;
        constraint c1 {  
                         rst dist {0:=80 , 1:=20};
                         opcode dist {[0:5]:=80,[6:7]:=20};
                         bypass_A dist {0:=80 , 1:=20};
                         bypass_B dist {0:=80 , 1:=20}; 
                         cin dist {0:/50,1:/50};// assert carry 50:50;

        }
        constraint C2 {

        // For ADD / MULT → apply special distributions
        if (opcode inside {ADD,MULT}) {
            A dist { MAXPOS :/ 30, MAXNEG :/ 30, 0 :/ 30, [1:6] :/ 5, [-7:-1] :/ 5 };
            B dist { MAXPOS :/ 30, MAXNEG :/ 30, 0 :/ 30, [1:6] :/ 5, [-7:-1] :/ 5 };
        }

        // For reduction OR/XOR
        else if ((opcode inside {OR, XOR}) && red_op_A) {
            A dist {
            3'b001 := 10,
            3'b010 := 10,
            3'b100 := 10,
            3'b000 := 1,
            3'b011 := 1,
            3'b101 := 1,
            3'b110 := 1,
            3'b111 := 1
            };
            B dist {
            3'b000 := 20,
            3'b001 := 1,
            3'b010 := 1,
            3'b011 := 1,
            3'b100 := 1,
            3'b101 := 1,
            3'b110 := 1,
            3'b111 := 1
            };
        }

        else if ((opcode inside {OR, XOR}) && red_op_B) {
            B dist {
            3'b001 := 10,
            3'b010 := 10,
            3'b100 := 10,
            3'b000 := 1,
            3'b011 := 1,
            3'b101 := 1,
            3'b110 := 1,
            3'b111 := 1
            };
            A dist {
            3'b000 := 20,
            3'b001 := 1,
            3'b010 := 1,
            3'b011 := 1,
            3'b100 := 1,
            3'b101 := 1,
            3'b110 := 1,
            3'b111 := 1
            };
        }

        // For SHIFT / ROTATE → no constraints on A and B (free randomization)
        else if (opcode inside {SHIFT, ROTATE}) {
            // Do nothing → A and B unconstrained
        }

        }


    endclass
endpackage                     

