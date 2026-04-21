// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file Trend_main.ctl
  @author Adapted for Sklad project
  @brief Общие функции для трендов проекта Sklad (конвейеры)
  @details Убрана специфика ТМК (рулоны, плавки).
           Добавлены вспомогательные функции для работы с конвейерными DP.
*/

//----------------------------------------------------------------------------------------
// Libraries used (#uses)

//----------------------------------------------------------------------------------------

/**
  @brief Получение случайного цвета для кривой тренда
  @return строка цвета из набора g_Trend_curve_colors
*/
string TRCK_getRandomColorCurve()
{
  int rnd = rand() % mappinglen(g_Trend_curve_colors) + 1;
  string color_curve = mappingGetValue(g_Trend_curve_colors, rnd);
  return color_curve;
}

//----------------------------------------------------------------------------------------
/**
  @brief Получение полного имени DPE конвейера
  @details Формирует строку вида "ConveyorN.<element>" для подстановки в тренд.
  @param conveyorNum  номер конвейера (1 или 2)
  @param dpeElement   элемент точки данных, например "control.speed"
  @return полное имя DPE
*/
string SKLAD_GetConveyorDpe(int conveyorNum, string dpeElement)
{
  return "Conveyor" + conveyorNum + "." + dpeElement;
}

//----------------------------------------------------------------------------------------
/**
  @brief Возвращает список всех DPE заданного конвейера
  @param conveyorNum  номер конвейера (1 или 2)
  @return dyn_string  массив полных имён DPE
*/
dyn_string SKLAD_GetAllConveyorDpes(int conveyorNum)
{
  dyn_string elements = makeDynString(
    "status.running"
    ,"control.speed"
    ,"counters.itemCount"
    ,"counters.totalProcessed"
    ,"counters.runHours"
    ,"motor.hzActual"
  );

  dyn_string result;
  for (int i = 1; i <= dynlen(elements); i++)
    dynAppend(result, SKLAD_GetConveyorDpe(conveyorNum, elements[i]));

  return result;
}

//----------------------------------------------------------------------------------------
/**
  @brief Возвращает человекочитаемое описание DPE конвейера
  @param dpeElement   суффикс элемента (например "control.speed")
  @return строка описания или сам dpeElement если описание не найдено
*/
string SKLAD_GetConveyorDpeName(string dpeElement)
{
  if (mappingHasKey(SKLAD_CONVEYOR_DPE_NAMES, dpeElement))
    return SKLAD_CONVEYOR_DPE_NAMES[dpeElement];
  return dpeElement;
}

