`ifndef SCOREBOARD_SV
`define SCOREBOARD_SV
//-------------------------------------------------------------------------
//						www.verificationguide.com
//-------------------------------------------------------------------------
//scoreboardul preia datele de la monitor si verifica acuratetea acestora; pentru a se face aceasta verificare, in scoreboard este implementata functionalitatea DUT-ului; intrarile pe care le primeste DUT-ul sunt preluate de catre monitor si transmise scoreboardului; comparandu-se iesirile monitorului si ale scoreboardului se poate determina daca acestea functioneaza corect
//the scoreboard gets the packet from monitor, generates the expected result and compares with the actual result recived from Monitor

class scoreboard;

  //se declara portul prin care scoreboardul primeste date de la monitor; daca sunt mai multe monitoare, se pot declara mai multe porturi de acest tip
  //creating mailbox handle — cate un mailbox pentru fiecare canal de iesire
  mailbox mon2scb[4];

  //used to count the number of transactions
  int no_transactions;

  //se declara si se creaza colectorul de coverage
  coverage_out colector_coverage;

  //constructor
  function new(mailbox mon2scb[4]);
    //getting the mailbox handles from environment 
    foreach(mon2scb[i])
      this.mon2scb[i] = mon2scb[i];
    colector_coverage = new();
  endfunction

  //stores data and compare data_o with expected data for each channel
  task main;
    transaction_out trans;
    forever begin
      #10; // delay mic pentru verificare frecventa a mailbox-ului
      //se preiau datele de la fiecare monitor in parte
      foreach(mon2scb[i]) begin
        // procesa TOATE tranzactiile disponibile in mailbox, nu doar una
        while(mon2scb[i].num() > 0) begin
          mon2scb[i].get(trans);
          //mai jos se gaseste implementarea unui checker
          if(trans.valid_o) begin
            $display("[SCB-PASS] Canal = %0d \t data_o = %0h", i, trans.data_o);
            //daca tranzactia s-a executat cu succes, se colecteaza coverage-ul
            colector_coverage.sample_function(trans);
          end
          no_transactions++;
        end
      end
    end
  endtask

endclass
`endif