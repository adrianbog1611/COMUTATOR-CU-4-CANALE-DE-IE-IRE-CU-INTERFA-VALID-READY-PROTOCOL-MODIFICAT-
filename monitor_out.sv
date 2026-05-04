`ifndef MONITOR_OUT_SV
`define MONITOR_OUT_SV
//monitorul urmareste traficul de pe interfetele DUT-ului, preia datele verificate si recompune tranzactiile (folosind obiecte ale clasei transaction); in implementarea de fata, datele preluate de pe interfete sunt trimise scoreboardului pentru verificare
//Samples the interface signals, captures into transaction packet and send the packet to scoreboard.

//in macro-ul MON_IF se retine blocul de semnale de unde monitorul extrage datele
`define MON_OUT_IF out_vif.MON.mon_cb
class monitor_out;

  //creating virtual interface handle
  virtual out_interface out_vif;

  //indexul canalului monitorizat (0,1,2 sau 3)
  int canal;

  //se creaza portul prin care monitorul trimite scoreboardului datele colectate de pe interfata DUT-ului sub forma de tranzactii 
  //creating mailbox handle
  mailbox mon2scb;

  //cand se creaza obiectul de tip monitor (in fisierul environment.sv), interfata de pe care acesta colecteaza date este conectata la interfata reala a DUT-ului
  //constructor
  function new(virtual out_interface out_vif, int canal, mailbox mon2scb);
    //getting the interface
    this.out_vif = out_vif;
    this.canal   = canal;
    //getting the mailbox handles from environment 
    this.mon2scb = mon2scb;
  endfunction

  //Samples the interface signal and send the sample packet to scoreboard
  task main;
    forever begin
      //se declara si se creaza obiectul de tip tranzactie care va contine datele preluate de pe interfata
      transaction_out trans;
      trans = new();
      //datele sunt citite pe frontul de ceas, informatiile preluate de pe semnale fiind retinute in obiectul de tip tranzactie
      @(posedge out_vif.clk);
      // monitorizeaza cand valid=1, indiferent de ready — astfel nu se pierd date din FIFO
      if(out_vif.valid_o[canal]) begin
        @(posedge out_vif.clk); // asteapta un ciclu pentru stabilizarea datelor
        trans.valid_o = out_vif.valid_o[canal];
        trans.data_o  = out_vif.data_o[canal];
        trans.ready_i = out_vif.ready_i[canal];
        // dupa ce s-au retinut informatiile referitoare la o tranzactie, continutul obiectului trans se trimite catre scoreboard
        mon2scb.put(trans);
      end
    end
  endtask

endclass
`endif