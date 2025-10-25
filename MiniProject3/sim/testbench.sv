// - Simulates the complete system for 3.5 seconds (captures 3 pattern iterations)
// - Logs all LED color data to ws2812b_commands.csv for analysis/plotting
// - Generates VCD waveform file for GTKWave viewing
// - Monitors frame transitions and color state changes
//  * Output CSV: frame, pixel_index, time_ns, grb_data_hex, red, green, blue

`timescale 1ns/1ps

module testbench;
    reg clk;
    wire _48b;
    wire LED;
    
    top dut (.clk(clk), ._48b(_48b), .LED(LED));
    //clock
    initial begin
        clk = 0;
        forever #41.67 clk = ~clk;
    end
    
    integer cmd_file;
    integer frame_count = 0;
    reg [5:0] prev_pixel = 6'd63;
    
    initial begin
        cmd_file = $fopen("ws2812b_commands.csv", "w");
        $fdisplay(cmd_file, "frame,pixel_index,time_ns,grb_data_hex,red,green,blue");        
        #5000000; // 5ms simulation time
        $fclose(cmd_file);
        $finish;
    end
    
    // color data tracked when it's loaded into shift register
    reg [23:0] captured_color = 0;
    always @(posedge clk) begin
        if (dut.display_controller_inst.load_sreg) begin
            captured_color <= dut.shift_reg;
        end
    end
    
    always @(posedge dut.display_controller_inst.load_sreg) begin
        // detecting when frame wraps to the next pin
        if (prev_pixel == 6'd63 && dut.display_controller_inst.pixel == 6'd0) begin
            frame_count = frame_count + 1;            
            // only counting 3 frames for simulation
            if (frame_count >= 3) begin
                #10000;
                $fclose(cmd_file);
                $finish;
            end
        end
        prev_pixel <= dut.display_controller_inst.pixel;
        
        if (frame_count < 3) begin
            reg [23:0] pixel_data = captured_color;
            
            $fdisplay(cmd_file, "%0d,%0d,%0d,%06h,%0d,%0d,%0d",
                     frame_count,
                     dut.display_controller_inst.pixel,
                     $time,
                     pixel_data,
                     pixel_data[15:8],   // red 
                     pixel_data[23:16],  // green 
                     pixel_data[7:0]);   // blue
        end
    end
    
    initial begin
        $dumpfile("top.vcd");
        $dumpvars(0, testbench);
        $dumpvars(1, dut._48b);
        $dumpvars(1, dut.display_controller_inst.load_sreg);
        $dumpvars(1, dut.display_controller_inst.pixel);
        $dumpvars(1, dut.shift_reg);  // Monitor the actual shift register
        $dumpvars(1, captured_color); // Monitor our captured color
    end

endmodule