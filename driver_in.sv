`ifndef DRIVER_IN_SV
`define DRIVER_IN_SV
//driverul preia datele de la generator, la nivel abstract, si le trimite DUT-ului conform protocolului de comunicatie pe interfata respectiva
//gets the packet from generator and drive the transaction paket items into interface (interface is connected to DUT, so the items driven into interface signal will get driven in to DUT) 

// //se declara macro-ul DRIV_IF care va reprezenta interfata pe care driverul va trimite date DUT-ului
`define DRIV_IF in_vif.DRV.drv_cb
class driver_in;
  
  //used to count the number of transactions
  int no_transactions;
  
  //creating virtual interface handle
  virtual in_interface in_vif;
  
  //se creaza portul prin care driverul primeste datele la nivel abstract de la DUT
  //creating mailbox handle
  mailbox gen2driv;
  
  //constructor
  function new(virtual in_interface in_vif,mailbox gen2driv);
    //cand se creaza driverul, interfata pe care acesta trimite datele este conectata la interfata reala a DUT-ului
    //getting the interface
    this.in_vif = in_vif;
    //getting the mailbox handles from  environment 
    this.gen2driv = gen2driv;
  endfunction
  
  task reset;
    @(posedge in_vif.rst_ni); // asteapta dezactivarea resetului (trece din 0 in 1)
    in_vif.DRV.drv_cb.valid_i <= 0;
    in_vif.DRV.drv_cb.data_i  <= 0;
    //aaddr, rd_wr
  endtask

  task driving;
    //preluam tranzactia din mailbox  
    transaction_in trans;
    gen2driv.get(trans);

    $display("%0t--------- [DRIVER-STARTED: %0d] ---------",$time, no_transactions);

    repeat (trans.delay) 
      @(posedge in_vif.clk);
    
    in_vif.DRV.drv_cb.valid_i <= 1;
    in_vif.DRV.drv_cb.data_i <= trans.data_i;// se transmit cate 2 biti, unul pentru adresa si altul pentru data
    // asteapta pana cand DUT-ul accepta datele (ready_o=1)
    @(posedge in_vif.clk iff in_vif.ready_o);
    in_vif.DRV.drv_cb.valid_i <= 0;
    in_vif.DRV.drv_cb.data_i <= 0;

    no_transactions ++;
  endtask

  task main;
      forever begin
        while (in_vif.rst_ni == 0) // asteapta cat timp resetul este activ
          @(posedge in_vif.clk);

        fork
          //Asteapta reset
          begin
            reset();
          end

          //Driving de pachete
          begin
            driving();
          end
        join_any
        disable fork;

      end
  endtask
endclass
`undef DRIV_IF
`endif