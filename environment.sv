//-------------------------------------------------------------------------
//						www.verificationguide.com
//-------------------------------------------------------------------------
//in mediul de verificare se instantiaza toate componentele de verificare
`ifndef ENVIRONMENT_SV
`define ENVIRONMENT_SV

`include "transaction_in.sv"
`include "transaction_out.sv"
`include "generator_in.sv"
`include "generator_out.sv"
`include "driver_in.sv"
`include "driver_out.sv"
`include "coverage_in.sv"
`include "coverage_out.sv"
`include "monitor_in.sv"
`include "monitor_out.sv"
`include "scoreboard.sv"

class environment;
  
  //componentele de verificare sunt declarate
  //generator and driver instance
  generator_in  gen_in;
  generator_out gen_out[4];
  driver_in     driv_in;
  driver_out    driv_out[4];
  monitor_in    mon_in;
  monitor_out   mon_out[4];
  scoreboard    scb;
  
  //mailbox handle's
  mailbox gen2driv_in;
  mailbox gen2driv_out[4];
  mailbox input_mon2scb;
  mailbox mon2scb[4];
  
  //event for synchronization between generator and test
  event gen_ended;
  
  //virtual interface
  virtual in_interface  in_vif;
  virtual out_interface out_vif;
  
  //constructor
  function new(virtual in_interface in_vif, virtual out_interface out_vif);
    //get the interface from test
    this.in_vif  = in_vif;
    this.out_vif = out_vif;
    
    //creating the mailbox (Same handle will be shared across generator and driver)
    gen2driv_in   = new();
    input_mon2scb = new();
    foreach(gen2driv_out[i]) gen2driv_out[i] = new();
    foreach(mon2scb[i])      mon2scb[i]      = new();
    
    //componentele de verificare sunt create
    //creating generator and driver
    gen_in  = new(gen2driv_in, gen_ended);
    driv_in = new(in_vif, gen2driv_in);

    //monitorul de intrare — urmareste traficul pe interfata de intrare
    mon_in  = new(in_vif, input_mon2scb);

    foreach(gen_out[i])  gen_out[i]  = new(gen2driv_out[i]);
    foreach(driv_out[i]) driv_out[i] = new(out_vif, i, gen2driv_out[i]);
    foreach(mon_out[i])  mon_out[i]  = new(out_vif, i, mon2scb[i]);

    scb = new(mon2scb);
  endfunction
  
  //
  task pre_test();
    driv_in.reset();
  endtask
  
  task test();
    fork 
      gen_in.main();
      driv_in.main();
      mon_in.main();
      foreach(gen_out[i])  gen_out[i].main();
      foreach(driv_out[i]) driv_out[i].main();
      foreach(mon_out[i])  mon_out[i].main();
      scb.main();      
    join_any
  endtask
  
  task post_test();
    wait(gen_ended.triggered);
    //se urmareste ca toate datele generate sa fie transmise la DUT si sa ajunga si la scoreboard
    wait(gen_in.trans_cnt == driv_in.no_transactions);
    // asteapta extra ca scoreboard-ul sa proceseze toate datele ramase in FIFO
    #2000;
  endtask  
  
  function void report();
    scb.colector_coverage.print_coverage();
  endfunction
  
  //run task
  task run;
    pre_test();
    // $stop; <-- Atentie: comentat, altfel nu ruleaza simularea!
    test();
    post_test();
    report();
    //linia de mai jos este necesara pentru ca simularea sa se termine
    $finish;
  endtask
  
endclass
`endif