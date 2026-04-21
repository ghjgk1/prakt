// License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
	@file relPath
	@copyright copyright
	@author Danil
*/

//----------------------------------------------------------------------------------------
// Libraries used (#uses)
//----------------------------------------------------------------------------------------
#uses "classes/Secur_SetShapeProperty"
#uses "classes/Trend_board"
#uses "classes/Trend_redrawer"
#uses "classes/Secur_UserDefinedSettings"
#uses "Trend_main"
#uses "Trend_conf"
// Variables and Constants
//----------------------------------------------------------------------------------------

/**
*/
class Trend_view
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  /// Шэйпы панели тренда
  private mapping shapesTrend;
  /// Тип отображения тренда исторический/онлайн
  private string typeView;
  /// Тип отображения материала Заготовка/труба/..
  private string typeMat;
  /// Конфигурация трендов
  private dyn_mapping jsonConfig;
  /// Цнс айди точки для которой отображаем
  private string cnsIdNavigation;
  /// Точка для которой отображаем
  private string dpNavigation;
  /// Точка данных где хранится конфигурация
  private string dpTrend;
  /// Имя панели
  private string panelName;
  /// Преффикс точки данных тренда для общих настроек
  private const string dpTrendPreffixDefault = "_trendConf_default_";
  /// Преффикс точки данных тренда для пользовательских настроек
  private const string dpTrendPreffixUser = "_trendConf_" + getUserName() + "_";
  /// Выбранный префикс точки данных с конфигурацией тренда польз/общий
  private string dpTrendPreffixSelected = dpTrendPreffixDefault;
  // Конфигурация борда тренда по умолчанию
  private dyn_mapping defaultPropBoard = makeDynMapping(
      makeMapping(
        "boardName", "Первый"
        , "areaSizes", makeDynInt(100)
        , "multiRulerMode", "false"
        , "maxRulers", 10
        , "areaNames", makeDynString("")
        , "curves", makeDynMapping()
      )
                                         );
  private Secur_TimeIntervalSettings timeIntervalSettings;
//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------
  /// Объект класса тренд борда
  public shared_ptr<Trend_board> TrendBoard;
  ///Обьект класса для перерисовки трендов
  public shared_ptr<Trend_redrawer> TrendRedrawer;
