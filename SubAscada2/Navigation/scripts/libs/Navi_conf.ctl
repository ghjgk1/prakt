global string CURRENT_SCREEN_ID = "";
global vector<string> BACK_STACK;
global vector<string> FORWARD_STACK;

global string LAST_MESSAGE_DPE = "";

// ID экрана, который открывается при запуске программы
const string START_SCREEN_ID = "TRENDS";

// Если значение равно 1, то при попытке закрыть программу будет появляться окно, требующее подтверждение
const bool ASK_WHEN_EXIT = false;
const bool HIGHLIGHT_BUTTONS = true;

/*
  @brief Список экранов
  @details Ключ — ID экрана, значение — маппинг с ключами
  @param ["CAPTION"] название экрана. Отображается в строке навигации
  @param ["PANEL"] путь к панели экрана
  @param ["CONTEXT"] ID контекста, в котором находится экран
  @param ["LEFT_PANEL"] путь к левой панели
  @param ["RIGHT_PANEL"] путь к правой панели
  @param ["PARAMETERS"] $-параметры панели экрана
  @param ["HighlightButtons"] номера кнопок, которые подсвечиваются при выбо-ре экрана.
                              <номер главной кнопки, 1..n> <номер контекстной кнопки, 1..m>
  @param ["SECURITY"]

  */
