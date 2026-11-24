extends TestCase

const CREDITS_SCRIPT: GDScript = preload("res://screens/credits/credits_screen.gd")
const MENU_SCRIPT: GDScript = preload("res://screens/menu/main_menu.gd")


func test_every_credits_line_is_translated_in_both_languages() -> void:
	var keys: PackedStringArray = ["MENU_CREDITS", "CREDITS_TITLE", "CREDITS_NOTICE"]
	for row in CREDITS_SCRIPT.ROWS:
		keys.append("CREDITS_ROLE_" + row)
		keys.append("CREDITS_VALUE_" + row)
	var locale: String = TranslationServer.get_locale()
	for language in ["pt_BR", "en"]:
		TranslationServer.set_locale(language)
		for key in keys:
			assert_ne(TranslationServer.translate(key), key, "%s em %s" % [key, language])
	TranslationServer.set_locale(locale)


func test_credits_open_from_extras_through_the_router() -> void:
	assert_true(SceneRouter.SCREENS.has(&"credits"))
	assert_true(ResourceLoader.exists(SceneRouter.SCREENS[&"credits"]))
	var ids: Array = []
	for item in MENU_SCRIPT.GROUPS[&"extras"]["items"]:
		ids.append(item[0])
	assert_true(ids.has(&"credits"))


func test_credits_name_the_engine_font_and_samples_licenses() -> void:
	var locale: String = TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	assert_true(TranslationServer.translate("CREDITS_VALUE_ENGINE").contains("MIT"))
	assert_true(TranslationServer.translate("CREDITS_VALUE_FONT").contains("Open Font License"))
	assert_true(TranslationServer.translate("CREDITS_VALUE_MUSIC").contains("CC0"))
	TranslationServer.set_locale(locale)
