"""Embed deterministic input replays in the Windows pack. No external scripts are loaded."""
from pathlib import Path
import re
dst=Path('game/checks')
dst.mkdir(exist_ok=True)
base="""extends Node
var root:Window
var process_frame:Signal
var physics_frame:Signal
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	root=get_tree().root
	physics_frame=get_tree().physics_frame
	process_frame=get_tree().process_frame
	call("_initialize")
func create_timer(t,always=true,physics=false,ignore=false):
	return get_tree().create_timer(t,always,physics,ignore)
func quit():
	get_tree().quit()
func arguments():
	var opt=OS.get_cmdline_user_args()
	var folder=ProjectSettings.globalize_path("user://proofs/")
	DirAccess.make_dir_recursive_absolute(folder)
	var tag=opt[2].validate_filename().replace(".","_").left(64)
	var flags=[]
	for s in opt.slice(3):flags.append(s.validate_filename().replace(".","_").left(64))
	if opt[1]=="journey":
		folder+=tag
		DirAccess.make_dir_recursive_absolute(folder)
		return [folder,"8","photos","final"]
	if opt[1]=="frame":return [folder+tag+".json","0","1","2","3","4","5","6","7","0"]
	return [folder,tag]+flags
"""
(dst/'base.gd').write_text(base,encoding='utf8')
for name in ['route','closeup','frame','journey','first_key','push','labels','bench','film','last','craftplay','weights','actions','porter','socket','carriers','link','stress','replay','reorder','trestle_test','lists','cards','exchange','pairs','visitor','mail','visit_return']:
    path=Path('tools')/(name+'.gd')
    if not path.exists(): continue
    s=path.read_text('utf-8-sig').replace("extends SceneTree",'extends "base.gd"').replace("OS.get_cmdline_user_args()","arguments()")
    (dst/path.name).write_text(s,encoding='utf8')
