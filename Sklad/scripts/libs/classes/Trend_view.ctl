// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file Trend_view.ctl
  @author Adapted for Sklad project
  @brief Управление видом тренда — конвейеры Sklad.
  @details Упрощена относительно SubAscada2:
           - Убран режим "По номеру рулона" (нет смысла для конвейеров)
           - Убрана зависимость от cascadeBtn_matType
           - Убрана зависимость от Secur_SetShapeProperty / Secur_UserDefinedSettings
           - Оставлены: Оперативные / Исторические
           - Добавлена инициализация предустановленных бордов из TrendsList
*/

#uses "classes/Trend_board"
#uses "classes/Trend_redrawer"
#uses "Trend_main"
#uses "Trend_conf"
#uses "TrendsList"

class Trend_view
{
  private mapping shapesTrend;
  private string  typeView;
  private dyn_mapping jsonConfig;
  private string  cnsIdNavigation;
  private string  dpNavigation;
  private string  dpTrend;
  private string  panelName;

  private const string dpTrendPreffixDefault = "_trendConf_default_";
  private const string dpTrendPreffixUser    = "_trendConf_" + getUserName() + "_";
  private string dpTrendPreffixSelected      = dpTrendPreffixDefault;

  // Конфигурация борда по умолчанию (пустой, свободный выбор)
  private dyn_mapping defaultPropBoard = makeDynMapping(
    makeMapping(
       "boardName"     , "Свободный выбор"
      ,"areaSizes"     , makeDynInt(100)
      ,"multiRulerMode", false
      ,"maxRulers"     , 10
      ,"areaNames"     , makeDynString("")
      ,"curves"        , makeDynMapping()
    )
  );

  public shared_ptr<Trend_board>   TrendBoard;
  public shared_ptr<Trend_redrawer> TrendRedrawer;

//----------------------------------------------------------------------------------------
  public Trend_view(mapping shapesTrend, string cns_id, string panelName, string dpNavigation = "")
  {
    this.shapesTrend      = shapesTrend;
    this.cnsIdNavigation  = cns_id;
    this.panelName        = panelName;
    this.dpNavigation     = dpNavigation;

    InitDisplayProperty();
    SetProfileTrend(this.dpTrendPreffixSelected);
  }

//----------------------------------------------------------------------------------------
  /**
  @brief Ограничение периода: в Sklad не используется (TREND_IGNORE_MAX_PERIOD = TRUE)
  */
  public time GetUserSpan()
  {
    return SKLAD_TREND_IGNORE_MAX_PERIOD ? (time)0 : SKLAD_TREND_MAX_PERIOD_IN_DAYS * 24 * 60 * 60;
  }

//----------------------------------------------------------------------------------------
  public void NotifyTimeIntervalChanged(time start, time span)
  {
    if ((GetUserSpan() != (time)0) && span > GetUserSpan())
    {
      setValue(this.shapesTrend["shpTrend"], "timeInterval", GetUserSpan());
      span = GetUserSpan();
    }

    while (TrendBoard == nullptr) delay(0, 100);

    TrendBoard.NotifyTimeIntervalChanged(start, span);
    g_trend_displayProperty[panelName]["timeBegin"]   = start;
    g_trend_displayProperty[panelName]["timeInterval"] = span;
  }

//----------------------------------------------------------------------------------------
  public void RefreshTrendByCalculation()
  {
    if (TrendRedrawer == nullptr)
      TrendRedrawer = new Trend_redrawer(this.TrendBoard, this.panelName, this.shapesTrend["shpTrend"]);
    else
      TrendRedrawer.RefreshTrendByCalculation(false);
  }

//----------------------------------------------------------------------------------------
  public void DisplayTrend()
  {
    if (TrendBoard != nullptr)
    {
      if (TrendRedrawer != nullptr) TrendRedrawer = nullptr;
    }

    string nameBoard;
    getValue(this.shapesTrend["cbox_trendNames"], "selectedText", nameBoard);

    // Если combobox пустой но есть конфиг — берём первый
    if (nameBoard == "" && dynlen(this.jsonConfig) > 0)
      nameBoard = this.jsonConfig[1]["boardName"];

    if (nameBoard == "")
    {
      DebugTN(__FILE__, __LINE__, "Trend_view::DisplayTrend — нет бордов для отображения");
      return;
    }

    shape shpTrend = this.shapesTrend["shpTrend"];
    int numTrendAreas;
    getValue(shpTrend, "numTrendAreas", numTrendAreas);

    for (int i = numTrendAreas - 1; i >= 0; i--)
      shpTrend.removeTrendArea(i);

    shpTrend.addTrendArea();
    shpTrend.timeScaleVisibility(0, true, SCALE_BOTTOM);
    shpTrend.timeFormat(0, false, "%X", "%x");
    TrendBoard = nullptr;

    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
    {
      const mapping boardTrendConfig = this.jsonConfig[i];
      if (nameBoard == boardTrendConfig["boardName"])
      {
        TrendLoad(true);
        TrendBoard = new Trend_board(this.shapesTrend["shpTrend"], this.jsonConfig[i], this.dpNavigation, this.panelName);
        TrendLoad(false);
      }
    }

    CheckPreviousState();

    if (TrendBoard == nullptr)
      DebugTN(__FILE__, __LINE__, "Trend_view::DisplayTrend — борд не найден: " + nameBoard);
  }

//----------------------------------------------------------------------------------------
  public void TrendLoad(bool start)
  {
    if (!TREND_DRAW_BY_CALCULATION) return;

    shape cbox_trendNames = this.shapesTrend["cbox_trendNames"];
    shape btn_timeRange   = this.shapesTrend["btn_timeRange"];
    shape TREND_LOAD      = this.shapesTrend["TREND_LOAD"];

    if (start)
    {
      cbox_trendNames.enabled(false);
      btn_timeRange.enabled(false);
      TREND_LOAD.start();
    }
    else
    {
      cbox_trendNames.enabled(true);
      btn_timeRange.enabled(true);
      TREND_LOAD.stop();
    }
  }

