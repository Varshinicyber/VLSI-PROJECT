module Main_Code (Clk,Rst,x,X1,V,e,hold,Phase,test,R_Out,Test_XOR_Out,CUT_Out);
  input Clk,Rst;
  input x,X1;
  input [1:0]V;
  input [15:0]e;
  input hold,Phase;
  input test;
  output [16:0]Test_XOR_Out;
  output [16:0]CUT_Out;
  output [15:0]R_Out;
  
  wire [16:0]Test_Ckt_Out,SC_Out_A;
  
  wire [15:0]LFSR_Out,SR_Out,PS_Out;
  wire [15:0]SC_Out_D,A,B;
  wire SO1,SO2;
  
  LP_Logic Test_Pattern_Logic (
    .Clk(Clk),
    .Rst(Rst),
    .x(x),
    .X1(X1),
    .e(e),
    .hold(hold),
    .Phase(Phase),
    .test(test),
    .R_Out(R_Out)
    );
  
  Shadow_Register SR_Block (
    .Clk(Clk),
    .Rst(Rst),
    .Data_In(LFSR_Out),
    .Data_Out(SR_Out)
    );
  
  SD_16_Bit_LFSR LFSR_Block (
    .Clk(Clk),
    .Rst(Rst),
    .V(V),
    .Out(LFSR_Out)
    );

  M_Phase_Shifter PS_Block (
    .In(SR_Out),
    .Out(PS_Out)
    );
  
  ScanChain Deactivated_ScanChain_Block (
    .Clk(Clk),
    .SIn(PS_Out[0]),
    .Ptest(test),
    .PPO(PS_Out),
    .SO(SO1),
    .SC_Out(SC_Out_D)
    );
  
  ScanChains Activated_ScanChain_Block (
    .Clk(Clk),
    .SIn(PS_Out[0]),
    .Ptest(test),
    .PPO(Test_Ckt_Out),
    .SO(SO2),
    .SC_Out(SC_Out_A)
    );
  
    
assign A=LFSR_Out;
assign B=SC_Out_D;
  
  Carry_Skip_Adder Test_Circuit (
    .a(A),
    .b(B),
    .sum(Test_Ckt_Out)
    );
    
 
  CUT CUT_Design (
    .A(A),
    .B(B),
    .Sum_Out(CUT_Out)
    );

  XOR_Network Xor_Block (
    .A(Test_Ckt_Out),
    .B(CUT_Out),
    .C(Test_XOR_Out)
    );   

endmodule