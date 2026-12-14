// Drive inputs and check outputs on the falling edge.
reg clk = 0;
reg rst = 1;
always #(HALF_NS) clk = !clk;

task cycles(input integer n);
    repeat (n) @(negedge clk);
endtask

task reset;
    begin
        rst = 1;
        cycles(2);
        rst = 0;
    end
endtask

reg [8*100-1:0] trace;
initial begin
    if ($value$plusargs("trace=%s", trace)) begin
        $dumpfile(trace);
        $dumpvars(0, tb);
    end
    cycles(200000);
    $fatal(1, "Timeout");
end

// Case inequality also detects unknown and high-impedance bits.
`define CHECK(signal, expected) \
    if ((signal) !== (expected)) $fatal(1, "%s: got %h, expected %h", `"signal`", (signal), (expected));
