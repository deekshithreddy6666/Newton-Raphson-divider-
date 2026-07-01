/*
=============================================
    Newton-Raphson Divider Verification
=============================================

Total Test Vectors            : 99000
Valid Divisions               : 95435

Division-by-zero Tests        : 500
Correct Exception Detection   : 500
Incorrect Exception Detection : 0
False Exception Detection     : 0

Overflow Cases                : 3065

Absolute Error Region         : |Qref| <= 1000
Vectors Used                  : 94456
Relative Error Region         : 0.010 <= |Qref| <= 1000
Vectors Used                  : 93499

Maximum Absolute Error        : 0.5969450194
Mean Absolute Error           : 0.0002526298
RMSE Absolute Error           : 0.0046785060

Maximum Relative Error (%)    : 0.28602389
Mean Relative Error (%)       : 0.00864381
RMSE Relative Error (%)       : 0.02958507
*/
module NR(
    input [31:0] A,
    input [31:0] B,
    input clk,
    input start,
    output reg [31:0] Q,   
    output reg done
);
reg [2:0] state=3'b0;
reg [31:0] x;
reg [63:0] Q_temp;
reg [31:0] B_norm;
reg signed [5:0]  shift;
localparam ONE=32'h00010000;
localparam [63:0] TWO=64'h000000020000;
always @(posedge clk) begin
    if(start) begin
    state <= 3'b0;
    done  <= 1'b0;

    if(B == 0) begin
        Q <= 32'h7FFFFFFF;   //
        done <= 1'b1;
        state <= 3'b111;
    end
    else begin
        B_norm <= B;
        shift  <= 0;
        x      <= ONE;
    end
    end
    else begin
        case(state)
        3'b000: begin
            if(B_norm < ONE) begin
                B_norm <= B_norm << 1;
                shift <= shift + 1;
            end
            else if(B_norm >= 32'h00020000) begin
                B_norm <= B_norm >> 1;
                shift <= shift - 1;
            end
            else begin
                x <= reciprocal_LUT(B_norm[19:16]);
                state <= 3'd1;
            end
        end

        3'b001,
        3'b010,
        3'b011,
        3'b100,
        3'b101: begin
            x<=next_x(x);
            state<=state+1;
        end

        3'b110: begin
            Q_temp<=A*x;
            state<=3'd7;
        end

        3'b111: begin
            if(shift >= 0)
                Q <= Q_temp[47:16] << shift;
            else
                Q <= Q_temp[47:16] >> (-shift);
            done<=1;
            state<=3'd7;
        end
        endcase
    end
end
function [31:0] next_x;
input [31:0] x;
reg [63:0] temp;
begin
temp=B_norm*x;
temp=temp>>16;
temp=TWO-temp;
temp=x*temp;
temp=temp>>16;
next_x=temp[31:0];
end
endfunction
function [31:0] reciprocal_LUT;
input [3:0] addr;
begin
case(addr)
    4'h0: reciprocal_LUT = 32'h0000F83E; // 1/(1.03125)
    4'h1: reciprocal_LUT = 32'h0000EA0F; // 1/(1.09375)
    4'h2: reciprocal_LUT = 32'h0000DD68; // 1/(1.15625)
    4'h3: reciprocal_LUT = 32'h0000D20D; // 1/(1.21875)
    4'h4: reciprocal_LUT = 32'h0000C7CE; // 1/(1.28125)
    4'h5: reciprocal_LUT = 32'h0000BE83; // 1/(1.34375)
    4'h6: reciprocal_LUT = 32'h0000B60B; // 1/(1.40625)
    4'h7: reciprocal_LUT = 32'h0000AE4C; // 1/(1.46875)
    4'h8: reciprocal_LUT = 32'h0000A72F; // 1/(1.53125)
    4'h9: reciprocal_LUT = 32'h0000A0A1; // 1/(1.59375)
    4'hA: reciprocal_LUT = 32'h00009A91; // 1/(1.65625)
    4'hB: reciprocal_LUT = 32'h000094F2; // 1/(1.71875)
    4'hC: reciprocal_LUT = 32'h00008FB8; // 1/(1.78125)
    4'hD: reciprocal_LUT = 32'h00008AD9; // 1/(1.84375)
    4'hE: reciprocal_LUT = 32'h0000864C; // 1/(1.90625)
    4'hF: reciprocal_LUT = 32'h00008208; // 1/(1.96875)
    default: reciprocal_LUT = 32'h00010000;
endcase
end
endfunction
endmodule