// ============================================================
//  MS_conf.ctl — конфигурация журнала алармов проекта СКЛАД
//  Переопределяет конфиг из библиотеки SubAscada2/Messages
// ============================================================

/**
 * @brief Описание столбцов таблицы по порядку
 */
global const dyn_string MS_TABLE_CONF = makeDynString(
  "Тип", "Приоритет", "Время", "Сообщение", "Значение",
  "Группа", "Квитирование", "Статус", "Акт.статус", "Квит.статус", "Точка данных"
);

global const string MS_DP_MASK = "{dpName}";

global const dyn_bool MS_VISIBLE_MASK_NOTIME   = makeDynBool(TRUE,  FALSE, TRUE,  TRUE,  FALSE, TRUE,  FALSE, TRUE, FALSE, FALSE, TRUE);
global const dyn_bool MS_VISIBLE_MASK_TIME      = makeDynBool(TRUE,  FALSE, TRUE,  TRUE,  TRUE,  TRUE,  FALSE, TRUE, FALSE, FALSE, TRUE);
global const dyn_bool MS_VISIBLE_MASK_MAXLINES  = makeDynBool(TRUE,  FALSE, TRUE,  TRUE,  FALSE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE);
global const dyn_bool MS_VISIBLE_MASK_DRIVE     = makeDynBool(FALSE, FALSE, TRUE,  TRUE,  FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE);

/**
 * @brief Конфигурация заполнения столбцов таблицы алармов
 * Совместима со структурой MS__Messager из библиотеки SubAscada2
 * ВАЖНО: "alert" -> "A" (латиница) — именно так хранится в _alert_hdl.._class
 */
global const mapping MS_QUERY_CONF = makeMapping(
  1,  makeMapping(
        "source", "'_alert_hdl.._class'",
        "map", makeMapping(
          "alert",        "A",
          "warning",      "П",
          "S7_Warning",   "П",
          "S7_Alarm",     "А",
          "230_S7_Alarm", "А",
          "information",  "И"),
        "width", 60, "index", 3),
  2,  makeMapping(
        "map", makeMapping(
          "alert",        "10",
          "warning",      "40",
          "S7_Warning",   "45",
          "S7_Alarm",     "10",
          "230_S7_Alarm", "10",
          "information",  "90"),
        "width", 40, "mapBy", 3),
  3,  makeMapping("source", "'_alert_hdl.._system_time'",  "width", 200, "index", 4),
  4,  makeMapping("source", "'_alert_hdl.._text'",          "width", 1100, "index", 5),
  5,  makeMapping("source", "'_alert_hdl.._value'",        "width", 40,  "index", 6),
  6,  makeMapping(
        "map", makeMapping(
          "Conveyor", "Конвейер",
          "Motor",    "Мотор",
          "Gen",      "Общие"),
        "width", 200, "index", 1),
  7,  makeMapping("source", "'_alert_hdl.._ack_oblig'",    "width", 40,  "index", 7),
  8,  makeMapping("source", "'_alert_hdl.._direction'",    "width", 100, "index", 8),
  9,  makeMapping("source", "'_alert_hdl.._act_state'",    "width", 40,  "index", 9),
  10, makeMapping("source", "'_alert_hdl.._ack_state'",    "width", 40,  "index", 10),
  11, makeMapping("width", 400, "index", 1)
);

/**
 * @brief Индекс столбца для расчёта цвета строки
 */
global const int MS_BCOLINDEX_CONF = 3;

/**
 * @brief Фильтры таблицы
 */
global const mapping MS_TABLEFILTER_CONF = makeMapping(
  "Сообщение",    "'_alert_hdl.._text'",
  "Точка данных", "_EL"
);

/**
 * @brief Группы alert-классов с цветами
 */
global const mapping MS_ALCLASS_CONF = makeMapping(
  1, makeMapping(
    "name",      "А",
    "label",     "ASC_Red",
    "backCol",   "ASC_Red",
    "fontColor", "White",
    "class",     makeDynString("alert.", "S7_Alarm.", "230_S7_Alarm.")),
  2, makeMapping(
    "name",      "П",
    "label",     "ASC_Yellow",
    "backCol",   "ASC_Yellow",
    "fontColor", "Black",
    "class",     makeDynString("warning.", "S7_Warning.")),
  3, makeMapping(
    "name",      "И",
    "label",     "ASC_Blue",
    "backCol",   "ASC_Blue",
    "fontColor", "White",
    "class",     makeDynString("information."))
);

/**
 * @brief Режимы отображения: активные / исторические
 */
global const mapping MS_ALDATE_CONF = makeMapping(
  "Активные",    "ACTIVE",
  "Исторические","CUSTOM"
);

global const bool MS_IGNORE_MAX_PERIOD  = FALSE;
global const int  MS_MAX_PERIOD_IN_DAYS = 10;
