`ifndef OUT_INTERFACE_SV
`define OUT_INTERFACE_SV
interface out_interface (input logic clk, rst_ni);

// 4 canale de iesire corespunzatoare celor 4 porturi ale switch-ului
logic [3:0]      valid_o;
logic [3:0][7:0] data_o;
logic [3:0]      ready_i;

//initializare semnale la timp 0
initial begin
  ready_i = 0;
end

//clocking block pentru driving
clocking drv_cb @(posedge clk);
    input  valid_o;
    input  data_o;
    output ready_i;
endclocking

//clocking block pentru monitorizare
clocking mon_cb @(posedge clk);
    input  valid_o;
    input  data_o;
    input  ready_i;
endclocking

modport DRV (clocking drv_cb, input rst_ni, clk);
modport MON (clocking mon_cb, input rst_ni, clk);

// --- asertie: daca valid_o[i] este 1 -> datele data_o[i] sa fie valide (sa fie diferite de x si z)
property valid_data_when_valid_asserted(valid_o_i, data_o_i);
    @(posedge clk) disable iff (!rst_ni)
    (valid_o_i) |=> !$isunknown(data_o_i);
endproperty

// instanta asertiei pentru fiecare canal
asertia_canal0: assert property (valid_data_when_valid_asserted(valid_o[0], data_o[0]))
    else $error("INTERFATA_IESIRE: a picat asertia valid_data_when_valid_asserted pe canalul 0");
asertia_canal1: assert property (valid_data_when_valid_asserted(valid_o[1], data_o[1]))
    else $error("INTERFATA_IESIRE: a picat asertia valid_data_when_valid_asserted pe canalul 1");
asertia_canal2: assert property (valid_data_when_valid_asserted(valid_o[2], data_o[2]))
    else $error("INTERFATA_IESIRE: a picat asertia valid_data_when_valid_asserted pe canalul 2");
asertia_canal3: assert property (valid_data_when_valid_asserted(valid_o[3], data_o[3]))
    else $error("INTERFATA_IESIRE: a picat asertia valid_data_when_valid_asserted pe canalul 3");

// cover pentru fiecare canal
valid_data_when_valid_asserted_c0: cover property (valid_data_when_valid_asserted(valid_o[0], data_o[0]));
valid_data_when_valid_asserted_c1: cover property (valid_data_when_valid_asserted(valid_o[1], data_o[1]));
valid_data_when_valid_asserted_c2: cover property (valid_data_when_valid_asserted(valid_o[2], data_o[2]));
valid_data_when_valid_asserted_c3: cover property (valid_data_when_valid_asserted(valid_o[3], data_o[3]));

// ---   datele sa fie nemiscate cat timp validul este 1 si ready este 0
// ---    resetul sa fie cunoscut la fiecare tact (sa fie diferit de x sau z)
// ---    valid si ready sa fie cunoscute la fiecare tact (sa fie diferit de x sau z)

endinterface
`endif