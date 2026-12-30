# Schema Handoff JSON — Skill `DESIGNBRIEF`

## 1. `arch_brief_data.json` *(Agent 01 → Agent 02, 03)*
```json
{
  "project_name": "",
  "location": "",
  "client": "",
  "consultant": "",
  "stage": "TKCS | TKKT | TKBVTC",
  "scale": {
    "basements": 0,
    "podium_floors": 0,
    "tower_floors": 0,
    "num_towers": 1,
    "total_above_ground_floors": 0,
    "total_height_m": null
  },
  "floor_heights_m": [],
  "functional_zones": [],
  "finishes_and_walls": [],
  "source_files": [],
  "conflicts": [],
  "data_missing": []
}
```

## 2. `standards_criteria.json` *(Agent 02 → Agent 03, 04)*
```json
{
  "design_life_years": 50,
  "consequence_class": "C2",
  "project_grade": "",
  "grade_standard": "TT 34/2026/TT-BXD",
  "importance_factor_gamma_n": 1.0,
  "importance_factor_gamma_I": 1.0,
  "fire_resistance_grade": "II",
  "fire_limits": {
    "basement_beam_R": "R120",
    "basement_slab_REI": "REI120",
    "upper_beam_R": "R90",
    "upper_slab_REI": "REI90"
  },
  "wind": {
    "region": "",
    "W0_daN_m2": null,
    "terrain_category": "B"
  },
  "seismic": {
    "agR_g": null,
    "ag_g": null,
    "zone_class": "DCL | DCM | DCH",
    "behavior_factor_q": 1.5,
    "soil_type": "Data Missing"
  },
  "standards_list": [],
  "concrete_grades": [],
  "rebar_grades": [],
  "concrete_cover_mm": {},
  "rebar_ratios": {}
}
```

## 3. `loads_and_limits.json` *(Agent 03 → Agent 04, 05)*
```json
{
  "unit_weights": [],
  "sdl_tables": [],
  "wall_load_tables": [],
  "live_loads": [],
  "special_loads": [],
  "load_cases": [],
  "uls_combinations": [],
  "sls_combinations": [],
  "deflection_and_crack_combos": {},
  "limits": {
    "overturning_sf_min": 1.5,
    "top_drift_wind": "h/500",
    "story_drift_wind": "hs/500",
    "story_drift_seismic": "0.005*h",
    "allowable_settlement_cm": 15,
    "waterproofing_grade": "W-4 | W-6 | W-8"
  },
  "geotech_summary": {
    "borehole_data_status": "Available | Data Missing",
    "groundwater_depth_m": null
  },
  "structural_solution": {
    "foundation": "",
    "basement": "",
    "lateral_system": "",
    "gravity_system": "",
    "floor_system": "",
    "software": ["ETABS", "SAFE", "SAP2000", "AutoCAD", "Excel"]
  }
}
```