  public void RedrawTimeScale(dyn_int sizes)
  {
    TrendBoard.RedrawTimeScaleForSizes(sizes);
  }

//----------------------------------------------------------------------------------------
  public void SetProfileTrend(string dpTrendPreffix)
  {
    if (this.dpTrendPreffixSelected != dpTrendPreffix)
      this.dpTrendPreffixSelected = dpTrendPreffix;

    SetConfigForTrends();
    FillCboxTrendNames();
    DisplayTrend();
  }

//----------------------------------------------------------------------------------------
  public void SaveConfigTrend()
  {
    dpSet(this.dpTrend + ".JsonConfig", jsonEncode(this.jsonConfig));
  }

//----------------------------------------------------------------------------------------
  /**
  @brief Переключение режима: Оперативные / Исторические
  @details Режим "По номеру рулона" не используется в Sklad
  */
  public void ChangeTypeView(string type)
  {
    this.typeView = type;
    shape shpTrend = this.shapesTrend["shpTrend"];

    if (type == "Оперативные")
    {
      setValue(shpTrend, "gotoNow");
      setValue(shpTrend, "areaStopped", 0, FALSE);
      setValue(shpTrend, "scrollPercent", 20);
      setMultiValue(
        this.shapesTrend["dte_startTime"], "enabled", FALSE
        ,this.shapesTrend["dte_endTime"],  "enabled", FALSE
        ,this.shapesTrend["btn_timeRange"],"enabled", FALSE
      );
    }
    else if (type == "Исторические")
    {
      setMultiValue(
        this.shapesTrend["dte_startTime"], "enabled", TRUE
        ,this.shapesTrend["dte_endTime"],  "enabled", TRUE
        ,this.shapesTrend["btn_timeRange"],"enabled", TRUE
      );
    }

    SetDataFilterInGlobal();
  }

//----------------------------------------------------------------------------------------
  public void ChangeIntervalTrend()
  {
    SetDataFilterInGlobal();

    if (this.typeView == "Исторические")
    {
      time t1 = g_trend_displayProperty[panelName]["dte_startTime"];
      time t2 = g_trend_displayProperty[panelName]["dte_endTime"];
      setValue(this.shapesTrend["shpTrend"],
               "timeBegin",   t1,
               "timeInterval", t2 - t1);
    }
  }

//----------------------------------------------------------------------------------------
  public int AddTrendBoard(string boardName)
  {
    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
      if (boardName == this.jsonConfig[i]["boardName"]) return -1;

    mapping tempConfig = defaultPropBoard[1];
    tempConfig["boardName"] = boardName;
    dynAppend(this.jsonConfig, tempConfig);
    FillCboxTrendNames();
    setValue(this.shapesTrend["cbox_trendNames"], "selectedText", boardName);
    DisplayTrend();
    return 0;
  }

//----------------------------------------------------------------------------------------
  public void DeleteTrendBoard(string boardName)
  {
    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
      if (boardName == this.jsonConfig[i]["boardName"])
        dynRemove(this.jsonConfig, i);

    if (dynlen(this.jsonConfig) == 0)
      this.jsonConfig = defaultPropBoard;

    FillCboxTrendNames();
    string selectedBoard;
    getValue(this.shapesTrend["cbox_trendNames"], "selectedText", selectedBoard);
    DisplayTrend();
  }

//----------------------------------------------------------------------------------------
  public mapping GetConfigTrend()
  {
    if (TrendBoard == nullptr)
    {
      // Борд ещё не создан — возвращаем первый известный конфиг
      if (dynlen(this.jsonConfig) > 0)
        return this.jsonConfig[1];
      return makeMapping(
         "boardName"     , "Свободный выбор"
        ,"areaSizes"     , makeDynInt(100)
        ,"multiRulerMode", false
        ,"maxRulers"     , 10
        ,"areaNames"     , makeDynString("")
        ,"curves"        , makeDynMapping()
      );
    }
    return TrendBoard.GetTrendConfig();
  }

//----------------------------------------------------------------------------------------
  public void SetConfigTrend(string newConfig)
  {
    string activeBoardName = TrendBoard.GetProperty("boardName");
    mapping m_newConfig    = jsonDecode(newConfig);

    for (int i = 1; i <= dynlen(jsonConfig); i++)
      if (activeBoardName == jsonConfig[i]["boardName"])
        jsonConfig[i] = jsonDecode(newConfig);

    FillCboxTrendNames(m_newConfig["boardName"]);
    DisplayTrend();
  }

//----------------------------------------------------------------------------------------
  public void AddNewCurveNonConfig(string dpe, int area)
  {
    TrendBoard.AddNewCurveNonConfig(dpe, area);

    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
      if (TrendBoard.GetProperty("boardName") == this.jsonConfig[i]["boardName"])
        this.jsonConfig[i] = TrendBoard.GetTrendConfig();
  }

//----------------------------------------------------------------------------------------
  public void OpenPopup(string nameCurve = "")
  {
    if (nameCurve == "") OpenPopupContextMenu();
    else                 OpenPopupCurveData(nameCurve);
  }

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------

