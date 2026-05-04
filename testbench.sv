//-------------------------------------------------------------------------
//				www.verificationguide.com   testbench.sv
//-------------------------------------------------------------------------
//tbench_top or testbench top, this is the top most file, in which DUT(Design Under Test) and Verification environment are connected. 
//-------------------------------------------------------------------------

//including interface and testcase files
`include "in_interface.sv"
`include "out_interface.sv"

//-------------------------[NOTE]---------------------------------
//Particular testcase can be run by uncommenting, and commenting the rest
//`include "random_test.sv"
//`include "wr_rd_test.sv"
//`include "default_rd_test.sv"
//----------------------------------------------------------------

module testbench;
  
  //clock and reset signal declaration
  bit clk;
  bit reset;
  
  //clock generation
  always #5 clk = ~clk;
  
  //reset Generation
  initial begin
    reset = 0; // rst_ni=0 — reset activ
    #15 reset = 1; // rst_ni=1 — functionare normala
  end
  
  //creatinng instance of interface, inorder to connect DUT and testcase
  in_interface  intf_in(clk, reset);
  out_interface intf_out(clk, reset);
  
  //Testcase instance, interface handle is passed to test as an argument
  test t1(intf_in, intf_out);
  
  //DUT instance, interface signals are connected to the DUT ports
  switch DUT (
    .rst_ni(reset),
    .clk_i(clk),
    .valid_i(intf_in.valid_i),
    .data_i(intf_in.data_i),
    .ready_o(intf_in.ready_o),
    .valid_o(intf_out.valid_o),
    .data_o(intf_out.data_o),
    .ready_i(intf_out.ready_i)
  );

/*
initial begin
    // Asteptam iesirea din reset
    @(posedge reset);
    #10;
    
    fork
      begin
        // Rulam la infinit, in paralel cu testul
        forever begin
          @(posedge clk);
          // Generam gatuire random (aprox 30% sansa ca ready sa cada in 0) pe fiecare canal
          if ($urandom_range(1, 100) <= 30) force intf_out.ready_i[0] = 1'b0;
          else release intf_out.ready_i[0];

          if ($urandom_range(1, 100) <= 30) force intf_out.ready_i[1] = 1'b0;
          else release intf_out.ready_i[1];

          if ($urandom_range(1, 100) <= 30) force intf_out.ready_i[2] = 1'b0;
          else release intf_out.ready_i[2];

          if ($urandom_range(1, 100) <= 30) force intf_out.ready_i[3] = 1'b0;
          else release intf_out.ready_i[3];
        end
      end
    join_none // Lasa simularea sa ruleze mai departe
  end
*/

  bind switch sva_checker_out u_sva (
    .clk(clk_i), .rst_ni(rst_ni), 
    .valid_o(valid_o), .ready_i(ready_i), .data_o(data_o)
  );
  
  //enabling the wave dump
  initial begin 
    $dumpfile("dump.vcd"); $dumpvars;
  end
endmodule


