// SPDX-License-Identifier: GPL-3.0-or-later
// Board wiring adapted from Arcade-IGSPGM by Martin Donlon, 2026.
// Pocket integration by EmDav.
import system_consts::*;
`default_nettype none

module core_top (
input   wire            clk_74a,
input   wire            clk_74b,

inout   wire    [7:0]   cart_tran_bank2,
output  wire            cart_tran_bank2_dir,
inout   wire    [7:0]   cart_tran_bank3,
output  wire            cart_tran_bank3_dir,
inout   wire    [7:0]   cart_tran_bank1,
output  wire            cart_tran_bank1_dir,
inout   wire    [7:4]   cart_tran_bank0,
output  wire            cart_tran_bank0_dir,
inout   wire            cart_tran_pin30,
output  wire            cart_tran_pin30_dir,
output  wire            cart_pin30_pwroff_reset,
inout   wire            cart_tran_pin31,
output  wire            cart_tran_pin31_dir,

input   wire            port_ir_rx,
output  wire            port_ir_tx,
output  wire            port_ir_rx_disable,

inout   wire            port_tran_si,
output  wire            port_tran_si_dir,
inout   wire            port_tran_so,
output  wire            port_tran_so_dir,
inout   wire            port_tran_sck,
output  wire            port_tran_sck_dir,
inout   wire            port_tran_sd,
output  wire            port_tran_sd_dir,

output  wire    [21:16] cram0_a,
inout   wire    [15:0]  cram0_dq,
input   wire            cram0_wait,
output  wire            cram0_clk,
output  wire            cram0_adv_n,
output  wire            cram0_cre,
output  wire            cram0_ce0_n,
output  wire            cram0_ce1_n,
output  wire            cram0_oe_n,
output  wire            cram0_we_n,
output  wire            cram0_ub_n,
output  wire            cram0_lb_n,

output  wire    [21:16] cram1_a,
inout   wire    [15:0]  cram1_dq,
input   wire            cram1_wait,
output  wire            cram1_clk,
output  wire            cram1_adv_n,
output  wire            cram1_cre,
output  wire            cram1_ce0_n,
output  wire            cram1_ce1_n,
output  wire            cram1_oe_n,
output  wire            cram1_we_n,
output  wire            cram1_ub_n,
output  wire            cram1_lb_n,

output  wire    [12:0]  dram_a,
output  wire    [1:0]   dram_ba,
inout   wire    [15:0]  dram_dq,
output  wire    [1:0]   dram_dqm,
output  wire            dram_clk,
output  wire            dram_cke,
output  wire            dram_ras_n,
output  wire            dram_cas_n,
output  wire            dram_we_n,

output  wire    [16:0]  sram_a,
inout   wire    [15:0]  sram_dq,
output  wire            sram_oe_n,
output  wire            sram_we_n,
output  wire            sram_ub_n,
output  wire            sram_lb_n,

input   wire            vblank,

output  wire            dbg_tx,
input   wire            dbg_rx,
output  wire            user1,
input   wire            user2,
inout   wire            aux_sda,
output  wire            aux_scl,
output  wire            vpll_feed,

output  wire    [23:0]  video_rgb,
output  wire            video_rgb_clock,
output  wire            video_rgb_clock_90,
output  wire            video_de,
output  wire            video_skip,
output  wire            video_vs,
output  wire            video_hs,

output  wire            audio_mclk,
input   wire            audio_adc,
output  wire            audio_dac,
output  wire            audio_lrck,

output  wire            bridge_endian_little,
input   wire    [31:0]  bridge_addr,
input   wire            bridge_rd,
output  reg     [31:0]  bridge_rd_data,
input   wire            bridge_wr,
input   wire    [31:0]  bridge_wr_data,

input   wire    [31:0]  cont1_key,
input   wire    [31:0]  cont2_key,
input   wire    [31:0]  cont3_key,
input   wire    [31:0]  cont4_key,
input   wire    [31:0]  cont1_joy,
input   wire    [31:0]  cont2_joy,
input   wire    [31:0]  cont3_joy,
input   wire    [31:0]  cont4_joy,
input   wire    [15:0]  cont1_trig,
input   wire    [15:0]  cont2_trig,
input   wire    [15:0]  cont3_trig,
input   wire    [15:0]  cont4_trig
);

// ---------------------------------------------------------------- safe tie-offs
assign port_ir_tx = 1'b0;
assign port_ir_rx_disable = 1'b1;
assign bridge_endian_little = 1'b0;
assign cart_tran_bank3 = 8'hzz;  assign cart_tran_bank3_dir = 1'b0;
assign cart_tran_bank2 = 8'hzz;  assign cart_tran_bank2_dir = 1'b0;
assign cart_tran_bank1 = 8'hzz;  assign cart_tran_bank1_dir = 1'b0;
assign cart_tran_bank0 = 4'hf;   assign cart_tran_bank0_dir = 1'b1;
assign cart_tran_pin30 = 1'b0;   assign cart_tran_pin30_dir = 1'bz;
assign cart_pin30_pwroff_reset = 1'b0;
assign cart_tran_pin31 = 1'bz;   assign cart_tran_pin31_dir = 1'b0;
assign port_tran_so = 1'bz;      assign port_tran_so_dir = 1'b0;
assign port_tran_si = 1'bz;      assign port_tran_si_dir = 1'b0;
assign port_tran_sck = 1'bz;     assign port_tran_sck_dir = 1'b0;
assign port_tran_sd = 1'bz;      assign port_tran_sd_dir = 1'b0;




assign dbg_tx = 1'bZ; assign user1 = 1'bZ; assign aux_scl = 1'bZ; assign vpll_feed = 1'bZ;

wire clk_sys, clk_arm25, clk_sdr, clk_sdr_capture, clk_vid, clk_vid_90, pll_locked, init_done;
mf_pllbase pll(.refclk(clk_74a),.rst(1'b0),.outclk_0(clk_sys),.outclk_1(clk_sdr),
    .outclk_2(clk_vid),.outclk_3(clk_vid_90),.outclk_4(clk_sdr_capture),.outclk_5(clk_arm25),.locked(pll_locked));
reg [1:0] mem_ready = 0;
always @(posedge clk_74a) mem_ready <= {mem_ready[0], init_done & pll_locked};
wire target_read, stream_loaded, read_error;
wire [31:0] file_offset, target_length;
wire [7:0] core_r, core_g, core_b;
wire core_hb, core_vb, core_hs, core_vs, core_ce_pix;
wire [15:0] pcm;
wire        reset_n;
wire [31:0] cmd_bridge_rd_data;
wire        ld_boot_done = mem_ready[1];
wire        status_boot_done  = ld_boot_done;
// APF can enter run mode while the PGM CPUs remain in reset for loading.
wire        status_setup_done = ld_boot_done;
wire        status_running    = reset_n;

wire        dataslot_requestread;      wire [15:0] dataslot_requestread_id;
wire        dataslot_requestwrite;     wire [15:0] dataslot_requestwrite_id;  wire [31:0] dataslot_requestwrite_size;
wire        dataslot_update;           wire [15:0] dataslot_update_id;        wire [31:0] dataslot_update_size;
wire        dataslot_allcomplete;
wire [31:0] rtc_epoch_seconds, rtc_date_bcd, rtc_time_bcd;  wire rtc_valid;
wire        savestate_start, savestate_load;
wire        savestate_start_ack, savestate_start_busy, savestate_start_ok, savestate_start_err;
wire        savestate_load_ack, savestate_load_busy, savestate_load_ok, savestate_load_err;
wire        osnotify_inmenu;
wire        target_dataslot_ack, target_dataslot_done;  wire [2:0] target_dataslot_err;
wire [31:0] target_buffer_param_struct, target_buffer_resp_struct;
wire  [9:0] datatable_addr;  wire datatable_wren;  wire [31:0] datatable_data, datatable_q;

core_bridge_cmd icb (
    .clk ( clk_74a ), .reset_n ( reset_n ),
    .bridge_endian_little ( bridge_endian_little ),
    .bridge_addr ( bridge_addr ), .bridge_rd ( bridge_rd ), .bridge_rd_data ( cmd_bridge_rd_data ),
    .bridge_wr ( bridge_wr ), .bridge_wr_data ( bridge_wr_data ),
    .status_boot_done ( status_boot_done ), .status_setup_done ( status_setup_done ), .status_running ( status_running ),
    .dataslot_requestread ( dataslot_requestread ), .dataslot_requestread_id ( dataslot_requestread_id ),
    .dataslot_requestread_ack ( 1'b1 ), .dataslot_requestread_ok ( 1'b1 ),
    .dataslot_requestwrite ( dataslot_requestwrite ), .dataslot_requestwrite_id ( dataslot_requestwrite_id ),
    .dataslot_requestwrite_size ( dataslot_requestwrite_size ),
    .dataslot_requestwrite_ack ( 1'b1 ), .dataslot_requestwrite_ok ( 1'b1 ),
    .dataslot_update ( dataslot_update ), .dataslot_update_id ( dataslot_update_id ), .dataslot_update_size ( dataslot_update_size ),
    .dataslot_allcomplete ( dataslot_allcomplete ),
    .rtc_epoch_seconds ( rtc_epoch_seconds ), .rtc_date_bcd ( rtc_date_bcd ), .rtc_time_bcd ( rtc_time_bcd ), .rtc_valid ( rtc_valid ),
    .savestate_supported ( 1'b0 ), .savestate_addr ( 32'd0 ), .savestate_size ( 32'd0 ), .savestate_maxloadsize ( 32'd0 ),
    .savestate_start ( savestate_start ), .savestate_start_ack ( savestate_start_ack ), .savestate_start_busy ( savestate_start_busy ),
    .savestate_start_ok ( savestate_start_ok ), .savestate_start_err ( savestate_start_err ),
    .savestate_load ( savestate_load ), .savestate_load_ack ( savestate_load_ack ), .savestate_load_busy ( savestate_load_busy ),
    .savestate_load_ok ( savestate_load_ok ), .savestate_load_err ( savestate_load_err ),
    .osnotify_inmenu ( osnotify_inmenu ),
    .target_dataslot_read ( target_read ), .target_dataslot_write ( 1'b0 ),
    .target_dataslot_getfile ( 1'b0 ), .target_dataslot_openfile ( 1'b0 ),
    .target_dataslot_ack ( target_dataslot_ack ), .target_dataslot_done ( target_dataslot_done ), .target_dataslot_err ( target_dataslot_err ),
    .target_dataslot_id ( 16'd1 ), .target_dataslot_slotoffset ( file_offset ),
    .target_dataslot_bridgeaddr ( 32'd0 ), .target_dataslot_length ( target_length ),
    .target_buffer_param_struct ( target_buffer_param_struct ), .target_buffer_resp_struct ( target_buffer_resp_struct ),
    .datatable_addr ( 10'd3 ), .datatable_wren ( 1'b0 ),
    .datatable_data ( 32'd0 ), .datatable_q ( datatable_q )
);

always @* bridge_rd_data = cmd_bridge_rd_data;
wire rom_load_busy = !stream_loaded;
wire rom_data_wait;
wire rom_data_strobe;
wire [7:0] rom_data;

wire rom_set_map_base;
wire [3:0] rom_base_idx;
wire [31:0] rom_map_base;

board_cfg_t board_cfg;
wire supported = board_cfg.game >= GAME_KOV2 && board_cfg.game <= GAME_DWPC && board_cfg.flags == 0;

reg cart_present;
reg [23:0] cart_tile_base;
reg [23:0] cart_prog_base;
reg [23:0] cart_music_base;

reg [1:0] apf_run = 0;
// The APF holds the BCD payload stable after its RTC notification.
reg rtc_toggle = 0;
reg [2:0] rtc_sync = 0;
reg [64:0] game_rtc = 0;
always @(posedge clk_74a) if (rtc_valid) rtc_toggle <= ~rtc_toggle;
always @(posedge clk_sys) begin
    rtc_sync <= {rtc_sync[1:0], rtc_toggle};
    if (rtc_sync[2] != game_rtc[64])
        game_rtc <= {rtc_sync[2], 8'h00, 4'd0, rtc_time_bcd[27:24] + 4'd1,
                     rtc_date_bcd[23:0], rtc_time_bcd[23:0]};
end
always @(posedge clk_sys) apf_run <= {apf_run[0], reset_n};
wire workram_ready;
wire reset = !workram_ready || !apf_run[1] || rom_load_busy || !supported;
reg [31:0] pgm_slot_size = 0;
always @(posedge clk_74a) begin
    if (bridge_wr && bridge_addr == 32'hF0000020) pgm_slot_size <= bridge_wr_data;
    if (dataslot_update && dataslot_update_id == 16'd1) pgm_slot_size <= dataslot_update_size;
end

pgm_slot_stream stream(.bridge_clk(clk_74a), .sys_clk(clk_sys), .pll_locked(mem_ready[1]),
    .all_complete(dataslot_allcomplete), .slot_size(pgm_slot_size), .bridge_wr, .bridge_addr,
    .bridge_data(bridge_wr_data), .target_read, .file_offset, .target_length,
    .target_ack(target_dataslot_ack), .target_done(target_dataslot_done), .target_error(target_dataslot_err),
    .stream_loaded, .read_error, .byte_strobe(rom_data_strobe), .byte_data(rom_data), .byte_wait(rom_data_wait));
wire [26:0] sdr_ch1_addr, sdr_ch2_addr, sdr_ch4_addr, sdr_ch5_addr;
wire sdr_ch1_req, sdr_ch2_req, sdr_ch4_req, sdr_ch5_req;
wire sdr_ch1_ack, sdr_ch2_ack, sdr_ch4_ack, sdr_ch5_ack;
wire [31:0] sdr_ch1_dout;

wire [63:0] sdr_ch2_dout;

wire [63:0] sdr_ch3_dout;
wire sdr_ch3_ack;

wire [63:0] sdr_ch4_dout;

wire [63:0] sdr_ch5_dout;   // sprite A-ROM (colour)

wire [26:0] sdr_cpu_addr, sdr_rom_addr;
wire [15:0] sdr_cpu_din, sdr_rom_din;
wire [1:0] sdr_cpu_be, sdr_rom_be;
wire sdr_cpu_req, sdr_rom_req;
wire sdr_cpu_rw, sdr_rom_rw;

wire [26:0] sdr_ch3_addr = rom_load_busy ? sdr_rom_addr : sdr_cpu_addr;
wire [15:0] sdr_ch3_din = sdr_rom_din;
wire [63:0] sdr_cpu_dout;
wire bios_req, sdr_cpu_ack;
wire [1:0] sdr_ch3_be = rom_load_busy ? sdr_rom_be : 2'b00;
wire sdr_ch3_req = rom_load_busy ? sdr_rom_req : bios_req;

wire sdr_rom_ack = rom_load_busy ? sdr_ch3_ack : sdr_rom_req;
wire sdr_ch3_rnw = rom_load_busy ? sdr_rom_rw  : 1;

pgm_pocket_sdram sdram
(
    .clk_capture(clk_sdr_capture),
    .init(~pll_locked),        // reset to initialize RAM
    .clk(clk_sdr), .init_done(init_done),         // clock 64MHz

    .doRefresh(core_vb),

    .SDRAM_DQ(dram_dq),    // 16 bit bidirectional data bus
    .SDRAM_A(dram_a),     // 13 bit multiplexed address bus
    .SDRAM_DQML(dram_dqm[0]),  // two byte masks
    .SDRAM_DQMH(dram_dqm[1]),  //
    .SDRAM_BA(dram_ba),    // two banks
    .SDRAM_nCS(),   // a single chip select
    .SDRAM_nWE(dram_we_n),   // write enable
    .SDRAM_nRAS(dram_ras_n),  // row address select
    .SDRAM_nCAS(dram_cas_n),  // columns address select
    .SDRAM_CKE(dram_cke),   // clock enable
    .SDRAM_CLK(dram_clk),   // clock for chip

    .ch1_addr(sdr_ch1_addr),    // 25 bit address for 8bit mode. addr[0] = 0 for 16bit mode for correct operations.
    .ch1_dout(sdr_ch1_dout),    // data output to cpu
    .ch1_req(sdr_ch1_req),     // request
    .ch1_ack(sdr_ch1_ack),

    .ch2_addr(27'd0),
    .ch2_dout(),
    .ch2_req(1'b0),
    .ch2_ack(),

    .ch3_addr(sdr_ch3_addr),
    .ch3_dout(sdr_ch3_dout),
    .ch3_din(sdr_ch3_din),
    .ch3_be(sdr_ch3_be),
    .ch3_req(sdr_ch3_req),
    .ch3_rnw(sdr_ch3_rnw),     // 1 - read, 0 - write
    .ch3_ack(sdr_ch3_ack),

    .ch4_addr(sdr_ch4_addr),
    .ch4_dout(sdr_ch4_dout),
    .ch4_req(sdr_ch4_req),
    .ch4_ack(sdr_ch4_ack),

    .ch5_addr(sdr_ch5_addr),
    .ch5_dout(sdr_ch5_dout),
    .ch5_req(sdr_ch5_req),
    .ch5_ack(sdr_ch5_ack)
);
ddr_if ddr_host(), ddr_romload_loader(), ddr_f2(), cpu_bus(), runtime_bus();
ddr_if loader_prot(), loader_sound(), audio_bus(), sound_host();
pgm_type2_load_split split(.loader(ddr_romload_loader), .prot(loader_prot), .sound(loader_sound));
ddr_mux arm_cpu(.clk(clk_sys), .x(runtime_bus), .a(ddr_f2), .b(cpu_bus));
ddr_mux protect_bus(.clk(clk_sys), .x(ddr_host), .a(runtime_bus), .b(loader_prot));
ddr_mux sound_bus(.clk(clk_sys), .x(sound_host), .a(audio_bus), .b(loader_sound));
pgm_pocket_ddr protect_memory(.clk(clk_sys), .reset(!pll_locked), .bus(ddr_host), .*);
pgm_pocket_ddr #(.PAGE(8'h3d)) sound_memory(.clk(clk_sys), .reset(!pll_locked), .bus(sound_host),
    .cram0_a(cram1_a), .cram0_dq(cram1_dq), .cram0_wait(cram1_wait), .cram0_clk(cram1_clk),
    .cram0_adv_n(cram1_adv_n), .cram0_cre(cram1_cre), .cram0_ce0_n(cram1_ce0_n), .cram0_ce1_n(cram1_ce1_n),
    .cram0_oe_n(cram1_oe_n), .cram0_we_n(cram1_we_n), .cram0_ub_n(cram1_ub_n), .cram0_lb_n(cram1_lb_n));
pgm_type2_cpu_rom main_rom(.clk(clk_sys), .enable(!rom_load_busy), .req(sdr_cpu_req), .addr(sdr_cpu_addr),
    .ack(sdr_cpu_ack), .data(sdr_cpu_dout), .sdr_req(bios_req), .sdr_ack(sdr_ch3_ack), .sdr_data(sdr_ch3_dout), .bus(cpu_bus));
wire [31:0] audio_addr = sdr_ch2_addr[25] ? {8'h3d,sdr_ch2_addr[23:0]} :
    (32'h3dc00000 + {11'd0,(sdr_ch2_addr[20:0] ^ 21'h100000)});
pgm_type2_line_reader sound_rom(.clk(clk_sys), .enable(!rom_load_busy), .req(sdr_ch2_req), .addr(audio_addr),
    .ack(sdr_ch2_ack), .data(sdr_ch2_dout), .bus(audio_bus));
rom_loader rom_loader(
    .sys_clk(clk_sys),

    .ioctl_wr(rom_data_strobe),
    .ioctl_data(rom_data),
    .ioctl_wait(rom_data_wait),

    .sdr_addr(sdr_rom_addr),
    .sdr_data(sdr_rom_din),
    .sdr_be(sdr_rom_be),
    .sdr_req(sdr_rom_req),
    .sdr_ack(sdr_rom_ack),
    .sdr_rw(sdr_rom_rw),

    .ddr(ddr_romload_loader),

    .board_cfg(board_cfg),

    .set_map_base(rom_set_map_base),
    .map_base(rom_map_base),
    .base_idx(rom_base_idx)
);

reg prev_rom_load_busy;

always_ff @(posedge clk_sys) begin
    prev_rom_load_busy <= rom_load_busy;

    if (rom_load_busy & ~prev_rom_load_busy) begin
        cart_present <= 0;
    end

    if (rom_set_map_base) begin
        case (rom_base_idx)
            1: begin
                cart_prog_base <= rom_map_base[23:0];
                cart_present <= 1;
            end
            2: begin
                cart_tile_base <= rom_map_base[23:0];
                cart_present <= 1;
            end
            3: begin
                cart_music_base <= rom_map_base[23:0];
                cart_present <= 1;
            end
            default: begin end
        endcase
    end
end

wire [15:0] pad[0:3];
assign {pad[3],pad[2],pad[1],pad[0]} = {cont4_key[15:0],cont3_key[15:0],cont2_key[15:0],cont1_key[15:0]};
wire [9:0] joystick[0:3];
wire [3:0] start, coin;
genvar p;
generate for (p=0;p<4;p=p+1) begin : controls
    reg [15:0] meta=0, key=0;
    always @(posedge clk_sys) begin meta <= pad[p]; key <= meta; end
    assign joystick[p] = {key[9:4], key[0],key[1],key[2],key[3]};
    assign start[p] = key[15];
    coin_pulse coin_stretch(.clk(clk_sys), .vblank(core_vb), .button(key[14]), .pulse(coin[p]));
end
endgenerate
// The first region in the Gladiator slot file is the 68000 BIOS. Its
// payload begins at file offset 11, after the configuration and region header.
reg [19:0] diag_file_position = 20'b1;
reg [63:0] diag_file_bytes = 0, diag_write_words = 0;
reg [3:0] diag_write_seen = 0;
reg diag_last_rom_req = 0;
always @(posedge clk_sys) begin
    if (!pll_locked) begin
        diag_file_position <= 20'b1;
        diag_write_seen <= 0;
        diag_last_rom_req <= 0;
    end else begin
        if (rom_data_strobe && !diag_file_position[19]) begin
            diag_file_position <= {diag_file_position[18:0],1'b0};
            diag_file_bytes <= {diag_file_bytes[55:0],rom_data};
        end
        diag_last_rom_req <= sdr_rom_req;
        if (rom_load_busy && sdr_rom_req != diag_last_rom_req && !sdr_rom_rw &&
            sdr_rom_addr[26:3] == 0 && !sdr_rom_addr[0] && sdr_rom_be == 2'b11) begin
            case (sdr_rom_addr[2:1])
                2'd0: begin diag_write_words[63:48] <= sdr_rom_din; diag_write_seen[0] <= 1; end
                2'd1: begin diag_write_words[47:32] <= sdr_rom_din; diag_write_seen[1] <= 1; end
                2'd2: begin diag_write_words[31:16] <= sdr_rom_din; diag_write_seen[2] <= 1; end
                2'd3: begin diag_write_words[15:0]  <= sdr_rom_din; diag_write_seen[3] <= 1; end
            endcase
        end
    end
end
// BIOS slot bytes are little-endian within each 16-bit SDRAM word.
wire [63:0] diag_file_words;
assign diag_file_words = {
    diag_file_bytes[55:48], diag_file_bytes[63:56],
    diag_file_bytes[39:32], diag_file_bytes[47:40],
    diag_file_bytes[23:16], diag_file_bytes[31:24],
    diag_file_bytes[7:0],   diag_file_bytes[15:8]};
wire diag_fetch_seen;
wire [23:0] diag_fetch_addr;
reg diag_vector_pending, diag_vector_seen;
reg [63:0] diag_vector_line;
// Sample on the same acknowledged clock edge used by the 68000 ROM cache.
always @(posedge clk_sys) begin
    if (reset) begin
        diag_vector_seen <= 0;
        diag_vector_pending <= 0;
        diag_vector_line <= 0;
    end else if (!diag_vector_seen && !rom_load_busy) begin
        if (sdr_cpu_req != sdr_cpu_ack && sdr_cpu_addr == 0)
            diag_vector_pending <= 1;
        if (diag_vector_pending && sdr_cpu_req == sdr_cpu_ack) begin
            diag_vector_seen <= 1;
            diag_vector_pending <= 0;
            diag_vector_line <= sdr_cpu_dout;
        end
    end
end

PGM #(.ENABLE_SAVESTATES(1'b0)) pgm_inst(
    .sram_power_reset(!pll_locked), .workram_ready,
    .sram_a, .sram_dq, .sram_oe_n, .sram_we_n, .sram_ub_n, .sram_lb_n,
    .clk_50m(clk_sys),
    .clk_arm25(clk_arm25),
    .reset(reset),

    .pause(1'b0),

    .nvram_wr(1'b0),
    .nvram_addr(17'd0),
    .nvram_data(8'd0),
    .nvram_q(),

    .game(board_cfg.game),
    .board_flags(8'd0),

    .ce_pixel(core_ce_pix),
    .hsync(core_hs),
    .hblank(core_hb),
    .vsync(core_vs),
    .vblank(core_vb),
    .red(core_r),
    .green(core_g),
    .blue(core_b),

    .dipswitch(8'h00),
    .region(8'hff),

    .joystick_p1(joystick[0]),
    .joystick_p2(joystick[1]),
    .joystick_p3(joystick[2]),
    .joystick_p4(joystick[3]),

    .start(start),
    .coin(coin),

    .audio_out(pcm),

    .diag_fetch_seen, .diag_fetch_addr,
    .sdr_cpu_addr(sdr_cpu_addr),
    .sdr_cpu_q(sdr_cpu_dout),
    .sdr_cpu_req(sdr_cpu_req),
    .sdr_cpu_ack(sdr_cpu_ack),

    .sdr_tile_addr(sdr_ch1_addr),
    .sdr_tile_q(sdr_ch1_dout),
    .sdr_tile_req(sdr_ch1_req),
    .sdr_tile_ack(sdr_ch1_ack),

    .sdr_audio_addr(sdr_ch2_addr),
    .sdr_audio_q(sdr_ch2_dout),
    .sdr_audio_req(sdr_ch2_req),
    .sdr_audio_ack(sdr_ch2_ack),

    .cart_present,
    .cart_prog_base,
    .cart_tile_base,
    .cart_music_base,

    .sdr_sprite_addr(sdr_ch4_addr),
    .sdr_sprite_q(sdr_ch4_dout),
    .sdr_sprite_req(sdr_ch4_req),
    .sdr_sprite_ack(sdr_ch4_ack),

    .sdr_arom_addr(sdr_ch5_addr),
    .sdr_arom_q(sdr_ch5_dout),
    .sdr_arom_req(sdr_ch5_req),
    .sdr_arom_ack(sdr_ch5_ack),

    .ddr(ddr_f2),

    .ss_index(2'b0),
    .ss_do_save(1'b0),
    .ss_do_restore(1'b0),
    .ss_state_out(),

    .mister_rtc(game_rtc),

    .sync_fix(1'b1),
    .audio_filter_en(2'b00),

    .global_flip_x(1'b0),
    .global_flip_y(1'b0)
);
wire [23:0] game_rgb;
wire game_de, game_hs, game_vs;
pgm_av av(.video_rgb(game_rgb), .video_de(game_de), .video_hs(game_hs), .video_vs(game_vs), .*);
reg saw_cpu_read = 0, saw_color = 0;
always @(posedge clk_sys) begin
    if (reset) begin
        saw_cpu_read <= 0;
        saw_color <= 0;
    end else begin
        if (sdr_cpu_req != sdr_cpu_ack) saw_cpu_read <= 1;
        if (core_ce_pix && !core_hb && !core_vb && |{core_r,core_g,core_b}) saw_color <= 1;
    end
end
pgm_boot_video boot_video(
    .diag_file_seen(diag_file_position[19]), .diag_file_words,
    .diag_write_valid(&diag_write_seen), .diag_write_words,
    .clk_sys, .diag_vector_seen, .diag_vector_line, .diag_fetch_seen, .diag_fetch_addr,
    .clk_vid, .show(reset || !saw_color || cont1_key[9]), .read_error,
    .status({saw_color, saw_cpu_read, !reset, supported,
             stream_loaded, file_offset != 0, dataslot_allcomplete, workram_ready, init_done, pll_locked}),
    .progress(stream_loaded ? 8'hff : file_offset[25:18]), .game_rgb, .game_de, .game_hs, .game_vs,
    .video_rgb, .video_de, .video_hs, .video_vs);
endmodule
`default_nettype wire





