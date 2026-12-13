`timescale 1ns/1ps
module stuck_at_tb;
    logic [3:0] word, site;
    logic stuck;
    wire [1:0] observed, good;
    logic [17:0] covered, zeros, walking;
    integer checks = 0;
    stuck_at_toy dut(word, site, stuck, observed);
    stuck_at_toy baseline(word, 4'd15, 1'b0, good);

    function automatic [1:0] oracle(input int w, f, s);
        reg [8:0] v;
        reg [3:0] truth;
        int a, b;
        for (int i=0; i<9; i++) begin
            if (i == f) v[i] = s[0];
            else if (i < 4) v[i] = w[i];
            else begin
                case (i)
                    4: begin a=0; b=1; truth=4'b1000; end
                    5: begin a=0; b=2; truth=4'b0110; end
                    6: begin a=4; b=5; truth=4'b1110; end
                    7: begin a=6; b=3; truth=4'b0110; end
                    8: begin a=4; b=3; truth=4'b1000; end
                endcase
                v[i] = truth[{v[a], v[b]}];
            end
        end
        return {v[8], v[7]};
    endfunction

    initial begin
        covered='0; zeros='0; walking='0;
        for (int w=0; w<16; w++)
            for (int f=0; f<9; f++)
                for (int s=0; s<2; s++) begin
                    word=w[3:0]; site=f[3:0]; stuck=s[0];
                    #1;
                    if (observed !== oracle(w,f,s) || good !== oracle(w,15,0))
                        $fatal(1,"oracle mismatch word=%0d site=%0d stuck=%0d",w,f,s);
                    if (observed != good) begin
                        covered[2*f+s]=1;
                        if (w==0) zeros[2*f+s]=1;
                        if (w==1 || w==2 || w==4 || w==8) walking[2*f+s]=1;
                    end
                    checks++;
                end
        if (checks != 288 || covered != '1) $fatal(1,"wrong total");
        $display("PASS: %0d comparisons; zeros=%0d walking_ones=%0d exhaustive=%0d",
                 checks,$countones(zeros),$countones(walking),$countones(covered));
        $finish;
    end
endmodule
