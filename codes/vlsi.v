module master(pclk,presetn,pready,ptransfer,pwrite,psel1,psel2,penable,paddr,pwdata,prdata1,prdata2,paddr_bus,pwdata_bus,pwrite_bus);
input[31:0]pwdata_bus,paddr_bus;
input pwrite_bus;
input pclk,presetn,pready,ptransfer;
output reg pwrite,psel1,psel2,penable;
output reg[31:0]paddr,pwdata;
input[31:0]prdata1,prdata2;
 //The first [31:0] describes the width of each register,
 ////while the second [31:0] describes the number of elements (32)

localparam idle = 2'b00;
localparam setup = 2'b01;
localparam access = 2'b10;
reg[1:0]ps,ns;

always@(posedge pclk or negedge presetn)begin //active low reset in apb, also async here
        if(~presetn)
                ps <= idle;
        else
                ps <= ns;
end

always@(*)begin

pwrite = pwrite_bus;
paddr = paddr_bus;
pwdata = pwdata_bus;

ns = ps;
psel = 1'b0;
penable = 1'b0;

        case(ps)

                idle:begin
                        if(ptransfer)
                                ns = setup;
                        else
                                ns = idle;
                end

                setup:begin
                                ns = access;
                                if(paddr[31] == 0)begin 
                                    psel1 = 1'b1;
                                    psel2 = 1'b0;
                                end 
                                else begin 
                                    psel2 = 1'b1;
                                    psel1 = 1'b0;
                                end
                                //psel = 1'b1;
                end

                access:begin
                psel = 1'b1;
                penable = 1'b1;
                        if(pready == 1 && ptransfer == 0)
                                ns = idle;
                        else if(pready == 1 && ptransfer == 1)
                                ns = setup;
                        else
                                ns = access;
                end

                default: ns = idle;

        endcase
end
endmodule

module slave_one(input pclk,presetn,pwrite,psel1,penable,output pready,input[31:0]pwdata,paddr,output reg[31:0]prdata);
reg[31:0]dataf;
assign pready = 1'b1;
always@(posedge pclk or negedge presetn)begin
        if(~presetn)
                dataf <= 0;
        else begin
                        if(pwrite == 1 && penable == 1 && psel1 == 1)
                                dataf <= pwdata;
                        else if(pwrite == 0 && penable == 1 && psel1 == 1)
                                prdata <= dataf;
        end
end
endmodule

module slave_two(input pclk,presetn,pwrite,psel2,penable,output pready,input[31:0]pwdata,paddr,output reg[31:0]prdata);
reg[31:0]dataf;
assign pready = 1'b1;
always@(posedge pclk or negedge presetn)begin
        if(~presetn)
                dataf <= 0;
        else begin
                        if(pwrite == 1 && penable == 1 && psel2 == 1)
                                dataf <= pwdata;
                        else if(pwrite == 0 && penable == 1 && psel2 == 1)
                                prdata <= dataf;
        end
end
endmodule






//Your vlsi inputs are the system-bus side
module vlsi(
    input pclk,
    input presetn,
    input ptransfer,
    input pwrite_bus,
    input [31:0] paddr_bus,
    input [31:0] pwdata_bus
            );

 wire psel1,psel2,penable,pwrite,pready;
 wire [31:0] paddr,pwdata,prdata1,prdata2,prdata;



master m1(.pclk(pclk),
          .presetn(presetn),
          .penable(penable),
          .psel(psel),
          .pready(pready),
          .pwrite(pwrite),
          .paddr(paddr),
          .pwdata(pwdata),
          .prdata(prdata),
          .ptransfer(ptransfer),
          .paddr_bus(paddr_bus),
          .pwdata_bus(pwdata_bus),
          .pwrite_bus(pwrite_bus)
          );

slave_one s1(.pclk(pclk),
         .presetn(presetn),
         .pwrite(pwrite),
         .psel(psel1),
         .penable(penable),
         .pready(pready),
         .paddr(paddr),
         .pwdata(pwdata),
         .prdata(prdata2)
         );

slave_two s2(.pclk(pclk),
         .presetn(presetn),
         .pwrite(pwrite),
         .psel(psel2),
         .penable(penable),
         .pready(pready),
         .paddr(paddr),
         .pwdata(pwdata),
         .prdata(prdata2)
         );

endmodule 



