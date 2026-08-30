module capture_controller
(
    input  wire        clk,
    input  wire        rst_n,

    //==========================================================
    // Configuration
    //==========================================================
    input  wire        capture_enable_i,
    input  wire        window_mode_i,      // 0 = Sample Mode
                                          // 1 = Time Mode

    input  wire [31:0] window_size_i,      // Number of events
    input  wire [31:0] window_time_i,

    //==========================================================
    // Event Compare
    //==========================================================
    input  wire        event_match_i,

    //==========================================================
    // Output
    //==========================================================
    output reg         capture_valid_o
);

    //==========================================================
    // Internal counters
    //==========================================================
    reg [31:0] sample_counter;
    reg [31:0] time_counter;

    //==========================================================
    // Previous event_match_i
    // Used for rising-edge detection
    //==========================================================
    reg event_match_d;

    //==========================================================
    // Rising-edge detection
    //==========================================================
    wire event_match_pulse;

    assign event_match_pulse = event_match_i & ~event_match_d;


    //==========================================================
    // Sequential logic
    //==========================================================
    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            sample_counter  <= 32'd0;
            time_counter    <= 32'd0;
            event_match_d   <= 1'b0;
            capture_valid_o <= 1'b0;
        end
        else
        begin
            //==================================================
            // Save current event_match for next-cycle
            // rising-edge detection
            //==================================================
            event_match_d <= event_match_i;

            //==================================================
            // Default
            //==================================================
            capture_valid_o <= 1'b0;


            //==================================================
            // Capture disabled
            //==================================================
            if (!capture_enable_i)
            begin
                sample_counter <= 32'd0;
                time_counter   <= 32'd0;
            end


            //==================================================
            // SAMPLE WINDOW MODE
            // window_mode_i = 0
            //==================================================
            else if (!window_mode_i)
            begin
                // A new matched event
                if (event_match_pulse)
                begin
                    // Make sure window size is non-zero
                    if (window_size_i != 32'd0)
                    begin
                        // Capture while counter is below
                        // programmed window size
                        if (sample_counter < window_size_i)
                        begin
                            sample_counter  <= sample_counter + 32'd1;
                            capture_valid_o <= 1'b1;
                        end
                    end
                end
            end


            //==================================================
            // TIME WINDOW MODE
            // window_mode_i = 1
            //==================================================
            else
            begin
                //================================================
                // Run time window
                //================================================
                if (window_time_i != 32'd0)
                begin
                    if (time_counter < window_time_i)
                    begin
                        time_counter <= time_counter + 32'd1;

                        // Capture matched events
                        if (event_match_pulse)
                        begin
                            capture_valid_o <= 1'b1;
                        end
                    end
                    else
                    begin
                        // Restart time window
                        time_counter <= 32'd0;
                    end
                end
                else
                begin
                    // No time window programmed
                    time_counter <= 32'd0;
                end
            end
        end
    end

endmodule



