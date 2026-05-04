//-------------------------------------------------------------------------
//						www.verificationguide.com
//-------------------------------------------------------------------------
`ifndef GENERATOR_IN_SV
`define GENERATOR_IN_SV
class generator_in;
  
  //clasa contine doua atribute de tipul "transaction"
  rand transaction_in trans, tr;
  
  //repeat_count arata numarul de tranzactii care vor fi generate
  int  trans_cnt;
  
  //tipul de date mailbox, care poate fi vazut ca o structura de tip coada, reprezinta "portul" prin care generatorul trimite date driver-ului.
  //mailbox, to generate and send the packet to driver
  mailbox gen2driv;
  
  //event pentru sincronizarea cu environment-ul dupa terminarea generarii
  event gen_ended;
  
  //constructor
  function new(mailbox gen2driv, event gen_ended);
    //getting the mailbox handle from env, in order to share the transaction packet between the generator and driver, the same mailbox is shared between both.
    this.gen2driv  = gen2driv;
    this.gen_ended = gen_ended;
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
    ->gen_ended; // semnalizeaza ca generatorul a terminat
    
  endtask
  
endclass
`endif