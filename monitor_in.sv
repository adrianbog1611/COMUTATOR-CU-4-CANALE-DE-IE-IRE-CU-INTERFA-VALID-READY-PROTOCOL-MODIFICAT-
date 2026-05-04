`ifndef MONITOR_IN_SV
`define MONITOR_IN_SV
//monitorul urmareste traficul de pe interfetele DUT-ului, preia datele verificate si recompune tranzactiile (folosind obiecte ale clasei transaction); in implementarea de fata, datele preluate de pe interfete sunt trimise scoreboardului pentru verificare
//Samples the interface signals, captures into transaction packet and send the packet to scoreboard.

//in macro-ul MON_IF se retine blocul de semnale de unde monitorul extrage datele
`define MON_IN_IF in_vif.MON.mon_cb
class monitor_in;

  //creating virtual interface handle
  virtual in_interface in_vif;

  //se creaza portul prin care monitorul trimite scoreboardului datele colectate de pe interfata DUT-ului sub forma de tranzactii 
  //creating mailbox handle
  mailbox mon2scb;

  //colectorul de coverage pentru interfata de intrare
  coverage_in coverage_collector;

  //cand se creaza obiectul de tip monitor (in fisierul environment.sv), interfata de pe care acesta colecteaza date este conectata la interfata reala a DUT-ului
  //constructor
  function new(virtual in_interface in_vif, mailbox mon2scb);
    //getting the interface
    this.in_vif = in_vif;
    //getting the mailbox handles from environment 
    this.mon2scb = mon2scb;
    //se creaza colectorul de coverage pentru interfata de intrare
    coverage_collector = new();
  endfunction

  //Samples the interface signal and send the sample packet to scoreboard
  task main;
    forever begin
      //se declara si se creaza obiectul de tip tranzactie care va contine datele preluate de pe interfata
      transaction_in trans;
      trans = new();
      //datele sunt citite pe frontul de ceas, informatiile preluate de pe semnale fiind retinute in obiectul de tip tranzactie
      @(posedge in_vif.clk);
      if(in_vif.valid_i && in_vif.ready_o) begin
        @(posedge in_vif.clk); // asteapta un ciclu pentru stabilizarea datelor
        trans.valid_i = in_vif.valid_i;
        trans.data_i  = in_vif.data_i;
        // dupa ce s-au retinut informatiile referitoare la o tranzactie, continutul obiectului trans se trimite catre scoreboard
        mon2scb.put(trans);
        //se colecteaza coverage-ul pentru interfata de intrare
        coverage_collector.sample_function(trans);
      end
    end
  endtask

endclass
`endif