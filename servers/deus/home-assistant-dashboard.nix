# Home Assistant Lovelace dashboard, declared in Nix (YAML mode, not editable in the UI).
# Only standard cards are used (tile, grid, gauge, entities, history-graph, map, markdown).
# Entity ids are from the sonnenbatterie integration (custom_prefix "sonnen") in core.entity_registry.
# Car entities come from the Stellantis integration (Opel Mokka-e), ids from core.entity_registry.
{ ... }:
let
  sonnen = name: "sensor.sonnenbatterie_sb_162708_fritz_box_sonnen_${name}";
  car_prefix = "garage_vxkukzkxzmw042676";
  car = name: "sensor.${car_prefix}_${name}";
  car_binary = name: "binary_sensor.${car_prefix}_${name}";
  car_tracker = "device_tracker.${car_prefix}_vehicle";

  header = title: {
    type = "markdown";
    content = "## ${title}";
    text_only = true;
  };

  tile = entity: name: icon: {
    type = "tile";
    inherit entity name icon;
    show_entity_picture = false;
  };
in
{
  services.home-assistant = {
    lovelaceConfigWritable = false;
    lovelaceConfig = {
      title = "Home";
      views = [
        # ---------------------------------------------------------------- Energy
        {
          title = "Energy";
          path = "energy";
          icon = "mdi:solar-power";
          cards = [
            (header "Energy")
            {
              type = "grid";
              columns = 2;
              square = false;
              cards = [
                {
                  type = "gauge";
                  entity = sonnen "battery_state_of_charge";
                  name = "Battery";
                  min = 0;
                  max = 100;
                  severity = {
                    green = 60;
                    yellow = 30;
                    red = 0;
                  };
                }
                {
                  type = "gauge";
                  entity = sonnen "backup_buffer";
                  name = "Backup buffer";
                  min = 0;
                  max = 100;
                  severity = {
                    green = 50;
                    yellow = 20;
                    red = 0;
                  };
                }
              ];
            }
            {
              type = "grid";
              columns = 2;
              square = false;
              cards = [
                (tile (sonnen "solar_production") "Solar production" "mdi:solar-power")
                (tile (sonnen "house_consumption") "House consumption" "mdi:home-lightning-bolt")
                (tile (sonnen "grid_feed_in") "Grid feed-in" "mdi:transmission-tower-export")
                (tile (sonnen "battery_charging") "Battery charging" "mdi:battery-charging")
                (tile (sonnen "battery_discharging") "Battery discharging" "mdi:battery-arrow-down")
              ];
            }
            {
              type = "history-graph";
              title = "Last 48 hours";
              hours_to_show = 48;
              entities = [
                { entity = sonnen "battery_state_of_charge"; name = "Battery"; }
                { entity = sonnen "solar_production"; name = "Solar"; }
                { entity = sonnen "house_consumption"; name = "House"; }
                { entity = sonnen "grid_feed_in"; name = "Feed-in"; }
              ];
            }
          ];
        }

        # ------------------------------------------------------------------- Car
        {
          title = "Car";
          path = "car";
          icon = "mdi:car-electric";
          cards = [
            (header "Opel Mokka-e")
            {
              type = "grid";
              columns = 2;
              square = false;
              cards = [
                {
                  type = "gauge";
                  entity = car "battery";
                  name = "Battery";
                  min = 0;
                  max = 100;
                  severity = {
                    green = 50;
                    yellow = 20;
                    red = 0;
                  };
                }
                (tile (car "range") "Range" "mdi:map-marker-distance")
                (tile (car "battery_charging_rate") "Charging rate" "mdi:ev-station")
                (tile (car "battery_charging_end") "Charging ends" "mdi:clock-end")
                (tile (car "mileage") "Mileage" "mdi:counter")
                (tile (car "temperature") "Outside temperature" "mdi:thermometer")
              ];
            }
            {
              type = "entities";
              title = "Vehicle state";
              show_header_toggle = false;
              entities = [
                { entity = car_binary "battery_charging"; name = "Charging"; }
                { entity = car_binary "battery_plugged"; name = "Plugged in"; }
                { entity = car_binary "battery_charging_limit_80"; name = "Charge limit 80%"; }
                { entity = car_binary "doors"; name = "Doors"; }
                { entity = car_binary "trunk"; name = "Trunk"; }
                { entity = car_binary "alarm"; name = "Alarm"; }
                { entity = car_binary "engine"; name = "Engine"; }
                { entity = car_binary "moving"; name = "Moving"; }
                { entity = car_binary "preconditioning"; name = "Preconditioning"; }
                { entity = car "days_before_maintenance"; name = "Days until maintenance"; }
              ];
            }
            {
              type = "map";
              title = "Location";
              entities = [ { entity = car_tracker; } ];
              default_zoom = 14;
              hours_to_show = 24;
            }
          ];
        }

        # ---------------------------------------------------------------- Status
        {
          title = "Status";
          path = "status";
          icon = "mdi:heart-pulse";
          cards = [
            (header "System status")
            {
              type = "grid";
              columns = 2;
              square = false;
              cards = [
                (tile (sonnen "system_status") "System status" "mdi:shield-check")
                (tile (sonnen "inverter_state") "Inverter" "mdi:sine-wave")
                (tile (sonnen "bms_state") "Battery management" "mdi:battery-check")
                (tile (sonnen "operating_mode") "Operating mode" "mdi:cog")
              ];
            }
            {
              type = "entities";
              title = "sonnenBatterie";
              show_header_toggle = false;
              entities = [
                { entity = sonnen "controller_state"; name = "Controller"; }
                { entity = sonnen "microgrid_status"; name = "Microgrid"; }
                { entity = sonnen "system_validation"; name = "System validation"; }
                { entity = sonnen "system_installation_status"; name = "Installation status"; }
                { entity = sonnen "installed_batteries"; name = "Installed batteries"; }
                { entity = sonnen "software_version"; name = "Software version"; }
                { entity = sonnen "charge_cycle_count"; name = "Charge cycles"; }
                { entity = sonnen "battery_state_of_health"; name = "Battery health"; }
                { entity = sonnen "timestamp"; name = "Last update"; }
              ];
            }
          ];
        }
      ];
    };
  };
}
