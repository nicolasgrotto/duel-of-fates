extends TestCase

const SIDE_SCREEN: GDScript = preload("res://screens/side/side_screen.gd")
const INFILTRATION_SCREEN: GDScript = preload("res://screens/infiltration/infiltration_screen.gd")
const DUEL_SCREEN: GDScript = preload("res://screens/duel/duel_screen.gd")
const SideSectionData = preload("res://data/side/side_section_data.gd")
const MODE_MUSIC: ModeMusicData = preload("res://data/audio/mode_music.tres")
const SAGA_MUSIC: SagaMusicData = preload("res://data/audio/saga_music.tres")
const MIX: MusicMixData = preload("res://data/audio/music_mix.tres")
const ROUTES: Resource = preload("res://data/audio/screen_music.tres")
const SIDE_TRACKS: Dictionary = {
	"refinery_conduits": "side_refinery_conduits", "crossfire_mine": "side_crossfire_mine", "suspended_rooftops": "side_suspended_rooftops",
	"forge_passage": "side_forge_passage", "skyborne_deck": "side_skyborne_deck", "suspended_rooftops_saga": "side_suspended_rooftops",
}
const SAGA_PATH: String = "user://test_music_routes.cfg"


func after_each() -> void:
	SagaMode.release()
	if FileAccess.file_exists(SAGA_PATH):
		DirAccess.remove_absolute(SAGA_PATH)


func _music(name: String) -> MusicData:
	return load("res://data/audio/%s_music.tres" % name) as MusicData


func test_long_side_levels_play_their_own_track_and_sections_can_override_it() -> void:
	for file: String in SIDE_TRACKS:
		var level: SideLevelData = load("res://data/side/levels/%s.tres" % file) as SideLevelData
		assert_eq(SIDE_SCREEN.level_music(level, null), _music(SIDE_TRACKS[file]), file)
		assert_eq(SIDE_SCREEN.level_music(level, level.sections[0]), level.music, "%s: an empty section keeps the level track" % file)
	var level: SideLevelData = load("res://data/side/levels/forge_passage.tres") as SideLevelData
	var section: SideSectionData = SideSectionData.new()
	section.music = _music("side_boss_sting")
	assert_eq(SIDE_SCREEN.level_music(level, section), section.music)


func test_side_levels_without_a_track_fall_back_to_the_arena() -> void:
	var practice: SideLevelData = load("res://data/side/levels/proving_ground.tres") as SideLevelData
	assert_eq(practice.music, null)
	assert_eq(SIDE_SCREEN.level_music(practice, null), practice.arena.music)


func test_side_sections_set_the_floor_and_only_the_boss_section_opens_the_climax() -> void:
	var section: SideSectionData = SideSectionData.new()
	var floors: Array[float] = []
	for cue in [SideSectionData.MusicCue.TRAVERSAL, SideSectionData.MusicCue.ENCOUNTER, SideSectionData.MusicCue.PRESSURE, SideSectionData.MusicCue.BOSS]:
		section.music_cue = cue
		assert_eq(SIDE_SCREEN.cue_of(false, section), cue)
		floors.append(MIX.side_cue_floors[SIDE_SCREEN.cue_of(false, section)])
	assert_eq(floors[0], 0.0, "traversal keeps only the base")
	assert_true(floors[0] < floors[1] and floors[1] < floors[2] and floors[2] <= floors[3], "each cue opens more layers")
	assert_eq(SIDE_SCREEN.cue_of(true, null), SideSectionData.MusicCue.BOSS, "a legacy boss area counts as the boss section")
	assert_eq(SIDE_SCREEN.cue_of(false, null), SideSectionData.MusicCue.TRAVERSAL)
	assert_true(MIX.boss_sting != null and MIX.boss_sting.base != null, "the boss section opens with its sting")


func test_side_intensity_follows_the_boss_but_not_a_weak_enemy() -> void:
	assert_eq(SIDE_SCREEN.focus_index(3, 5), -1, "a weak enemy does not open the music")
	assert_eq(SIDE_SCREEN.focus_index(5, 5), 5, "the boss health counts")
	assert_eq(SIDE_SCREEN.focus_index(-1, 5), -1)
	assert_eq(SIDE_SCREEN.focus_index(-1, -1), -1)
	var weak: float = AudioMusicPolicy.intensity(1.0, MIX.side_cue_floors[SideSectionData.MusicCue.ENCOUNTER])
	var boss: float = AudioMusicPolicy.intensity(0.2, MIX.side_cue_floors[SideSectionData.MusicCue.BOSS])
	assert_eq(weak, MIX.side_cue_floors[SideSectionData.MusicCue.ENCOUNTER])
	assert_eq(boss, 1.0)


func test_operations_missions_pick_the_infiltration_or_incursion_track() -> void:
	var infiltration: InfiltrationMissionData = InfiltrationMissionData.new()
	infiltration.id = &"test_quiet"
	var incursion: BlasterOpsMissionData = BlasterOpsMissionData.new()
	incursion.id = &"test_assault"
	assert_eq(INFILTRATION_SCREEN.mission_music(infiltration), _music("mode_infiltration"))
	assert_eq(INFILTRATION_SCREEN.mission_music(incursion), _music("mode_incursion"))
	assert_eq(INFILTRATION_SCREEN.mission_music(null), _music("mode_incursion"), "training plays the Incursion track")
	var table: ModeMusicData = load("res://data/audio/mode_music.tres") as ModeMusicData
	table.overrides.set(&"test_quiet", _music("mode_hunt"))
	assert_eq(INFILTRATION_SCREEN.mission_music(infiltration), _music("mode_hunt"), "the table overrides one mission")
	table.overrides.erase(&"test_quiet")


