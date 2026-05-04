`ifndef GENERATOR_OUT_SV
`define GENERATOR_OUT_SV
//-------------------------------------------------------------------------
//						www.verificationguide.com
//-------------------------------------------------------------------------
class generator_out;
  
  //clasa contine doua atribute de tipul "transaction"
  rand transaction_out trans, tr;

  //trans_cnt arata numarul de tranzactii care vor fi generate
  int trans_cnt;
  
  //tipul de date mailbox, care poate fi vazut ca o structura de tip coada, reprezinta "portul" prin care generatorul trimite date driver-ului.
  //mailbox, to generate and send the packet to driver
  mailbox gen2driv;
  
  //constructor
  function new(mailbox gen2driv);
    //getting the mailbox handle from env, in order to share the transaction packet between the generator and driver, the same mailbox is shared between both.
    this.gen2driv = gen2driv;
    //se creaza obiectul de tranzactie care va fi randomizat si copiat
    trans = new();
  endfunction

  //generatorul aleatorizeaza si transmite spre exterior prin "portul" de tip mailbox continutul tranzactiilor (al caror numar este egal cu repeat_count)
  //main task, generates(create and randomizes) the repeat_count number of transaction packets and puts into mailbox
  task main();
    repeat(trans_cnt) begin
    	if( !trans.randomize() ) 
          $fatal("Gen:: trans randomization failed");
    	//se copiaza tranzactia randomizata intr-un nou obiect si se trimite in mailbox
    	tr = trans.do_copy();
    	gen2driv.put(tr);
    end
  endtask
  
endclass
`endif