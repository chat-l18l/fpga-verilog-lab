// Independent serial source for the receiver tests.
reg line = 1;
task send_byte(input [7:0] value, input integer ticks, input integer stops,
               input integer bad_stop);
    integer i;
    begin
        line = 0;
        cycles(ticks);
        for (i = 0; i < 8; i = i + 1) begin
            line = value[i];
            cycles(ticks);
        end
        for (i = 1; i <= stops; i = i + 1) begin
            line = (i != bad_stop);
            cycles(ticks);
        end
        line = 1;
    end
endtask
