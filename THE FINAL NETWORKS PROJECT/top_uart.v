module top_uart(
    input MAX10_CLK1_50,
    input [1:0] KEY,
    output UART_TX
);

    wire clk = MAX10_CLK1_50;
    wire reset = ~KEY[0];

    reg [7:0] message [0:5];
    reg [2:0] index = 0;

    initial begin
        message[0] = "H";
        message[1] = "E";
        message[2] = "L";
        message[3] = "L";
        message[4] = "O";
        message[5] = 10;   // newline
    end

    reg tx_start = 0;
    wire tx_done;
    reg [7:0] tx_data;

    uart_tx #(.CLKS_PER_BIT(434)) TX0 (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(UART_TX),
        .tx_done(tx_done)
    );

    reg [23:0] wait_counter = 0;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            index <= 0;
            tx_start <= 0;
        end else begin

            if (tx_done) begin
                tx_start <= 0;
                wait_counter <= wait_counter + 1;

                if (wait_counter == 500000) begin
                    wait_counter <= 0;
                    index <= (index == 5) ? 0 : index + 1;
                end
            end else begin
                if (!tx_start && wait_counter == 0) begin
                    tx_data <= message[index];
                    tx_start <= 1;
                end
            end

        end
    end

endmodule
