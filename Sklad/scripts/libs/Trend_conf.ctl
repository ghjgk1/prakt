// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file Trend_conf.ctl
  @author Adapted for Sklad project
  @brief Специфичные для проекта Sklad переопределения и расширения констант трендов.
  @details Содержит все необходимые глобальные переменные и константы для трендов.
           Если SubAscada2/Trend_conf.ctl уже загружен — дублирования не будет
           (WinCC OA не допускает повторного объявления global).
           Sklad-специфичные константы добавлены в нижней части файла.
*/

// ---------------------------------------------------------------------------
// Базовые глобалы трендов (необходимы Trend_view.ctl и Trend_board.ctl)
// Объявляются здесь, т.к. панель SubAscada2\Trends использует libs из Sklad
// ---------------------------------------------------------------------------
global mapping        g_trend_displayProperty;
global mapping        m_curvesTrend;
global bool           TREND_CURVE_SCALED = true;

// Для SQLite Data Manager запросы dpQuery из расчётного режима тренда не поддерживаются.
// Используем стандартный режим тренда (connectDirectly), который корректно работает с локальным архивом.
global const bool     TREND_DRAW_BY_CALCULATION          = false;
global const int      TREND_TIME_UPDATE                  = 5;
global const int      TREND_OPTIMIZATION_ACTIVATION_RATIO= 3;
global const bool     TREND_AVERAGE_BOOLEAN_VALUES        = false;
global const bool     TREND_USE_NGA_DIRECT_READ           = false; // NGA не используется в Sklad
global const string   TREND_MASK_DPE                     = "{dpName}";
global const bool     TREND_IS_FILTERED_DPTREE            = FALSE;
global const bool     TREND_INTERCONNECT_DP_TREE_ENABLE   = FALSE;
global const bool     TREND_IGNORE_MAX_PERIOD             = FALSE;
global const int      TREND_MAX_PERIOD_IN_DAYS            = 3;
global const int      TREND_TIME_DURATION                 = 3*60*60;

global const int TREND_POINT_NONE            = 0;
global const int TREND_POINT_RECT            = 1;
global const int TREND_POINT_X               = 2;
global const int TREND_POINT_PLUS            = 3;
global const int TREND_POINT_STAR            = 4;
global const int TREND_POINT_CIRCLE          = 5;
global const int TREND_POINT_TRIANGLE        = 6;
global const int TREND_POINT_FILLED_CIRCLE   = 7;
global const int TREND_POINT_FILLED_TRIANGLE = 8;
global const int TREND_POINT_DEFAULT         = 0;

global const int TREND_CURVE_TYPE_POINTS = 0;
global const int TREND_CURVE_TYPE_STEPS  = 1;
global const int TREND_CURVE_TYPE_LINEAR = 2;
global const int TREND_CURVE_TYPE_EVENT  = 4;

global const int TREND_CURVE_FILLED_NONE     = 0;
global const int TREND_CURVE_FILLED_AXIS     = 1;
global const int TREND_CURVE_FILLED_REFVALUE = 2;

global const dyn_int DM_ATTRTYPE_FORTREND = makeDynInt(
  BOOL_VAR, INT_VAR, LONG_VAR, ULONG_VAR, FLOAT_VAR, UINT_VAR
);

global const mapping g_Trend_curve_colors = makeMapping(
   "TmkTrend_lilac"     ,"{198, 62, 255}"
  ,"TmkTrend_Purple"    ,"{211, 60, 139}"
  ,"TmkTrend_Pink"      ,"{255, 74, 100}"
  ,"TmkTrend_Red"       ,"{213, 57, 67}"
  ,"TmkTrend_Orange"    ,"{235, 102, 8}"
  ,"TmkTrend_Lemon"     ,"{255, 176, 0}"
  ,"TmkTrend_Lime"      ,"{187, 255, 0}"
  ,"TmkTrend_Green"     ,"{33, 170, 0}"
  ,"TmkTrend_Grass"     ,"{0, 168, 140}"
  ,"TmkTrend_Mint"      ,"{6, 234, 190}"
  ,"TmkTrend_Ice"       ,"{51, 237, 242}"
  ,"TmkTrend_Skyblue"   ,"{49, 193, 244}"
  ,"TmkTrend_Blue"      ,"{45, 131, 232}"
  ,"TmkTrend_Aquamarine","{46, 85, 229}"
  ,"TmkTrend_Plum"      ,"{117, 48, 226}"
);

global const mapping trend_defaultProp = makeMapping(
   "curveType"  , 1
  ,"curveLeader", ""
  ,"pointType"  , 5
  ,"propEvent"  , makeMapping()
  ,"autoScale"  , false
  ,"maxVal"     , 100
  ,"dpe"        , ""
  ,"color"      , "{198, 62, 255}"
  ,"minVal"     , 0
  ,"curveFilled", 0
  ,"refValue"   , "0.0"
);

// ---------------------------------------------------------------------------
// Sklad-специфичные переопределения
// ---------------------------------------------------------------------------

/// Для Sklad нет ограничения периода просмотра (в SubAscada2 TREND_IGNORE_MAX_PERIOD = FALSE)
/// Переопределяем через отдельную константу проекта:
global const bool SKLAD_TREND_IGNORE_MAX_PERIOD  = TRUE;
global const int  SKLAD_TREND_MAX_PERIOD_IN_DAYS = 7;

// ---------------------------------------------------------------------------
// Описание точек данных конвейеров для быстрого выбора в дереве трендов
// ---------------------------------------------------------------------------
/**
@brief Параметры Конвейера 1
*/
global const dyn_string SKLAD_CONVEYOR1_DPES = makeDynString(
   "Conveyor1.status.running"
  ,"Conveyor1.control.speed"
  ,"Conveyor1.counters.itemCount"
  ,"Conveyor1.counters.totalProcessed"
  ,"Conveyor1.counters.runHours"
  ,"Conveyor1.motor.hzActual"
);

/**
@brief Параметры Конвейера 2
*/
global const dyn_string SKLAD_CONVEYOR2_DPES = makeDynString(
   "Conveyor2.status.running"
  ,"Conveyor2.control.speed"
  ,"Conveyor2.counters.itemCount"
  ,"Conveyor2.counters.totalProcessed"
  ,"Conveyor2.counters.runHours"
  ,"Conveyor2.motor.hzActual"
);

/**
@brief Человекочитаемые имена параметров конвейеров
*/
global const mapping SKLAD_CONVEYOR_DPE_NAMES = makeMapping(
   "status.running"        , "Статус работы"
  ,"control.speed"         , "Скорость"
  ,"counters.itemCount"    , "Счётчик изделий"
  ,"counters.totalProcessed", "Всего обработано"
  ,"counters.runHours"     , "Часы работы"
  ,"motor.hzActual"        , "Частота двигателя (Гц)"
);
