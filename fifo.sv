// Example RTL only. Replace with the actual FIFO implementation.
module fifo (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       wr_en,
    input  logic       rd_en,
    input  logic [7:0] data_in,
    output logic [7:0] data_out,
    output logic       full,
    output logic       empty
);
    timeunit 1ns;
    timeprecision 1ps;

    logic [7:0] mem [0:7];
    logic [2:0] wr_ptr, rd_ptr;
    logic [3:0] used; // Internal RTL state; not a DUT port.
    logic do_write, do_read;

    assign full     = (used == 4'd8);
    assign empty    = (used == 4'd0);
    assign do_write = wr_en && !full;
    assign do_read  = rd_en && !empty;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr   <= '0;
            rd_ptr   <= '0;
            used     <= '0;
            data_out <= '0;
        end else begin
            if (do_write) begin
                mem[wr_ptr] <= data_in;
                wr_ptr      <= wr_ptr + 3'd1;
            end
            if (do_read) begin
                data_out <= mem[rd_ptr];
                rd_ptr   <= rd_ptr + 3'd1;
            end
            case ({do_write, do_read})
                2'b10: used <= used + 4'd1;
                2'b01: used <= used - 4'd1;
                default: ;
            endcase
        end
    end
endmodule