  private void OpenPopupContextMenu()
  {
    int ans;
    mapping configTrend = GetConfigTrend();
    bool bMultiRuler = configTrend["multiRulerMode"];
    string sMultiRuler = bMultiRuler ? "1" : "0";

    dyn_string txt = makeDynString(
       "PUSH_BUTTON, Отменить последнее изменение масштаба, 1, 1"
      ,"PUSH_BUTTON, Перейти к масштабу 1:1, 2, 1"
      ,"PUSH_BUTTON, Перейти к текущему моменту, 3, 1"
      ,"PUSH_BUTTON, Перейти к реперной линии, 4, 1"
      ,"PUSH_BUTTON, Отображать легенду, 5, 1"
      ,"SEPARATOR"
      ,"CHECK_BUTTON, Мультиреперный режим, 6, 1, " + sMultiRuler
    );
    popupMenu(txt, ans);
    shape sh = this.shapesTrend["shpTrend"];
    bool legendVisibility;

    switch (ans)
    {
      case 1: setValue(sh, "undoLastZoom");  break;
      case 2: setValue(sh, "trendUnzoom");   break;
      case 3: setValue(sh, "gotoNow");       break;
      case 4: setValue(sh, "gotoRuler");     break;
      case 5:
        getValue(sh, "manageLegend", legendVisibility);
        sh.manageLegend(!legendVisibility);
        break;
      case 6:
        configTrend["multiRulerMode"] = !bMultiRuler;
        SetConfigTrend(jsonEncode(configTrend));
        break;
    }
  }

