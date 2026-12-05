`timescale 1ns/1ps
// =============================================================
// Bo nhan W x W bit, giao tiep valid/ready. Dac ta: doc/dac-ta.md
//
// Lab 3        : phan khai bao cong co loi. Sua khi cong cu bao loi
//                va doi chieu voi bang cong trong dac ta.
// Lab bo nhan  : khai bao trang thai, thanh ghi va viet than module.
// =============================================================
module mul16 #(
    parameter int W = 16
) (
    input  logic            clk,
    input  logic            rst,
    // phia yeu cau
    input  logic            req_valid,
    output logic             req_ready,
    input  logic  [W-1:0]     a,
    input  logic  [W-1:0]   b,
    // phia ket qua
    output logic             resp_valid,
    input  logic            resp_ready,
    output logic   [2*W-1:0]   p
);
  typedef enum logic [1:0] {IDLE, CALC, DONE} state_t;
  state_t state, state_next;

  localparam int CNT_W = (W <= 1) ? 1 : $clog2(W);

  logic [2*W-1:0] acc, mcand;
  logic [W-1:0]   mplier;
  logic [CNT_W-1:0] cnt;

  assign req_ready  = (state == IDLE);
  assign resp_valid = (state == DONE);
  assign p          = acc;

  always_comb begin
    state_next = state;
    case (state)
      IDLE: if (req_valid) state_next = CALC;
      CALC: if (cnt == CNT_W'(W-1)) state_next = DONE;
      DONE: if (resp_ready) state_next = IDLE;
      default: state_next = IDLE;
    endcase
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      state  <= IDLE;
      acc    <= '0;
      mcand  <= '0;
      mplier <= '0;
      cnt    <= '0;
    end else begin
      state <= state_next;

      case (state)
        IDLE: if (req_valid) begin
          acc    <= '0;
          mcand  <= {{W{1'b0}}, a};
          mplier <= b;
          cnt    <= '0;
        end

        CALC: begin
          if (mplier[0])
            acc <= acc + mcand;
          mcand  <= mcand << 1;
          mplier <= mplier >> 1;
          cnt    <= cnt + 1'b1;
        end

        default: ;
      endcase
    end
  end

endmodule
