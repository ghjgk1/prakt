// ============================================================
//  Navi_conf.ctl — конфигурация навигации проекта СКЛАД
//  Переопределяет конфиг из библиотеки Navigation
// ============================================================

global string CURRENT_SCREEN_ID = "";
global vector<string> BACK_STACK;
global vector<string> FORWARD_STACK;
global string LAST_MESSAGE_DPE = "";

// Стартовый экран
const string START_SCREEN_ID = "CONVEYOR";

const bool ASK_WHEN_EXIT  = false;
const bool HIGHLIGHT_BUTTONS = true;

// ── Экраны ──────────────────────────────────────────────────
const mapping NAVI_PANELS = makeMapping(

  "CONVEYOR", makeMapping(
      "CAPTION",    "Конвейеры"
    , "PANEL",      "Sklad/Conveyor.xml"
    , "CONTEXT",    "CONVEYOR"
    , "LEFT_PANEL", ""
    , "RIGHT_PANEL",""
    , "PARAMETERS", makeDynString("$sysName:System1:")
    , "SECURITY",   0),

  "TRENDS", makeMapping(
      "CAPTION",    "Тренды"
    , "PANEL",      "Trend_mainTrend_three.xml"
    , "CONTEXT",    "TRENDS"
    , "LEFT_PANEL", ""
    , "RIGHT_PANEL",""
    , "PARAMETERS", makeDynString("$sysName:System1:")
    , "SECURITY",   0),

  "MESSAGES", makeMapping(
      "CAPTION",    "Журнал алармов"
    , "PANEL",      "MS_main_three.xml"
    , "CONTEXT",    "MESSAGES"
    , "LEFT_PANEL", ""
    , "RIGHT_PANEL",""
    , "PARAMETERS", makeDynString("$sysName:System1:")
    , "SECURITY",   0)
);

// ── Горячие клавиши ─────────────────────────────────────────
const dyn_mapping HOTKEY_TO_SCREEN = makeDynMapping(
  makeMapping("HOTKEY", "", "ID", ""));

// ── Меню ────────────────────────────────────────────────────
const mapping NAVI_MENU = makeMapping(
  "Склад", makeDynMapping(
    makeMapping("PARENT_ID", "", "TYPE", 0, "ID", "CONVEYOR",  "TEXT", "Конвейеры"),
    makeMapping("PARENT_ID", "", "TYPE", 0, "ID", "TRENDS",    "TEXT", "Тренды"),
    makeMapping("PARENT_ID", "", "TYPE", 0, "ID", "MESSAGES",  "TEXT", "Журнал алармов"))
);

// ── Главные кнопки (footer) ──────────────────────────────────
const dyn_mapping NAVI_MAIN_BUTTONS = makeDynMapping(
  makeMapping("ID", "CONVEYOR",  "CAPTION", "Конвейеры"),
  makeMapping("ID", "TRENDS",    "CAPTION", "Тренды"),
  makeMapping("ID", "MESSAGES",  "CAPTION", "Алармы")
);

// ── Цвета контекста ──────────────────────────────────────────
const mapping NAVI_CONTEXT_COLOR = makeMapping(
  "CONVEYOR",  "ASC_Blue",
  "TRENDS",    "ASC_Green",
  "MESSAGES",  "ASC_Orange"
);

// ── Контекстные кнопки ───────────────────────────────────────
const mapping NAVI_CONTEXT_BUTTONS = makeMapping(
  "CONVEYOR",  makeDynMapping(makeMapping("ID", "CONVEYOR",  "CAPTION", "Конвейеры")),
  "TRENDS",    makeDynMapping(makeMapping("ID", "TRENDS",    "CAPTION", "Тренды")),
  "MESSAGES",  makeDynMapping(makeMapping("ID", "MESSAGES",  "CAPTION", "Алармы"))
);
