// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file Trend_curve.ctl
  @author Danil Akhmatdinov (copied to Sklad project without changes)
  @brief Класс прорисовки кривой тренда и управления её свойствами
*/

#uses "Trend_conf"
#uses "Trend_main"
#uses "classes/Trend_ScriptWrapper"

class Trend_curve
{
  private mapping props;
  private string nameCurve;
  private shape boardTrend;
  private string dpNavigation;
  private bool scaleIsVisible = true;
  private mapping configTrend;

  public Trend_curve(shape board, mapping props, string dpNavigation = "", mapping configTrend)
  {
    this.boardTrend   = board;
    this.dpNavigation = dpNavigation;
    this.props        = props;
    this.configTrend  = configTrend;
    SetNameCurve();
  }

  public void RemoveInterval(time start, time end)
  {
    setValue(boardTrend, "curveRemoveInterval", nameCurve, start, end);
    setValue(boardTrend, "trendRefresh");
  }

  public void UpdateAreaIdxOnBoard(int newIdxArea)
  {
    this.props["areaNum"] = newIdxArea;
  }

  public void AddCurveInArea()
  {
    try
    {
      boardTrend.addCurve(this.props["areaNum"], this.nameCurve);
      this.AddValues();
      this.SetCurveProperty();
    }
    catch
    {
      dyn_errClass err = getLastException();
      throwError(err);
    }
  }

  public void SetCurveProperty()
  {
    boardTrend.curveType(nameCurve, this.props["curveType"]);
    boardTrend.pointType(nameCurve, this.props["pointType"]);
    setValue(boardTrend, "curveFilled",          nameCurve, this.props["curveFilled"]);
    setValue(boardTrend, "refValue",             nameCurve, this.props["refValue"]);
    setValue(boardTrend, "curveColor",           nameCurve, this.props["color"]);
    setValue(boardTrend, "curveGridAuto",        nameCurve, TRUE);
    setValue(boardTrend, "curveGridVisible",     nameCurve, TRUE);
    setValue(boardTrend, "curveAutoscale",       nameCurve, this.props["autoScale"]);
    setValue(boardTrend, "curveScaleVisibility", nameCurve, scaleIsVisible);
    setValue(boardTrend, "curveValuesProperties",nameCurve, this.props["propEvent"]);
    setValue(boardTrend, "scrollPercent", 20);

    if (dynlen(this.configTrend["areaNames"]) >= this.props["areaNum"] + 1)
      setValue(boardTrend, "areaLabel", this.props["areaNum"], this.configTrend["areaNames"][(this.props["areaNum"] + 1)]);
    else
      setValue(boardTrend, "areaLabel", this.props["areaNum"], "");

    if (this.props["curveType"] == 4)
    {
      setValue(boardTrend, "curveScaleVisibility", nameCurve, false);
      setValue(boardTrend, "curveFilled",          nameCurve, 1);
    }

    if (!this.props["autoScale"] && this.props["curveLeader"] == "")
      setValue(boardTrend, "curveMinMax", nameCurve, this.props["minVal"], this.props["maxVal"]);

    if (TREND_DRAW_BY_CALCULATION)
    {
      if (dpExists(nameCurve))
      {
        string comment = dpGetComment(nameCurve);
        setValue(boardTrend, "curveLegendName", nameCurve, comment);
      }
      else
        setValue(boardTrend, "curveLegendName", nameCurve, "Точки данных не существует!");
    }
  }

  public void SetVisible(bool visible)
  {
    setValue(boardTrend, "curveVisible", nameCurve, visible);
  }

  public void ChangeCurveColor(string newColor)
  {
    this.props["color"] = newColor;
    setValue(boardTrend, "curveColor", nameCurve, newColor);
  }

  public void LinkWithAnotherCurve()
  {
    string curveLeader = this.props["curveLeader"];
    if (curveLeader != "")
    {
      if (dpExists(this.dpNavigation))
        strreplace(curveLeader, TREND_MASK_DPE, this.dpNavigation);

      setValue(boardTrend, "linkCurves",          curveLeader, nameCurve,
               "curveScaleVisibility", nameCurve, FALSE);
      scaleIsVisible = false;
    }
  }

