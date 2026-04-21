  /**
 * @brief Описание столбцов таблицы по порядку
 */
global const dyn_string MS_TABLE_CONF = makeDynString("Тип", "Приоритет", "Время", "Сообщение", "Значение", "Группа", "Квитирование", "Статус", "Акт.статус", "Квит.статус", "Точка данных");

global const string MS_DP_MASK = "{dpName}";
global const dyn_bool MS_VISIBLE_MASK_NOTIME = makeDynBool(TRUE, FALSE, TRUE, TRUE, FALSE, TRUE, FALSE, TRUE, FALSE, FALSE, TRUE);
global const dyn_bool MS_VISIBLE_MASK_TIME = makeDynBool(TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, FALSE, FALSE, TRUE);
global const dyn_bool MS_VISIBLE_MASK_MAXLINES = makeDynBool(TRUE, FALSE, TRUE, TRUE, FALSE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE);
global const dyn_bool MS_VISIBLE_MASK_DRIVE = makeDynBool(FALSE, FALSE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE);
/**
 * @brief Массив настроек заполнения таблицы по результатам запроса
 * @details "source" - источник данных для таблицы;
 * 			"index" - номер столбца из результата запроса для заполнения таблицы;
 * 			"map" и "mapBy" - массив для заполнения данных по результатом выбранного столбца или собственного при отсутствии mapBy;
 * 			"cut" - результат запроса без SystemName (1), без точек и SystemName (2)
 *
 */
global const mapping MS_QUERY_CONF = makeMapping(1, makeMapping("source", "'_alert_hdl.._class'",
                                     "map", makeMapping("alert", "A",
                                         "warning", "П",
                                         "S7_Warning", "П",
                                         "information", "И"),
                                     "width", 60, "index", 3),
                                     2, makeMapping("map", makeMapping("alert", "10",
                                         "warning", "40",
                                         "S7_Warning", "45",
                                         "information", "90"),
                                         "width", 40,	"mapBy", 3),
                                     3, makeMapping("source", "'_alert_hdl.._system_time'", "width", 200, "index", 4),
                                     4, makeMapping("source", "'_alert_hdl.._text'", "width", 1100, "index", 5),
                                     5, makeMapping("source", "'_alert_hdl.._value'", "width", 40,	"index", 6),
                                     6, makeMapping("map", makeMapping("Gen", "Общие предупреждения/аварии",
                                         "AI", "Аналоговые датчики", "HSH", "ГВД", "HSL", "ГНД", "PS", "Контроль источников питания",
                                         "Drive", "Привод", "Lube", "Редукторная смазка клети",
                                         "Comm", "Связь",
                                         "HC", "Система управления преднагрузкой", "Coolant_Aux", "Технологическая смазка (СОЖ)",
                                         "Table", "Таблицы", "MILL", "Клеть. Валки", "REBS", "Смазка REBS", "PNMC", "Система плоскостности"),
                                         "width", 300, "index", 1),
                                     7, makeMapping("source", "'_alert_hdl.._ack_oblig'", "width", 40, "index", 7),
                                     8, makeMapping("source", "'_alert_hdl.._direction'", "width", 100, "index", 8),
                                     9, makeMapping("source", "'_alert_hdl.._act_state'", "width", 40, "index", 9),
                                     10, makeMapping("source", "'_alert_hdl.._ack_state'", "width", 40, "index", 10),
                                     11, makeMapping("width", 400, "index", 1));

/**
 * @brief Указатель на индекс столбца из получаемых данных БД, по которому рассчитывается заливка
 */
global const int MS_BCOLINDEX_CONF = 3;

/**
 * @brief Настройка фильтра таблицы по ключевому слову LIKE
 * @details Ключ - имя фильтра, значение - фильтруемый столбец или фильтруемое ключевое слово
 */
global const mapping MS_TABLEFILTER_CONF = makeMapping("Сообщение", "'_alert_hdl.._text'", "Точка данных", "_EL");

/**
 * @brief Настройка фильтра таблицы по группам alert-классов
 * @details name - имя группы alert-классов
 * 			label - цвет заливки иконки фильтра
 * 			backCol - цвет заливки строки
 * 			class - список alert-классов попадающих в группу
 */
global const mapping MS_ALCLASS_CONF = makeMapping(1, makeMapping("name", "А",
                                       "label", "ASC_Red",
                                       "backCol", "ASC_Red",
                                       "fontColor", "White",
                                       "class", makeDynString("alert.")),
                                       2, makeMapping("name", "П",
                                           "label", "ASC_Yellow",
                                           "backCol", "ASC_Yellow",
                                           "fontColor", "Black",
                                           "class", makeDynString("warning.", "S7_Warning.")),
                                       3, makeMapping("name", "И",
                                           "label", "ASC_Blue",
                                           "backCol", "ASC_Blue",
                                           "fontColor", "White",
                                           "class", makeDynString("information.")));



/**
 * @brief Настройка фильтра таблицы
 */
global const mapping MS_ALDATE_CONF = makeMapping("Активные", "ACTIVE",
                                      "Исторические", "CUSTOM");

/**
@brief Ограничения периода просмотра сообщений
@details Установка константных значений
*/
global const bool MS_IGNORE_MAX_PERIOD = FALSE;
global const int MS_MAX_PERIOD_IN_DAYS = 10;