//----------------------------------------------------------------------------------------
  /**
  	@brief Конструктор
  	@param shapesTrend шэйп тренда
  	@param cnsId цнс айди для которой отображаем тренд
  	@param panelName имя панели на которой отображается тренд
  */
  public Trend_view(mapping shapesTrend
                    , string cns_id
                    , string panelName
                    , string dpNavigation = "")
  {
    this.shapesTrend = shapesTrend;
    this.cnsIdNavigation = cns_id;
    this.panelName = panelName;
    string dpNav = dpNavigation;

    if (dpNavigation != "" && cns_id == "")
    {
      this.cnsIdNavigation = dpNavigation;
    }
    else cnsGetId(cns_id, this.dpNavigation);

    this.dpNavigation = dpNav;
    InitDisplayProperty();
    SetProfileTrend(this.dpTrendPreffixSelected);
    Secur_UserDefinedSettings userDefinedSettings = new Secur_UserDefinedSettings(getUserName());
    this.timeIntervalSettings = userDefinedSettings.GetTimeIntervalData();
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Установка ограничения периода просмотра трендов
    @details Функция выполняет определение временной константы
    @details Необходимо для ограничения окна просмотра трендов, для того, чтобы юзер не мог загружать большие промежутки трендов,
    перегружая InfluxDB, в рамках доступных исторических значений
  	@return Константа для подстановки в условие ограничения для периода просмотра трендов
  	@author Субботина А.С.
  	@date 19.06.2025
  */

  public time GetUserSpan()
  {
    return TREND_IGNORE_MAX_PERIOD ? 0 : TREND_MAX_PERIOD_IN_DAYS * 24 * 60 * 60;
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Запоминание текущего временного интервала тренда
  	@param start время старта
  	@param span прмежуток времени от старта до окончания шкалы времени
  	@version
  	@date 2022-07-26

    @note 30.08.2023 Кущенко А.А. - Добавлено условие для вызова функции GetUserSpan()
    @note 31.08.2023 Кущенко А.А. - Добавлено условие для ограничения промежутка отображаемого времени
    @note 01.09.2023 Кущенко А.А. - Исправлено условие, когда выставлено только ограничение на конечное время доступных исторических значений.
    Добавлено возвращение в рамки доступных исторических значений для конечной границы доступных исторических значений
  */
  public void NotifyTimeIntervalChanged(time start, time span)
  {
    if ((GetUserSpan() != (time)0) && span > GetUserSpan())
    {
      setValue(this.shapesTrend["shpTrend"], "timeInterval", GetUserSpan());
      span = GetUserSpan();
    }
//     else
//       setValue(this.shapesTrend["shpTrend"], "timeInterval", span);

    while(TrendBoard == nullptr)
      delay(0,100);

    if (this.timeIntervalSettings.IsStartBoundActive && this.timeIntervalSettings.IsEndBoundActive)
    {
      vector< shared_ptr<Trend_curve> > curvesVector = this.TrendBoard.curvesVector;

      for (int i = 0; i < curvesVector.count(); i++)
      {
        const anytype curve = curvesVector[i];
        time t;
        curve.RemoveInterval(t, this.timeIntervalSettings.StartTimeBound);
        curve.RemoveInterval(this.timeIntervalSettings.EndTimeBound, getCurrentTime());
      }

      time endTimeInScale = start + span;

      if (start < this.timeIntervalSettings.StartTimeBound
          || start > this.timeIntervalSettings.EndTimeBound)
      {
        start = this.timeIntervalSettings.StartTimeBound;
        setValue(this.shapesTrend["shpTrend"], "timeBegin", this.timeIntervalSettings.StartTimeBound);
      }

      if (endTimeInScale > this.timeIntervalSettings.EndTimeBound
          || endTimeInScale < this.timeIntervalSettings.StartTimeBound)
      {
        span = this.timeIntervalSettings.EndTimeBound - start;
        setValue(this.shapesTrend["shpTrend"], "timeInterval", span);
      }
    }
    else if (this.timeIntervalSettings.IsStartBoundActive)
    {
      vector< shared_ptr<Trend_curve> > curvesVector = this.TrendBoard.curvesVector;

      for (int i = 0; i < curvesVector.count(); i++)
      {
        const anytype curve = curvesVector[i];
        time t;
        curve.RemoveInterval(t, this.timeIntervalSettings.StartTimeBound);
      }

      if (start < this.timeIntervalSettings.StartTimeBound)
      {
        start = this.timeIntervalSettings.StartTimeBound;
        setValue(this.shapesTrend["shpTrend"], "timeBegin", this.timeIntervalSettings.StartTimeBound);
      }

      if ((GetUserSpan() != (time)0) && span > GetUserSpan())
        setValue(this.shapesTrend["shpTrend"], "timeInterval", GetUserSpan());
//       else
//         setValue(this.shapesTrend["shpTrend"], "timeInterval", span);
    }
    else if (this.timeIntervalSettings.IsEndBoundActive)
    {
      time endTimeInScale = start + span;
      vector< shared_ptr<Trend_curve> > curvesVector = this.TrendBoard.curvesVector;

      for (int i = 0; i < curvesVector.count(); i++)
      {
        const anytype curve = curvesVector[i];
        curve.RemoveInterval(this.timeIntervalSettings.EndTimeBound, getCurrentTime());
      }

      if (endTimeInScale > this.timeIntervalSettings.EndTimeBound)// было this.timeIntervalSettings.StartTimeBound
      {
        if (start > this.timeIntervalSettings.EndTimeBound)
        {
          start = this.timeIntervalSettings.EndTimeBound - 3600 * 2;
          setValue(this.shapesTrend["shpTrend"], "timeBegin", start);

          span = this.timeIntervalSettings.EndTimeBound - start;
          setValue(this.shapesTrend["shpTrend"], "timeInterval", span);
        }

        span = this.timeIntervalSettings.EndTimeBound - start;
        setValue(this.shapesTrend["shpTrend"], "timeInterval", span);
      }
    }

    TrendBoard.NotifyTimeIntervalChanged(start, span);
    g_trend_displayProperty[panelName]["timeBegin"] = start;
    g_trend_displayProperty[panelName]["timeInterval"] = span;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Обновление данных тренда
  	@details
  	@version
  */
  public void RefreshTrendByCalculation()
  {
    if (TrendRedrawer == nullptr)
      TrendRedrawer = new Trend_redrawer(this.TrendBoard, this.panelName, this.shapesTrend["shpTrend"]);
    else
      TrendRedrawer.RefreshTrendByCalculation(false);
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Переключение тренда из списка
  	@details
  	@version
  	@date 2022-06-16
  */
  public void DisplayTrend()
  {
    if (TrendBoard != nullptr)
    {
      if(TrendRedrawer != nullptr)
        TrendRedrawer = nullptr;

      mapping configPrev = TrendBoard.GetTrendConfig();
      int panelNum = dynlen(configPrev["areaSizes"]);

      if (isPanelOpen("_trendRulerPanel_shpTrend" + panelNum, myModuleName()))
      {
        invokeMethod(myModuleName() + "._trendRulerPanel_shpTrend" + panelNum + ":", "deleteRulerLegend");
      }
    }

    string nameBoard;
    getValue(this.shapesTrend["cbox_trendNames"], "selectedText", nameBoard);
    shape shpTrend = this.shapesTrend["shpTrend"];
    int numTrendAreas;
    getValue(shpTrend, "numTrendAreas", numTrendAreas);

    for (int i = numTrendAreas - 1; i >= 0; i--)
    {
      shpTrend.removeTrendArea(i);
    }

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
    {
      DebugN(__FILE__, __LINE__, __FUNCTION__); DebugN("Ошибка в конфигурации");
    }
  }

  public void TrendLoad(bool start)
  {
      if(!TREND_DRAW_BY_CALCULATION)
          return;

      shape cbox_trendNames = this.shapesTrend["cbox_trendNames"];
      shape btn_timeRange = this.shapesTrend["btn_timeRange"];
      shape TREND_LOAD = this.shapesTrend["TREND_LOAD"];

      if(start)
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
  /**
  	@brief Изменение типа трендов на общие/пользовательские
  	@details
  	@version 0.1
  	@warning !!!Будет замена на другой примитив
  	@date 2022-07-13
  */
  public void SetProfileTrend(string dpTrendPreffix)
  {
    if (this.dpTrendPreffixSelected != dpTrendPreffix)
    {
      this.dpTrendPreffixSelected = dpTrendPreffix;
    }

    SetConfigForTrends();
    FillCboxTrendNames();
    DisplayTrend();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Сохранение тренда в точку данных
  	@details
  	@version
  	@date 2022-06-03
  */
  public void SaveConfigTrend()
  {
    dpSet(this.dpTrend + ".JsonConfig", jsonEncode(this.jsonConfig));
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Изменение типа отображения графика
  	@details
  	@param type тип отображения Оперативные/Исторические
  	@version
  	@date 2022-07-13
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
        this.shapesTrend["dte_startTime"]	, "enabled", FALSE
        , this.shapesTrend["dte_endTime"]	, "enabled", FALSE
        , this.shapesTrend["cascadeBtn_matType"]	, "enabled", FALSE
        , this.shapesTrend["txtFld_matNo"]	, "enabled", FALSE
        , this.shapesTrend["btn_timeRange"]	, "enabled", FALSE
      );
    }
    else if (type == "Исторические")
    {
//       setValue(shpTrend, "areaStopped", 0, TRUE);
      setMultiValue(
        this.shapesTrend["dte_startTime"]	, "enabled", TRUE
        , this.shapesTrend["dte_endTime"]	, "enabled", TRUE
        , this.shapesTrend["txtFld_matNo"]	, "enabled", FALSE
        , this.shapesTrend["btn_timeRange"]	, "enabled", TRUE
      );
    }
    else if (type == "По номеру рулона")
    {
//       setValue(shpTrend, "areaStopped", 0, TRUE);
      setMultiValue(
        this.shapesTrend["dte_startTime"]	, "enabled", FALSE
        , this.shapesTrend["dte_endTime"]	, "enabled", FALSE
        , this.shapesTrend["txtFld_matNo"]	, "enabled", TRUE
        , this.shapesTrend["btn_timeRange"]	, "enabled", TRUE
      );
    }

    SetDataFilterInGlobal();
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Изменяет временной интервал тренда в зависимости от условия
  	@details
  	@version
  	@date 2022-07-26
  */
  public void ChangeIntervalTrend()
  {
    SetDataFilterInGlobal();

    if (this.typeView == "Исторические")
    {
      time t1 = g_trend_displayProperty[panelName]["dte_startTime"];
      time t2 = g_trend_displayProperty[panelName]["dte_endTime"];
      time t_interval = t2 - t1;
      setValue(this.shapesTrend["shpTrend"], "timeBegin", t1
               , "timeInterval", t_interval
              );
    }
    else if (this.typeView == "По номеру рулона")
    {
      string typeMat = g_trend_displayProperty[panelName]["typeMat"];
      string identifier = g_trend_displayProperty[panelName]["matNo"];
      string err = SetTimeTrendForMaterial(identifier, typeMat);

      if (err != "")
      {
        dyn_float dreturnf;
        dyn_string dreturns;
        ChildPanelOnCentral("SecondaryWindow/UP_question"
                            , "Trend_view_error"
                            , makeDynString("$text_question:" + err
                                            , "$1:Ok"
                                           )
                            , dreturnf
                            , dreturns
                           );
      }
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Добавление тренд борда к вьюшке
  	@details
  	@param boardName имя борда
  	@version
  	@date 2022-07-13
  	@return 0 успешно -1 ошибка
  */
  public int AddTrendBoard(string boardName)
  {
    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
    {
      const mapping boardTrendConfig = this.jsonConfig[i];

      if (boardName == boardTrendConfig["boardName"])
      {
        return -1;
      }
    }

    mapping tempConfigForBoard = defaultPropBoard[1];
    tempConfigForBoard["boardName"] = boardName;
    dynAppend(this.jsonConfig, tempConfigForBoard);
    FillCboxTrendNames();
    shape cbox_trendNames = this.shapesTrend["cbox_trendNames"];
    setValue(cbox_trendNames, "selectedText", boardName);
    DisplayTrend(boardName);
    return 0;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Удаление борды из конфигурации
  	@details
  	@param boardName имя борда
  	@version
  	@date 2022-07-13
  */
  public void DeleteTrendBoard(string boardName)
  {
    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
    {
      const mapping boardTrendConfig = this.jsonConfig[i];

      if (boardName == boardTrendConfig["boardName"])
      {
        dynRemove(this.jsonConfig, i);
      }
    }

    if (dynlen(this.jsonConfig) == 0)
    {
      this.jsonConfig = defaultPropBoard;
    }

    FillCboxTrendNames();
    shape cbox_trendNames = this.shapesTrend["cbox_trendNames"];
    string selectedBoard;
    getValue(cbox_trendNames, "selectedText", selectedBoard);
    DisplayTrend(selectedBoard);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Возвращение конфигурации тренда
  	@details
  	@version
  	@date 2022-07-13
  	@return configTrend конфигурация тренда
  */
  public mapping GetConfigTrend()
  {
    mapping configTrend = TrendBoard.GetTrendConfig();
    return configTrend;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Изменение конфигурации тренда
  	@details
  	@param newConfig новая конфигурация string
  	@version
  	@date 2022-06-16
  */
  public void SetConfigTrend(string newConfig)
  {
    string activeBoardName = TrendBoard.GetProperty("boardName");
    mapping m_newConfig = jsonDecode(newConfig);
    string newBoardName = m_newConfig["boardName"];

    for (int i = 1; i <= dynlen(jsonConfig); i++)
    {
      string boardName = jsonConfig[i]["boardName"];

      if (activeBoardName == boardName)
      {
        jsonConfig[i] = jsonDecode(newConfig);
      }
    }

    FillCboxTrendNames(newBoardName);
    DisplayTrend();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Добавление новой линии к борду
  	@details
  	@param dpe имя элемента точки данных
  	@param area область тренда
  	@version
  	@date 2022-07-13
  */
  public void AddNewCurveNonConfig(string dpe, int area)
  {
    TrendBoard.AddNewCurveNonConfig(dpe, area);
    mapping newBoardConf = TrendBoard.GetTrendConfig();

    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
    {
      const mapping boardTrendConfig = this.jsonConfig[i];

      if (TrendBoard.GetProperty("boardName") == boardTrendConfig["boardName"])
      {
        this.jsonConfig[i] = TrendBoard.GetTrendConfig();
      }
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Установка инжекса типа материала в конфигурацию
  	@details
  	@param idx индекс
  	@version
  	@date 2022-07-13
  */
  public void SetTypeMat(string type)
  {
    this.typeMat = type;
  }
//----------------------------------------------------------------------------------------
//@protected members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
  /**
  	@brief Поиск временого интервала по номеру продукта
  	@details
  	@param matCode код материала
  	@param typeMat тип материала
  	@version
  	@date 2022-07-14
  	@return err если ошибок нет то пустой иначе текст ошибки
  */
  private string SetTimeTrendForMaterial(string matCode, string typeMat)
  {
    string err;
    dyn_time timeIntervalMaterial;

    if (isFunctionDefined("Trend_GetDatesMaterialCode"))
    {
      timeIntervalMaterial = Trend_GetDatesMaterialCode(this.dpNavigation, matCode, typeMat);
    }
    else
    {
      err = "Функция поиска материала не определена";
      return err;
    }

    if (dynlen(timeIntervalMaterial) != 2)
    {
      err = "Номер рулона не найден";
    }
    else
    {
      time t_interval = timeIntervalMaterial[2] - timeIntervalMaterial[1];
      setValue(this.shapesTrend["shpTrend"], "timeBegin", timeIntervalMaterial[1]
               , "timeInterval", t_interval);
    }

    return err;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Считывание конфига тренда
  	@details Сохраняет в переменную jsonConfig
  	@version
  	@date 2022-06-16
  */
  private void SetConfigForTrends()
  {
    string sTemp = this.cnsIdNavigation;
    strreplace(sTemp, ":", "_");
    strreplace(sTemp, ".", "_");
    this.dpTrend = dpTrendPreffixSelected + sTemp;
    string conf;

    if (!dpExists(this.dpTrend))
    {
      dpCreate(this.dpTrend, "_TrendUserConfig");
      dpSet(this.dpTrend + ".JsonConfig", jsonEncode(defaultPropBoard));
    }

    dpGet(this.dpTrend + ".JsonConfig", conf);
    this.jsonConfig = makeMapping();

    try
    {
      this.jsonConfig = jsonDecode(conf);
    }
    catch
    {
      dyn_errClass err = getLastException();
      throwError(err);
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Заполнение комбобокса имени тренда
  	@details Если имеется ключ order требуется выстваить порядок
  	@param selectedText если не пустой, сразу же вибирает тренда
  	@version
  	@date 2022-06-16
  */
  private void FillCboxTrendNames(string selectedText = "")
  {
    shape cbox_trendNames = this.shapesTrend["cbox_trendNames"];
    cbox_trendNames.deleteAllItems();
    dyn_string boardNames, tempBoardNames;
    bool isHaveAnyOrderKey = FALSE;

    //заполняем временный массив длиной основного
    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
    {
      tempBoardNames[i] = "";
    }

    //при наличия ключа order у борда, вставлям во временный массив имя
    // в соответсвии с позицией
    for (int i = 1; i <= dynlen(this.jsonConfig); i++)
    {
      const mapping boardTrendConfig = this.jsonConfig[i];
      boardNames[i] = boardTrendConfig["boardName"];

      if (mappingHasKey(boardTrendConfig, "order"))
      {
        isHaveAnyOrderKey = TRUE;
        tempBoardNames[boardTrendConfig["order"]] = boardTrendConfig["boardName"];
      }
    }

    //если требуется раскидать по позициям находим все пустые имена во временном массиве
    // и вставляем их туда
    if (isHaveAnyOrderKey)
    {
      for (int i = 1; i <= dynlen(this.jsonConfig); i++)
      {
        const mapping boardTrendConfig = this.jsonConfig[i];

        if (dynContains(tempBoardNames, boardTrendConfig["boardName"]) > 0)
        {
          continue;
        }
        else
        {
          for (int j = 1; j <= dynlen(tempBoardNames); j++)
          {
            if (tempBoardNames[j] != "")
            {
              continue;
            }
            else
            {
              tempBoardNames[j] = boardTrendConfig["boardName"];
              break;
            }
          }
        }
      }

      setValue(cbox_trendNames, "items", tempBoardNames);
    }
    else
    {
      setValue(cbox_trendNames, "items", boardNames);
    }

    if (selectedText != "")
    {
      setValue(cbox_trendNames, "selectedText", selectedText);
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Проверка предыдущего вида тренда
  	@details При переключении тренда выставляет предыдущие настройки времени и
  		вбитых данных
  	@version
  	@date 2022-07-26
  */
  private void CheckPreviousState()
  {
    if (mappingHasKey(g_trend_displayProperty[panelName], "timeBegin") && !TREND_DRAW_BY_CALCULATION)
    {
        setValue(this.shapesTrend["shpTrend"], "timeBegin", g_trend_displayProperty[panelName]["timeBegin"]
        , "timeInterval", g_trend_displayProperty[panelName]["timeInterval"]
      );
    }

    string typeView = g_trend_displayProperty[panelName]["typeView"];

    if (typeView == "Исторические" || typeView == "По номеру рулона")
    {
      time dte_startTime = g_trend_displayProperty[panelName]["dte_startTime"];
      time dte_endTime = g_trend_displayProperty[panelName]["dte_endTime"];
      string typeMat = g_trend_displayProperty[panelName]["typeMat"];
      string identifier = g_trend_displayProperty[panelName]["matNo"];
      setMultiValue(
        this.shapesTrend["cbox_typeView"], "selectedText", typeView
        , this.shapesTrend["dte_startTime"], "dateTime", dte_startTime
        , this.shapesTrend["dte_endTime"], "dateTime", dte_endTime
        , this.shapesTrend["txtFld_matNo"], "text", identifier
      );
      ChangeTypeView(typeView);
    }
  }
  //----------------------------------------------------------------------------------------
  /**
  	@brief Открытие popup при правом щелчке мыши по области тренда
  	@details actions: =OpenPopupCurveData - отображение данных о кривой при щелчке
                      =OpenPopupContextMenu - отображение контекстного меню при щелчке
             nameCurve: имя тренда
  	@version
  	@date 2023-04-28
  */
  public void OpenPopup(string nameCurve = "")
  {
    if (nameCurve == "")
      OpenPopupContextMenu();
    else
      OpenPopupCurveData(nameCurve);
  }

  private void OpenPopupContextMenu()
  {
    int ans, num, maxRuler;
    mapping configTrend = GetConfigTrend();
    bool bMultiRuler = configTrend["multiRulerMode"];
    maxRuler = configTrend["maxRulers"];
    string sMultiRuler;

    if (bMultiRuler == false)
      sMultiRuler = "0";
    else sMultiRuler = "1";

    dyn_string txt = makeDynString("PUSH_BUTTON, Отменить последнее изменение масштаба, 1, 1"
                                   , "PUSH_BUTTON, Перейти к масштабу 1:1, 2,1"
                                   , "PUSH_BUTTON, Перейти к текущему моменту времени, 3, 1"
                                   , "PUSH_BUTTON, Перейти к реперной линии, 4,1"
                                   , "PUSH_BUTTON, Отображать легенду, 5,1"
                                   , "SEPARATOR"
                                   , "CHECK_BUTTON, Активировать мультиреперный режим, 6, 1, " + sMultiRuler
                                  );
    popupMenu(txt, ans);
    shape sh = this.shapesTrend["shpTrend"];
    bool legendVisibility;

    switch (ans)
    {
      case 1: // Отменить последнее изменение масштаба
        setValue(sh, "undoLastZoom");
        break;

      case 2: // Перейти к масштабу 1:1
        setValue(sh, "trendUnzoom");
        break;

      case 3: // Перейти к текущему моменту времени
        setValue(sh, "gotoNow");
        break;

      case 4: // Перейти к реперной линии
        setValue(sh, "gotoRuler");
        break;

      case 5: // Отображение легенды
        getValue(sh, "manageLegend", legendVisibility);
        sh.manageLegend(!legendVisibility);
        break;

      case 6: // Активировать мультиреперный режим
        if (bMultiRuler == false)
          configTrend["multiRulerMode"] = true;
        else
        {
          configTrend["multiRulerMode"] = false;
          maxRuler = 1;
        }

        SetConfigTrend(jsonEncode(configTrend));

        break;
    }
  }

  private void OpenPopupCurveData(string nameCurve)
  {
    string dp, descr, t, val, unit;
    int x, y;
    shape sh = this.shapesTrend["shpTrend"];
    descr = dpGetDescription(nameCurve);
    unit = dpGetUnit(nameCurve);

    if (descr != nameCurve)
    {
      if (descr != "" && unit != "")
        descr = descr + " [" + unit + "]";
    }
    else descr = "";

    dpGet(nameCurve, val);
    dpGet(nameCurve + ":_original.._stime", t);
    getCursorPosition(x, y);
    dyn_anytype da = makeDynAnytype(myModuleName(), getPath(PANELS_REL_PATH, "objects_parts/Trend_curveData.xml"), myPanelName(), "", x, y, 1.0, true, makeDynString("$decr:" + descr, "$dp:" + nameCurve, "$time:" + t, "$val:" + val), false, makeMapping("windowFlags", "Popup"));
    dyn_anytype da2;
    childPanel(da, da2);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Инициализации настроек тренда
  	@details Создаются пустой маппинг настроек вида тренда (время, вбитые маткодб маттайп)
  		и выбор режима отображения
  	@version
  	@date 2022-07-27
  */
  private void InitDisplayProperty()
  {
    if (!mappingHasKey(g_trend_displayProperty, panelName))
    {
      g_trend_displayProperty[panelName] = makeMapping();
      g_trend_displayProperty[panelName]["typeView"] = "Оперативные";
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Установка настроек тренда
  	@details
  	@version
  	@date 2022-07-27
  */
  private void SetDataFilterInGlobal()
  {
    string identifier;
    getValue(this.shapesTrend["txtFld_matNo"], "text", identifier);
    shape dte_startTime = this.shapesTrend["dte_startTime"];
    shape dte_endTime = this.shapesTrend["dte_endTime"];
    g_trend_displayProperty[panelName]["typeView"] = this.typeView;
    g_trend_displayProperty[panelName]["dte_startTime"] = dte_startTime.dateTime();
    g_trend_displayProperty[panelName]["dte_endTime"] = dte_endTime.dateTime();
    g_trend_displayProperty[panelName]["matNo"] = identifier;
    g_trend_displayProperty[panelName]["typeMat"] = 1;
  }
};
