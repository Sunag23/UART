
`define WORD_LEN  8                                   
`define XTAL_CLK  100_000_000                          
`define BAUD_RATE 2400                                
`define CW        $clog2(`XTAL_CLK/(`BAUD_RATE*16*2))  