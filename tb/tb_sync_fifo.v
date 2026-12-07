//==============================================================================
// File Name    : tb_sync_fifo.v
// Block Name   : tb_sync_fifo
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
`timescale 1ns/1ps

module tb_sync_fifo;

parameter DATA_WIDTH = 8;
parameter MEM_DEPTH  = 256;

reg clk;
reg rst_n;

reg wr_en;
reg rd_en;
reg [DATA_WIDTH-1:0] wr_data;

wire [DATA_WIDTH-1:0] rd_data;
wire full;
wire empty;

//--------------------------------------------------
// DUT
//--------------------------------------------------

sync_fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .MEM_DEPTH(MEM_DEPTH)
)dut(
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .wr_data(wr_data),
    .rd_data(rd_data),
    .full(full),
    .empty(empty)
);

//--------------------------------------------------
// Clock
//--------------------------------------------------

always #5 clk = ~clk;

//--------------------------------------------------
// Reference Model
//--------------------------------------------------

reg [DATA_WIDTH-1:0] ref_mem [0:1023];

integer wr_ptr_ref;
integer rd_ptr_ref;
integer ref_count;

//--------------------------------------------------

integer cycle;

integer pass_cnt;
integer fail_cnt;

reg [DATA_WIDTH-1:0] expected;

//--------------------------------------------------
// Reset
//--------------------------------------------------

initial begin

    clk=0;

    rst_n=0;

    wr_en=0;
    rd_en=0;
    wr_data=0;

    wr_ptr_ref=0;
    rd_ptr_ref=0;
    ref_count=0;

    pass_cnt=0;
    fail_cnt=0;

    repeat(5) @(posedge clk);

    rst_n=1;

end

//--------------------------------------------------
// Random Generator + Driver + Scoreboard
//--------------------------------------------------

initial begin

    wait(rst_n);

    for(cycle=0;cycle<24;cycle=cycle+1)
    begin

        @(negedge clk);

        //------------------------------------------
        // Random Transaction
        //------------------------------------------

        case($random%3)

        0:
        begin
            wr_en = 1;
            rd_en = 0;
        end

        1:
        begin
            wr_en = 0;
            rd_en = 1;
        end

        default:
        begin
            wr_en = 1;
            rd_en = 1;
        end

        endcase

        //------------------------------------------
        // Prevent illegal accesses
        //------------------------------------------

        if(full)
            wr_en = 0;

        if(empty)
            rd_en = 0;

        //------------------------------------------
        // Random Data
        //------------------------------------------

        wr_data = $random;

        //------------------------------------------
        // Save Expected Data
        //------------------------------------------

        if(wr_en)
        begin

            ref_mem[wr_ptr_ref] = wr_data;

            wr_ptr_ref = wr_ptr_ref + 1;

            ref_count = ref_count + 1;

            $display("[%0t] WRITE  %02h",
                     $time,
                     wr_data);

        end

        //------------------------------------------
        // Expected Read Data
        //------------------------------------------

        if(rd_en)

            expected = ref_mem[rd_ptr_ref];

        @(posedge clk);
        #1;

        //------------------------------------------
        // Scoreboard
        //------------------------------------------

        if(rd_en)
        begin

            if(rd_data===expected)
            begin

                pass_cnt = pass_cnt + 1;

                $display("[%0t] PASS  Expected=%02h Actual=%02h",
                         $time,
                         expected,
                         rd_data);

            end
            else
            begin

                fail_cnt = fail_cnt + 1;

                $display("[%0t] FAIL Expected=%02h Actual=%02h",
                         $time,
                         expected,
                         rd_data);

            end

            rd_ptr_ref = rd_ptr_ref + 1;

            ref_count = ref_count - 1;

        end

    end

    //------------------------------------------
    // Summary
    //------------------------------------------

    $display("\n==============================");
    $display("Simulation Finished");
    $display("==============================");
    $display("PASS = %0d",pass_cnt);
    $display("FAIL = %0d",fail_cnt);

    if(fail_cnt==0)
        $display("TEST PASSED");
    else
        $display("TEST FAILED");

    $finish;

end

//--------------------------------------------------
// Monitor
//--------------------------------------------------

always @(posedge clk)
begin

    $display("T=%0t WR=%b RD=%b FULL=%b EMPTY=%b WDATA=%02h RDATA=%02h",
              $time,
              wr_en,
              rd_en,
              full,
              empty,
              wr_data,
              rd_data);

end

//--------------------------------------------------
// Dump
//--------------------------------------------------

initial begin

    $dumpfile("fifo.vcd");

    $dumpvars(0,tb_sync_fifo);

end

endmodule


