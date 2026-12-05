class_name DialogueData
extends Resource

@export var id: StringName = &""
@export var speaker_key: String = ""
@export var line_keys: PackedStringArray = PackedStringArray()
## Optional Dialogue Manager script (.dialogue). When set and the DialogueManager autoload
## exists, DialogueBox plays it (with player choices) instead of line_keys.
## line_keys stays as the fallback and as the source for tests and story/quest variants.
@export var dm_resource: Resource = null
## Title inside dm_resource to start from; empty = the first title.
@export var dm_title: String = ""
## Extra localization keys shown after the Dialogue Manager conversation ends
## (quest progress, weather, world-cleared remarks appended by NpcActor).
@export var tail_keys: PackedStringArray = PackedStringArray()


func uses_dialogue_manager() -> bool:
	return dm_resource != null
