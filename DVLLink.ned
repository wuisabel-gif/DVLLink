package dvllink;

import inet.networklayer.configurator.ipv4.Ipv4NetworkConfigurator;
import inet.node.ethernet.EthernetSwitch;
import inet.node.inet.Router;
import inet.node.inet.StandardHost;
import inet.visualizer.integrated.IntegratedVisualizer;
import ned.DatarateChannel;

channel FastEthernet extends DatarateChannel
{
    datarate = 100Mbps;
    delay = 100us;
}

// Mode 1: no tether. The onboard computer and DVL are connected directly.
// Static-to-static on one subnet: computer=192.168.8.170, DVL=192.168.8.148.
// No DHCP server exists in this mode, which is exactly why both ends must be
// static.
network DirectDvlLink
{
    parameters:
        @display("bgb=760,320");
    submodules:
        configurator: Ipv4NetworkConfigurator {
            @display("p=90,65");
        }
        visualizer: IntegratedVisualizer {
            @display("p=90,130");
        }
        dvl: StandardHost {
            @display("p=250,180;i=misc/sensor");
        }
        jetson: StandardHost {
            @display("p=520,180;i=device/server");
        }
    connections:
        dvl.ethg++ <--> FastEthernet <--> jetson.ethg++;
}

// Mode 2: tethered. Same flat LAN with infrastructure present: the DVL,
// computer, router, and surface computer all share 192.168.8.0/24 through
// the onboard switch. The claim under test: adding the router/surface gear
// renumbers nothing - both sensor endpoints keep their static addresses.
network TetheredDvlLink
{
    parameters:
        @display("bgb=980,430");
    submodules:
        configurator: Ipv4NetworkConfigurator {
            @display("p=80,60");
        }
        visualizer: IntegratedVisualizer {
            @display("p=80,125");
        }
        dvl: StandardHost {
            @display("p=190,235;i=misc/sensor");
        }
        sensorSwitch: EthernetSwitch {
            @display("p=420,235;i=device/switch");
        }
        jetson: StandardHost {
            @display("p=650,155;i=device/server");
        }
        router: Router {
            @display("p=650,315;i=device/router");
        }
        surfaceComputer: StandardHost {
            @display("p=870,315;i=device/laptop");
        }
    connections:
        dvl.ethg++ <--> FastEthernet <--> sensorSwitch.ethg++;
        jetson.ethg++ <--> FastEthernet <--> sensorSwitch.ethg++;
        router.ethg++ <--> FastEthernet <--> sensorSwitch.ethg++;
        surfaceComputer.ethg++ <--> FastEthernet <--> sensorSwitch.ethg++;
}