func test_space_and_hunt_tracks_come_from_the_mode_table() -> void:
	assert_eq(MODE_MUSIC.space, _music("mode_space"))
	assert_eq(MODE_MUSIC.pick(&"any_mission", MODE_MUSIC.space), MODE_MUSIC.space)
	var hunt: HuntData = HuntMode.HUNTS[0]
	var plain: CharacterData = DuelFixture.SHADOW
	var boss: CharacterData = DuelFixture.character(&"elder")
	assert_eq(HuntMode.hunt_music(hunt, plain), _music("mode_hunt"), "a hunt without a boss theme plays the Hunt track")
	assert_eq(HuntMode.hunt_music(hunt, boss), null, "a boss keeps its own theme")
	var setup: DuelSetup = DuelSetup.new()
	setup.arena = DuelMode.DEFAULT_ARENA
	setup.characters = [DuelFixture.GUARDIAN, plain]
	setup.music = HuntMode.hunt_music(hunt, plain)
	assert_eq(DUEL_SCREEN.duel_music(setup), _music("mode_hunt"))
	setup.characters = [DuelFixture.GUARDIAN, boss]
	setup.music = HuntMode.hunt_music(hunt, boss)
	assert_eq(DUEL_SCREEN.duel_music(setup), boss.theme)


func test_menus_route_to_the_menu_track_and_the_saga_hub_to_its_theme() -> void:
	assert_eq(ROUTES.screens["res://screens/side/side_menu.tscn"], _music("menu"))
	assert_eq(ROUTES.screens["res://screens/saga/saga_hub.tscn"], _music("saga_hub"))
	assert_eq(ROUTES.screens["res://screens/space/space_menu.tscn"], _music("menu"))


func test_saga_pages_play_the_hub_choice_and_late_chapter_music() -> void:
	var mode: SagaMode = SagaMode.new(SagaProgress.new(SagaMode.campaign_data(), SAGA_PATH))
	mode.progress.open_profile(StoryCampaign.create("Iria", 0, 0, 0, 1, 1))
	assert_eq(mode.page_music(SagaMode.Page.HUB), SAGA_MUSIC.hub)
	assert_eq(mode.page_music_intensity(), 0.0)
	var choice: Vector2i = _first_choice(mode.progress.data)
	mode.progress.chapter_index = choice.x
	mode.progress.beat_index = choice.y
	assert_eq(mode.page_music(SagaMode.Page.BRIEFING), SAGA_MUSIC.choice, "a choice briefing plays the choice motif")
	assert_eq(mode.page_music(SagaMode.Page.HUB), SAGA_MUSIC.hub)
	var chapters: Array[SagaChapter] = mode.progress.data.chapters
	for index in chapters.size():
		mode.progress.chapter_index = index
		mode.progress.beat_index = 0
		var late: bool = chapters[index].number >= SAGA_MUSIC.late_chapter
		assert_eq(mode.page_music_intensity(), SAGA_MUSIC.late_intensity if late else 0.0, "chapter %d" % chapters[index].number)


func test_saga_hooks_override_the_hub_music_and_fall_back_when_empty() -> void:
	var mode: SagaMode = SagaMode.new(SagaProgress.new(SagaMode.campaign_data(), SAGA_PATH))
	mode.progress.open_profile(StoryCampaign.create("Iria", 1, 0, 0, 1, 1))
	var chapter: SagaChapter = mode.progress.chapter()
	var beat: SagaBeat = mode.progress.beat()
	assert_eq(chapter.music, null)
	assert_eq(beat.music, null)
	chapter.music = _music("mode_space")
	assert_eq(mode.page_music(SagaMode.Page.HUB), chapter.music)
	beat.music = _music("mode_hunt")
	assert_eq(mode.page_music(SagaMode.Page.BRIEFING), beat.music)
	chapter.music = null
	beat.music = null


func test_saga_intros_and_epilogues_have_their_music() -> void:
	for path in 2:
		var intro: CutsceneData = load("res://data/cutscenes/intro_%s.tres" % ["aurora", "eclipse"][path]) as CutsceneData
		assert_eq(intro.music, _music("saga_intro_%s" % ["aurora", "eclipse"][path]))
		assert_eq(SAGA_MUSIC.epilogue(path), _music("saga_epilogue_%s" % ["aurora", "eclipse"][path]))
	assert_eq(SAGA_MUSIC.epilogue(5), null)


func _first_choice(data: SagaData) -> Vector2i:
	for chapter in data.chapters.size():
		var beats: Array[SagaBeat] = data.chapters[chapter].beats(0)
		for beat in beats.size():
			if beats[beat].kind == SagaBeat.Kind.CHOICE:
				return Vector2i(chapter, beat)
	return Vector2i(-1, -1)
