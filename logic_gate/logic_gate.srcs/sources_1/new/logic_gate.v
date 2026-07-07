module logic_gate(
    input wire ia,
    input wire ib,
    output wire oc
);

assign oc = ia&ib;

endmodule