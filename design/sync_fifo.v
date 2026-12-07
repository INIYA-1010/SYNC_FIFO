//==============================================================================
// File Name    : sync_fifo.v
// Block Name   : sync_fifo
// Project      : SYNC_FIFO
// Project Root : /home/nova/Projects/SYNC_FIFO
// Language     : Verilog HDL
//==============================================================================
//
// Description  :
//
//
// Dependencies :
//   None
//
// Author       : INIYAVAN
// Created On   : 17-Jul-2026
//==============================================================================
// Revision History
//------------------------------------------------------------------------------
// Version | Date        | Author     | Description
//------------------------------------------------------------------------------
// 1.0     | 17-Jul-2026 | INIYAVAN | Initial implementation
//==============================================================================

module sync_fifo #(
	parameter MEM_DEPTH   = 	256,
	parameter DATA_WIDTH  = 	8
	)(
	input 				clk,
	input				rst_n,
	input				wr_en,
	input 				rd_en,
	input  	   [DATA_WIDTH - 1:0] 	wr_data,
	output reg [DATA_WIDTH - 1:0]	rd_data,
	output 				full,
	output 				empty
	);

	reg [$clog2(MEM_DEPTH) - 1:0] 	wr_ptr,rd_ptr;
	reg [DATA_WIDTH - 1:0]		fifo [0:MEM_DEPTH - 1];

	always @(posedge clk)
	begin
	if (!rst_n)
		begin
			rd_data 	<= 1'b0;
			wr_ptr  	<= 1'b0;
			rd_ptr  	<= 1'b0;
		end
	else if(wr_en && !full )
		begin
			fifo[wr_ptr]	<= wr_data;
			wr_ptr 		<= wr_ptr + 1;
		end
	end

	always @(posedge clk)
	begin
	if (rd_en && !empty )
		begin
			rd_data 	<= fifo[rd_ptr];
			rd_ptr		<= rd_ptr + 1 ;
		end
	end

	assign full  = ((wr_ptr+1'b1) == rd_ptr);
	assign empty = (wr_ptr == rd_ptr);

endmodule

