// Count high samples in one PWM period after the new levels take effect.
task check_pwm(input [7:0] r, g, b);
    integer nr, ng, nb;
    begin
        cycles(260);
        nr = 0;
        ng = 0;
        nb = 0;
        repeat (255) begin
            nr = nr + red;
            ng = ng + green;
            nb = nb + blue;
            cycles(1);
        end
        `CHECK(nr, r)
        `CHECK(ng, g)
        `CHECK(nb, b)
    end
endtask
