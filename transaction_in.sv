//aici se declara tipul de data folosit pentru a stoca datele vehiculate intre generator si driver; monitorul, de asemenea, preia datele de pe interfata, le recompune folosind un obiect al acestui tip de data, si numai apoi le proceseaza
`ifndef TRANSACTION_IN_SV
`define TRANSACTION_IN_SV
class transaction_in;
  //se declara atributele clasei
  //campurile declarate cu cuvantul cheie rand vor primi valori aleatoare la aplicarea functiei randomize()
  rand bit       valid_i;
  rand bit [9:0] data_i;
       bit       ready_o;

  int trans_no;
  rand int delay;

  //constrangerile reprezinta un tip de membru al claselor din SystemVerilog, pe langa atribute si metode
  //constrangerile sunt aplicate de catre compilator atunci cand atributele clasei primesc valori aleatoare in urma folosirii functiei randomize
  constraint delay_constr { delay >= 0 && delay < 20; }
  //extern constraint data_c;

  //aceasta functie este apelata dupa aplicarea functiei randomize() asupra obiectelor apartinand acestei clase
  //aceasta functie afiseaza valorile aleatorizate ale atributelor clasei
  function void display();
    $display("--------------- Transactia nr. : %0d ---------------", trans_no);
    $display("valid_i = %0b", valid_i);
    $display("data_i = %0h", data_i);
    $display("ready_o = %0b", ready_o);
    $display("delay = %0b", delay);
  endfunction

  //operator de copiere a unui obiect intr-un alt obiect (deep copy)
  function transaction_in do_copy();
    transaction_in trans;
    trans = new();
    trans.valid_i  = this.valid_i;
    trans.data_i   = this.data_i;
    trans.ready_o  = this.ready_o;
    trans.delay    = this.delay;
    trans.trans_no = this.trans_no;
    return trans;
  endfunction
endclass
`endif