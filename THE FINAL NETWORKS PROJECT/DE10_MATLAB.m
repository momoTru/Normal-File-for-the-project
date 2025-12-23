clc
clear

u = serialport("COM5",115200);
configureTerminator(u,"LF");
flush(u);

disp("Waiting for data...");
while true
    data = readline(u);
    disp(data);
end





