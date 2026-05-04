//-------------------------------------------------------------------------
//						www.verificationguide.com
//-------------------------------------------------------------------------
//testele contin unul sau mai multe scenarii de verificare; testele instantiaza mediul de verificare (a se vedea linia 28); testele sunt pornite din testbench
`include "environment.sv"
program test(in_interface intf_in, out_interface intf_out);
  
  class my_trans extends transaction_in;
    
    bit [2:0] count;
    
    //in cadrul acestui test, se doreste ca sa nu primeasca valori aleatorii campurile valid_i si data_i (astfel, putem zice ca avem de-a face cu un text directionat spre a testa DUT-ul doar in modul de citire)
    function void pre_randomize();
      valid_i.rand_mode(0);
      data_i.rand_mode(0);
        valid_i = 1;
        // toate pe canalul 0, date care acopera toate bin-urile: 0, 42, 85, 170, 255
        case(count % 5)
          0: data_i = {2'b00, 8'd0};
          1: data_i = {2'b00, 8'd42};
          2: data_i = {2'b00, 8'd85};
          3: data_i = {2'b00, 8'd170};
          4: data_i = {2'b00, 8'd255};
        endcase
      count++;
    endfunction
    
  endclass
    
  environment env;
  my_trans my_tr;
  
  initial begin
    env = new(intf_in, intf_out);
    my_tr = new();
    
    //setting the repeat count of generator as 15, means to generate 15 packets
    env.gen_in.trans_cnt = 15;
    
    //seteaza trans_cnt pentru fiecare canal de iesire
    foreach(env.gen_out[i])
      env.gen_out[i].trans_cnt = 15;
    
    env.gen_in.trans = my_tr;
    env.run();
  end
endprogram