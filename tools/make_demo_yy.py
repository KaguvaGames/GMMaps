"""Writes the demo's .yy files (objects from their event .gml files, rooms, scripts) and the .yyp resource list.
Run after adding an event file or a page:  python tools/make_demo_yy.py
(Never gm-cli resourcetool: it re-saves the whole project.)"""
import json, os, re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMMaps_gml")
EVENTS = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_64": (64, 8), "CleanUp_0": (0, 12), "Other_3": (3, 7),
          "Alarm_0": (0, 2), "Other_63": (63, 7)}
OBJECTS = {"obj_maps_app": True, "obj_maps_menu": False, "obj_maps_map": False, "obj_maps_shapes": False,
           "obj_maps_geocode": False, "obj_maps_tests": False}
ROOMS = [("rm_maps_menu", ["obj_maps_app", "obj_maps_menu"]), ("rm_maps_map", ["obj_maps_map"]),
         ("rm_maps_shapes", ["obj_maps_shapes"]), ("rm_maps_geocode", ["obj_maps_geocode"]),
         ("rm_maps_tests", ["obj_maps_tests"])]
SCRIPTS = {"GMMaps_tools": "folders/GMMaps.yy", "scr_maps_demo": "folders/Demo/Scripts.yy"}


def dump(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(data, indent=2))


for name, persistent in OBJECTS.items():
    d = os.path.join(ROOT, "objects", name)
    evs = []
    for fn in sorted(os.listdir(d)):
        base = fn[:-4]
        if fn.endswith(".gml"):
            num, typ = EVENTS[base]
            evs.append({"$GMEvent": "v1", "%Name": "", "collisionObjectId": None, "eventNum": num, "eventType": typ,
                        "isDnD": False, "name": "", "resourceType": "GMEvent", "resourceVersion": "2.0"})
    dump(os.path.join(d, name + ".yy"), {
        "$GMObject": "", "%Name": name, "eventList": evs, "managed": True, "name": name, "overriddenProperties": [],
        "parent": {"name": "Objects", "path": "folders/Demo/Objects.yy"}, "parentObjectId": None,
        "persistent": persistent, "physicsAngularDamping": 0.1, "physicsDensity": 0.5, "physicsFriction": 0.2,
        "physicsGroup": 1, "physicsKinematic": False, "physicsLinearDamping": 0.1, "physicsObject": False,
        "physicsRestitution": 0.1, "physicsSensor": False, "physicsShape": 1, "physicsShapePoints": [],
        "physicsStartAwake": True, "properties": [], "resourceType": "GMObject", "resourceVersion": "2.0",
        "solid": False, "spriteId": None, "spriteMaskId": None, "visible": True})

for name, folder in SCRIPTS.items():
    dump(os.path.join(ROOT, "scripts", name, name + ".yy"), {
        "$GMScript": "v1", "%Name": name, "isCompatibility": False, "isDnD": False, "name": name,
        "parent": {"name": folder.split("/")[-1][:-3], "path": folder}, "resourceType": "GMScript",
        "resourceVersion": "2.0"})

view = {"hborder": 32, "hport": 720, "hspeed": -1, "hview": 720, "inherit": False, "objectId": None, "vborder": 32,
        "visible": False, "vspeed": -1, "wport": 1280, "wview": 1280, "xport": 0, "xview": 0, "yport": 0, "yview": 0}
