`ifndef DRIVER_OUT_SV
`define DRIVER_OUT_SV
//driverul preia datele de la generator, la nivel abstract, si le trimite DUT-ului conform protocolului de comunicatie pe interfata respectiva
//gets the packet from generator and drive the transaction packet items into interface (interface is connected to DUT, so the items driven into interface signal will get driven in to DUT)

//se declara macro-ul DRIV_OUT_IF care va reprezenta interfata pe care driverul va trimite date DUT-ului
`define DRIV_OUT_IF out_vif.DRV.drv_cb
class driver_out;
  
  //used to count the number of transactions
  int no_transactions;

  //indexul canalului pe care acest driver il deserveste (0,1,2 sau 3)
  int canal;
  
  //creating virtual interface handle
  virtual out_interface out_vif;
  
  //se creaza portul prin care driverul primeste datele la nivel abstract
  //creating mailbox handle
  mailbox gen2driv;
  
  //constructor
  function new(virtual out_interface out_vif, int canal, mailbox gen2driv);
    //cand se creaza driverul, interfata pe care acesta trimite datele este conectata la interfata reala a DUT-ului
    //getting the interface
    this.out_vif  = out_vif;
    this.canal    = canal;
    //getting the mailbox handles from environment
    this.gen2driv = gen2driv;
  endfunction
  
  //Reset task — aduce semnalele la valori initiale si asteapta dezactivarea resetului
  task reset;
    wait(!out_vif.rst_ni); // asteapta activarea resetului
    $display("--------- [DRIVER] Reset Started ---------");
    out_vif.ready_i[canal] <= 0; // dezactiveaza ready pe canalul corespunzator
    wait(out_vif.rst_ni); // asteapta dezactivarea resetului
    $display("--------- [DRIVER] Reset Ended ---------");
  endtask
  
  //drives the transaction items to interface signals
  task drive;
    transaction_out trans;
    
    //se asteapta ca modulul sa iasa din reset
    wait(out_vif.rst_ni);
    
    //daca nu are date de la generator, driverul ramane cu executia la linia de mai jos, pana cand primeste respectivele date
    gen2driv.get(trans);

    repeat(trans.delay) 
        @(posedge out_vif.clk);

    // pune ready=1 si asteapta ca DUT-ul sa confirme valid=1 pe acest canal
    out_vif.ready_i[canal] <= 1;
    $display("--------- [DRIVER-TRANSFER: %0d canal: %0d] ---------", no_transactions, canal);
    
    // asteapta pana cand DUT-ul pune valid=1 pe acest canal — confirma ca are date de transmis
    @(posedge out_vif.clk iff out_vif.valid_o[canal]);
    @(posedge out_vif.clk);
    out_vif.ready_i[canal] <= 0; // dezactiveaza ready dupa citirea datelor
    
    $display("-----------------------------------------");
    no_transactions++;
  endtask
  
  //Cele doua fire de executie de mai jos ruleaza in paralel. Dupa ce primul dintre ele se termina al doilea este intrerupt automat. Daca se activeaza reset-ul, nu se mai transmit date.
  task main;
    forever begin
      fork
        //Thread-1: Waiting for reset
        begin
          wait(!out_vif.rst_ni); // linie valabila daca resetul este activ in 0
        end
        //Thread-2: Calling drive task
        begin
          //transmiterea datelor se face permanent, dar este conditionata de primirea datelor de la generator
          forever
            drive();
        end
      join_any
      disable fork;
      reset(); // daca s-a iesit din structura fork-join_any, inseamna ca s-a activat semnalul de reset
    end
  endtask
        
endclass
`endif