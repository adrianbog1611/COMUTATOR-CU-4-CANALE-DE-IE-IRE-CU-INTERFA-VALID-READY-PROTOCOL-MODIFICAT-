//aici se declara tipul de data folosit pentru a stoca datele vehiculate intre generator si driver; monitorul, de asemenea, preia datele de pe interfata, le recompune folosind un obiect al acestui tip de data, si numai apoi le proceseaza
`ifndef TRANSACTION_OUT_SV
`define TRANSACTION_OUT_SV
class transaction_out;
  //se declara atributele clasei
  //campurile declarate cu cuvantul cheie rand vor primi valori aleatoare la aplicarea functiei randomize()
  bit             valid_o;
  bit [7:0]       data_o;
  rand bit        ready_i;

  int trans_no;
  rand int delay;

  //constrangerile reprezinta un tip de membru al claselor din SystemVerilog, pe langa atribute si metode
  //constrangerile sunt aplicate de catre compilator atunci cand atributele clasei primesc valori aleatoare in urma folosirii functiei randomize
  constraint delay_constr { delay == 0; }

  //aceasta functie este apelata dupa aplicarea functiei randomize() asupra obiectelor apartinand acestei clase
  //aceasta functie afiseaza valorile aleatorizate ale atributelor clasei
  function void display();
    $display("--------------- Transactia nr. : %0d ---------------", trans_no);
    $display("valid_o = %0b", valid_o);
    $display("data_o = %0h", data_o);
    $display("ready_i = %0b", ready_i);
    $display("delay = %0b", delay);
  endfunction

  //operator de copiere a unui obiect intr-un alt obiect (deep copy)
  function transaction_out do_copy();
    transaction_out trans;
    trans = new();
    trans.valid_o  = this.valid_o;
    trans.data_o   = this.data_o;
    trans.ready_i  = this.ready_i;
    trans.delay    = this.delay;
    trans.trans_no = this.trans_no;
    return trans;
  endfunction
endclass
`endif