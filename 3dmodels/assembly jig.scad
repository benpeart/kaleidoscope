fudge=0.001;

led_width = 5;
led_height = 1.6;
led_diameter = 4+0.25;
pcb_height = 1.2;
pcb_diameter = 10+0.25;
pcb_resistor_width = 1.2;
pcb_resistor_length = 3.15;
pcb_resistor_height = 0.5;
pad_length=2.3;
pad_width=1.3;
pad_height=0.1;
pad_separation=1.75;

stroke = 2;
notch_width = 21;
notch_depth = 1;
distance_apart = 33 + 1/3;
wall_depth = 2;
triangle_height = (distance_apart * sqrt(3)) / 2;
triangle_zaxis_offset=(pcb_height/2)+notch_depth;    // why 2?
num_rings = 10;
radius = distance_apart * num_rings;

difference()
{
    // draw the hexagon
    rotate(30) cylinder(h=wall_depth, r=radius, $fn=6);
    
    // remove notches for the led strips
    for (i = [num_rings / 2 - 1:-1:(-2 * num_rings) + (num_rings / 2)]) // draws the square
    {
        orgin = [triangle_height * -10, distance_apart * i  + (triangle_height - notch_width) / 2, wall_depth - notch_depth];
                                                                           //the + 1 is needed to finish the etch
        translate(orgin) rotate(30)cube([distance_apart * (num_rings * 2 + 1), notch_width,notch_depth]); 
    }
    
    // remove the triangles for the lights
    for (y = [-num_rings+3:-1:-num_rings]) 
    {
        for (x = [-num_rings+8:2:num_rings/2])
        {
            translate([x * triangle_height + (triangle_height * (2/3)), y * distance_apart, triangle_zaxis_offset]) rotate(60) 
                cylinder (h=wall_depth+fudge, r=(triangle_height* 2/3) - stroke/2, $fn=3);
            translate([x * triangle_height - (triangle_height * (2/3)), y * distance_apart, triangle_zaxis_offset]) rotate(0) 
                cylinder (h=wall_depth+fudge, r=(triangle_height* 2/3) - stroke/2, $fn=3);
            
            translate([(x+1) * triangle_height + (triangle_height * (2/3)), (y) * distance_apart + distance_apart / 2, triangle_zaxis_offset]) rotate(60) 
                cylinder (h=wall_depth+fudge, r=(triangle_height* 2/3) - stroke/2, $fn=3);
            translate([(x+1) * triangle_height - (triangle_height * (2/3)), (y) * distance_apart + distance_apart / 2, triangle_zaxis_offset]) rotate(0) 
                cylinder (h=wall_depth+fudge, r=(triangle_height* 2/3) - stroke/2, $fn=3);        

            translate([x * triangle_height + (triangle_height * (2/3)), y * distance_apart, triangle_zaxis_offset]) 
                rotate(120) mirror([0, 0, 180]) led();
            translate([x * triangle_height - (triangle_height * (2/3)), y * distance_apart, triangle_zaxis_offset])
                rotate(120) mirror([0, 0, 180]) led();

            translate([(x+1) * triangle_height + (triangle_height * (2/3)), (y) * distance_apart + distance_apart / 2, triangle_zaxis_offset]) 
                rotate(120) mirror([0, 0, 180]) led();
            translate([(x+1) * triangle_height - (triangle_height * (2/3)), (y) * distance_apart + distance_apart / 2, triangle_zaxis_offset]) 
                rotate(120) mirror([0, 0, 180]) led();
        }
    }

    // shrink the size for testing purposes
    translate([0,0,-1]) rotate(60) cube([1000,1000,100]);
    translate([0,0,-1]) rotate(120) cube([1000,1000,100]);
    translate([0,0,-1]) rotate(180) cube([1000,1000,100]);
    translate([0,0,-1]) rotate(-0) cube([1000,1000,100]);
    translate([0,0,-1]) rotate(-30) cube([1000,1000,100]);
    translate([0,-8 * distance_apart,-1]) rotate(30) cube([1000,1000,100]);
    translate([0,-6 * distance_apart,-1]) rotate(-30) cube([1000,1000,100]);
}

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
        rotate(-360 / 8 / 2) translate([0, 0, led_height]) rotate(360 / 8 / 2) color("white") 
//        difference()
        {
            cube([led_width, led_width, led_height], center=true);
//            cylinder(h=led_height/2+fudge, d=led_diameter, $fn=360);
        }
        
        // resistor
        translate([pcb_diameter/4 + 0.4, -pcb_resistor_length/2,  pcb_height]) color("silver") cube([pcb_resistor_width, pcb_resistor_length, pcb_resistor_height]);
        
        // capacitor
        translate([-(pcb_diameter/4 + 0.4 + pcb_resistor_width), -pcb_resistor_length/2,  pcb_height]) color("silver") cube([pcb_resistor_width, pcb_resistor_length, pcb_resistor_height]);

/*        // solder pads
        color("silver") rotate(90) union ()
        {
            translate([pad_length-pad_width/2, 0, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([pad_length-pad_width/2, pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([pad_length-pad_width/2, -pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([-pad_length, 0, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([-pad_length, pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);

            translate([-pad_length, -pad_separation, -pad_height]) solder_pad(pad_length, pad_width, pad_height);
        }
        */
    }
}