//----------------------------------------------------------------------------------------
/**
  @brief Формирует конфигурацию борда для предустановленного тренда по ID
  @details Вызывается при инициализации, если борд ещё не создан в DP.
           Возвращает готовый mapping, который можно сохранить через dpSet.
  @param boardId  идентификатор из TrendsList (например "Conv1_All")
  @return mapping конфигурации борда
*/
mapping SKLAD_BuildDefaultBoardConfig(string boardId)
{
  mapping cfg;
  dyn_mapping curves;

  // Цвета по порядку для кривых
  dyn_string colorKeys = makeDynString(
    "TmkTrend_Blue"
    ,"TmkTrend_Orange"
    ,"TmkTrend_Green"
    ,"TmkTrend_Pink"
    ,"TmkTrend_Mint"
    ,"TmkTrend_Lemon"
  );

  dyn_string dpes;
  int convNum = 0;

  // ── Конвейер 1 ─────────────────────────────────────
  if (boardId == "Conv1_Status")
  {
    cfg["boardName"] = "Конвейер 1 — Статус и скорость";
    dpes = makeDynString(
      "Conveyor1.status.running"
      ,"Conveyor1.control.speed"
    );
  }
  else if (boardId == "Conv1_Counters")
  {
    cfg["boardName"] = "Конвейер 1 — Счётчики";
    dpes = makeDynString(
      "Conveyor1.counters.itemCount"
      ,"Conveyor1.counters.totalProcessed"
      ,"Conveyor1.counters.runHours"
    );
  }
  else if (boardId == "Conv1_Motor")
  {
    cfg["boardName"] = "Конвейер 1 — Двигатель";
    dpes = makeDynString(
      "Conveyor1.motor.hzActual"
      ,"Conveyor1.control.speed"
    );
  }
  else if (boardId == "Conv1_All")
  {
    cfg["boardName"] = "Конвейер 1 — Все параметры";
    dpes = SKLAD_GetAllConveyorDpes(1);
  }

  // ── Конвейер 2 ─────────────────────────────────────
  else if (boardId == "Conv2_Status")
  {
    cfg["boardName"] = "Конвейер 2 — Статус и скорость";
    dpes = makeDynString(
      "Conveyor2.status.running"
      ,"Conveyor2.control.speed"
    );
  }
  else if (boardId == "Conv2_Counters")
  {
    cfg["boardName"] = "Конвейер 2 — Счётчики";
    dpes = makeDynString(
      "Conveyor2.counters.itemCount"
      ,"Conveyor2.counters.totalProcessed"
      ,"Conveyor2.counters.runHours"
    );
  }
  else if (boardId == "Conv2_Motor")
  {
    cfg["boardName"] = "Конвейер 2 — Двигатель";
    dpes = makeDynString(
      "Conveyor2.motor.hzActual"
      ,"Conveyor2.control.speed"
    );
  }
  else if (boardId == "Conv2_All")
  {
    cfg["boardName"] = "Конвейер 2 — Все параметры";
    dpes = SKLAD_GetAllConveyorDpes(2);
  }

  // ── Сравнительные тренды ───────────────────────────
  else if (boardId == "Both_Speed")
  {
    cfg["boardName"] = "Сравнение — Скорость конвейеров";
    dpes = makeDynString(
      "Conveyor1.control.speed"
      ,"Conveyor2.control.speed"
    );
  }
  else if (boardId == "Both_Counters")
  {
    cfg["boardName"] = "Сравнение — Счётчики конвейеров";
    dpes = makeDynString(
      "Conveyor1.counters.itemCount"
      ,"Conveyor2.counters.itemCount"
      ,"Conveyor1.counters.totalProcessed"
      ,"Conveyor2.counters.totalProcessed"
    );
  }
  else
  {
    // Свободный выбор — пустой борд
    cfg["boardName"] = "Свободный выбор";
    cfg["areaSizes"]  = makeDynInt(100);
    cfg["multiRulerMode"] = false;
    cfg["maxRulers"]  = 10;
    cfg["areaNames"]  = makeDynString("");
    cfg["curves"]     = makeDynMapping();
    return cfg;
  }

  // Формируем кривые: каждая DPE — отдельная зона (area)
  dyn_int areaSizes;
  for (int i = 1; i <= dynlen(dpes); i++)
  {
    int area = i - 1;
    string colorKey = colorKeys[((i - 1) % dynlen(colorKeys)) + 1];

    mapping curve = makeMapping(
       "dpe"        , dpes[i]
      ,"areaNum"    , area
      ,"curveType"  , TREND_CURVE_TYPE_LINEAR
      ,"curveLeader", ""
      ,"pointType"  , TREND_POINT_NONE
      ,"propEvent"  , makeMapping()
      ,"autoScale"  , true
      ,"maxVal"     , 100
      ,"minVal"     , 0
      ,"color"      , g_Trend_curve_colors[colorKey]
      ,"curveFilled", TREND_CURVE_FILLED_NONE
      ,"refValue"   , "0.0"
    );
    dynAppend(curves, curve);

    // Каждая кривая — своя зона одинакового размера
    dynAppend(areaSizes, 100 / dynlen(dpes));
  }
  // Компенсируем погрешность деления — последней зоне добавляем остаток
  int total = 0;
  for (int i = 1; i <= dynlen(areaSizes); i++) total += areaSizes[i];
  if (total < 100) areaSizes[dynlen(areaSizes)] += (100 - total);

  cfg["areaSizes"]      = areaSizes;
  cfg["multiRulerMode"] = false;
  cfg["maxRulers"]      = 10;
  cfg["areaNames"]      = makeDynString();
  for (int i = 1; i <= dynlen(dpes); i++)
    dynAppend(cfg["areaNames"], "");
  cfg["curves"] = curves;

  return cfg;
}
