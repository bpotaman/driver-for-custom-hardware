/* verilator lint_off UNUSED */
/* verilator lint_off UNDRIVEN */
/* verilator lint_off MULTIDRIVEN */
/* verilator lint_off COMBDLY */
/* verilator lint_off WIDTH */
/* verilator lint_off BLKANDNBLK */

module gpioemu(
    n_reset,
    saddress[15:0], srd, swr, // rozmiar saddress może trzeba będzie zmienić na 31:0
    sdata_in[31:0], sdata_out[31:0],
    gpio_in[31:0], gpio_latch,
    gpio_out[31:0],
    clk,
    gpio_in_s_insp[31:0]  // sygnały testowe
);

input clk;
input n_reset;
input [15:0] saddress;
input srd;
input swr;
input [31:0] sdata_in;
input gpio_latch;
input [31:0] gpio_in;
output reg [31:0] sdata_out;
output [31:0] gpio_out;
output [31:0] gpio_in_s_insp;
reg [31:0] sdata_out_s;
reg [31:0] gpio_in_s;
reg [31:0] gpio_out_s;

// moje sygnały
/* --------------------------------- */
reg [63:0] arg1;  // cała liczba zmiennoprzecinkowa
reg [31:0] arg1_lsbs;  // jej młodsza część
reg [31:0] arg1_msbs;  // starsza część
reg arg1_s;  // 38 bit od lewej strony
reg [38:0] arg1_m;  // 0 bit od lewej strony (+ domyślna jedynka z przodu)
reg [24:0] arg1_e;  // 39 bit od lewej strony

// to samo dla arg2
reg [63:0] arg2;
reg [31:0] arg2_lsbs;
reg [31:0] arg2_msbs;
reg arg2_s;  
reg [38:0] arg2_m;  
reg [24:0] arg2_e;

// to samo dla wyniku
reg [63:0] res;
reg [31:0] res_msbs;
reg [31:0] res_lsbs;
reg res_s;
reg [38:0] res_m;
reg [24:0] res_e;

reg [1:0] state;  
/* sterownik będzie mógł sprawdzić stan wykonania obliczeń w tym rejestrze
 0 - moduł jest gotowy na przyjęcie argumentów
 1 - moduł wykonuje obliczenia
 2 - overflow
 3 - underflow
*/

reg ctrl;  // sterownik będzie sterować tym modułem tym rejestrem 
reg [3:0] counter;  // rozwiązuje problem 'non-blocking assgignments'
reg [77:0] prod;  // wynik mnożenia będzie tymczasowo zapisany w tym proderze

// dla wygody
always @(arg1_msbs, arg1_lsbs) begin
    arg1 <= {arg1_msbs, arg1_lsbs};
end

always @(arg2_msbs, arg2_lsbs) begin
    arg2 <= {arg2_msbs, arg2_lsbs};
end

always @(res) begin
    {res_msbs, res_lsbs} <= res;
end

assign gpio_out = gpio_out_s;

// reset
always @(negedge n_reset) begin
    gpio_in_s <= 0;
    gpio_out_s <= 0;
    sdata_out <= 0;
    ctrl <= 0;
    state <= 0;
end