module sva_checker_out(
  input clk, 
  input rst_ni,
  input [3:0] valid_o,
  input [3:0] ready_i,
  input [3:0][7:0] data_o
);

  // ====================================================================
  // 1. Daca valid este 1 -> datele sa fie valide (diferite de X si Z)
  // ====================================================================
  property valid_data_when_valid_asserted(v, d);
    @(posedge clk) disable iff (!rst_ni)
    (v) |=> !$isunknown(d);
  endproperty

  asertia_valid_data_c0: assert property (valid_data_when_valid_asserted(valid_o[0], data_o[0])) 
    else $error("Ch0: Valid e 1, dar datele au valoare X sau Z!");
  asertia_valid_data_c1: assert property (valid_data_when_valid_asserted(valid_o[1], data_o[1])) 
    else $error("Ch1: Valid e 1, dar datele au valoare X sau Z!");
  asertia_valid_data_c2: assert property (valid_data_when_valid_asserted(valid_o[2], data_o[2])) 
    else $error("Ch2: Valid e 1, dar datele au valoare X sau Z!");
  asertia_valid_data_c3: assert property (valid_data_when_valid_asserted(valid_o[3], data_o[3])) 
    else $error("Ch3: Valid e 1, dar datele au valoare X sau Z!");

  // ====================================================================
  // 2. Daca valid este 1, validul nu devine 0 pana cand ready este 1
  // ====================================================================
  property data_stable_until_ready(v, r);
    @(posedge clk) disable iff (!rst_ni)
    $fell(v) |-> $past(r);
  endproperty

  asertia_valid_fall_c0: assert property (data_stable_until_ready(valid_o[0], ready_i[0])) 
    else $error("Ch0: Valid a picat in 0 fara ca ready sa fi fost 1!");
  asertia_valid_fall_c1: assert property (data_stable_until_ready(valid_o[1], ready_i[1])) 
    else $error("Ch1: Valid a picat in 0 fara ca ready sa fi fost 1!");
  asertia_valid_fall_c2: assert property (data_stable_until_ready(valid_o[2], ready_i[2])) 
    else $error("Ch2: Valid a picat in 0 fara ca ready sa fi fost 1!");
  asertia_valid_fall_c3: assert property (data_stable_until_ready(valid_o[3], ready_i[3])) 
    else $error("Ch3: Valid a picat in 0 fara ca ready sa fi fost 1!");

  // ====================================================================
  // 3. Datele sa fie nemiscate cat timp validul este 1 si ready este 0
  // ====================================================================
  property data_stable(v, r, d);
    @(posedge clk) disable iff (!rst_ni)
    (v && !r) |=> $stable(d);
  endproperty

  asertia_data_c0: assert property (data_stable(valid_o[0], ready_i[0], data_o[0])) 
    else $error("Ch0: Datele s-au schimbat cat timp valid=1 si ready=0!");
  asertia_data_c1: assert property (data_stable(valid_o[1], ready_i[1], data_o[1])) 
    else $error("Ch1: Datele s-au schimbat cat timp valid=1 si ready=0!");
  asertia_data_c2: assert property (data_stable(valid_o[2], ready_i[2], data_o[2])) 
    else $error("Ch2: Datele s-au schimbat cat timp valid=1 si ready=0!");
  asertia_data_c3: assert property (data_stable(valid_o[3], ready_i[3], data_o[3])) 
    else $error("Ch3: Datele s-au schimbat cat timp valid=1 si ready=0!");

  // ====================================================================
  // 4. Valid si ready sa fie cunoscute (sa fie diferit de X sau Z)
  // ====================================================================
  property valid_ready_known(v, r);
    @(posedge clk) disable iff (!rst_ni)
    !$isunknown({v, r}); 
  endproperty

  asertia_vr_x_c0: assert property (valid_ready_known(valid_o[0], ready_i[0])) 
    else $error("Ch0: valid sau ready au valoare necunoscuta (X/Z)!");
  asertia_vr_x_c1: assert property (valid_ready_known(valid_o[1], ready_i[1])) 
    else $error("Ch1: valid sau ready au valoare necunoscuta (X/Z)!");
  asertia_vr_x_c2: assert property (valid_ready_known(valid_o[2], ready_i[2])) 
    else $error("Ch2: valid sau ready au valoare necunoscuta (X/Z)!");
  asertia_vr_x_c3: assert property (valid_ready_known(valid_o[3], ready_i[3])) 
    else $error("Ch3: valid sau ready au valoare necunoscuta (X/Z)!");

  // ====================================================================
  // 5. Resetul sa fie cunoscut (sa fie diferit de X sau Z)
  // ====================================================================
  property rst_known;
    @(posedge clk)
    !$isunknown(rst_ni);
  endproperty

  asertia_rst_known_out: assert property (rst_known) 
    else $error("Semnalul de reset (rst_ni) are valoare necunoscuta (X/Z)!");

endmodule