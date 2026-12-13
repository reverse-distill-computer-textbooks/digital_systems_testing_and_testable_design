// Synthesizable simulation model: 0–8 select one forced site; 15 selects none.
// Force on an input models its stem, not an individual fanout branch.
module stuck_at_toy (
    input wire [3:0] stimulus,
    input wire [3:0] site,
    input wire stuck,
    output wire [1:0] observed
);
    function automatic logic node(input logic [3:0] id, input logic normal,
                                  input logic [3:0] selected, input logic forced);
        node = selected == id ? forced : normal;
    endfunction
    wire a = node(0, stimulus[0], site, stuck);
    wire b = node(1, stimulus[1], site, stuck);
    wire c = node(2, stimulus[2], site, stuck);
    wire d = node(3, stimulus[3], site, stuck);
    wire ab = node(4, a & b, site, stuck);
    wire ac = node(5, a ^ c, site, stuck);
    wire mix = node(6, ab | ac, site, stuck);
    assign observed = {node(8, ab & d, site, stuck), node(7, mix ^ d, site, stuck)};
endmodule
