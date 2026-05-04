module fifo_manager#(
 parameter FIFO_DEPTH = 6
)
(
 input                        rst_ni,
 input                        clk_i,
 input                        wr_i,
 input                        rd_i,
 
 output  reg [$clog2(FIFO_DEPTH)-1:0]  cnt_wr_o,
 output  reg [$clog2(FIFO_DEPTH)-1:0]  cnt_rd_o,
 output  reg                           fifo_full_o,
 output  reg                           fifo_empty_o,
 output  reg [$clog2(FIFO_DEPTH):0]    fifo_elements,
 output                                fifo_full_wire_o
);
reg fifo_full_wire;
reg fifo_empty_wire;

assign fifo_full_wire_o = fifo_full_wire;

//fifo full
always @(*) begin
  if(~rst_ni)
       fifo_full_wire = 0;
  else if(fifo_elements == FIFO_DEPTH)
        fifo_full_wire = 1;
  else 
        fifo_full_wire = 0;
end 
always @(posedge clk_i or negedge rst_ni) begin
  if(~rst_ni)
      fifo_full_o <= 0;
  else 
      fifo_full_o <= fifo_full_wire;
end
//cnt_wr_o
always @(posedge clk_i or negedge rst_ni) begin
  if(~rst_ni)
      cnt_wr_o <= 0;
  else if (wr_i && !fifo_full_wire)
      cnt_wr_o <= (cnt_wr_o + 'b1)%FIFO_DEPTH;
  else 
      cnt_wr_o <= cnt_wr_o;
end
//cnt_rd_o
always @(posedge clk_i or negedge rst_ni) begin
  if(~rst_ni)
      cnt_rd_o <= 0;
  else if(rd_i && !fifo_empty_wire)
      cnt_rd_o <= (cnt_rd_o +1)%FIFO_DEPTH;
  else 
      cnt_rd_o <= cnt_rd_o;
end
//fifo_elements
always @(posedge clk_i or negedge rst_ni) begin 
   if(~rst_ni)
       fifo_elements <= 0;
   else if(!rd_i || (rd_i && fifo_empty_wire)) begin
           if(wr_i && !fifo_full_wire)
              fifo_elements <= fifo_elements + 1;  
        end
   else begin
        if (~wr_i || (wr_i && fifo_full_wire))
            fifo_elements <= fifo_elements - 1;
        else
            fifo_elements <= fifo_elements;
end
end
//fifo_empty_o
always @(*) begin 
  if(~rst_ni)
      fifo_empty_wire = 1;
  else if(fifo_elements == 0)
      fifo_empty_wire = 1;
  else 
      fifo_empty_wire = 0;
end
always @(posedge clk_i or negedge rst_ni) begin
  if(~rst_ni)
      fifo_empty_o <= 1;
  else 
      fifo_empty_o <= fifo_empty_wire;
end
endmodule