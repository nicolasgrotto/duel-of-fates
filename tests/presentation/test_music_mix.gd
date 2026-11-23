extends TestCase

const MIX: MusicMixData = preload("res://data/audio/music_mix.tres")


func test_an_impact_dips_the_music_and_releases_it() -> void:
	assert_eq(AudioMusicPolicy.impact_dip(0.0, MIX), 0.0)
	assert_almost(AudioMusicPolicy.impact_dip(MIX.impact_attack_seconds, MIX), MIX.impact_dip_db, 0.001)
	assert_almost(AudioMusicPolicy.impact_dip(MIX.impact_attack_seconds + MIX.impact_hold_seconds, MIX), MIX.impact_dip_db, 0.001)
	var halfway: float = MIX.impact_attack_seconds + MIX.impact_hold_seconds + MIX.impact_release_seconds * 0.5
	assert_almost(AudioMusicPolicy.impact_dip(halfway, MIX), MIX.impact_dip_db * 0.5, 0.001)
	assert_eq(AudioMusicPolicy.impact_dip(INF, MIX), 0.0)
	assert_true(MIX.impact_dip_db >= 4.0 and MIX.impact_dip_db <= 6.0, "the dip stays between 4 and 6 dB")


func test_a_new_impact_keeps_the_dip_continuous() -> void:
	var releasing: float = MIX.impact_attack_seconds + MIX.impact_hold_seconds + MIX.impact_release_seconds * 0.4
	var level: float = AudioMusicPolicy.impact_dip(releasing, MIX)
	var restarted: float = AudioMusicPolicy.restarted_dip(releasing, MIX)
	assert_almost(AudioMusicPolicy.impact_dip(restarted, MIX), level, 0.001)
	assert_eq(AudioMusicPolicy.restarted_dip(MIX.impact_attack_seconds + 0.05, MIX), MIX.impact_attack_seconds, "a dip in its hold starts holding again")
	assert_eq(AudioMusicPolicy.restarted_dip(INF, MIX), 0.0)


func test_the_combat_level_keeps_every_measured_track_above_the_margin() -> void:
	var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/audio/music/combat_level.json"))
	for name: String in report["tracks"]:
		var row: Dictionary = report["tracks"][name]
		var worst: float = minf(row["headroom_db"], row.get("climax_headroom_db", row["headroom_db"]))
		assert_true(worst - MIX.combat_db >= 0.0, "%s stays %.2f dB above the margin" % [name, worst - MIX.combat_db])
