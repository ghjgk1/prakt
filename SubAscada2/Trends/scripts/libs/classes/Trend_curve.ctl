// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
	@file $relPath
	@copyright $copyright
	@author Danil Akhmatdinov
*/

//----------------------------------------------------------------------------------------
// Libraries used (#uses)
#uses "Trend_conf"
#uses "Trend_main"
#uses "classes/Trend_ScriptWrapper"
//----------------------------------------------------------------------------------------
// Variables and Constants
//----------------------------------------------------------------------------------------
/**
	@brief Класс реализует прорисовку линии и установку её ствойств
*/
class Trend_curve
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  /// Конфигурация кривой
  private mapping props;
  /// Имя кривой
  private string nameCurve;
  /// Шэйп тренда
  private shape boardTrend;
  ///dp для которой отображаем тренд
  private string dpNavigation;
  /// Видимость шкалы времени
  private bool scaleIsVisible = true;

  private mapping configTrend;
//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
  /**
  	@brief Конструктор
  	@param board шэйп тренда
  	@param props свойства линии
  	@param dpNavigation точка для которой отображаем тренд

    @note 25.10.2023 Кущенко А.А. - Добавлена передача конфигурации тренда для конструктора
  */
  public Trend_curve(shape board,	mapping props, string dpNavigation = "", mapping configTrend)
  {
    this.boardTrend = board;
    this.dpNavigation = dpNavigation;
    this.props = props;
    this.configTrend = configTrend;
    SetNameCurve();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Очищает данные линии
  	@details
  	@param start время начала
  	@param end время окончания
  	@version 0.1
  	@date 2022-12-16
  */
  public void RemoveInterval(time start, time end)
  {
    /*Если понадобится предыдущее значение*/
    // mapping data;
    // getValue(boardTrend, "curveDataAt", nameCurve, end, data);
    // if(mappingHasKey(data, "time"))
    // {
    // 	end = data["time"] - 1;
    // }
    setValue(boardTrend, "curveRemoveInterval", nameCurve, start, end);
    setValue(boardTrend, "trendRefresh");
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Обновляет номер области линии
  	@version 0.1
  	@date 28.06.21
  	@param новый номер области
  */
  public void UpdateAreaIdxOnBoard(int newIdxArea)
  {
    this.props["areaNum"] = newIdxArea;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Добавляет линию
  	@details Добавление линии в область тренда, и подключение к изменениям точки,
  		установка свойств
  	@version 0.1
  	@date 28.06.21
  */
  public void AddCurveInArea()
  {
    try
    {
      boardTrend.addCurve(
        this.props["areaNum"]
        , this.nameCurve
      ); //стандартная функция добавления линии к области
      this.AddValues();
      this.SetCurveProperty();
    }
    catch
    {
      // catch the error
      dyn_errClass err = getLastException();
      throwError(err);
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Установка свойств линии
  	@details устанавливает свойства исходя сохраненных переменных, если тип линии
  		"события" то шкалу не рисуем, если нет привязаной линии и не стоит  автомасштаб,
  		выставляем сохраненный мин макс шкалы
  	@version 0.1
  	@date 27.05.21

    @note 25.10.2023 Кущенко А.А. - Добавлено отображение наименования области для типа линий "событие"

  */
  public void SetCurveProperty()
  {
    boardTrend.curveType(nameCurve, this.props["curveType"]);
    boardTrend.pointType(nameCurve, this.props["pointType"]);
    setValue(boardTrend, "curveFilled"				, nameCurve	, this.props["curveFilled"]);
    setValue(boardTrend, "refValue"				, nameCurve	, this.props["refValue"]);
    setValue(boardTrend, "curveColor"				, nameCurve	, this.props["color"]);
    setValue(boardTrend, "curveGridAuto"			, nameCurve	, TRUE);
    setValue(boardTrend, "curveGridVisible"			, nameCurve	, TRUE);
    setValue(boardTrend, "curveAutoscale", nameCurve, this.props["autoScale"]);
    setValue(boardTrend, "curveScaleVisibility"		, nameCurve	, scaleIsVisible);
    setValue(boardTrend, "curveValuesProperties"	, nameCurve	, this.props["propEvent"]);
    setValue(boardTrend, "scrollPercent", 20);

    if (dynlen(this.configTrend["areaNames"]) >= this.props["areaNum"] + 1)
      setValue(boardTrend, "areaLabel", this.props["areaNum"], this.configTrend["areaNames"][(this.props["areaNum"] + 1)]);
    else
      setValue(boardTrend, "areaLabel", this.props["areaNum"], "");

    if (this.props["curveType"] == 4)
    {
      setValue(boardTrend, "curveScaleVisibility"	, nameCurve, false);
      setValue(boardTrend, "curveFilled"			, nameCurve, 1); //filled to bottom
    }

    if (!this.props["autoScale"] && this.props["curveLeader"] == "")
    {
      setValue(boardTrend, "curveMinMax", nameCurve, this.props["minVal"], this.props["maxVal"]);
    }

    if (TREND_DRAW_BY_CALCULATION)
    {
      if (dpExists(nameCurve))
      {
        string comment = dpGetComment(nameCurve);
        setValue(boardTrend, "curveLegendName", nameCurve, comment);
      }
      else setValue(boardTrend, "curveLegendName", nameCurve, "Точки данных не существует!");
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Управление видимостью линии
  	@details Скрывает или показывает линию
  	@version 0.1
  	@date 27.05.21
  	@param visible указывает видимость

  */
  public void SetVisible(bool visible)
  {
    setValue(boardTrend, "curveVisible", nameCurve, visible);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Изменить цвет линии
  	@version 0.1
  	@date 27.05.21
  	@param newColor изменяет цвет линии на тренде

  */
  public void ChangeCurveColor(string newColor)
  {
    this.props["color"] = newColor;
    setValue(boardTrend, "curveColor", nameCurve, newColor);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Связывает линию с другой(ведущей)
  	@details Связывает линию с другой, убирает видимость шкалы
  	@version 0.1
  	@date 27.05.21

  */
  public void LinkWithAnotherCurve()
  {
    string curveLeader = this.props["curveLeader"];

    if (curveLeader != "")
    {
      if (dpExists(this.dpNavigation))
      {
        strreplace(curveLeader, TREND_MASK_DPE, this.dpNavigation);
      }

      setValue(boardTrend	, "linkCurves"			, curveLeader, nameCurve
               , "curveScaleVisibility"	, nameCurve, FALSE
              );
      scaleIsVisible = false;
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Возвращение свойства линии
  	@details Если propName пустой возвращает полный конфиг
  	@version 0.1
  	@date 2022-05-30
  	@return result свойство линии
  */
  public anytype GetProperty(string propName = "")
  {
    anytype result;

    if (propName == "")
    {
      result = this.props;
    }

    if (mappingHasKey(props, propName))
    {
      result = props[propName];
    }

    return result;
  }

  public void NotifyTimeIntervalChanged(time start, time span)
  {
    if (mappingHasKey(this.props, "sourceData") && this.props["sourceData"]["type"] == "function")
    {
      ConnectToFunction(this.props["sourceData"], start, span);
    }
  }

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
  /**
  	@brief Замена маски точек данных
  	@details
  	@version
  	@date 2022-07-25
  */
  private void SetNameCurve()
  {
    if (!mappingHasKey(this.props, "sourceData"))
    {
      this.nameCurve = this.props["dpe"];
    }
    else if (this.props["sourceData"]["type"] == "dpe")
    {
      this.nameCurve = this.props["sourceData"]["dpe"];
    }
    else if (this.props["sourceData"]["type"] == "function")
    {
      this.nameCurve = "Curve:" + this.props["sourceData"]["function"];
    }

    if (dpExists(this.dpNavigation))
    {
      strreplace(this.nameCurve, TREND_MASK_DPE, this.dpNavigation);
    }
  }

  private void AddValues()
  {
    if (!TREND_DRAW_BY_CALCULATION)
    {
      if (!mappingHasKey(this.props, "sourceData"))
      {
        ConnectToDpe(this.props["dpe"]);
      }
      else if (this.props["sourceData"]["type"] == "dpe")
      {
        ConnectToDpe(this.props["sourceData"]);
      }
    }
  }

  public void setAutoScale()
  {
     setValue(boardTrend, "curveAutoscale", nameCurve, this.props["autoScale"]);
  }
  /**
   * Добавляет значения на график с возможной агрегацией (сглаживанием) по расчёту.
   * При необходимости выполняет оптимизированный SQL-запрос (AVG + GROUP BY), если данных слишком много.
   */
  public void AddValuesByCalculation(bool isFirstCallback = false)
  {
    string dpe = GetDpeName();
    string panelName = myPanelName();
    int areaNum = this.props["areaNum"];

    // Получаем временные границы
    time timeStart, timeEnd;

    if (!GetTimeRange(panelName, isFirstCallback, timeStart, timeEnd))
      return;

    if (TREND_USE_NGA_DIRECT_READ)
      setNGADirectRead(true);

    // Подготовка SQL-запроса
    string sql = PrepareSqlQuery(dpe, panelName, timeStart, timeEnd);

    if (sql.isEmpty())
      return;

    // Выполнение запроса к БД
    dyn_dyn_anytype queryResult, queryResult1;
    int queryError = StartDpQuerySplit(sql, queryResult, panelName);

    if (queryError != 0)
    {
      DebugTN("dpQuery error for DPE: " + dpe);
      return;
    }

    // Обработка результатов запроса
    dyn_anytype values, timestamps, statuses;
    ProcessQueryResult(queryResult, dpe, timeStart, values, timestamps, statuses);

    if (TREND_USE_NGA_DIRECT_READ)
      setNGADirectRead(false);

    // Отправка данных на график
    if (mappingHasKey(g_trend_displayProperty[panelName], "timeEndByCalculation"))
      boardTrend.curveRemoveData(dpe, getCurrentTime());

    boardTrend.curveValues(dpe, values, timestamps, statuses);
  }

  /**
  * Определяет временной диапазон: либо из кэша, либо из видимого диапазона графика.
  * @return false, если временной диапазон недоступен и это не первый вызов.
  */
  private bool GetTimeRange(string panelName, bool isFirstCallback, time &startTime, time &endTime)
  {
    if (mappingHasKey(g_trend_displayProperty[panelName], "timeBegin"))
    {
      startTime = g_trend_displayProperty[panelName]["timeBegin"];
      int interval = (int)g_trend_displayProperty[panelName]["timeInterval"];
      endTime = startTime + interval;
      return true;
    }
    else
    {
      if (!isFirstCallback)
        return false;

      getValue(boardTrend, "visibleTimeRange", 0, startTime, endTime);
      return true;
    }
  }

  /**
  * Обрабатывает результат dpQuery: извлекает значения, времена, статусы.
  * Добавляет начальное значение, если необходимо.
  */
  private void ProcessQueryResult(dyn_dyn_anytype result, string dpe, time timeStart,
                                  dyn_anytype &values, dyn_anytype &timestamps, dyn_anytype &statuses)
  {
    // Убираем заголовок и транспонируем
    if (dynlen(result) > 1)
    {
      result.removeAt(0);
      dynDynTurn(result);
    }

    // Добавляем значение на начало интервала, если нужно
    if (dpExists(dpe) && dynlen(result) <= 1 || (time)result[3][1] > timeStart)
    {
      anytype firstVal;
      time firstTime;
      bit64 firstStatus;

      dpGetAsynch(timeStart, dpe, firstVal,
                             dpe + ":_original.._stime", firstTime,
                             dpe + ":_offline.._status64", firstStatus);

      result[5] = makeDynAnytype();
      result[2].prepend(firstVal);
      result[3].prepend(firstTime);
      result[4].prepend(firstStatus);
    }

    // Извлекаем колонки: значения, времена, статусы
    if (dynlen(result) > 1)
    {
      dynAppend(values, result[2]);
      dynAppend(timestamps, result[3]);
      dynAppend(statuses, result[4]);
    }
  }

  /**
  * Формирует SQL-запрос с возможной агрегацией (AVG + GROUP BY), если данных слишком много.
  */
  private string PrepareSqlQuery(string dpe, string panelName, time timeStart, time timeEnd)
  {
    string remote = dpSubStr(dpe, DPSUB_SYS);

    // Получаем размер графика
    int width, height;
    getValue(boardTrend, "size", width, height);

    // Определяем, нужно ли агрегировать (сглаживать)
    int err;
    bool shouldAverage = ShouldUseAverageAggregation(dpe, panelName, timeStart, timeEnd, width, remote, err);

    if(err != 0)
      return "";

    if (shouldAverage)
    {
      int stepSecs = (int)(timeEnd - timeStart) / width;
      string selectClause = "SELECT 'AVG(_original.._value)', '_original.._stime', '_offline.._status64'";
      string groupByClause = "GROUP BY SECS(" + stepSecs + ")";

      // Помечаем, что кривая сглажена
      if (!mappingHasKey(g_trend_displayProperty[panelName], "isTrendSmoothed"))
        g_trend_displayProperty[panelName]["isTrendSmoothed"] = makeMapping();
      g_trend_displayProperty[panelName]["isTrendSmoothed"][dpe] = this.props["areaNum"];

      return selectClause +
             " FROM '" + dpe + "' REMOTE '" + remote + "'" +
             " TIMERANGE(\"" + (string)timeStart + "\",\"" + (string)timeEnd + "\",1,0)" +
             " SORT BY 0 " + groupByClause;
    }

    if (!mappingHasKey(g_trend_displayProperty[panelName], "isTrendSmoothed"))
      g_trend_displayProperty[panelName]["isTrendSmoothed"] = makeMapping();

    if (mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], dpe))
      mappingRemove(g_trend_displayProperty[panelName]["isTrendSmoothed"], dpe);

    //Обычный запрос без агрегации
    return "SELECT '_original.._value', '_original.._stime', '_offline.._status64' FROM '" + dpe + "' REMOTE '" + remote + "' TIMERANGE(\"" + (string)timeStart + "\",\"" + (string)timeEnd + "\",1,1)";
  }

  /**
  * Проверяет, нужно ли использовать агрегацию (AVG + GROUP BY).
  * Условия: много данных, не булев тип (если включено), не кривая типа 4.
  */
  private bool ShouldUseAverageAggregation(string dpe, string panelName, time timeStart, time timeEnd, int width, string remote, int &err)
  {
    // Не агрегируем, если тип кривой 4 и не нужно усреднять булевы
    if (this.props["curveType"] == 4)
      return false;

    if(dpElementType(dpe) == DPEL_BOOL)
      if(!TREND_AVERAGE_BOOLEAN_VALUES)
        return false;

    // Проверяем количество данных
    string sqlCount = "SELECT 'COUNT(_original.._value)' FROM '" + dpe + "' REMOTE '" + remote + "'" +
                      " TIMERANGE(\"" + (string)timeStart + "\",\"" + (string)timeEnd + "\",1,0)";

    dyn_dyn_anytype resultCount, resultCount1;
    err = dpQuery(sqlCount, resultCount);

    if (dynlen(resultCount) <= 1 || err != 0)
      return false;

    int dataCount = resultCount[2][2];
    int threshold = width * TREND_OPTIMIZATION_ACTIVATION_RATIO;

    // Уже сглажены и в пределах диапазона? Пропускаем
    if (mappingHasKey(g_trend_displayProperty[panelName], "timeStartByCalculation") &&
        mappingHasKey(g_trend_displayProperty[panelName], "timeEndByCalculation"))
    {
      time calcStart = g_trend_displayProperty[panelName]["timeStartByCalculation"];
      time calcEnd = g_trend_displayProperty[panelName]["timeEndByCalculation"];
      if (timeStart > calcStart && timeEnd < calcEnd)
        return false;
    }

    return dataCount >= threshold;
  }

  private int StartDpQuerySplit(string sql, dyn_dyn_anytype &resultCount, string panelName)
  {
    int reqId = 0;
    int progress = 0;
    int err = 0, count;
    dyn_dyn_anytype tab;

    g_trend_displayProperty[panelName]["reqId"] = 0;

    while ((progress < 100) && !err)
    {
      err = dpQuerySplit(g_trend_displayProperty[panelName]["reqId"], progress, sql, tab);
      dynAppend(resultCount, tab);
      dynClear(tab);
    }
    g_trend_displayProperty[panelName]["reqId"] = 0;
    return err;
  }

  public string GetDpeName()
  {
    string dpe;

    if (!mappingHasKey(this.props, "sourceData"))
      dpe = this.props["dpe"];
    else if (this.props["sourceData"]["type"] == "dpe")
      dpe = this.props["sourceData"];

    if (dpExists(this.dpNavigation))
      strreplace(dpe, TREND_MASK_DPE, this.dpNavigation);

    return dpe;
  }

  private void ConnectToDpe(string dpe)
  {
    if (dpExists(this.dpNavigation))
    {
      strreplace(dpe, TREND_MASK_DPE, this.dpNavigation);
    }

    boardTrend.connectDirectly
    (
      this.nameCurve
      , dpe + ":_original.._value"
    );

  }

  private void ConnectToFunction(mapping params, time start, time span)
  {
    if (dpExists(this.dpNavigation))
    {
      string jsonParams = jsonEncode(params);
      strreplace(jsonParams, TREND_MASK_DPE, this.dpNavigation);
      params = jsonDecode(jsonParams);
    }

    shared_ptr<Trend_ScriptWrapper> functionWrapper = new Trend_ScriptWrapper(params);

    dyn_mixed vals = functionWrapper.GetValuesForInterval(start, span);
    boardTrend.curveValues
    (
      this.nameCurve
      , vals[1]
      , vals[2]
      , vals[3]
    );

    boardTrend.curveLegendName
    (
      this.nameCurve
      , this.nameCurve
    );

  }

};
