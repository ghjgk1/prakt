// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file TrendsList.ctl
  @author Adapted for Sklad project
  @brief Список предустановленных трендов для конвейеров склада
  @details Каждая запись описывает группу трендов:
           ID       - идентификатор борда (совпадает с именем DP конфигурации)
           PARENT_ID - родительский узел (пусто = корень)
           NAME     - отображаемое имя в комбобоксе
           DP       - префикс точки данных (пусто = свободный выбор)
  @note Константа TRENDS читается панелью TrendsList.xml и Trend_view.ctl из SubAscada2.
        SKLAD_TRENDS — псевдоним для внутреннего использования в Trend_view.ctl проекта Sklad.
*/

//@public members

// TRENDS — основная константа, которую читает TrendsList.xml (панель навигации)
// и Trend_view.ctl из SubAscada2. SKLAD_TRENDS — псевдоним для совместимости
// внутри Trend_view.ctl проекта Sklad.
public const dyn_mapping TRENDS = makeDynMapping(
  // ── Корневые узлы дерева ──────────────────────────────────────────────────────
  makeMapping(
    "ID"        , "Conv1"
    ,"PARENT_ID", ""
    ,"NAME"     , "Конвейер 1"
    ,"DP"       , "Conveyor1"
  ),
  makeMapping(
    "ID"        , "Conv2"
    ,"PARENT_ID", ""
    ,"NAME"     , "Конвейер 2"
    ,"DP"       , "Conveyor2"
  ),

  // ── Конвейер 1 ───────────────────────────────────────────────────────────
  makeMapping(
    "ID"        , "Conv1_Status"
    ,"PARENT_ID", "Conv1"
    ,"NAME"     , "Статус и скорость"
    ,"DP"       , "Conveyor1"
  ),
  makeMapping(
    "ID"        , "Conv1_Counters"
    ,"PARENT_ID", "Conv1"
    ,"NAME"     , "Счётчики"
    ,"DP"       , "Conveyor1"
  ),
  makeMapping(
    "ID"        , "Conv1_Motor"
    ,"PARENT_ID", "Conv1"
    ,"NAME"     , "Двигатель"
    ,"DP"       , "Conveyor1"
  ),

  // ── Конвейер 2 ───────────────────────────────────────────────────────────
  makeMapping(
    "ID"        , "Conv2_Status"
    ,"PARENT_ID", "Conv2"
    ,"NAME"     , "Статус и скорость"
    ,"DP"       , "Conveyor2"
  ),
  makeMapping(
    "ID"        , "Conv2_Counters"
    ,"PARENT_ID", "Conv2"
    ,"NAME"     , "Счётчики"
    ,"DP"       , "Conveyor2"
  ),
  makeMapping(
    "ID"        , "Conv2_Motor"
    ,"PARENT_ID", "Conv2"
    ,"NAME"     , "Двигатель"
    ,"DP"       , "Conveyor2"
  ),

  // ── Свободный выбор ──────────────────────────────────────────────────────
  makeMapping(
    "ID"        , "0"
    ,"PARENT_ID", ""
    ,"NAME"     , "Свободный выбор"
    ,"DP"       , ""
  )
);

// Псевдоним для Trend_view.ctl проекта Sklad
public const dyn_mapping SKLAD_TRENDS = TRENDS;

//--------------------------------------------------------------------------------
//@private members
//--------------------------------------------------------------------------------