// odczytanie wyniku
always @(srd) begin
    // wynik jeśli pomyślnie zakończone!
    if (saddress == 12'h2c8 && state == 0)
        sdata_out <= res_lsbs;
    else if (saddress == 12'h2d0 && state == 0)
        sdata_out <= res_msbs;

    // rejestr stanu modułu
    else if (saddress == 12'h2c0)
        sdata_out <= state;
    else
        sdata_out <= 0;
end

// wpisanie argumentów
always @(swr) begin
    // rejestry arg1 i arg2
    if (saddress == 12'h2a0)
        arg1_lsbs <= sdata_in;
    else if (saddress == 12'h2a8)
        arg1_msbs <= sdata_in;
    else if (saddress == 12'h2b0)
        arg2_lsbs <= sdata_in;
    else if (saddress == 12'h2b8)
        arg2_msbs <= sdata_in;
    
    // rejestr sterujący pracą modułu
    else if (saddress == 12'h2d8)
        ctrl <= sdata_in;
end

/* wykonaj mnożenie w krokach */
always @(posedge ctrl) begin
    // jest w stanie: gotowy lub overflow lub underflow
    if (state == 2'b00 || state == 2'b10 || state == 2'b11) begin
        counter <= 0;
        state <= 1;
    end

end

// 0. pobierz znak, mantysę i wykładnik. 
always @(posedge clk) begin
    if (counter == 0) begin
        
        arg1_s <= arg1[25];
        arg1_m[37:0] <= arg1[63:26];
        arg1_m[38] <= 1;
        arg1_e <= arg1[24:0];

        arg2_s <= arg2[25];
        arg2_m[37:0] <= arg2[63:26];
        arg2_m[38] <= 1;
        arg2_e <= arg2[24:0];
        counter <= counter + 1;
    end
end

// 1. sprawdź argumenty, czy są 0, NaN, inf lub subnormalne
always @(posedge clk) begin
    if (counter == 1) begin
        if (arg1_e == 0 && arg1_m[37:0] == 0) begin  // arg1 = 0
            if (arg2_e == {25{1'b1}})  // arg2 = +/-inf
                res <= {64{1'b1}};  // res = NaN
            else
                res <= 0;
            state <= 0;
            counter <= 15;

        end
        else if (arg2_e == 0 && arg2_m[37:0] == 0) begin  // arg2 = 0
            if (arg1_e == {25{1'b1}})  // arg1 = +/-inf
                res <= {64{1'b1}};  // res = NaN
            else
                res <= 0;
            
            // finish
            state <= 0;
            counter <= 15;
        end
        else if (arg1_e == {25{1'b1}} && arg1_m[37:0] != 0) begin  // arg1 = NaN
            res <= {64{1'b1}};  // res = NaN
            
            // finish
            state <= 0;
            counter <= 15;
        end
        else if (arg2_e == {25{1'b1}} && arg2_m[37:0] != 0) begin  // arg2 = NaN
            res <= {64{1'b1}};  // res = NaN
            
            //finish
            state <= 0;
            counter <= 15;
        end
        else if (arg1_e == {25{1'b1}} && arg1_m[37:0] == 0) begin  // arg1 = +/-inf
            if (arg1_s ^ arg2_s)
                res <= {{38{1'b0}}, 1'b1, {25{1'b1}}};
            else
                res <= {{38{1'b0}}, 1'b0, {25{1'b1}}};
            
            // finish
            state <= 0;
            counter <= 15;
        end
        else if (arg2_e == {25{1'b1}} && arg2_m[37:0] == 0) begin  // arg2 = +/-inf
            if (arg1_s ^ arg2_s)
                res <= {{38{1'b0}}, 1'b1, {25{1'b1}}};
            else
                res <= {{38{1'b0}}, 1'b0, {25{1'b1}}};
            
            // finish
            state <= 0;
            counter <= 15;
        end
        
        // arg1 lub arg2 jest subnormalne
        else if (arg1_e == 0 || arg2_e == 0) begin
            // arg1 jest subnormalne
            if (arg1_e == 0) begin
                arg1_m[38] <= 0;
                arg1_e <= -1022;
            end
            // arg2 jest subnormalne
            if (arg2_e == 0) begin
                arg2_m[38] <= 0;
                arg2_e <= -1022;
            end
            // arg1 lub arg2 nie jest subnormalne
            if (arg1_e != 0)
                arg1_e <= arg1_e - 1023;
            if (arg2_e != 0)
                arg2_e <= arg2_e - 1023;
            
            counter <= counter + 1;
        end
        else begin
            arg1_e <= arg1_e - 1023;  // bias = 1023
            arg2_e <= arg2_e - 1023;
            counter <= counter + 1;
        end
    end

end

// 2. normalizacja arg1, które jest subnormalne
// 3. normalizacja arg2, które jest subnormalne
always @(posedge clk) begin
    if (counter == 2) begin
        if (arg1_m[38] == 0) begin
            arg1_m <= (arg1_m << 1);
            arg1_e <= arg1_e - 1;
        end
        else
            counter <= counter + 1;
    end
    else if (counter == 3) begin
        if (arg2_m[38] == 0) begin
            arg2_m <= (arg2_m << 1);
            arg2_e <= arg2_e - 1;
        end
        else
            counter <= counter + 1;
    end
end

// 4. przemnóż mantysy, dodaj eksponenty i ustal znak
always @(posedge clk) begin
    if (counter == 4) begin
        res_e <= arg1_e + arg2_e;
        res_s <= arg1_s ^ arg2_s;
        prod <= arg1_m * arg2_m;
        counter <= counter + 1;        
    end
end

// 5. sprawdź czy wynik subnormalny albo za mały/duży
// arg1_e i arg2_e nie są zbiasowane w tym bloku, ale res jest.
always @(posedge clk) begin
    if (counter == 5) begin
        // overflow
        if (($signed(arg1_e) > 0 || $signed(arg1_e) < -1023) && ($signed(arg2_e) > 0 || $signed(arg1_e) < -1023) && $signed(res_e) < 0) begin
            if (arg1_s ^ arg2_s)
                res <= {{38{1'b0}}, 1'b1, {25{1'b1}}};  // -inf
           else
                res <= {{38{1'b0}}, 1'b0, {25{1'b1}}};  // inf
            
           state <= 2;
           counter <= 15;
        end
       

        // underflow (w tym wynik subnormalny)
        else if ($signed(res_e) < -1022) begin
            // prod udaje się kompensować lekki underflow i daje liczbę subnormalną
            if ($signed(res_e) == -1024 && (prod[77:76] == 2'b11 || prod[77:76] == 2'b10)) begin
                res_e <= res_e + 2;
                prod <= (prod >> 2);
            end

            // prod udaje się kompensować lekki underflow i daje liczbę normalną (prod[77:76] 11 lub 10), a subnormalną dla (prod[77:76] 01)
            else if ($signed(res_e) == -1023) begin
                res_e <= res_e + 1;
                prod <= (prod >> 1);
            end

            else begin
                res <= 0;
                state <= 3;  // sygnał underflow 
                counter <= 15;
            end
        end
       
        else begin
            if (prod[77:76] == 2'b11 || prod[77:76] == 2'b10) begin
                prod <= (prod >> 1);
                res_e <= res_e + 1;
                counter <= counter + 1;
            end
            else begin
                res_e <= res_e;
                counter <= counter + 1;
            end
        end
    end
end

always @(posedge clk) begin
    if (counter == 6) begin
        // liczba subnormalna
        if ($signed(res_e) == -1022 && prod[77:76] == 2'b00)
            res_e <= 0;  // dodaj z powrotem bias
        else
            res_e <= res_e + 1023;
        
        counter <= counter + 1;
    end
end
// 6. zaokrąglij w dół i zapisz
always @(posedge clk) begin
    if (counter == 7) begin
        res <= {prod[75:38], res_s, res_e};
        counter <= 15;  // nieużywana wartość, więc moduł czeka na sygnał ctrl
        state <= 0;  // pomyślnie wykonane mnożenie
    end
end

always @(posedge gpio_latch) begin
    gpio_in_s <= gpio_in;
end

assign gpio_in_s_insp = gpio_in_s;
endmodule