  public anytype GetProperty(string propName = "")
  {
    anytype result;
    if (propName == "") result = this.props;
    if (mappingHasKey(props, propName)) result = props[propName];
    return result;
  }

  public void NotifyTimeIntervalChanged(time start, time span)
  {
    if (mappingHasKey(this.props, "sourceData") && this.props["sourceData"]["type"] == "function")
      ConnectToFunction(this.props["sourceData"], start, span);
  }

  private void SetNameCurve()
  {
    if (!mappingHasKey(this.props, "sourceData"))
      this.nameCurve = this.props["dpe"];
    else if (this.props["sourceData"]["type"] == "dpe")
      this.nameCurve = this.props["sourceData"]["dpe"];
    else if (this.props["sourceData"]["type"] == "function")
      this.nameCurve = "Curve:" + this.props["sourceData"]["function"];

    if (dpExists(this.dpNavigation))
      strreplace(this.nameCurve, TREND_MASK_DPE, this.dpNavigation);

    // Добавляем системный префикс если его нет и DP существует без него
    if (!patternMatch("*:*", this.nameCurve) && !patternMatch("Curve:*", this.nameCurve))
    {
      string localSys = dpSubStr(dpNames("*")[1], DPSUB_SYS);
      if (dpExists(localSys + this.nameCurve))
        this.nameCurve = localSys + this.nameCurve;
    }
  }

  private void AddValues()
  {
    if (!TREND_DRAW_BY_CALCULATION)
    {
      if (!mappingHasKey(this.props, "sourceData"))
        ConnectToDpe(this.props["dpe"]);
      else if (this.props["sourceData"]["type"] == "dpe")
        ConnectToDpe(this.props["sourceData"]);
    }
  }

  public void setAutoScale()
  {
    setValue(boardTrend, "curveAutoscale", nameCurve, this.props["autoScale"]);
  }