const mapping NAVI_PANELS = makeMapping(
                              "STACKER_INTERLOCKS_SECTION1-2", makeMapping("CAPTION", "Блокировки → Секция 1-2"
                                  , "PANEL",  "Stacker/Interlocks/Section1-2.xml"
                                  , "CONTEXT", "STACKER_INTERLOCKS"
                                  , "LEFT_PANEL", "Stacker/LeftPanel/LeftPanel.xml"
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "GENERAL_ELECTRICIAN", makeMapping("CAPTION", "Электрика → PC.03"
                                  , "PANEL",  "General/Electrician/PC.03.xml"
                                  , "CONTEXT", "GENERAL_ELECTRICIAN"
                                  , "LEFT_PANEL", ""
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "COLDCUT_HYDRAULICUS", makeMapping("CAPTION", "Гидравлика"
                                  , "PANEL",  "ColdCut/Hydraulics/Hydraulicus.xml"
                                  , "CONTEXT", "COLDCUT_HYDRAULICUS"
                                  , "LEFT_PANEL", "ColdCut/LeftPanel/LeftPanel.xml"
                                  , "RIGHT_PANEL", "ColdCut/RightPanel/RightPanel.xml"
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "COLDCUT_DRIVES_SB.N.01", makeMapping("CAPTION", "Приводы → SB.N.01"
                                  , "PANEL",  "ColdCut/Drives/SB.N.01.xml"
                                  , "CONTEXT", "COLDCUT_DRIVES"
                                  , "LEFT_PANEL", "ColdCut/LeftPanel/LeftPanel.xml"
                                  , "RIGHT_PANEL", "ColdCut/RightPanel/RightPanel.xml"
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "STACKER_RECIPES_GENERAL", makeMapping("CAPTION", "Рецепты → Общее"
                                  , "PANEL",  "Stacker/Recipes/General.xml"
                                  , "CONTEXT", "STACKER_RECIPES"
                                  , "LEFT_PANEL", "Stacker/LeftPanel/LeftPanel.xml"
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "STACKER_RECIPES_SECTION1", makeMapping("CAPTION", "Рецепты → Секция 1"
                                  , "PANEL",  "Stacker/Recipes/Section1.xml"
                                  , "CONTEXT", "STACKER_RECIPES"
                                  , "LEFT_PANEL", "Stacker/LeftPanel/LeftPanel.xml"
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "TRENDS", makeMapping("CAPTION", "Тренды"
                                  , "PANEL",  "Trend_mainTrend_three.xml"
                                  , "CONTEXT", "TRENDS"
                                  , "LEFT_PANEL", ""
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "MESSAGES", makeMapping("CAPTION", "Сообщения"
                                  , "PANEL",  "MS_main_three.xml"
                                  , "CONTEXT", "MESSAGES"
                                  , "LEFT_PANEL", ""
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "COLD_CUT_RECIPES1", makeMapping("CAPTION", "Сообщения"
                                  , "PANEL",  "ColdCut/Recipes/Recipes1.xml"
                                  , "CONTEXT", "COLD_CUT_RECIPES"
                                  , "LEFT_PANEL", ""
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "COLD_CUT_RECIPES2", makeMapping("CAPTION", "Сообщения"
                                  , "PANEL",  "ColdCut/Recipes/Recipes2.xml"
                                  , "CONTEXT", "COLD_CUT_RECIPES"
                                  , "LEFT_PANEL", ""
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0),
                              "TEST_PROCESS", makeMapping("CAPTION", "Test Process"
                                  , "PANEL",  "TestProcess.xml"
                                  , "CONTEXT", "TEST_PROCESS"
                                  , "LEFT_PANEL", ""
                                  , "RIGHT_PANEL", ""
                                  , "PARAMETERS", makeDynString("$sysName:System1:")
                                  , "SECURITY", 0)
                            );

/*
  @brief Горячие клавиши
  @param ["HOTKEY"] горячая клавиша
  @param ["ID"] ID экрана, который открывается при нажатии горячей клавиши
  */
const dyn_mapping HOTKEY_TO_SCREEN = makeDynMapping(
                                       makeMapping("HOTKEY", "", "ID", ""));

/*
  @brief Каскадное меню
  @details Ключ — название каскадного меню
  @param ["PARENT_ID"] ID элемента-родителя
  @param ["TYPE"] тип элемента
                  0 — элемент
                  1 — элемент со своими элементами-потомками, список которых отображается при наведении на этот элемент
  @param ["ID"] ID экрана, который открывается при нажатии на элемент
  @param ["TEXT"] название элемента
  */
const mapping NAVI_MENU = makeMapping(
                            "Хол. рез.", makeDynMapping(
                              makeMapping("PARENT_ID", "", "TYPE", 0, "ID", "COLDCUT_HYDRAULICUS", "TEXT", "Гидравлика"),
                              makeMapping("PARENT_ID", "", "TYPE", 1, "ID", "COLDCUT_DRIVES", "TEXT", "Приводы"),
                              makeMapping("PARENT_ID", "COLDCUT_DRIVES", "TYPE", 0, "ID", "COLDCUT_DRIVES_SB.N.01", "TEXT", "SB.N.01"),
                              makeMapping("PARENT_ID", "", "TYPE", 1, "ID", "COLD_CUT_RECIPES", "TEXT", "Рецепты"),
                              makeMapping("PARENT_ID", "COLD_CUT_RECIPES", "TYPE", 0, "ID", "COLD_CUT_RECIPES1", "TEXT", "Рецепты 1"),
                              makeMapping("PARENT_ID", "COLD_CUT_RECIPES", "TYPE", 0, "ID", "COLD_CUT_RECIPES2", "TEXT", "Рецепты 2")),
                            "Общее", makeDynMapping(
                              makeMapping("PARENT_ID", "", "TYPE", 1, "ID", "GENERAL", "TEXT", "Электрика"),
                              makeMapping("PARENT_ID", "GENERAL", "TYPE", 0, "ID", "GENERAL_ELECTRICIAN", "TEXT", "PC.03"),
                              makeMapping("PARENT_ID", "", "TYPE", 0, "ID", "TRENDS", "TEXT", "Тренды"),
                              makeMapping("PARENT_ID", "", "TYPE", 0, "ID", "MESSAGES", "TEXT", "Сообщения"),
                              makeMapping("PARENT_ID", "", "TYPE", 0, "ID", "TEST_PROCESS", "TEXT", "Test Process")),
                            "Укладчик", makeDynMapping(
                              makeMapping("PARENT_ID", "", "TYPE", 1, "ID", "STACKER_INTERLOCKS", "TEXT", "Блокировки"),
                              makeMapping("PARENT_ID", "STACKER_INTERLOCKS", "TYPE", 0, "ID", "STACKER_INTERLOCKS_SECTION1-2", "TEXT", "Секция 1-2"),
                              makeMapping("PARENT_ID", "", "TYPE", 1, "ID", "STACKER_RECIPES", "TEXT", "Рецепты"),
                              makeMapping("PARENT_ID", "STACKER_RECIPES", "TYPE", 0, "ID", "STACKER_RECIPES_GENERAL", "TEXT", "Общее"),
                              makeMapping("PARENT_ID", "STACKER_RECIPES", "TYPE", 0, "ID", "STACKER_RECIPES_SECTION1", "TEXT", "Секция 1"))
                          );


/*
  @brief Список кнопок фиксированной навигации
  @param ["id"] ID экрана, который открывается при нажатии кнопки
  @param ["CAPTION"] название кнопки
  */
const dyn_mapping NAVI_MAIN_BUTTONS = makeDynMapping(
                                        makeMapping("ID", "COLDCUT_DRIVES_SB.N.01", "CAPTION", "Хол. рез."),
                                        makeMapping("ID", "GENERAL_ELECTRICIAN", "CAPTION", "Общее"),
                                        makeMapping("ID", "STACKER_RECIPES_GENERAL", "CAPTION", "Укладчик")
                                      );

/*
  @brief Цвета кнопок на панели навигации
  @details Ключ — ID контекста, значение — цвет контекстно-зависимых кнопок
  */
const mapping NAVI_CONTEXT_COLOR = makeMapping("CM_01", "ASC_Orange", "CM_02", "ASC_LightBlue", "CM_03", "ASC_Cold", "CM_04", "ASC_Cold", "CM_05", "ASC_LightMagenta", "CM_06", "ASC_DarkYellow");

/*
  @brief Список кнопок контекстно-зависимой навигации
  @details Ключ — ID контекста, значение — список кнопок
  @param ["id"] ID экрана, который открывается при нажатии кнопки
  @param ["CAPTION"] название кнопки
  */
const mapping NAVI_CONTEXT_BUTTONS = makeMapping("GENERAL_ELECTRICIAN",
                                     makeDynMapping(
                                       makeMapping("ID", "GENERAL_ELECTRICIAN", "CAPTION", "PC.03")),
                                     "STACKER_INTERLOCKS",
                                     makeDynMapping(
                                       makeMapping("ID", "STACKER_INTERLOCKS_SECTION1-2", "CAPTION", "Секция 1-2")),
                                     "STACKER_RECIPES",
                                     makeDynMapping(
                                       makeMapping("ID", "STACKER_RECIPES_GENERAL", "CAPTION", "Общее"),
                                       makeMapping("ID", "STACKER_RECIPES_SECTION1", "CAPTION", "Секция 1")),
                                     "COLDCUT_HYDRAULICUS",
                                     makeDynMapping(
                                       makeMapping("ID", "COLDCUT_HYDRAULICUS", "CAPTION", "Гидравлика"),
                                       makeMapping("ID", "COLDCUT_DRIVES_SB.N.01", "CAPTION", "Приводы"),
                                       makeMapping("ID", "COLD_CUT_RECIPES1", "CAPTION", "Рецепты")),
                                     "COLDCUT_DRIVES",
                                     makeDynMapping(
                                       makeMapping("ID", "COLDCUT_HYDRAULICUS", "CAPTION", "Гидравлика"),
                                       makeMapping("ID", "COLDCUT_DRIVES_SB.N.01", "CAPTION", "SB.N.01"),
                                       makeMapping("ID", "COLD_CUT_RECIPES1", "CAPTION", "Рецепты")),
                                     "TRENDS",
                                     makeDynMapping(
                                       makeMapping("ID", "TRENDS", "CAPTION", "Тренды")),
                                     "MESSAGES",
                                     makeDynMapping(
                                       makeMapping("ID", "MESSAGES", "CAPTION", "Сообщения")),
                                     "COLD_CUT_RECIPES",
                                     makeDynMapping(
                                       makeMapping("ID", "COLDCUT_HYDRAULICUS", "CAPTION", "Гидравлика"),
                                       makeMapping("ID", "COLDCUT_DRIVES_SB.N.01", "CAPTION", "Приводы"),
                                       makeMapping("ID", "COLD_CUT_RECIPES1", "CAPTION", "Рецепты 1"),
                                       makeMapping("ID", "COLD_CUT_RECIPES2", "CAPTION", "Рецепты 2")),
                                     "TEST_PROCESS",
                                     makeDynMapping(
                                       makeMapping("ID", "TEST_PROCESS", "CAPTION", "Test Process")));
