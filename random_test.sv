//-------------------------------------------------------------------------
//						www.verificationguide.com
//-------------------------------------------------------------------------
//tranzactiile din acest test se genereaza complet aleatoriu (singura constrangere fiind in fisierul transaction_in.sv, aceasta asigurand functionalitatea corecta a DUT-ului)
`include "environment.sv"
program test(in_interface intf_in, out_interface intf_out);
  
  //declaring environment instance
  environment env;
  
  initial begin
    //creating environment
    env = new(intf_in, intf_out);
    
    //setting the repeat count of generator as 100, means to generate 100 packets
    env.gen_in.trans_cnt = 100;
    
    //seteaza trans_cnt pentru fiecare canal de iesire
    foreach(env.gen_out[i])
      env.gen_out[i].trans_cnt = 100;

    fork
      begin
        forever begin
          @(posedge intf_out.clk);
          // Generam gatuire random (ex: 30% sansa ca ready sa cada in 0) pentru fiecare canal
          if ($urandom_range(1, 100) <= 30) intf_out.ready_i[0] = 1'b0;
          else intf_out.ready_i[0] = 1'b1;

          if ($urandom_range(1, 100) <= 30) intf_out.ready_i[1] = 1'b0;
          else intf_out.ready_i[1] = 1'b1;

          if ($urandom_range(1, 100) <= 30) intf_out.ready_i[2] = 1'b0;
          else intf_out.ready_i[2] = 1'b1;

          if ($urandom_range(1, 100) <= 30) intf_out.ready_i[3] = 1'b0;
          else intf_out.ready_i[3] = 1'b1;
        end
      end
    join_none // Permite simularii sa continue la env.run()
    
    //calling run of env, it interns calls generator and driver main tasks.
    env.run();
  end
endprogram