led_width = 5;
led_height = 1.6;
led_diameter = 4;
pcb_height = 1.2;
pcb_diameter = 10;
pcb_resistor_width = 1.2;
pcb_resistor_length = 3.15;
pcb_resistor_height = 0.5;
pad_length=2.3;
pad_width=1.3;
pad_height=0.1;
pad_separation=1.75;
fudge=0.01;

led();

module solder_pad(length, width, height)
{
    union ()
    {
        cylinder(h=height, d=width, $fn=360);
        translate([length - width, 0, 0]) cylinder(h=height, d=width, $fn=360);
        translate([(length - width) / 2, 0, height/2]) cube([length - width, width, height], center=true);
    }
}

module led()
{
    union()
    {
        // PCB
        rotate(-360 / 8 / 2) color("lightgray") cylinder(h=pcb_height, d=pcb_diameter, $fn=8);

        // LED
        rotate(-360 / 8 / 2) translate([0, 0, led_height]) rotate(360 / 8 / 2) color("white") difference()
        {
            cube([led_width, led_width, led_height], center=true);
            cylinder(h=led_height/2+fudge, d=led_diameter, $fn=360);
        }
        
        // resistor
        translate([pcb_diameter/4 + 0.4, -pcb_resistor_length/2,  pcb_height]) color("silver") cube([pcb_resistor_width, pcb_resistor_length, pcb_resistor_height]);
        
        // capacitor
        translate([-(pcb_diameter/4 + 0.4 + pcb_resistor_width), -pcb_resistor_length/2,  pcb_height]) color("silver") cube([pcb_resistor_width, pcb_resistor_length, pcb_resistor_height]);

        // solder pads
        color("silver") rotate(90) union ()
        {
            translate([pad_length-pad_width/2, 0, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([pad_length-pad_width/2, pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([pad_length-pad_width/2, -pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([-pad_length, 0, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([-pad_length, pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([-pad_length, -pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);
        }
    }
}