for rname, objs in ROOMS:
    insts = []
    for i, o in enumerate(objs):
        iname = f"inst_{rname.upper()}_{i}"
        insts.append({"$GMRInstance": "v4", "%Name": iname, "colour": 4294967295, "frozen": False,
                      "hasCreationCode": False, "ignore": False, "imageIndex": 0, "imageSpeed": 1.0,
                      "inheritCode": False, "inheritedItemId": None, "inheritItemSettings": False, "isDnd": False,
                      "name": iname, "objectId": {"name": o, "path": f"objects/{o}/{o}.yy"}, "properties": [],
                      "resourceType": "GMRInstance", "resourceVersion": "2.0", "rotation": 0.0, "scaleX": 1.0,
                      "scaleY": 1.0, "x": 0.0, "y": 0.0})
    dump(os.path.join(ROOT, "rooms", rname, rname + ".yy"), {
        "$GMRoom": "v1", "%Name": rname, "creationCodeFile": "", "inheritCode": False, "inheritCreationOrder": False,
        "inheritLayers": False,
        "instanceCreationOrder": [{"name": x["name"], "path": f"rooms/{rname}/{rname}.yy"} for x in insts],
        "isDnd": False,
        "layers": [
            {"$GMRInstanceLayer": "", "%Name": "Instances", "depth": 0, "effectEnabled": True, "effectType": None,
             "gridX": 32, "gridY": 32, "hierarchyFrozen": False, "inheritLayerDepth": False,
             "inheritLayerSettings": False, "inheritSubLayers": True, "inheritVisibility": True, "instances": insts,
             "layers": [], "name": "Instances", "properties": [], "resourceType": "GMRInstanceLayer",
             "resourceVersion": "2.0", "userdefinedDepth": False, "visible": True},
            {"$GMRBackgroundLayer": "", "%Name": "Background", "animationFPS": 30.0, "animationSpeedType": 0,
             "colour": 4280424982, "depth": 100, "effectEnabled": True, "effectType": None, "gridX": 32, "gridY": 32,
             "hierarchyFrozen": False, "hspeed": 0.0, "htiled": False, "inheritLayerDepth": False,
             "inheritLayerSettings": False, "inheritSubLayers": True, "inheritVisibility": True, "layers": [],
             "name": "Background", "properties": [], "resourceType": "GMRBackgroundLayer", "resourceVersion": "2.0",
             "spriteId": None, "stretch": False, "userdefinedAnimFPS": False, "userdefinedDepth": False,
             "visible": True, "vspeed": 0.0, "vtiled": False, "x": 0, "y": 0}],
        "name": rname, "parent": {"name": "Rooms", "path": "folders/Demo/Rooms.yy"}, "parentRoom": None,
        "physicsSettings": {"inheritPhysicsSettings": False, "PhysicsWorld": False, "PhysicsWorldGravityX": 0.0,
                            "PhysicsWorldGravityY": 10.0, "PhysicsWorldPixToMetres": 0.1},
        "resourceType": "GMRoom", "resourceVersion": "2.0",
        "roomSettings": {"Height": 720, "inheritRoomSettings": False, "persistent": False, "Width": 1280},
        "sequenceId": None, "views": [view] * 8,
        "viewSettings": {"clearDisplayBuffer": True, "clearViewBackground": False, "enableViews": False,
                         "inheritViewSettings": False}, "volume": 1.0})

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMMaps", "extensions/GMMaps/GMMaps.yy"),
       ("ExtensionCore_api", "scripts/ExtensionCore_api/ExtensionCore_api.yy"),
       ("ExtensionCore_exports", "scripts/ExtensionCore_exports/ExtensionCore_exports.yy"),
       ("GMMaps_API", "scripts/GMMaps_API/GMMaps_API.yy")]
res += [(n, f"scripts/{n}/{n}.yy") for n in SCRIPTS]
res += [(n, f"objects/{n}/{n}.yy") for n in OBJECTS]
res += [(n, f"rooms/{n}/{n}.yy") for n, _ in ROOMS]
folders = [("ExtensionCore", "folders/ExtensionCore.yy"), ("GMMaps", "folders/GMMaps.yy"), ("Demo", "folders/Demo.yy"),
           ("Objects", "folders/Demo/Objects.yy"), ("Rooms", "folders/Demo/Rooms.yy"),
           ("Scripts", "folders/Demo/Scripts.yy")]
yyp = {
    "$GMProject": "v1", "%Name": "GMMaps",
    "AudioGroups": [{"$GMAudioGroup": "v1", "%Name": "audiogroup_default", "exportDir": "", "name": "audiogroup_default",
                     "resourceType": "GMAudioGroup", "resourceVersion": "2.0", "targets": -1}],
    "configs": {"children": [], "name": "Default"}, "defaultScriptType": 0,
    "Folders": [{"$GMFolder": "", "%Name": n, "folderPath": p, "name": n, "resourceType": "GMFolder",
                 "resourceVersion": "2.0"} for n, p in folders],
    "ForcedPrefabProjectReferences": [], "IncludedFiles": [], "isEcma": False, "LibraryEmitters": [],
    "MetaData": {"IDEVersion": "2024.14.4.222"}, "name": "GMMaps",
    "resources": [{"id": {"name": n, "path": p}} for n, p in res],
    "resourceType": "GMProject", "resourceVersion": "2.0",
    "RoomOrderNodes": [{"roomId": {"name": n, "path": f"rooms/{n}/{n}.yy"}} for n, _ in ROOMS],
    "templateType": "game",
    "TextureGroups": [{"$GMTextureGroup": "", "%Name": "Default", "autocrop": True, "border": 2,
                       "compressFormat": "bz2", "customOptions": "", "directory": "", "groupParent": None,
                       "isScaled": True, "loadType": "default", "mipsToGenerate": 0, "name": "Default",
                       "resourceType": "GMTextureGroup", "resourceVersion": "2.0", "targets": -1}]}
dump(os.path.join(ROOT, "GMMaps.yyp"), yyp)
print("ok:", len(res), "resources")