  private void OpenPopupCurveData(string nameCurve)
  {
    string descr = dpGetDescription(nameCurve);
    string unit  = dpGetUnit(nameCurve);
    if (descr != nameCurve && descr != "" && unit != "") descr = descr + " [" + unit + "]";
    else if (descr == nameCurve) descr = "";

    string val, t;
    dpGet(nameCurve, val);
    dpGet(nameCurve + ":_original.._stime", t);

    int x, y;
    getCursorPosition(x, y);
    dyn_anytype da = makeDynAnytype(
      myModuleName(),
      getPath(PANELS_REL_PATH, "objects_parts/Trend_curveData.xml"),
      myPanelName(), "", x, y, 1.0, true,
      makeDynString("$decr:" + descr, "$dp:" + nameCurve, "$time:" + t, "$val:" + val),
      false, makeMapping("windowFlags", "Popup")
    );
    dyn_anytype da2;
    childPanel(da, da2);
  }

//----------------------------------------------------------------------------------------
  /**
  @brief Считывание / создание конфигурации тренда из DP
  @details При первом запуске для каждого предустановленного борда из SKLAD_TRENDS
           создаётся конфиг через SKLAD_BuildDefaultBoardConfig()
  */
  private void SetConfigForTrends()
  {
    string sTemp = this.cnsIdNavigation;
    strreplace(sTemp, ":", "_");
    strreplace(sTemp, ".", "_");

    // Если cnsIdNavigation пустой — используем общее имя для проекта
    if (sTemp == "" || sTemp == "0") sTemp = "Sklad_Conveyors";

    this.dpTrend = dpTrendPreffixSelected + sTemp;

    // Строим список предустановленных бордов
    dyn_mapping presetBoards;
    for (int i = 1; i <= dynlen(TRENDS); i++)
    {
      string boardId = TRENDS[i]["ID"];
      // Пропускаем корневые папки и служебный "Свободный выбор"
      if (boardId == "Conv1" || boardId == "Conv2" || boardId == "0") continue;
      mapping boardCfg = SKLAD_BuildDefaultBoardConfig(boardId);
      dynAppend(presetBoards, boardCfg);
    }
    // Всегда добавляем "Свободный выбор" первым
    dyn_mapping allBoards;
    dynAppend(allBoards, defaultPropBoard[1]);
    for (int i = 1; i <= dynlen(presetBoards); i++)
      dynAppend(allBoards, presetBoards[i]);

    if (!dpExists(this.dpTrend))
    {
      int rc = dpCreate(this.dpTrend, "_TrendUserConfig");
      if (rc != 0)
      {
        // dpCreate не удался (тип DP не зарегистрирован) — работаем без DP,
        // используем предустановленный конфиг прямо из памяти
        DebugTN(__FILE__, __LINE__,
          "Trend_view: dpCreate failed for '" + this.dpTrend +
          "'. Используем конфиг из памяти. rc=" + rc);
        this.jsonConfig = allBoards;
        return;
      }
      dpSet(this.dpTrend + ".JsonConfig", jsonEncode(allBoards));
    }

    string conf;
    dpGet(this.dpTrend + ".JsonConfig", conf);
    this.jsonConfig = makeDynMapping();

    if (conf == "" || conf == "null")
    {
      // DP есть, но пустой — записываем дефолт
      this.jsonConfig = allBoards;
      dpSet(this.dpTrend + ".JsonConfig", jsonEncode(allBoards));
      return;
    }

    try   { this.jsonConfig = jsonDecode(conf); }
    catch
    {
      DebugTN(__FILE__, __LINE__, "Trend_view: jsonDecode failed, используем дефолт");
      this.jsonConfig = allBoards;
    }

    // Защита: если jsonConfig пуст после декодирования — откат на дефолт
    if (dynlen(this.jsonConfig) == 0)
      this.jsonConfig = allBoards;
  }

//----------------------------------------------------------------------------------------
  private void FillCboxTrendNames(string selectedText = "")
  {
    shape cbox_trendNames = this.shapesTrend["cbox_trendNames"];
    cbox_trendNames.deleteAllItems();
    dyn_string boardNames;

    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
      boardNames[i] = this.jsonConfig[i]["boardName"];

    setValue(cbox_trendNames, "items", boardNames);

    if (selectedText != "")
      setValue(cbox_trendNames, "selectedText", selectedText);
    else if (dynlen(boardNames) > 0)
      setValue(cbox_trendNames, "selectedText", boardNames[1]);
  }

//----------------------------------------------------------------------------------------
  private void CheckPreviousState()
  {
    if (mappingHasKey(g_trend_displayProperty[panelName], "timeBegin") && !TREND_DRAW_BY_CALCULATION)
    {
      setValue(this.shapesTrend["shpTrend"],
               "timeBegin",    g_trend_displayProperty[panelName]["timeBegin"],
               "timeInterval", g_trend_displayProperty[panelName]["timeInterval"]);
    }

    string typeView = g_trend_displayProperty[panelName]["typeView"];

    if (typeView == "Исторические")
    {
      time dte_startTime = g_trend_displayProperty[panelName]["dte_startTime"];
      time dte_endTime   = g_trend_displayProperty[panelName]["dte_endTime"];
      setMultiValue(
        this.shapesTrend["cbox_typeView"],   "selectedText", typeView
        ,this.shapesTrend["dte_startTime"],  "dateTime",     dte_startTime
        ,this.shapesTrend["dte_endTime"],    "dateTime",     dte_endTime
      );
      ChangeTypeView(typeView);
    }
  }

//----------------------------------------------------------------------------------------
  private void InitDisplayProperty()
  {
    if (!mappingHasKey(g_trend_displayProperty, panelName))
    {
      g_trend_displayProperty[panelName] = makeMapping();
      g_trend_displayProperty[panelName]["typeView"] = "Оперативные";
    }
  }

//----------------------------------------------------------------------------------------
  private void SetDataFilterInGlobal()
  {
    shape dte_startTime = this.shapesTrend["dte_startTime"];
    shape dte_endTime   = this.shapesTrend["dte_endTime"];
    g_trend_displayProperty[panelName]["typeView"]      = this.typeView;
    g_trend_displayProperty[panelName]["dte_startTime"] = dte_startTime.dateTime();
    g_trend_displayProperty[panelName]["dte_endTime"]   = dte_endTime.dateTime();
  }
};
