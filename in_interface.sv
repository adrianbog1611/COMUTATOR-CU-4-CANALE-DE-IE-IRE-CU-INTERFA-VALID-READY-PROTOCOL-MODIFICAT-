`ifndef IN_INTERFACE_SV
`define IN_INTERFACE_SV
interface in_interface (input logic clk, rst_ni);

logic valid_i;
logic [9:0] data_i;
logic ready_o;

//initializare semnale la timp 0
initial begin
  valid_i = 0;
  data_i  = 0;
end

//clocking block pentru driving
clocking drv_cb @(posedge clk);
    output valid_i;
    output data_i;
    input ready_o;
endclocking

//clocking block pentru monitor
clocking mon_cb @(posedge clk);
    input  valid_i;
    input  data_i;
    input  ready_o;
endclocking

modport DRV (clocking drv_cb, input rst_ni, clk);
modport MON (clocking mon_cb, input rst_ni, clk);

// --- asertie: daca valid este 1 -> datele sa fie valide (sa fie diferite de x si z)
property valid_data_when_valid_asserted;
    @(posedge clk) disable iff (!rst_ni)
    (valid_i) |=> !$isunknown(data_i);
endproperty

asertia_valid_data_when_valid_asserted: assert property (valid_data_when_valid_asserted)
    else $error("INTERFATA_INTRARE: a picat asertia asertia_valid_data_when_valid_asserted");

valid_data_when_valid_asserted_c: cover property (valid_data_when_valid_asserted);

// --- daca valid este 1, validul nu devine 0 pana cand ready este 1
property data_stable_until_ready;
    @(posedge clk) disable iff (!rst_ni)
    $fell(valid_i) |-> $past(ready_o);
endproperty

assert_data_stable_until_ready: assert property (data_stable_until_ready)
    else $error("INTERFATA_INTRARE: datele s-au schimbat cat timp valid=1 si ready=0");

data_stable_until_ready_c: cover property (data_stable_until_ready);

// --- datele sa fie nemiscate cat timp validul este 1 si ready este 0
property data_stable_when_valid_not_ready;
  @(posedge clk) disable iff (!rst_ni)
  (valid_i && !ready_o) |=> $stable(data_i);
endproperty

asertia_data_stable_when_valid_not_ready: assert property (data_stable_when_valid_not_ready)
  else $error("INTERFATA_INTRARE: datele s-au schimbat cat timp valid=1 si ready=0");

data_stable_when_valid_not_ready_c: cover property (data_stable_when_valid_not_ready);
  
// --- resetul sa fie cunoscut la fiecare tact (sa fie diferit de x sau z)
property rst_known;
  @(posedge clk)
  !$isunknown(rst_ni);
endproperty

asertia_rst_known: assert property (rst_known)
  else $error("INTERFATA_INTRARE: semnalul de reset (rst_ni) are valoare necunoscuta (X sau Z)");

rst_known_c: cover property (rst_known);

// --- valid si ready sa fie cunoscute la fiecare tact (sa fie diferit de x sau z)
property valid_ready_known;
  @(posedge clk) disable iff (!rst_ni)
  !$isunknown({valid_i, ready_o}); 
endproperty

asertia_valid_ready_known: assert property (valid_ready_known)
  else $error("INTERFATA_INTRARE: valid_i sau ready_o au valoare necunoscuta (X sau Z)");

valid_ready_known_c: cover property (valid_ready_known);

endinterface
`endif