  public void AddValuesByCalculation(bool isFirstCallback = false)
  {
    string dpe      = GetDpeName();
    string panelName = myPanelName();
    int areaNum     = this.props["areaNum"];

    time timeStart, timeEnd;
    if (!GetTimeRange(panelName, isFirstCallback, timeStart, timeEnd))
      return;

    if (TREND_USE_NGA_DIRECT_READ) {} // setNGADirectRead недоступен в Sklad, NGA не используется

    string sql = PrepareSqlQuery(dpe, panelName, timeStart, timeEnd);
    if (sql.isEmpty()) return;

    dyn_dyn_anytype queryResult;
    int queryError = StartDpQuerySplit(sql, queryResult, panelName);
    if (queryError != 0)
    {
      DebugTN("dpQuery error for DPE: " + dpe);
      return;
    }

    dyn_anytype values, timestamps, statuses;
    ProcessQueryResult(queryResult, dpe, timeStart, values, timestamps, statuses);

    if (TREND_USE_NGA_DIRECT_READ) {} // setNGADirectRead недоступен в Sklad, NGA не используется

    if (mappingHasKey(g_trend_displayProperty[panelName], "timeEndByCalculation"))
      boardTrend.curveRemoveData(dpe, getCurrentTime());

    boardTrend.curveValues(dpe, values, timestamps, statuses);
  }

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
      if (!isFirstCallback) return false;
      getValue(boardTrend, "visibleTimeRange", 0, startTime, endTime);
      return true;
    }
  }

  private void ProcessQueryResult(dyn_dyn_anytype result, string dpe, time timeStart,
                                  dyn_anytype &values, dyn_anytype &timestamps, dyn_anytype &statuses)
  {
    if (dynlen(result) > 1)
    {
      result.removeAt(0);
      dynDynTurn(result);
    }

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

    if (dynlen(result) > 1)
    {
      dynAppend(values,     result[2]);
      dynAppend(timestamps, result[3]);
      dynAppend(statuses,   result[4]);
    }
  }

  private string PrepareSqlQuery(string dpe, string panelName, time timeStart, time timeEnd)
  {
    string remote = dpSubStr(dpe, DPSUB_SYS);
    string remoteClause = GetRemoteClause(remote);
    int width, height;
    getValue(boardTrend, "size", width, height);

    int err;
    bool shouldAverage = ShouldUseAverageAggregation(dpe, panelName, timeStart, timeEnd, width, remote, err);
    if (err != 0) return "";

    if (shouldAverage)
    {
      int stepSecs = (int)(timeEnd - timeStart) / width;
      if (!mappingHasKey(g_trend_displayProperty[panelName], "isTrendSmoothed"))
        g_trend_displayProperty[panelName]["isTrendSmoothed"] = makeMapping();
      g_trend_displayProperty[panelName]["isTrendSmoothed"][dpe] = this.props["areaNum"];

      return "SELECT 'AVG(_original.._value)', '_original.._stime', '_offline.._status64'"
             + " FROM '" + dpe + "'" + remoteClause
             + " TIMERANGE(\"" + (string)timeStart + "\",\"" + (string)timeEnd + "\",1,0)"
             + " SORT BY 0 GROUP BY SECS(" + stepSecs + ")";
    }

    if (!mappingHasKey(g_trend_displayProperty[panelName], "isTrendSmoothed"))
      g_trend_displayProperty[panelName]["isTrendSmoothed"] = makeMapping();
    if (mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], dpe))
      mappingRemove(g_trend_displayProperty[panelName]["isTrendSmoothed"], dpe);

    return "SELECT '_original.._value', '_original.._stime', '_offline.._status64'"
           + " FROM '" + dpe + "'" + remoteClause
           + " TIMERANGE(\"" + (string)timeStart + "\",\"" + (string)timeEnd + "\",1,1)";
  }

  private bool ShouldUseAverageAggregation(string dpe, string panelName, time timeStart, time timeEnd,
                                           int width, string remote, int &err)
  {
    if (this.props["curveType"] == 4) return false;
    if (dpElementType(dpe) == DPEL_BOOL && !TREND_AVERAGE_BOOLEAN_VALUES) return false;

    string remoteClause = GetRemoteClause(remote);
    string sqlCount = "SELECT 'COUNT(_original.._value)' FROM '" + dpe + "'" + remoteClause
                      + " TIMERANGE(\"" + (string)timeStart + "\",\"" + (string)timeEnd + "\",1,0)";
    dyn_dyn_anytype resultCount;
    err = dpQuery(sqlCount, resultCount);

    if (dynlen(resultCount) <= 1 || err != 0) return false;

    int dataCount = resultCount[2][2];
    int threshold = width * TREND_OPTIMIZATION_ACTIVATION_RATIO;

    if (mappingHasKey(g_trend_displayProperty[panelName], "timeStartByCalculation") &&
        mappingHasKey(g_trend_displayProperty[panelName], "timeEndByCalculation"))
    {
      time calcStart = g_trend_displayProperty[panelName]["timeStartByCalculation"];
      time calcEnd   = g_trend_displayProperty[panelName]["timeEndByCalculation"];
      if (timeStart > calcStart && timeEnd < calcEnd) return false;
    }

    return dataCount >= threshold;
  }

  /**
   * Добавляет REMOTE только для действительно удаленной системы.
   * Для локальной системы clause должен быть пустой, иначе возможны ошибки DP_MSG_FILTER_REQUEST.
   */
  private string GetRemoteClause(string remote)
  {
    if (remote == "") return "";

    string localSys = dpSubStr(dpNames("*")[1], DPSUB_SYS);
    if (remote == localSys) return "";

    return " REMOTE '" + remote + "'";
  }

  private int StartDpQuerySplit(string sql, dyn_dyn_anytype &resultCount, string panelName)
  {
    int progress = 0;
    int err = 0;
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

    // Добавляем системный префикс если его нет
    if (!patternMatch("*:*", dpe))
    {
      string localSys = dpSubStr(dpNames("*")[1], DPSUB_SYS);
      if (dpExists(localSys + dpe))
        dpe = localSys + dpe;
    }

    return dpe;
  }

  private void ConnectToDpe(string dpe)
  {
    if (dpExists(this.dpNavigation))
      strreplace(dpe, TREND_MASK_DPE, this.dpNavigation);

    boardTrend.connectDirectly(this.nameCurve, dpe + ":_original.._value");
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
    boardTrend.curveValues(this.nameCurve, vals[1], vals[2], vals[3]);
    boardTrend.curveLegendName(this.nameCurve, this.nameCurve);
  }
};
