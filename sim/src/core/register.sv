module Register #(
    
    parameter WIDTH = 8,
    parameter INITIAL_STATE = 0

    )(

    input logic clk, r,

    input logic bus_we, bus_oe,

    inout wire [WIDTH-1:0] bus,
    output logic [WIDTH-1:0] data_direct

    );

    logic [WIDTH-1:0] data;

    assign data_direct = data;
    assign bus = bus_oe ? data : 'z;
    
    always @(posedge clk) begin
        
        if (r) begin
            data <= INITIAL_STATE;
        end else if (bus_we) begin
            data <= bus;
        end

    end

endmodule

module Register_IOSplit #( // Splits IN & OUT Data in Half
    
    parameter WIDTH = 8,
    parameter INITIAL_STATE = 0

    )(

    input logic clk, r,

    input logic byte_low_high_e,
    input logic bus_we, bus_oe,

    inout wire [(WIDTH/2)-1:0] bus,
    output logic [(WIDTH/2)-1:0] data_direct

    );

    logic [WIDTH-1:0] data_full;

    assign data_direct = !byte_low_high_e ? data_full[(WIDTH/2)-1:0] : data_full[WIDTH-1:WIDTH/2];

    Register #(WIDTH/2, INITIAL_STATE) low    (clk, r, bus_we && !byte_low_high_e, bus_oe && !byte_low_high_e, bus, data_full[(WIDTH/2)-1:0]);
    Register #(WIDTH/2, INITIAL_STATE) high   (clk, r, bus_we && byte_low_high_e, bus_oe && byte_low_high_e, bus, data_full[WIDTH-1:WIDTH/2]);

endmodule

module Register_ISplit_OFULL_LIBUFF #( // Splits IN Data in Half, OUT Data in Full ... LOW IN Data Buffered untill High Written
    
    parameter WIDTH = 8,
    parameter INITIAL_STATE = 0

    )(

    input logic clk, r,

    input logic byte_low_high_e,
    input logic bus_we, bus_oe,

    inout wire [(WIDTH/2)-1:0] bus,
    output logic [WIDTH-1:0] data_direct

    );

    wire [(WIDTH/2)-1:0] bus_low;
    logic [(WIDTH/2)-1:0] bus_low_buffer;

    assign bus = bus_oe ? bus_low : 'z;
    assign bus_low = bus_we && byte_low_high_e ? bus_low_buffer : 'z;

    Register #(WIDTH/2, INITIAL_STATE) low    (clk, r, bus_we && byte_low_high_e, bus_oe && !byte_low_high_e, bus_low, data_direct[(WIDTH/2)-1:0]);
    Register #(WIDTH/2, INITIAL_STATE) high   (clk, r, bus_we && byte_low_high_e, bus_oe && byte_low_high_e, bus, data_direct[WIDTH-1:WIDTH/2]);

    always @(posedge clk) begin
        
        if (bus_we && !byte_low_high_e) begin
            bus_low_buffer <= bus;
        end

    end

endmodule
