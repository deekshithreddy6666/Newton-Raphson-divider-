`timescale 1ns/1ps

module tb_NR;

reg  signed [31:0] A;
reg  signed [31:0] B;
reg  signed [31:0] A_org;
reg  signed [31:0] B_org;
reg         clk;
reg         start;
reg         sign;
reg  signed [31:0] Q_signed;
wire [31:0] Q;
wire        done;

NR dut (
    .A(A),
    .B(B),
    .clk(clk),
    .start(start),
    .Q(Q),
    .done(done)
);

always #5 clk = ~clk;
always @(posedge clk) begin
    $display("Time=%0t State=%0d x=%f",
             $time,
             dut.state,
             $itor($signed(dut.x))/65536.0);
end
real a_real;
real b_real;
real q_real;

initial begin
    clk   = 0;
    start = 0;
    A_org = $rtoi(3.5 * 65536);
    B_org = $rtoi(2.75 * 65536);
    A = A_org;
    B = B_org;
    sign = A[31] ^ B[31];
    if(A < 0)
        A = -A;
    if(B < 0)
        B = -B;
    #12;
    start = 1;
    #10;
    start = 0;
    wait(done);
    if(sign)
        Q_signed = -$signed(Q);
    else
        Q_signed = $signed(Q);
    a_real = A_org / 65536.0;
    b_real = B_org / 65536.0;
    q_real = Q_signed / 65536.0;
    $display("------------------------------------");
    $display("A       = %f", a_real);
    $display("B       = %f", b_real);
    $display("A/B exp = %f", a_real/b_real);
    $display("A/B NR  = %f", q_real);
    $display("Q(hex)  = %h", Q_signed);
    $display("------------------------------------");
    #20;
    $finish;
end
endmodule