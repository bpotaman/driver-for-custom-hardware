module gpioemu_tb;

reg n_reset;
reg [15:0] saddress;
reg srd;
reg swr;
reg [31:0] sdata_in;
wire [31:0] sdata_out;
reg [31:0] gpio_in;
reg gpio_latch;
wire [31:0] gpio_out;
reg clk = 0;
wire [31:0] gpio_in_s_insp;
parameter PERIOD = 2;

gpioemu dut(n_reset, 
    saddress, 
    srd,
    swr,
    sdata_in, 
    sdata_out, 
    gpio_in, 
    gpio_latch, 
    gpio_out, 
    clk,
    gpio_in_s_insp
);

always begin
    #(PERIOD/2) clk = ~clk;
end


initial begin
$dumpfile("gpioemu.vcd");
$dumpvars(0, gpioemu_tb);


end

initial begin
    n_reset = 1;
    #1 n_reset = 0;
   
    /* TEST 1: 1.5 * 1.5 */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, {10{1'b1}}};  // lsb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, {10{1'b1}}};  // lsb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    // Ten krok jest dziwny, bo niby
    // skąd wiadomo, że przestał. W skrócie to nie wiem, ale to jest symulator,
    // więc powinno działać. Sterownik będzie sprawdzał rejestr stanu, 
    // żeby się dowiedzieć.
    // Może i da się to zrobić w testbenchu, ale chyba nie warto - sprawdzamy
    // tylko czy hardware działa.
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 1: 1.5 * 1.5", $time);  // pomocne, by znaleźć ten test w GTK wave
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    
    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
   
    # 1 saddress = 12'h2c8;  // odczyt młodszej części
    # 1 srd = 1;
    # 1 srd = 0;
    
    # 1 saddress = 12'h2d0;  // odczyt starszej części
    # 1 srd = 1;
    
    // cleanup
    # 1 srd = 0; saddress = 0; sdata_in = 0; swr = 0;
    
    /* TEST 2: -1.5 * 1.5 */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b1, {15{1'b0}}, {10{1'b1}}};  // lsb liczby -1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby -1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, {10{1'b1}}};  // lsb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;
    $display("[%0t] TEST 2: -1.5 * 1.5", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
    
    /* TEST 3: -1.5 * (-1.5) */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b1, {15{1'b0}}, {10{1'b1}}};  // lsb liczby -1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby -1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b1, {15{1'b0}}, {10{1'b1}}};  // lsb liczby -1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;
    $display("[%0t] TEST 3: -1.5 * (-1.5)", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;

    /* TEST 4 (subnorm * norm = subnorm): 0.5x2^-1022 * 1.5 */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{5{1'b0}}, 1'b0, 1'b0,  {15{1'b0}}, {10{1'b0}}};  // lsb liczby 0.5x2^-1022
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 0.5x2^-1022
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, {10{1'b1}}};  // lsb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;
    $display("[%0t] TEST 4: (subnorm * norm = subnorm)", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;


    /* TEST 5 (subnorm * norm = norm): 0.5x2^-1022 * 1.5x2^10 */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{5{1'b0}}, 1'b0, 1'b0,  {15{1'b0}}, {10{1'b0}}};  // lsb liczby 0.5x2^-1022
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 0.5x2^-1022
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b0, {14{1'b0}}, 11'b10000001001};  // lsb liczby 1.5x2^10
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;
    $display("[%0t] TEST 5: (subnorm * norm = norm)", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
    
    /* TEST 6 (norm * norm = subnorm): 1.75x2^-401 * (-1.75x2^-623) */
    /* --------------------------------------- */
    

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, 10'b1001101110};  // lsb liczby 1.75x2^-401
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {{2{1'b1}}, 30'b0};  // msb liczby 1.75x2^-401
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b1, {16{1'b0}}, 9'b110010000};  // lsb liczby -1.75x2^-623
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {{2{1'b1}}, 30'b0};  // msb liczby -1.75x2^-623
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;
    $display("[%0t] TEST 6: (norm * norm = subnorm)  1.75x2^-400 * (-1.75x2^-623)", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;


    /* TEST 7 (underflow): 1.75x2^-600 * (-1.75x2^-623) */
    /* --------------------------------------- */
    

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b0, {16{1'b0}}, 9'b110100111};  // lsb liczby 1.75x2^-600
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {{2{1'b1}}, 30'b0};  // msb liczby 1.75x2^-600
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b1, {16{1'b0}}, 9'b110010000};  // lsb liczby -1.75x2^-623
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {{2{1'b1}}, 30'b0};  // msb liczby -1.75x2^-623
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;
    $display("[%0t] TEST 7: (underflow)  1.75x2^-600 * (-1.75x2^-623)", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
 

    /* TEST 8 (overflow): 1.5x2^big * (-1.75x2^big) */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{5{1'b0}}, 1'b0, 1'b0, {15{1'b1}}, {10{1'b0}}};  // lsb liczby 0.5x2^big
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 0.5x2^big
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{5{1'b0}}, 1'b1, 1'b0, {15{1'b1}}, {10{1'b0}}};  // lsb liczby -0.75x2^big
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {2'b11, 30'b0};  // msb liczby -0.75x2^big
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    
    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;
    $display("[%0t] TEST 8 (overflow): 1.5x2^big * (-1.75x2^big)", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;



    /* TEST 9: 1.5 * 0 */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, {10{1'b1}}};  // lsb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {32'b0};  // lsb liczby 0
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {32'b0};  // msb liczby 0
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 9: 1.5 * 0", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
    
    /* TEST 10: 1.5 * inf */
    /* --------------------------------------- */

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, {10{1'b1}}};  // lsb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{7{1'b0}}, {25{1'b1}}};  // lsb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {32{1'b0}};  // msb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 10: 1.5 * inf", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
   
    /* TEST 11: -1.5 * inf */
    /* --------------------------------------- */
    
    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b1, {15{1'b0}}, {10{1'b1}}};  // lsb liczby -1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {1'b1, 31'b0};  // msb liczby -1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{7{1'b0}}, {25{1'b1}}};  // lsb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {32{1'b0}};  // msb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 11: -1.5 * inf", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
    
    /* TEST 12: 0 * inf */
    /* --------------------------------------- */

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {32{1'b0}};  // lsb liczby 0
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {32{1'b0}};  // msb liczby 0
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{7{1'b0}}, {25{1'b1}}};  // lsb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {32{1'b0}};  // msb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 12: 0 * inf", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;

    /* TEST 13: -inf * inf */
    /* --------------------------------------- */

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b1, {25{1'b1}}};  // lsb liczby -inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {32{1'b0}};  // msb liczby -inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b0, {25{1'b1}}};  // lsb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {32{1'b0}};  // msb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 13: -inf * inf", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;


    /* TEST 14: NaN * 1.5 */
    /* --------------------------------------- */

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {32{1'b1}};  // lsb liczby NaN
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {32{1'b1}};  // msb liczby NaN
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {{6{1'b0}}, 1'b0, {15{1'b0}}, {10{1'b1}}};  // lsb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {1'b1, 31'b0};  // msb liczby 1.5
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 14: NaN * 1.5", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
    
    /* TEST 15: inf * NaN */
    /* --------------------------------------- */

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {{6{1'b0}}, 1'b0, {25{1'b1}}};  // lsb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {32{1'b0}};  // msb liczby inf
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {32{1'b1}};  // lsb liczby NaN
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {32{1'b0}};  // msb liczby NaN
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 15: inf * NaN", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;
    
    /* TEST 16: 0 * NaN */
    /* --------------------------------------- */

    /* ZAPIS ARGUMENTÓW */
    // zapis młodszej części arg1
    #1 saddress = 12'h2a0;
    sdata_in = {32{1'b0}};  // lsb liczby 0
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg1
    # 1 saddress = 12'h2a8;
    sdata_in = {32{1'b0}};  // msb liczby 0
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis młodszej części arg2
    #1 saddress = 12'h2b0;
    sdata_in = {32{1'b1}};  // lsb liczby NaN
    # 1 swr = 1;
    # 1 swr = 0;

    // zapis starszej części arg2
    # 1 saddress = 12'h2b8;
    sdata_in = {32{1'b0}};  // msb liczby NaN
    # 1 swr = 1;
    # 1 swr = 0;

    // wykonaj obliczenie, czyli wpis jedynki pod adres 2d8
    # 1 saddress = 12'h2d8;
    # 1 sdata_in = 1;
    # 1 swr = 1;
    # 1 swr = 0;
    

    // wpisz 0 w rejestr kontrolny, aby moduł przeszedł do stanu bezczynności
    # 20 saddress = 12'h2d8;  // dajmy czas, żeby wykonał działanie
    $display("[%0t] TEST 16: 0 * NaN", $time);
    # 1 sdata_in = 0;
    # 1 swr = 1;
    # 1 swr = 0;

    /* ODCZYT WYNIKU */
    /* na razie niepotrzebny */

    // cleanup
    # 1 saddress = 0; sdata_in = 0; swr = 0;


    # 1000 $finish;
end

endmodule
