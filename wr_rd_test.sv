//-------------------------------------------------------------------------
//						www.verificationguide.com
//-------------------------------------------------------------------------
//testul alterneaza intre tranzactii de scriere (valid_i=1) si ne-scriere (valid_i=0), cu date care acopera toate bin-urile de coverage
`include "environment.sv"
program test(in_interface intf_in, out_interface intf_out);
  
  //clasa extinsa din transaction_in pentru a controla direct valid_i si data_i
  class my_trans extends transaction_in;
    
    bit [2:0] count;
    
    function void pre_randomize();
      valid_i.rand_mode(0);
      data_i.rand_mode(0);
      //se selecteaza cu probabilitate de 50% daca memoria va fi doar citita sau doar scrisa pe parcursul testului
      if(count % 2 == 0) begin
        valid_i = 1;
        // date care acopera toate bin-urile: 0, 42, 85, 170, 255
        case((count/2) % 5)
          0: data_i = {2'b00, 8'd0};
          1: data_i = {2'b00, 8'd42};
          2: data_i = {2'b00, 8'd85};
          3: data_i = {2'b00, 8'd170};
          4: data_i = {2'b00, 8'd255};
        endcase
      end 
      else begin
        valid_i = 0; // ciclu fara scriere
        data_i  = 0;
      end
      count++;
    endfunction
    
  endclass
    
  //declaring environment instance
  environment env;
  my_trans my_tr;
  
  initial begin
    //creating environment
    env = new(intf_in, intf_out);
    
    my_tr = new();
    
    //setting the repeat count of generator as 20, means to generate 20 packets
    env.gen_in.trans_cnt = 20;
    
    //seteaza trans_cnt pentru fiecare canal de iesire
    foreach(env.gen_out[i])
      env.gen_out[i].trans_cnt = 20;
    
    env.gen_in.trans = my_tr;
    
    //calling run of env, it interns calls generator and driver main tasks.
    env.run();
  end
endprogram