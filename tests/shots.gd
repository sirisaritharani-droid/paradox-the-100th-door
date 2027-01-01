extends Node
## Takes pictures of the game. Run:
##   godot res://tests/shots.tscn -- <folder> [name,name...]

const DOOR_9 := "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered,hiding_found,door_009_open"   ## everything up to the pale wall of Door 008
const DOOR_11 := DOOR_9 + ",door_009_entered,card_decoded,door_010_open,door_010_entered,dollhouse_solved,door_011_open,world1_midpoint"   ## everything up to Door 011
const DOOR_14 := DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open,door_013_entered,coat_seen,door_014_open"   ## everything up to the door of Door 014
const DOOR_15 := DOOR_14 + ",door_014_entered,marble_home,door_015_open"   ## everything up to the door of Door 015
const DOOR_16 := DOOR_15 + ",door_015_entered,orrery_aligned,door_016_open"   ## everything up to the door of Door 016
const DOOR_17 := DOOR_16 + ",door_016_entered,hand_matched,door_017_open"   ## everything up to the door of Door 017
const DOOR_18 := DOOR_17 + ",door_017_entered,mirror_covered,door_018_open"   ## everything up to the door of Door 018
const DOOR_19 := DOOR_18 + ",door_018_entered,station_0_found,station_1_found,station_2_found,stations_found,door_019_open"   ## everything up to the door of Door 019
const DOOR_20 := DOOR_19 + ",door_019_entered,evening_sat,evening_seen,door_020_open"   ## everything up to the door of Door 020
const W2 := "intro,world1_complete,door_021_open,world2_started,world2_arrived"
const W3 := W2 + ",world2_complete,door_041_open,world3_started,world3_arrived"
const W4 := W3 + ",world3_complete,door_061_open,world4_started,world4_arrived"
const W5 := W4 + ",world4_complete,door_081_open,world5_started,world5_arrived"
const VIEWS := {
	"w5_081": [Vector3(-3.90, 0.00, -4.00), Vector3(-8.30, 1.10, -4.00), W5 + ",door_081_entered,eva_081_said", "", false],
	"w5_082": [Vector3(5.20, 0.00, -10.00), Vector3(8.30, 1.45, -10.00), W5 + ",door_082_open,door_082_entered,eva_082_said", "", false],
	"w5_083": [Vector3(-3.50, 0.00, -16.00), Vector3(-8.30, 0.90, -16.20), W5 + ",door_082_open,door_083_open,door_083_entered,eva_083_said", "", false],
	"w5_084": [Vector3(5.20, 0.00, -22.00), Vector3(8.30, 1.50, -22.00), W5 + ",door_082_open,door_083_open,door_084_open,door_084_entered,eva_084_said", "", false],
	"w5_085": [Vector3(-5.70, 0.00, -28.00), Vector3(-8.30, 1.35, -28.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_085_entered,eva_085_said", "", false],
	"w5_086": [Vector3(3.40, 0.00, -34.00), Vector3(6.30, 0.90, -34.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_086_entered,eva_086_said", "", false],
	"w5_087": [Vector3(-5.20, 0.00, -40.00), Vector3(-8.30, 1.55, -40.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_087_entered,eva_087_said", "", false],
	"w5_088": [Vector3(3.30, 0.00, -46.00), Vector3(10.30, 1.40, -46.50), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_088_entered,eva_088_said", "", false],
	"w5_088_photo": [Vector3(4.80, 0.00, -45.40), Vector3(4.80, 1.50, -48.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_088_entered,eva_088_said", "", false],
	"w5_089": [Vector3(-5.20, 0.00, -52.00), Vector3(-8.30, 1.50, -52.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_089_entered,eva_089_said", "", false],
	"w5_089_done": [Vector3(-5.20, 0.00, -52.00), Vector3(-8.30, 1.50, -52.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_089_entered,eva_089_said,duck_walked", "", false],
	"w5_090": [Vector3(3.20, 0.00, -58.00), Vector3(5.70, 0.90, -58.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_090_entered,eva_090_said", "", false],
	"w5_090_done": [Vector3(3.60, 0.00, -58.00), Vector3(5.30, 0.80, -58.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_090_entered,eva_090_said,tea_laid", "", false],
	"w5_091": [Vector3(-4.90, 0.00, -64.00), Vector3(-8.30, 1.60, -64.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_091_entered,eva_091_said", "", false],
	"w5_091_done": [Vector3(-4.90, 0.00, -64.00), Vector3(-8.30, 1.60, -64.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_091_entered,eva_091_said,kite_home", "", false],
	"w5_092": [Vector3(3.10, 0.00, -69.70), Vector3(11.30, 1.00, -70.50), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_092_entered,eva_092_said", "", false],
	"w5_092_end": [Vector3(12.50, 0.00, -69.50), Vector3(15.70, 0.80, -70.90), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_092_entered,eva_092_said", "", false],
	"w5_093": [Vector3(-4.80, 0.00, -76.00), Vector3(-8.30, 1.80, -76.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_093_entered,eva_093_said", "", false],
	"w5_093_done": [Vector3(-4.80, 0.00, -76.00), Vector3(-8.30, 1.80, -76.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_093_entered,eva_093_said,ring_closed", "", false],
	"w5_094": [Vector3(4.90, 0.00, -82.00), Vector3(8.30, 1.50, -82.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_094_entered,eva_094_said", "", false],
	"w5_094_corner": [Vector3(6.20, 0.00, -81.00), Vector3(8.30, 0.90, -80.40), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_094_entered,eva_094_said,rubbed_one", "", false],
	"w5_095": [Vector3(-3.20, 0.00, -88.00), Vector3(-12.30, 1.50, -88.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_095_entered,eva_095_said", "", false],
	"w5_095_end": [Vector3(-13.70, 0.00, -88.60), Vector3(-16.30, 1.50, -87.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_095_entered,eva_095_said", "", false],
	"w5_096": [Vector3(4.60, 0.00, -94.00), Vector3(8.30, 1.70, -94.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_096_entered,eva_096_said", "", false],
	"w5_096_done": [Vector3(4.60, 0.00, -94.00), Vector3(8.30, 1.70, -94.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_096_entered,eva_096_said,rabbit_down", "", false],
	"ui_hint": [Vector3(4.60, 0.00, -94.00), Vector3(8.30, 1.70, -94.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_096_entered,eva_096_said,duck_down,block_down", "", false],
	"w5_097": [Vector3(-4.70, 0.00, -100.00), Vector3(-8.30, 1.70, -100.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_097_entered,eva_097_said", "", false],
	"w5_097_done": [Vector3(-4.70, 0.00, -100.00), Vector3(-8.30, 1.70, -100.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_097_entered,eva_097_said,home_first,home_lit", "", false],
	"w5_098": [Vector3(4.70, 0.00, -106.00), Vector3(8.30, 1.70, -106.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_098_entered,eva_098_said", "", false],
	"w5_098_done": [Vector3(4.70, 0.00, -106.00), Vector3(8.30, 1.70, -106.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_098_entered,eva_098_said,pedal_one,pedal_two,basket_reached", "", false],
	"w5_099": [Vector3(-4.70, 0.00, -112.00), Vector3(-8.30, 1.70, -112.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_099_open,door_099_entered,eva_099_said", "", false],
	"w5_099_three": [Vector3(-4.70, 0.00, -112.00), Vector3(-8.30, 1.70, -112.00), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_099_open,door_099_entered,eva_099_said,echo_one,echo_two", "", false],
	"w5_100": [Vector3(0.0, 0.0, -124.0), Vector3(0.0, 1.55, -130.0), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_099_open,door_100_open", "", false],
	"w5_100_ajar": [Vector3(0.3, 0.0, -127.2), Vector3(-0.1, 1.4, -130.0), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_099_open,door_100_open,door_100_entered", "", false],
	"w5_100_paper": [Vector3(1.6, 0.0, -126.7), Vector3(1.9, 0.0, -127.9), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_099_open,door_100_open,door_100_entered", "", false],
	"w5_100_front": [Vector3(0.0, 0.0, 2.5), Vector3(0.0, 1.4, 7.0), W5 + ",door_082_open,door_083_open,door_084_open,door_085_open,door_086_open,door_087_open,door_088_open,door_089_open,door_090_open,door_091_open,door_092_open,door_093_open,door_094_open,door_095_open,door_096_open,door_097_open,door_098_open,door_099_open,door_100_open,door_100_entered", "", false],
	"w5_hall": [Vector3(0.00, 0.00, 1.00), Vector3(-0.60, 1.60, -10.00), W5, "", false],
	"w5_far": [Vector3(0.00, 0.00, -112.00), Vector3(0.00, 1.60, -122.00), W5, "", false],
	"w4_061_now": [Vector3(-3.10, 0.00, -4.60), Vector3(-6.80, 0.90, -3.80), W4 + ",door_061_open,door_061_entered,eva_061_said,core_taken,core_set", "", false],
	"w4_061_then": [Vector3(-7.70, 0.00, -4.20), Vector3(-9.50, 0.60, -4.20), W4 + ",door_061_open,door_061_entered,eva_061_said,core_taken,core_set,drawing_taken", "", false],
	"w4_062_now": [Vector3(2.70, 0.00, -10.00), Vector3(7.80, 0.00, -10.00), W4 + ",door_061_open,door_062_open,door_062_entered,eva_062_said", "", false],
	"w4_062_far": [Vector3(7.80, 0.00, -8.00), Vector3(11.80, 0.00, -10.80), W4 + ",door_061_open,door_062_open,door_062_entered,eva_062_said", "", false],
	"w4_063_then": [Vector3(-3.20, 0.00, -16.00), Vector3(-6.80, 0.70, -16.00), W4 + ",door_061_open,door_062_open,door_063_open,door_063_entered,eva_063_said,shot_past", "", false],
	"w4_063_now": [Vector3(-4.10, 0.00, -15.00), Vector3(-7.30, 1.00, -17.00), W4 + ",door_061_open,door_062_open,door_063_open,door_063_entered,eva_063_said,peg_taken", "", false],
	"w4_064_figure": [Vector3(10.30, 0.00, -21.80), Vector3(13.90, 0.80, -22.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_064_entered,eva_064_said,shot_figure", "", false],
	"w4_064_rabbit": [Vector3(5.10, 0.00, -22.00), Vector3(9.30, 0.40, -21.50), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_064_entered,eva_064_said,figure_gone", "", false],
	"w4_065_then": [Vector3(-3.10, 0.00, -28.40), Vector3(-6.80, 0.60, -27.70), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_065_entered,eva_065_said,shot_past", "", false],
	"w4_065_now": [Vector3(-3.70, 0.00, -27.40), Vector3(-7.80, 0.50, -28.60), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_065_entered,eva_065_said,treasures_safe", "", false],
	"w4_066_now": [Vector3(4.80, 0.00, -33.80), Vector3(6.50, 1.20, -33.55), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_066_entered,eva_066_said", "", false],
	"w4_066_then": [Vector3(4.80, 0.00, -33.80), Vector3(6.50, 1.20, -33.55), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_066_entered,eva_066_said,shot_past", "", false],
	"w4_067_then": [Vector3(-3.20, 0.00, -40.00), Vector3(-5.70, 0.70, -40.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_067_entered,eva_067_said,shot_past", "", false],
	"w4_067_now": [Vector3(-3.90, 0.00, -40.00), Vector3(-6.10, 0.75, -40.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_067_entered,eva_067_said", "", false],
	"w4_068_now": [Vector3(5.90, 0.00, -46.80), Vector3(9.80, 1.00, -45.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_068_entered,eva_068_said", "", false],
	"w4_068_then": [Vector3(6.90, 0.00, -45.40), Vector3(9.80, 1.10, -44.50), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_068_entered,eva_068_said,knocked_back,shot_past", "", false],
	"w4_069_then": [Vector3(-4.90, 0.00, -52.20), Vector3(-7.90, 1.00, -51.10), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_069_entered,eva_069_said,shot_past", "", false],
	"w4_069_now": [Vector3(-6.20, 0.00, -52.20), Vector3(-8.20, 1.40, -52.10), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_069_entered,eva_069_said,clock_running", "", false],
	"w4_070_then": [Vector3(4.10, 0.00, -58.40), Vector3(7.90, 1.00, -57.40), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_070_entered,eva_070_said,shot_past", "", false],
	"w4_070_now": [Vector3(5.00, 0.00, -58.30), Vector3(6.20, 0.50, -58.30), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_070_entered,eva_070_said,photo_taken", "", false],
	"w4_071_then": [Vector3(-3.30, 0.00, -64.00), Vector3(-6.10, 1.20, -64.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_071_entered,eva_071_said,shot_past", "", false],
	"w4_072_then": [Vector3(3.60, 0.00, -70.00), Vector3(6.70, 1.40, -69.90), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_072_entered,eva_072_said,shot_past,shot_paint", "", false],
	"w4_073_now": [Vector3(-6.30, 0.00, -76.20), Vector3(-16.30, 1.60, -75.90), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_073_entered,eva_073_said", "", false],
	"w4_073_end": [Vector3(-15.90, 0.00, -76.00), Vector3(-18.20, 1.55, -76.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_073_entered,eva_073_said,clocks_stopped", "", false],
	"w4_074_then": [Vector3(4.30, 0.00, -82.00), Vector3(7.30, 1.25, -82.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_074_entered,eva_074_said,shot_past", "", false],
	"w4_074_done": [Vector3(6.20, 0.00, -82.00), Vector3(8.30, 1.75, -82.10), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_074_entered,eva_074_said,potatoes_printed", "", false],
	"w4_075_now": [Vector3(-9.50, 0.00, -88.60), Vector3(-11.70, 1.50, -85.07), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_075_entered,eva_075_said", "", false],
	"w4_075_long": [Vector3(-3.90, 0.00, -89.80), Vector3(-8.80, 1.30, -85.07), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_075_entered,eva_075_said,long_drawing_then,shot_past", "", false],
	"w4_076": [Vector3(3.60, 0.00, -94.00), Vector3(6.30, 0.90, -94.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_076_entered,eva_076_said,shot_past", "", false],
	"w4_077": [Vector3(-8.90, 0.00, -100.30), Vector3(-12.30, 1.30, -100.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_077_entered,eva_077_said", "", false],
	"w4_077_open": [Vector3(-9.90, 0.00, -100.50), Vector3(-12.30, 1.10, -100.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_077_entered,eva_077_said,called_then,shot_past", "", false],
	"w4_078": [Vector3(3.20, 0.00, -106.00), Vector3(5.90, 0.00, -106.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_078_entered,eva_078_said,shot_past", "", false],
	"w4_078_now": [Vector3(3.50, 0.00, -106.00), Vector3(6.80, 0.40, -106.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_078_entered,eva_078_said", "", false],
	"w4_079_then": [Vector3(-5.50, 0.00, -112.20), Vector3(-8.30, 0.90, -111.60), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_079_entered,eva_079_said,little_coat_hung,shot_past", "", false],
	"w4_079_now": [Vector3(-5.90, 0.00, -112.00), Vector3(-8.30, 1.10, -112.50), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_079_entered,eva_079_said,little_coat_hung", "", false],
	"w4_080_cross": [Vector3(2.60, 0.00, -118.00), Vector3(7.30, 0.10, -118.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_080_open,door_080_entered,eva_080_said", "", false],
	"w4_080_vines": [Vector3(9.10, 0.00, -118.00), Vector3(11.80, 0.80, -118.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_080_open,door_080_entered,eva_080_said,face_crossed,shot_past", "", false],
	"w4_080_vines_now": [Vector3(9.10, 0.00, -118.00), Vector3(11.80, 1.00, -117.60), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_080_open,door_080_entered,eva_080_said,face_crossed,shot_grown", "", false],
	"w4_080_gears": [Vector3(16.90, 0.00, -118.00), Vector3(20.30, 1.20, -118.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_080_open,door_080_entered,eva_080_said,face_crossed,vines_climbed,shot_past", "", false],
	"w4_080_reveal": [Vector3(13.30, 0.00, -118.00), Vector3(15.80, 1.15, -118.00), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_080_open,door_080_entered,eva_080_said,face_crossed,vines_climbed,gears_driven,shot_two", "", false],
	"w4_080_after": [Vector3(13.70, 0.00, -118.30), Vector3(16.80, 1.10, -116.60), W4 + ",door_061_open,door_062_open,door_063_open,door_064_open,door_065_open,door_066_open,door_067_open,door_068_open,door_069_open,door_070_open,door_071_open,door_072_open,door_073_open,door_074_open,door_075_open,door_076_open,door_077_open,door_078_open,door_079_open,door_080_open,door_080_entered,eva_080_said,face_crossed,vines_climbed,gears_driven,seen_her", "", false],
	"w4_hall": [Vector3(0.00, 0.00, 1.00), Vector3(-0.60, 1.60, -10.00), W4, "", false],
	"w3_041_dark": [Vector3(-20.50, 0.00, -12.97), Vector3(-18.76, 1.70, -17.66), W3 + ",door_041_near,door_041_entered", "", false],
	"w3_041_on": [Vector3(-19.47, 0.00, -15.16), Vector3(-18.86, 1.60, -17.69), W3 + ",door_041_near,door_041_entered,switched_on", "", false],
	"w3_042_room": [Vector3(5.00, 0.00, -23.50), Vector3(9.50, 0.00, -23.50), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,door_042_entered,eva_042_said", "", false],
	"w3_042_done": [Vector3(4.40, 0.00, -23.30), Vector3(10.50, 0.00, -23.50), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,door_042_entered,eva_042_said,walkers_home", "", false],
	"w3_043_hall": [Vector3(25.90, 0.00, 3.68), Vector3(28.53, 1.70, 11.76), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,door_042_entered,eva_042_said,walkers_home,door_043_open,door_043_entered,eva_043_said", "", false],
	"w3_043_screen": [Vector3(26.27, 0.00, 5.77), Vector3(28.53, 1.80, 7.66), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,door_042_entered,eva_042_said,walkers_home,door_043_open,door_043_entered,eva_043_said", "", false],
	"w3_043_last": [Vector3(30.02, 0.00, 15.69), Vector3(31.59, 1.60, 20.86), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,door_042_entered,eva_042_said,walkers_home,door_043_open,door_043_entered,eva_043_said", "", false],
	"w3_044_room": [Vector3(8.72, 0.00, 22.71), Vector3(7.18, 0.60, 23.83), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,walkers_home,door_043_open,feed_passed,door_044_open,door_044_entered,eva_044_said", "", false],
	"w3_044_in": [Vector3(10.33, 0.00, 21.54), Vector3(7.34, 0.80, 23.71), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,walkers_home,door_043_open,feed_passed,door_044_open,door_044_entered,eva_044_said", "", false],
	"w3_045_room": [Vector3(-18.59, 0.00, 15.54), Vector3(-19.82, 1.00, 14.52), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,walkers_home,door_043_open,feed_passed,door_044_open,toys_tidied,door_045_open,door_045_entered", "", false],
	"w3_045_played": [Vector3(-18.73, 0.00, 15.07), Vector3(-19.70, 1.10, 14.36), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,walkers_home,door_043_open,feed_passed,door_044_open,toys_tidied,door_045_open,door_045_entered,recorder_back,recording_played", "", false],
	"w3_lift": [Vector3(-11.49, 0.00, 9.64), Vector3(-10.46, 1.00, 3.40), W3 + ",door_041_near,door_046_open", "", false],
	"w3_ring2": [Vector3(-14.46, 8.00, 2.03), Vector3(-12.99, 8.60, -7.50), W3 + ",door_041_near,door_046_open", "", false],
	"w3_046_room": [Vector3(-20.80, 8.00, -12.02), Vector3(-19.41, 8.30, -16.30), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,walkers_home,door_043_open,feed_passed,door_044_open,toys_tidied,door_045_open,recorder_back,recording_played,door_046_open,door_046_entered,eva_046_said", "", false],
	"w3_046_done": [Vector3(-20.62, 8.00, -12.59), Vector3(-19.26, 8.00, -16.77), W3 + ",door_041_near,door_041_entered,switched_on,door_042_open,walkers_home,door_043_open,feed_passed,door_044_open,toys_tidied,door_045_open,recorder_back,recording_played,door_046_open,door_046_entered,eva_046_said,floor_one_colour", "", false],
	"w3_047_hall": [Vector3(4.30, 8.00, -23.50), Vector3(10.00, 9.40, -23.70), W3 + ",door_046_open,floor_one_colour,door_047_open,door_047_entered,eva_047_said,frame_pressed", "", false],
	"w3_047_eight": [Vector3(13.20, 8.00, -23.80), Vector3(14.35, 9.40, -22.00), W3 + ",door_046_open,floor_one_colour,door_047_open,door_047_entered,eva_047_said,frame_pressed", "", false],
	"w3_048_board": [Vector3(24.70, 8.00, -0.03), Vector3(25.13, 9.40, 1.30), W3 + ",door_046_open,door_047_open,frame_pressed,door_048_open,door_048_entered,eva_048_said", "", false],
	"w3_048_done": [Vector3(24.70, 8.00, -0.03), Vector3(25.13, 9.40, 1.30), W3 + ",door_046_open,door_047_open,frame_pressed,door_048_open,door_048_entered,eva_048_said,all_watched", "", false],
	"w3_049_walk": [Vector3(8.96, 8.00, 22.54), Vector3(2.49, 8.80, 27.24), W3 + ",door_046_open,door_047_open,door_048_open,all_watched,door_049_open,door_049_entered,eva_049_said", "", false],
	"w3_049_back": [Vector3(2.49, 8.00, 27.24), Vector3(7.34, 8.00, 23.71), W3 + ",door_046_open,door_047_open,door_048_open,all_watched,door_049_open,door_049_entered,eva_049_said", "", false],
	"w3_050_screens": [Vector3(-20.93, 8.00, 13.84), Vector3(-23.12, 9.50, 12.25), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,walk_crossed,door_050_open,door_050_entered,eva_050_said", "", false],
	"w3_ring3": [Vector3(-13.86, 16.00, 1.95), Vector3(-12.99, 16.80, -7.50), W3 + ",door_046_open,door_051_open", "", false],
	"w3_051_walls": [Vector3(-20.14, 16.00, -11.80), Vector3(-21.10, 17.60, -17.90), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_051_entered,eva_051_said", "", false],
	"w3_051_real": [Vector3(-21.76, 16.00, -16.85), Vector3(-23.28, 17.45, -17.03), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_051_entered,eva_051_said", "", false],
	"w3_051_left": [Vector3(-21.31, 16.00, -15.97), Vector3(-23.21, 17.49, -17.09), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_051_entered,eva_051_said,original_found", "", false],
	"w3_052_board": [Vector3(8.15, 16.00, -23.50), Vector3(9.00, 17.42, -23.50), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_052_entered,eva_052_said", "", false],
	"w3_052_done": [Vector3(6.30, 16.00, -23.50), Vector3(11.00, 16.90, -23.50), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_052_entered,eva_052_said,bridge_mended", "", false],
	"w3_053_in": [Vector3(23.71, 16.00, -3.08), Vector3(25.54, 17.00, 1.59), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_053_entered,eva_053_said", "", false],
	"w3_053_changed": [Vector3(23.71, 16.00, -3.08), Vector3(25.54, 17.60, 1.59), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_053_entered,eva_053_said,wrong_room_left", "", false],
	"w3_053_door": [Vector3(25.30, 16.00, 0.19), Vector3(23.55, 17.40, -3.55), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_053_entered,eva_053_said,wrong_room_left", "", false],
	"w3_054_tray": [Vector3(7.42, 16.00, 23.66), Vector3(6.53, 17.60, 24.30), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_054_entered,eva_054_said", "", false],
	"w3_054_room": [Vector3(8.96, 16.00, 22.54), Vector3(4.51, 17.60, 25.77), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_054_entered,eva_054_said", "", false],
	"w3_054_done": [Vector3(7.26, 16.00, 23.77), Vector3(6.53, 17.45, 24.30), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_054_entered,eva_054_said,beads_sorted", "", false],
	"w3_055_chair": [Vector3(-16.77, 16.00, 15.26), Vector3(-20.67, 17.20, 14.16), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_055_entered", "", false],
	"w3_055_sit": [Vector3(-20.53, 15.58, 14.13), Vector3(-22.55, 17.25, 12.66), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_055_entered,sat_in_chair", "", false],
	"w3_055_badge": [Vector3(-20.53, 15.58, 14.13), Vector3(-22.12, 16.95, 13.10), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_055_entered,sat_in_chair,asked_nicely", "", false],
	"w3_056_table": [Vector3(-19.97, 24.00, -14.59), Vector3(-19.41, 25.00, -16.30), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_056_entered,eva_056_said", "", false],
	"w3_056_done": [Vector3(-19.78, 24.00, -15.16), Vector3(-19.41, 25.00, -16.30), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_056_entered,eva_056_said,rabbit_followed", "", false],
	"w3_057_row": [Vector3(4.50, 24.00, -23.50), Vector3(16.00, 25.60, -23.50), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_057_entered,eva_057_said", "", false],
	"w3_057_shut": [Vector3(12.00, 24.00, -23.50), Vector3(22.00, 25.50, -23.40), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_057_entered,eva_057_said,lockdown_walked", "", false],
	"w3_057_end": [Vector3(23.20, 24.00, -23.30), Vector3(25.60, 25.60, -23.10), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_057_entered,eva_057_said,lockdown_walked", "", false],
	"w3_058_floor": [Vector3(24.54, 24.00, 0.44), Vector3(25.05, 24.75, 1.69), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_058_entered,eva_058_said", "", false],
	"w3_058_keys": [Vector3(24.50, 24.00, 0.66), Vector3(24.31, 24.60, 1.67), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_058_entered,eva_058_said", "", false],
	"w3_058_done": [Vector3(24.76, 24.00, 0.47), Vector3(25.14, 24.70, 1.66), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_058_entered,eva_058_said,block_in_hole", "", false],
	"w3_059_store": [Vector3(9.61, 24.00, 22.07), Vector3(-2.37, 25.00, 30.77), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_059_open,door_059_entered,eva_059_said", "", false],
	"w3_059_file": [Vector3(-1.92, 24.00, 30.19), Vector3(-3.09, 24.95, 30.80), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_059_open,door_059_entered,eva_059_said,file_played", "", false],
	"w3_060_room": [Vector3(-17.53, 24.00, 16.31), Vector3(-21.50, 24.90, 13.43), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_059_open,door_060_open,door_060_entered,eva_060_said", "", false],
	"w3_060_board": [Vector3(-19.15, 24.00, 15.13), Vector3(-21.01, 24.50, 13.78), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_059_open,door_060_open,door_060_entered,eva_060_said", "", false],
	"w3_060_three": [Vector3(-19.15, 24.00, 15.13), Vector3(-21.01, 24.40, 13.78), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_059_open,door_060_open,door_060_entered,eva_060_said,trap_stage_1,trap_stage_2", "", false],
	"w3_060_login": [Vector3(-19.07, 24.00, 15.19), Vector3(-20.45, 25.40, 14.19), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_059_open,door_060_open,door_060_entered,eva_060_said,trap_stage_1,trap_stage_2,trap_stage_3", "", false],
	"w3_060_open": [Vector3(-19.40, 24.00, 13.10), Vector3(-25.62, 25.50, 12.29), W3 + ",door_046_open,door_047_open,door_048_open,door_049_open,door_050_open,door_051_open,door_052_open,door_053_open,door_054_open,door_055_open,door_056_open,door_057_open,door_058_open,door_059_open,door_060_open,door_060_entered,eva_060_said,trap_stage_1,trap_stage_2,trap_stage_3,admin_signed", "", false],
	"w3_arrival": [Vector3(0, 0, 13.0), Vector3(-2.0, 3.6, 0.0), W3, "", false],
	"w3_up": [Vector3(0, 0, 12.0), Vector3(-1.0, 24.0, -6.0), W3, "", false],
	"w3_041_cell": [Vector3(-9.5, 0, -1.5), Vector3(-15.2, 2.2, -4.9), W3, "", false],
	"ui_pockets": [Vector3(0, 0, 0), Vector3(0, 1, -1), "intro", "", false],
	# name: [player position, look at, flags, items, flashlight]
	"w2_021_gate": [Vector3(-9.3, 0, 5.4), Vector3(-13.6, 1.3, 7.9), W2, "", false],
	"w2_022_room": [Vector3(-18.25, -3, -15.4), Vector3(-15.0, -2.9, -21.0), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,eva_022_said", "", false],
	"w2_022_down": [Vector3(-16.6, -0.9, -9.6), Vector3(-20.0, -3.0, -11.6), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,eva_022_said", "", false],
	"w2_023_room": [Vector3(6.6, -3, -23.5), Vector3(11.5, -1.6, -23.5), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,lamps_lit,door_023_open,door_023_entered,eva_023_said", "", false],
	"w2_023_tray": [Vector3(10.0, -3, -23.5), Vector3(11.5, -1.3, -23.5), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,lamps_lit,door_023_open,door_023_entered,eva_023_said", "", false],
	"w2_024_hall": [Vector3(22.5, -3, -8.03), Vector3(29.0, -1.8, 3.2), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,lamps_lit,door_023_open,door_023_entered,stone_free,door_024_open,door_024_entered,eva_024_said", "", false],
	"w2_024_turned": [Vector3(26.35, -3, -1.36), Vector3(30.35, -1.6, 5.57), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,lamps_lit,door_023_open,door_023_entered,stone_free,door_024_open,door_024_entered,eva_024_said", "", false],
	"w2_025_arcade": [Vector3(15.3, 0, 7.9), Vector3(32.76, 1.2, 19.26), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,lamps_lit,door_023_open,door_023_entered,stone_free,door_024_open,door_024_entered,watchers_passed,door_025_open,door_025_entered", "", false],
	"w2_025_boat": [Vector3(26.45, 0, 15.39), Vector3(26.38, 0.2, 16.61), W2 + ",door_021_entered,sun_taken,door_022_open,door_022_entered,lamps_lit,door_023_open,door_023_entered,stone_free,door_024_open,door_024_entered,watchers_passed,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived", "", false],
	"w2_court2": [Vector3(37.5, 4, 21.6), Vector3(52.0, 6.0, 16.0), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open", "", false],
	"w2_026_room": [Vector3(56.9, 1, 4.65), Vector3(60.5, 2.4, 4.65), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_026_entered,eva_026_said", "", false],
	"w2_026_done": [Vector3(58.3, 1, 4.65), Vector3(60.5, 2.9, 4.65), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_026_entered,eva_026_said,mural_done", "", false],
	"w2_027_start": [Vector3(71.86, 1.00, 21.16), Vector3(79.11, 1.60, 33.72), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_026_entered,mural_done,door_027_open,door_027_entered,eva_027_said", "", false],
	"w2_027_far": [Vector3(95.11, 1.00, 61.43), Vector3(99.81, 2.20, 69.57), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_026_entered,mural_done,door_027_open,door_027_entered,eva_027_said", "", false],
	"w2_028_table": [Vector3(65.16, 1.00, 46.74), Vector3(64.36, 1.85, 48.13), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_028_entered,eva_028_said", "", false],
	"w2_029_crowd": [Vector3(43.76, 1.00, 51.65), Vector3(28.76, 2.40, 53.15), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_029_entered", "", false],
	"w2_029_lifted": [Vector3(27.76, 1.00, 51.65), Vector3(38.76, 1.90, 51.95), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_029_entered,figure_found,eva_029_said", "", false],
	"w2_029_child": [Vector3(28.16, 1.00, 53.75), Vector3(26.76, 1.60, 54.55), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_029_entered,figure_found,eva_029_said", "", false],
	"w2_030_board": [Vector3(23.71, 1.00, 31.76), Vector3(22.61, 2.55, 29.85), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said", "", false],
	"w2_court3": [Vector3(87.0, 8, 30.0), Vector3(104.0, 9.5, 24.0), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open", "", false],
	"w2_031_hall": [Vector3(93.45, 5.0, 4.8), Vector3(114.23, 6.5, -7.2), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_031_entered,eva_031_said", "", false],
	"w2_031_narrow": [Vector3(110.77, 5.0, -5.2), Vector3(115.53, 6.5, -7.95), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_031_entered,eva_031_said", "", false],
	"w2_032_seesaw": [Vector3(117.47, 5.0, 11.1), Vector3(118.98, 5.85, 11.97), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_032_entered,eva_032_said", "", false],
	"w2_033_garden": [Vector3(123.5, 5.0, 33.15), Vector3(124.2, 5.4, 39.15), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_033_entered,eva_033_said", "", false],
	"w2_033_vase": [Vector3(123.0, 5.0, 36.15), Vector3(123.5, 5.7, 37.55), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_033_entered,eva_033_said", "", false],
	"w2_034_house": [Vector3(107.42, 5.0, 51.0), Vector3(104.13, 5.0, 52.9), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_034_entered,eva_034_said", "", false],
	"w2_035_rings": [Vector3(82.53, 5.0, 45.2), Vector3(81.32, 5.95, 44.5), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_035_entered,eva_035_said", "", false],
	"w2_stair4": [Vector3(100.0, 8, 34.0), Vector3(100.0, 9.8, 46.0), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_036_open", "", false],
	"w2_court4": [Vector3(100, 12, 78), Vector3(100, 13.6, 100), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_036_entered,eva_036_said", "", false],
	"w2_036_box": [Vector3(123.37, 9.0, 86.48), Vector3(124.65, 9.7, 87.7), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_036_entered,eva_036_said", "", false],
	"w2_036_drawn": [Vector3(122.85, 9.0, 84.58), Vector3(125.85, 10.4, 89.78), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_036_entered,eva_036_said,stub_taken", "", false],
	"w2_037_arches": [Vector3(117.35, 9.0, 108.95), Vector3(115.1, 10.3, 115.44), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_037_entered,eva_037_said", "", false],
	"w2_037_bridge": [Vector3(105.35, 9.0, 129.73), Vector3(97.85, 9.9, 142.72), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_037_entered,eva_037_said", "", false],
	"w2_038_drawing": [Vector3(91.5, 9.0, 115.8), Vector3(91.5, 10.3, 119.8), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said", "", false],
	"w2_038_copy": [Vector3(91.5, 9.0, 115.2), Vector3(91.5, 10.3, 111.3), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said", "", false],
	"w2_038_open": [Vector3(91.5, 9.0, 115.2), Vector3(91.5, 10.3, 111.3), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found", "", false],
	"w2_039_hall": [Vector3(76.65, 9.0, 98.55), Vector3(71.3, 10.4, 89.29), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said", "", false],
	"w2_039_pinned": [Vector3(72.05, 9.0, 90.59), Vector3(71.3, 10.2, 89.29), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned", "", false],
	"w2_040_approach": [Vector3(84.45, 9.0, 74.94), Vector3(63.56, 11.5, 59.12), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said", "", false],
	"w2_040_guardian": [Vector3(70.48, 9.0, 63.12), Vector3(63.56, 11.8, 59.12), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken", "", false],
	"w2_040_stage1": [Vector3(80.01, 9.0, 68.62), Vector3(71.35, 8.6, 63.62), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken", "", false],
	"w2_040_stage3": [Vector3(80.01, 9.0, 68.62), Vector3(71.35, 8.6, 63.62), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken,guardian_stage1,guardian_stage2", "", false],
	"w2_040_above": [Vector3(77.41, 14.0, 67.12), Vector3(70.92, 9.0, 63.37), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken", "", false],
	"w2_040_counter": [Vector3(77.87, 9.0, 71.14), Vector3(74.74, 10.2, 70.95), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken", "", false],
	"w2_040_round_door": [Vector3(65.76, 9.0, 65.3), Vector3(61.4, 10.0, 55.86), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken,guardian_stage1,guardian_stage2,guardian_lit", "", false],
	"w2_040_stone": [Vector3(59.57, 9.0, 56.82), Vector3(51.43, 10.3, 52.12), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken,guardian_stage1,guardian_stage2,guardian_lit", "", false],
	"w2_040_paper": [Vector3(58.71, 9.0, 56.32), Vector3(51.43, 10.3, 52.12), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken,guardian_stage1,guardian_stage2,guardian_lit,archive_seen", "", false],
	"w2_040_sheet": [Vector3(55.24, 9.0, 54.32), Vector3(53.51, 9.6, 53.32), W2 + ",door_021_entered,door_025_open,door_025_entered,boat_taken,boat_floating,boat_arrived,door_026_open,door_027_open,door_028_open,door_029_open,door_030_open,door_030_entered,eva_030_said,stone_in_bowl,door_031_open,door_032_open,door_033_open,door_034_open,door_035_open,door_036_open,door_037_open,door_038_open,door_038_entered,eva_038_said,differences_found,door_039_open,door_039_entered,eva_039_said,sheet_taken,line_drawn,sheet_pinned,door_040_open,door_040_entered,eva_040_said,guardian_woken,guardian_stage1,guardian_stage2,guardian_lit,archive_seen,archive_read", "", false],
	"w2_021_near": [Vector3(-11.0, 0, 8.6), Vector3(-13.4, 0.9, 6.8), W2, "", false],
	"wake": [Vector3(-2.0, 0, 5.3), Vector3(0, 1.3, 0), "intro", "", false],
	"torch": [Vector3(-2.0, 0, 5.3), Vector3(-1.2, 1.1, 0), "intro", "flashlight", true],
	"table": [Vector3(-2.5, 0, 4.3), Vector3(-3.6, 0.65, 4.3), "intro", "", false],
	"lab_on": [Vector3(-2.6, 0, 6.4), Vector3(1.6, 1.0, 1.0), "intro,power_on", "", false],
	"desk": [Vector3(1.9, 0, 2.6), Vector3(3.5, 1.05, 2.3), "intro,power_on", "", false],
	"bed": [Vector3(0.6, 0, 2.6), Vector3(-3.4, 0.8, 5.4), "intro,power_on", "", false],
	"generator": [Vector3(1.6, 0, 5.2), Vector3(3.6, 0.9, 5.9), "intro,power_on", "", false],
	"door1": [Vector3(0.5, 0, 2.0), Vector3(0.2, 1.2, 0), "intro,power_on,door_001_unlocked", "", false],
	"marks": [Vector3(0.5, 0, 0.95), Vector3(0.6, 1.1, 0), "intro,power_on", "", false],
	"locker": [Vector3(-2.4, 0, 1.6), Vector3(-3.8, 1.0, 1.2), "intro,power_on,locker_open", "", false],
	"corridor": [Vector3(0.3, 0, -1.2), Vector3(0, 1.35, -20), "intro,power_on,door_001_unlocked,door_001_open", "", false],
	"corridor2": [Vector3(0.6, 0, -15.5), Vector3(-0.4, 1.3, -24), "intro,power_on", "", false],
	"relay": [Vector3(-2.3, 0, -6.2), Vector3(-9, 1.2, -6), "intro,power_on", "", false],
	"console": [Vector3(-7.3, 0, -6.3), Vector3(-9.2, 1.1, -5.6), "intro,power_on", "", false],
	"tape": [Vector3(-7.7, 0, -7.4), Vector3(-8.9, 0.8, -8.6), "intro,power_on", "", false],
	"archive": [Vector3(2.5, 0, -11.2), Vector3(8, 1.2, -12.3), "intro,power_on", "", false],
	"pictures": [Vector3(6.4, 0, -13.0), Vector3(9.4, 1.8, -12.0), "intro,power_on", "", false],
	"photos": [Vector3(4.5, 0, -10.0), Vector3(4.6, 0.75, -8.9), "intro,power_on", "", false],
	"stranger": [Vector3(0.3, 0, -12.6), Vector3(0, 1.3, -25), "intro,power_on,clocks_solved", "", false],
	"door4": [Vector3(0.9, 0, -16.2), Vector3(-1.7, 1.2, -18), "intro,power_on,clocks_solved,stranger_seen,door_004_open", "", false],
	# Door 005
	"room5_door": [Vector3(-2.4, 0, -23.0), Vector3(-5.0, 1.0, -25.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open", "flashlight", true],
	"room5_pool": [Vector3(-3.6, 0, -24.0), Vector3(-6.0, 0.4, -24.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open", "flashlight", true],
	"room5_north": [Vector3(-3.4, 0, -24.0), Vector3(-3.6, 0.7, -26.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open", "flashlight", true],
	"room5_south": [Vector3(-3.4, 0, -25.0), Vector3(-3.2, 1.2, -22.4), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open", "flashlight", true],
	"room5_dry": [Vector3(-3.6, 0, -24.0), Vector3(-6.0, 0.3, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open" + ",pools_solved", "flashlight", true],
	"door6": [Vector3(0.0, 0, -22.0), Vector3(1.7, 1.2, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open" + ",pools_solved", "tide_key", false],
	"ui_pool": [Vector3(-4.2, 0, -24.6), Vector3(-5.2, 0.4, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open", "flashlight", false],
	"ui_marker": [Vector3(-4.2, 0, -24.6), Vector3(-6.2, 0.7, -25.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open", "", false],
	# Door 006
	"room6_door": [Vector3(1.9, 0, -24.0), Vector3(5.5, 1.1, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"room6_lamp": [Vector3(2.6, 0, -23.0), Vector3(7.4, 1.1, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"room6_wall": [Vector3(3.0, 0, -24.6), Vector3(7.4, 1.1, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open" + "", "flashlight", false],
	"room6_bed": [Vector3(5.6, 0, -22.4), Vector3(3.0, 0.6, -27.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"room6_shelf": [Vector3(5.0, 0, -23.4), Vector3(6.4, 0.9, -27.4), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"room6_drawing": [Vector3(3.6, 0, -23.0), Vector3(3.6, 1.6, -21.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"room6_marks": [Vector3(3.0, 0, -23.2), Vector3(4.4, 0.0, -24.1), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"room6_pose": [Vector3(3.0, 0, -24.6), Vector3(7.4, 1.1, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"room6_solved": [Vector3(3.0, 0, -24.6), Vector3(7.4, 1.1, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open" + ",rabbit_solved", "flashlight", false],
	"room7_door": [Vector3(-5.2, 0, -30.8), Vector3(-7.5, 1.2, -30.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered", "flashlight", false],
	"room7_hall": [Vector3(-2.4, 0, -29.2), Vector3(-6.5, 1.2, -32.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered", "flashlight", false],
	"room7_open": [Vector3(-5.2, 0, -30.8), Vector3(-9.5, 1.0, -30.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open", "flashlight", false],
	"ui_knock": [Vector3(-6.0, 0, -30.8), Vector3(-7.5, 1.2, -30.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered", "flashlight", false],
	"room8_in": [Vector3(2.4, 0, -30.8), Vector3(5.5, 1.0, -30.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered", "flashlight", false],
	"room8_piano": [Vector3(4.6, 0, -31.2), Vector3(4.6, 0.7, -29.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered", "flashlight", false],
	"room8_stairs": [Vector3(4.6, 0, -30.5), Vector3(4.6, 0.7, -32.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered", "flashlight", false],
	"room8_bath": [Vector3(5.0, 0, -30.6), Vector3(6.8, 0.5, -33.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered", "flashlight", false],
	"room8_window": [Vector3(5.0, 0, -31.2), Vector3(6.4, 1.4, -28.4), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered", "flashlight", false],
	"room8_open": [Vector3(4.6, 0, -30.8), Vector3(8.8, 1.1, -30.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered,hiding_found,door_009_open", "flashlight", false],
	"ui_hiding": [Vector3(4.6, 0, -30.0), Vector3(4.6, 0.7, -31.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open,rabbit_solved,door_007_open,door_007_entered,knock_solved,door_008_open,door_008_entered", "flashlight", false],
	# Door 009
	"room9_in": [Vector3(-2.4, 0, -37.0), Vector3(-6.0, 1.2, -37.0), DOOR_9 + ",door_009_entered", "flashlight", false],
	"room9_table": [Vector3(-3.4, 0, -36.2), Vector3(-5.0, 0.85, -37.0), DOOR_9 + ",door_009_entered", "flashlight", false],
	"room9_banner": [Vector3(-4.0, 0, -37.0), Vector3(-7.4, 2.1, -37.0), DOOR_9 + ",door_009_entered", "flashlight", false],
	"room9_corner": [Vector3(-2.6, 0, -35.2), Vector3(-6.8, 1.0, -38.8), DOOR_9 + ",door_009_entered", "flashlight", false],
	"room9_corner_floor": [Vector3(-5.8, 0, -38.2), Vector3(-7.0, 0.12, -39.05), DOOR_9 + ",door_009_entered", "flashlight", false],
	"room9_lit": [Vector3(-3.4, 0, -36.2), Vector3(-5.0, 0.85, -37.0), DOOR_9 + ",door_009_entered,card_decoded,door_010_open", "flashlight", false],
	# Door 010
	"room10_in": [Vector3(2.4, 0, -37.0), Vector3(5.5, 1.0, -37.0), DOOR_9 + ",card_decoded,door_010_open,door_010_entered", "flashlight", false],
	"room10_house": [Vector3(2.7, 0, -37.0), Vector3(4.0, 0.85, -37.0), DOOR_9 + ",card_decoded,door_010_open,door_010_entered", "flashlight", false],
	"room10_plan": [Vector3(3.0, 0, -36.2), Vector3(3.2, 1.45, -34.5), DOOR_9 + ",card_decoded,door_010_open,door_010_entered", "flashlight", false],
	"room10_glass": [Vector3(2.6, 0, -35.8), Vector3(6.4, 1.0, -37.6), DOOR_9 + ",card_decoded,door_010_open,door_010_entered", "flashlight", false],
	"room10_held": [Vector3(2.7, 0, -37.0), Vector3(4.0, 0.85, -37.0), DOOR_9 + ",card_decoded,door_010_open,door_010_entered", "flashlight", false],
	"room10_solved": [Vector3(2.7, 0, -37.0), Vector3(5.5, 1.1, -37.2), DOOR_9 + ",card_decoded,door_010_open,door_010_entered,dollhouse_solved,door_011_open,world1_midpoint", "flashlight", false],
	"room10_wall": [Vector3(3.25, 0, -37.0), Vector3(3.25, 1.2, -39.6), DOOR_9 + ",card_decoded,door_010_open,door_010_entered,dollhouse_solved,door_011_open,world1_midpoint", "flashlight", false],
	# Door 011
	"room11_in": [Vector3(-2.4, 0, -45.0), Vector3(-6.0, 1.2, -45.0), DOOR_11 + ",door_011_entered", "", false],
	"room11_desk": [Vector3(-4.2, 0, -44.3), Vector3(-4.2, 1.05, -43.0), DOOR_11 + ",door_011_entered", "", false],
	"room11_windows": [Vector3(-3.2, 0, -43.4), Vector3(-4.0, 1.5, -47.5), DOOR_11 + ",door_011_entered", "", false],
	"room11_turnstile": [Vector3(-4.2, 0, -44.0), Vector3(-5.8, 0.8, -45.2), DOOR_11 + ",door_011_entered", "", false],
	"room11_directory": [Vector3(-2.9, 0, -44.0), Vector3(-1.8, 1.5, -43.5), DOOR_11 + ",door_011_entered", "", false],
	"room11_signed": [Vector3(-4.4, 0, -44.0), Vector3(-4.5, 1.08, -43.1), DOOR_11 + ",door_011_entered,visitor_signed", "visitor_badge", false],
	"room11_after": [Vector3(-3.6, 0, -44.6), Vector3(-8.5, 1.2, -45.0), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open", "visitor_badge", false],
	"room12_in": [Vector3(2.4, 0, -45.0), Vector3(6.0, 1.0, -45.0), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered", "visitor_badge", false],
	"room12_table": [Vector3(3.7, 0, -45.0), Vector3(4.9, 0.78, -45.0), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered", "visitor_badge", false],
	"room12_some": [Vector3(3.7, 0, -45.0), Vector3(4.9, 0.78, -45.0), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered", "visitor_badge", false],
	"room12_room": [Vector3(6.8, 0, -43.2), Vector3(3.0, 1.0, -46.0), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered", "visitor_badge", false],
	"room12_solved": [Vector3(3.4, 0, -44.0), Vector3(7.5, 1.1, -45.0), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open", "visitor_badge", false],
	"room13_dark": [Vector3(-2.6, 0, -51.0), Vector3(-7.4, 1.3, -51.2), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open,door_013_entered", "", false],
	"room13_shape": [Vector3(-3.6, 0, -50.8), Vector3(-7.8, 1.4, -51.2), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open,door_013_entered", "", false],
	"room13_hiding": [Vector3(-3.6, 0, -50.8), Vector3(-7.8, 1.4, -51.2), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open,door_013_entered", "", false],
	"room13_lit": [Vector3(-3.0, 0, -52.0), Vector3(-7.4, 1.2, -51.2), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open,door_013_entered,coat_seen", "", false],
	"room13_room": [Vector3(-6.6, 0, -50.0), Vector3(-3.0, 0.8, -52.0), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open,door_013_entered,coat_seen", "", false],
	"room13_open": [Vector3(-3.4, 0, -51.2), Vector3(-8.5, 1.2, -51.2), DOOR_11 + ",door_011_entered,visitor_signed,turnstile_passed,door_012_open,door_012_entered,pairs_solved,door_013_open,door_013_entered,coat_seen,door_014_open", "", false],
	# Door 014
	"room14_in": [Vector3(2.4, 0, -51.2), Vector3(5.5, 1.0, -51.2), DOOR_14 + ",door_014_entered", "", false],
	"room14_board": [Vector3(3.7, 0, -51.2), Vector3(5.5, 0.95, -51.2), DOOR_14 + ",door_014_entered", "", false],
	"room14_pads": [Vector3(3.7, 0, -50.4), Vector3(5.05, 0.92, -51.0), DOOR_14 + ",door_014_entered", "", false],
	"room14_room": [Vector3(2.2, 0, -49.2), Vector3(5.5, 1.0, -52.4), DOOR_14 + ",door_014_entered", "", false],
	"room14_open": [Vector3(3.6, 0, -50.2), Vector3(4.6, 0.7, -51.2), DOOR_14 + ",door_014_entered,marble_home,door_015_open", "", false],
	"room14_after": [Vector3(3.8, 0, -51.2), Vector3(8.5, 1.2, -51.2), DOOR_14 + ",door_014_entered,marble_home,door_015_open", "", false],
	# Door 015
	"room15_in": [Vector3(-2.4, 0, -57.4), Vector3(-6.0, 1.0, -57.4), DOOR_15 + ",door_015_entered", "", false],
	"room15_orrery": [Vector3(-2.9, 0, -57.4), Vector3(-4.85, 0.85, -57.4), DOOR_15 + ",door_015_entered", "", false],
	"room15_cranks": [Vector3(-3.0, 0, -56.6), Vector3(-4.3, 0.8, -57.4), DOOR_15 + ",door_015_entered", "", false],
	"room15_room": [Vector3(-2.3, 0, -55.4), Vector3(-6.0, 1.2, -58.6), DOOR_15 + ",door_015_entered", "", false],
	"room15_drawing": [Vector3(-5.6, 0, -55.6), Vector3(-7.38, 1.5, -55.7), DOOR_15 + ",door_015_entered", "", false],
	"room15_open": [Vector3(-2.9, 0, -57.4), Vector3(-4.0, 0.7, -57.4), DOOR_15 + ",door_015_entered,orrery_aligned,door_016_open", "", false],
	"room15_after": [Vector3(-4.4, 0, -55.8), Vector3(-8.5, 1.2, -57.4), DOOR_15 + ",door_015_entered,orrery_aligned,door_016_open", "", false],
	# Door 016
	"room16_in": [Vector3(2.4, 0, -57.4), Vector3(6.0, 1.0, -57.4), DOOR_16 + ",door_016_entered", "", false],
	"room16_prints": [Vector3(3.9, 0, -57.4), Vector3(4.95, 0.0, -57.2), DOOR_16 + ",door_016_entered", "", false],
	"room16_room": [Vector3(2.2, 0, -55.4), Vector3(5.5, 1.0, -58.8), DOOR_16 + ",door_016_entered", "", false],
	"room16_frame": [Vector3(5.8, 0, -57.6), Vector3(7.3, 1.2, -59.2), DOOR_16 + ",door_016_entered", "", false],
	"room16_still": [Vector3(3.9, 0, -57.4), Vector3(4.95, 0.0, -57.2), DOOR_16 + ",door_016_entered,hand_matched", "", false],
	"room16_after": [Vector3(3.8, 0, -57.4), Vector3(8.5, 1.2, -57.4), DOOR_16 + ",door_016_entered,hand_matched,door_017_open", "", false],
	# Door 017
	"room17_in": [Vector3(-2.4, 0, -63.6), Vector3(-6.0, 1.3, -63.9), DOOR_17 + ",door_017_entered", "", false],
	"room17_mirror": [Vector3(-4.6, 0, -63.8), Vector3(-7.37, 1.5, -63.95), DOOR_17 + ",door_017_entered", "", false],
	"room17_near": [Vector3(-4.6, 0, -63.8), Vector3(-7.37, 1.5, -63.95), DOOR_17 + ",door_017_entered", "", false],
	"room17_room": [Vector3(-2.2, 0, -62.0), Vector3(-6.0, 1.0, -65.0), DOOR_17 + ",door_017_entered", "", false],
	"room17_covered": [Vector3(-4.6, 0, -63.8), Vector3(-7.37, 1.5, -63.95), DOOR_17 + ",door_017_entered,mirror_covered", "", false],
	"room17_band": [Vector3(-4.2, 0, -64.0), Vector3(-3.8, 0.8, -65.1), DOOR_17 + ",door_017_entered,mirror_covered,door_018_open", "", false],
	# Door 018
	"room18_in": [Vector3(2.4, 0, -63.6), Vector3(6.0, 1.1, -63.0), DOOR_18 + ",door_018_entered", "", false],
	"room18_radio": [Vector3(5.6, 0, -63.0), Vector3(6.9, 1.1, -62.9), DOOR_18 + ",door_018_entered", "", false],
	"room18_room": [Vector3(2.2, 0, -62.0), Vector3(5.5, 1.0, -64.5), DOOR_18 + ",door_018_entered", "", false],
	"room18_found": [Vector3(5.6, 0, -63.0), Vector3(6.9, 1.1, -62.9), DOOR_18 + ",door_018_entered,station_0_found", "", false],
	"room18_after": [Vector3(5.0, 0, -63.4), Vector3(8.5, 1.2, -65.2), DOOR_18 + ",door_018_entered,station_0_found,station_1_found,station_2_found,stations_found,door_019_open", "", false],
	# Door 019
	"room19_in": [Vector3(-2.4, 0, -69.8), Vector3(-5.5, 1.2, -69.8), DOOR_19 + ",door_019_entered", "", false],
	"room19_table": [Vector3(-3.2, 0, -68.6), Vector3(-4.6, 0.8, -69.8), DOOR_19 + ",door_019_entered", "", false],
	"room19_prints": [Vector3(-4.6, 0, -69.0), Vector3(-6.4, 0.0, -71.2), DOOR_19 + ",door_019_entered,evening_sat,evening_seen", "", false],
	"room19_after": [Vector3(-4.0, 0, -70.6), Vector3(-8.5, 1.2, -71.3), DOOR_19 + ",door_019_entered,evening_sat,evening_seen,door_020_open", "", false],
	# Door 020
	"room20_booth": [Vector3(2.7, 0, -69.0), Vector3(2.6, 1.2, -67.4), DOOR_20 + ",door_020_entered", "", false],
	"room20_hall": [Vector3(3.8, 0, -69.8), Vector3(8.0, 0.8, -69.8), DOOR_20 + ",door_020_entered", "", false],
	"room20_monitor": [Vector3(2.6, 0, -68.9), Vector3(2.55, 1.4, -67.5), DOOR_20 + ",door_020_entered", "", false],
	"room20_prints": [Vector3(5.0, 0, -69.2), Vector3(7.0, 0.2, -70.4), DOOR_20 + ",door_020_entered", "", false],
	"room20_core": [Vector3(11.2, 0, -69.8), Vector3(13.7, 1.0, -69.8), DOOR_20 + ",door_020_entered,hall_crossed", "", false],
	"room20_island": [Vector3(11.6, 0, -69.8), Vector3(13.0, 0.95, -69.8), DOOR_20 + ",door_020_entered,hall_crossed", "", false],
	"room20_feeds": [Vector3(11.4, 0, -69.8), Vector3(16.5, 1.5, -69.8), DOOR_20 + ",door_020_entered,hall_crossed,badge_refused,hand_scanned,record_read,world1_complete,door_021_open", "", false],
	"w2_landing": [Vector3(0, 0, 25.5), Vector3(0, 3.0, 8.0), "world1_complete,door_021_open,world2_started,world2_arrived,flash_hint", "", false],
	"w2_court": [Vector3(0, 0, 13.0), Vector3(-6.0, 2.5, -8.0), "world1_complete,door_021_open,world2_started,world2_arrived,flash_hint", "", false],
	"w2_arch": [Vector3(-4.0, 0, 4.0), Vector3(-13.9, 3.2, 8.0), "world1_complete,door_021_open,world2_started,world2_arrived,flash_hint", "", false],
	"w2_moon": [Vector3(0, 0, 18.0), Vector3(20.0, 22.0, -60.0), "world1_complete,door_021_open,world2_started,world2_arrived,flash_hint", "", false],
	"room11_corridor": [Vector3(0.0, 0, -40.0), Vector3(-0.6, 1.2, -50.0), DOOR_11, "", false],
	"room6_open": [Vector3(3.0, 0, -24.6), Vector3(8.5, 1.1, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open" + ",rabbit_solved,door_007_open", "flashlight", false],
	"ui_shadow": [Vector3(3.4, 0, -23.4), Vector3(4.4, 1.0, -24.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "flashlight", false],
	"ui_rabbit": [Vector3(3.6, 0, -23.0), Vector3(3.6, 1.6, -21.6), "intro,power_on,clocks_solved,stranger_seen,door_004_open,fuse_cupboard_open,breakers_solved,door_005_open,pools_solved,door_006_open", "", false],
	"ui_terminal": [Vector3(2.2, 0, 2.4), Vector3(3.5, 1.05, 2.3), "intro,power_on", "", false],
	"ui_login": [Vector3(2.2, 0, 2.4), Vector3(3.5, 1.05, 2.3), "intro,power_on", "", false],
	"ui_network": [Vector3(-7.3, 0, -6.3), Vector3(-9.2, 1.1, -5.6), "intro,power_on", "", false],
	"ui_note": [Vector3(2.2, 0, 2.4), Vector3(3.5, 1.05, 2.3), "intro,power_on", "", false],
	"ui_photo": [Vector3(4.5, 0, -10.0), Vector3(4.6, 0.75, -8.9), "intro,power_on", "", false],
	"ui_keypad": [Vector3(6.4, 0, -13.0), Vector3(9.4, 1.8, -12.0), "intro,power_on", "", false],
	"ui_journal": [Vector3(2.2, 0, 2.4), Vector3(3.5, 1.05, 2.3), "intro,power_on", "flashlight,power_cell", false],
	# Door 004
	"room4_door": [Vector3(0.6, 0, -16.6), Vector3(-3.5, 1.2, -18.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open", "flashlight", true],
	"room4_in": [Vector3(-2.5, 0, -18.0), Vector3(-6.5, 1.1, -18.2), "intro,power_on,clocks_solved,stranger_seen,door_004_open", "flashlight", true],
	"room4_bed": [Vector3(-3.3, 0, -18.4), Vector3(-5.8, 0.6, -20.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open", "flashlight", true],
	"room4_south": [Vector3(-4.6, 0, -17.2), Vector3(-5.0, 0.8, -15.8), "intro,power_on,clocks_solved,stranger_seen,door_004_open", "flashlight", true],
	"room4_cupboard": [Vector3(-5.4, 0, -18.0), Vector3(-7.0, 1.2, -18.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open" + ",fuse_cupboard_open", "flashlight,fuse_card", true],
	"room4_lit": [Vector3(-3.3, 0, -18.4), Vector3(-5.8, 0.6, -20.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open" + ",fuse_cupboard_open,breakers_solved", "flashlight,fuse_card", false],
	"gate_open": [Vector3(0.0, 0, -17.0), Vector3(0.0, 1.3, -26.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open" + ",fuse_cupboard_open,breakers_solved", "", false],
	"ui_breakers": [Vector3(-5.4, 0, -18.0), Vector3(-7.0, 1.2, -18.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open" + ",fuse_cupboard_open", "flashlight,fuse_card", false],
	"ui_note4": [Vector3(-3.3, 0, -18.4), Vector3(-5.8, 0.6, -20.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open", "", false],
	"ui_torch": [Vector3(-3.3, 0, -18.4), Vector3(-5.8, 0.6, -20.0), "intro,power_on,clocks_solved,stranger_seen,door_004_open", "", false],
}

## Opens the screen a "ui_" view is about.
func _stage(id: String, game: Node) -> void:
	var t: TerminalView = game.terminal_view
	match id:
		"ui_terminal":
			t.show_terminal(game.world.find_child("Terminal", true, false))
			t._shown = 9999.0
		"ui_login":
			t.show_terminal(game.world.find_child("Terminal", true, false))
			t.submit("MARA7")
			t.submit("protocol.txt")
			t._shown = 9999.0
		"ui_network":
			t.show_terminal(game.world.get_node("Room002_Relay/Console/Terminal"))
			t.submit("route")
			t.network.puzzle.tiles = t.network.puzzle.answer.duplicate()
			t.network.puzzle.turn(Vector2i(3, 2))
		"ui_breakers":
			Journal.found = ["label_heater", "label_kettle", "label_fridge", "label_radio", "label_hall_lamp", "label_night_light"]
			game.breaker_view.puzzle = LoadPuzzle.new()
			EventBus.open_breakers.emit(game.world.find_child("BreakerPanel", true, false))
			for pair in [["heater", 0], ["kettle", 0], ["radio", 1]]:
				game.breaker_view.choose(pair[0])
				game.breaker_view.put(pair[1])
		"ui_pool":
			Journal.found = ["label_bucket_7", "label_bucket_4", "tide_marker"]
			game.jugs_view.puzzle = JugsPuzzle.new()
			EventBus.open_pool.emit(game.world.find_child("CrabPool", true, false))
			for m in ["fill_0", "pour_0", "empty_1", "pour_0"]:
				game.jugs_view.move(m)
		"room6_pose":
			var sr: ShadowRoom = game.world.find_child("ShadowRoom", true, false)
			sr.puzzle.set_solution()
			sr._place(false)
		"ui_shadow":
			EventBus.open_shadow.emit(game.world.find_child("ShadowRoom", true, false))
		"ui_knock":
			EventBus.open_knock.emit(game.world.find_child("KnockDoor", true, false))
		"ui_hiding":
			Journal.found = ["hide_note_1", "hide_note_2", "hide_note_3", "hide_note_4"]
			var hroom: HidingRoom = game.world.find_child("HidingRoom", true, false)
			hroom.puzzle.toggle("wardrobe")
			hroom.puzzle.toggle("curtain")
			EventBus.open_hiding.emit(hroom)
		"room17_near":
			var wroom: WardRoom = game.world.find_child("WardRoom", true, false)
			wroom.watch.step = 3
			wroom._show_step(3, false)
		"room12_some":
			var proom: PairsRoom = game.world.find_child("PairsRoom", true, false)
			for i in [0, PairsPuzzle.partner(0), 5, PairsPuzzle.partner(5), 2]:
				proom.flip(i)
		"room13_dark", "room13_shape", "room13_hiding":
			var croom: CoatRoom = game.world.find_child("CoatRoom", true, false)
			croom.state = CoatRoom.COMING      # hold the moment still for the picture
			game.world.environment.ambient_light_energy = CoatRoom.DARK
			if id != "room13_dark":
				croom.shape.visible = true
				croom._glass(0.0)
				croom.behind.light_energy = 0.22
				croom.pivot.rotation.y = deg_to_rad(CoatRoom.DOOR_OPEN)
			if id == "room13_hiding":
				croom.state = CoatRoom.THERE
				croom.hide_player(game.player)
		"w2_024_turned":      # as they look when the player turns round after a while
			var hall: WatcherHall = game.world.find_child("WatcherHall", true, false)
			for head: Node3D in hall.heads:
				var to: Vector3 = head.get_parent().to_local(game.player.camera.global_position) - head.position
				head.rotation.y = atan2(-to.x, -to.z)
		"room10_held":
			var lroom: LayoutRoom = game.world.find_child("LayoutRoom", true, false)
			lroom.hold("chair")
		"ui_rabbit": game.document_view.show_clue("evidence_rabbit")
		"ui_marker": game.document_view.show_clue("tide_marker")
		"ui_note4": game.document_view.show_clue("note_nightlight")
		"ui_torch": game.document_view.show_clue("evidence_torch")
		"ui_note": game.document_view.show_clue("note_password")
		"ui_photo": game.document_view.show_clue("evidence_photo")
		"ui_keypad":
			EventBus.open_keypad.emit(game.world.find_child("Keypad", true, false))
			game.keypad_view.press("7")
			game.keypad_view.press("9")
		"ui_pockets":
			for i in Inventory.catalog:
				Inventory.items.append(i)
			game.pause_view.show_page("inventory")
		"ui_hint":     # the longest journal entry: the last step of Door 096
			Journal.found = ["note_password", "drawing_family", "evidence_wristband"]
			for level in LevelManager.levels.filter(func(l): return l.id < 96):
				GameState.flags[String(level.complete).trim_prefix("flag:")] = true
			game.pause_view.show_page("journal")
			game.pause_view._hint_for = LevelManager.current_objective().text
			game.pause_view.show_page("journal")
		"ui_journal":
			Journal.found = ["note_password", "drawing_family", "evidence_wristband"]
			game.pause_view.show_page("journal")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	var folder: String = args[0]
	SaveManager.root = "user://shots/"      # the worlds save by themselves: never over a real game
	DirAccess.make_dir_recursive_absolute(SaveManager.root)
	var wanted: Array = Array(args[1].split(",")) if args.size() > 1 else VIEWS.keys() + ["menu", "players", "ending", "ending2"]
	for id in wanted:
		if id == "notes":
			await _notes(folder)
			continue
		if id.begins_with("play_"):
			await _play(folder, id.trim_prefix("play_"))
			continue
		if id.begins_with("help_"):
			await _help(folder, id.trim_prefix("help_"))
			continue
		if id.begins_with("new_"):
			await _new_player(folder, id.trim_prefix("new_"))
			continue
		if id in ["final", "final_first", "credits"]:
			await _final(folder, id)
			continue
		if id in ["menu", "players", "ending", "ending2"]:
			await _screen(folder, id)
			continue
		SaveManager.new_game()
		var v: Array = VIEWS[id]
		for f in v[2].split(",", false):
			GameState.flags[f] = true
		GameState.flags["flash_hint"] = true
		Inventory.items = Array(v[3].split(",", false))
		var game: Node = load("res://scenes/main/game_root.tscn").instantiate()
		add_child(game)
		game.player.global_position = v[0]
		game.player.set_physics_process(false)
		game.player.look_toward(v[1])
		game.player.light.visible = v[4]
		game.player.light.global_transform = game.player.camera.global_transform
		game.world.set_process(false)
		_stage(id, game)
		if GameState.flags.has("shot_figure"):
			var still: StillRoom = game.world.get_node("Room064")
			still.returns = 1
			still.show_time()
		if GameState.flags.has("shot_paint"):
			var paint: SkyRoom = game.world.get_node("Room072")
			paint.mix.scoops = [2, 1, 1]
			paint._dress()
		if GameState.flags.has("shot_grown"):
			var keeper: KeeperRoom = game.world.get_node("Room080")
			keeper.planted = [1, 3, 2]
			keeper._dress()
		if GameState.flags.has("shot_two"):
			var keeper: KeeperRoom = game.world.get_node("Room080")
			keeper.signing = true
			keeper.get_node("Reveal").visible = true
		if GameState.flags.has("shot_past"):      # a World 4 room always loads as "now"
			for room in game.world.find_children("Room*", "Node3D", false, false):
				if room is TimeRoom:
					room.past = true
					room.show_time()
		for i in 14:
			await get_tree().process_frame
			game.player.look_toward(v[1])
		if not id in ["ui_journal", "ui_pockets", "ui_hint"] and game.pause_view.visible:
			game.pause_view.close()      # losing window focus opens the pause menu, which is not what the picture is of
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [folder, id], 0.9)
		print("shot ", id)
		Narrative.clear()
		Audio.stop_all()
		game.free()
	get_tree().quit()

func _screen(folder: String, id: String) -> void:
	_pretend_players(id == "menu")
	if id == "ending2":
		for f in ["world1_complete", "world2_started", "world2_complete"]:
			GameState.flags[f] = true
		GameState.world_starts = {"2": 1800.0}
		GameState.play_time = 7260.0
		Journal.found = ["evidence_first_sun", "evidence_boat", "evidence_archive"]
	var menu: Node = load("res://scenes/main/%s.tscn" % {"menu": "main_menu", "players": "main_menu", "ending": "ending", "ending2": "ending"}[id]).instantiate()
	add_child(menu)
	for i in 14:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [folder, id], 0.9)
	print("shot ", id)
	menu.free()

## The "next step" helper: help_offer, help_room, help_screen (a close-up screen), help_pause, help_journal.
func _help(folder: String, what: String) -> void:
	SaveManager.new_game()
	Settings.values.step_help = true
	for f in ["intro", "power_on", "flash_hint"]:
		GameState.flags[f] = true
	var game: Node = load("res://scenes/main/game_root.tscn").instantiate()
	add_child(game)
	game.intro_view.close()
	game.pause_view.close()
	game.player.set_physics_process(false)
	game.player.global_position = Vector3(1.6, 0, 2.9)
	game.player.look_toward(Vector3(3.5, 1.0, 2.2))
	for i in 10:
		await get_tree().process_frame
	if what == "screen":
		EventBus.open_terminal.emit(game.world.find_children("*", "Node3D", true, false).filter(func(n): return n is Terminal)[0])
		for i in 6:
			await get_tree().process_frame
	if what == "offer":
		game.step_help.fails = StepHelp.FAILS
	elif what == "pause":
		game.pause_view.show_page("resume")
		game.pause_view.open()
	elif what == "journal":
		game.pause_view.open()
		game.pause_view.show_page("journal")
	else:
		game.step_help.show_next()
	await get_tree().create_timer(1.0).timeout
	if not what in ["pause", "journal"] and game.pause_view.visible:
		game.pause_view.close()
		await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/help_%s.jpg" % [folder, what], 0.9)
	print("shot help_", what)
	Narrative.clear()
	Audio.stop_all()
	get_tree().paused = false
	game.free()

## What a new player sees: new_intro0 to new_intro3, new_move ... new_pause, new_stuck (with a subtitle), new_howto, new_settings,
## new_menu_howto, new_menu_settings, new_menu_doors, new_menu_erase.
func _new_player(folder: String, what: String) -> void:
	_pretend_players(what.begins_with("menu_"))
	var stage: Node
	if what.begins_with("menu_"):
		stage = load("res://scenes/main/main_menu.tscn").instantiate()
		add_child(stage)
		await get_tree().process_frame
		var named: String = {"menu_howto": "How to play", "menu_settings": "Settings", "menu_doors": "Doors", "menu_erase": "New game"}[what]
		for b in stage._main.get_children():
			if b is Button and b.text == named:
				b.pressed.emit()
				break
	else:
		SaveManager.player = Profiles.list()[0].id
		SaveManager.new_game()
		stage = load("res://scenes/main/game_root.tscn").instantiate()
		add_child(stage)
		if what.begins_with("intro"):
			stage.intro_view._show(int(what.trim_prefix("intro")))
		else:
			stage.intro_view.close()
			stage.pause_view.close()
			stage.player.set_physics_process(false)
			stage.player.global_position = Vector3(-2.4, 0, 4.4)
			stage.player.look_toward(Vector3(-3.52, 0.67, 4.32))
			if what == "howto":
				stage.pause_view.show_page("how_to_play")
			elif what == "settings":
				stage.pause_view.show_page("settings")
			elif what == "journal_open":
				stage.pause_view.show_page("journal")
			else:
				stage.hud.tips.set_process(false)
				stage.hud.tips._show(what)
				stage.hud.tips._box.visible = true
				if what == "stuck":
					EventBus.subtitle.emit("", "Someone knocked. From the other side.", 30.0)
	await get_tree().create_timer(1.6).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.resize(1280, 1280 * image.get_height() / image.get_width())
	image.save_jpg("%s/new_%s.jpg" % [folder, what], 0.9)
	print("shot new_", what)
	Narrative.clear()
	Audio.stop_all()
	get_tree().paused = false
	stage.free()

## One picture of every note, printout and picture, and of the journal with its longest pages.
func _notes(folder: String) -> void:
	SaveManager.new_game()
	for id in Journal.catalog:
		if Journal.catalog[id].get("evidence", false):
			Journal.found.append(id)
	Journal.catalog["evidence_sheet"].text = SecurityCore.sheet_text()
	var view := DocumentView.new()
	add_child(view)
	for id in Journal.catalog:
		view.show_clue(id)
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/note_%s.jpg" % [folder, id], 0.85)
		print("shot ", id)
		view.close()
	view.free()

## Two made-up players for the menu pictures; `chosen` puts the first one in play.
func _pretend_players(chosen: bool) -> void:
	for f in DirAccess.get_files_at(SaveManager.root):
		DirAccess.remove_absolute(SaveManager.root + f)
	SaveManager.player = 0
	var ids := [Profiles.add("Player 1"), Profiles.add("Sixteen letters!")]
	SaveManager.player = ids[0]
	SaveManager.new_game()
	GameState.flags["intro"] = true
	GameState.play_time = 4300.0
	SaveManager.save_game()
	SaveManager.player = ids[0] if chosen else 0

## An ending of Door 100 as it plays, a picture every second and a half: play_Truth, play_Freedom, play_Repetition, play_Unknown.
func _play(folder: String, ending: String) -> void:
	SaveManager.new_game()
	for f in VIEWS["w5_100_ajar"][2].split(",", false):
		GameState.flags[f] = true
	GameState.flags["flash_hint"] = true
	if ending == "Unknown":
		for id in Journal.catalog:
			if Journal.catalog[id].get("evidence", false):
				Journal.found.append(id)
	var game: Node = load("res://scenes/main/game_root.tscn").instantiate()
	add_child(game)
	game.world.finished.disconnect(game._ending)
	var room: ThresholdRoom = game.world.get_node("Room100")
	game.player.global_position = Vector3(0, 0.02, 5.2) if ending == "Freedom" else Vector3(0.3, 0.02, -127.9)
	await get_tree().create_timer(4.0 if ending == "Unknown" else 0.5).timeout
	game.pause_view.close()
	room._begin(ending)
	var n := 0
	while not room.card_due:
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		image.resize(800, 450)
		image.save_jpg("%s/play_%s_%02d.jpg" % [folder, ending, n], 0.85)
		n += 1
		if room.knocks >= 0 and room.knocks < 3:
			room.press("knock")
		await get_tree().create_timer(1.5).timeout
	print("shot play_", ending, "  ", n)
	Narrative.clear()
	Audio.stop_all()
	game.free()
	SceneManager._rect.modulate.a = 0.0

## The last card (with some evidence missing), the card straight after an ending, and the credits half way up.
func _final(folder: String, id: String) -> void:
	SaveManager.new_game()
	GameState.flags["world5_complete"] = true
	GameState.play_time = 34210.0
	GameState.endings = ["Truth"] if id == "final_first" else ["Truth", "Freedom", "Repetition", "Unknown"]
	GameState.last_ending = GameState.endings.back()
	for clue in Journal.catalog:
		if Journal.catalog[clue].get("evidence", false) and (id != "final_first" or hash(clue) % 3 > 0):
			Journal.found.append(clue)
	SaveManager.save_game()
	Endings.fresh = id == "final_first"
	var card: Control = load("res://scenes/main/ending.tscn").instantiate()
	add_child(card)
	if id == "credits":
		card.find_child("Credits", true, false).pressed.emit()
		await get_tree().create_timer(9.0).timeout
	for i in 14:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [folder, id], 0.9)
	print("shot ", id)
	Audio.stop_all()
	card.free()
