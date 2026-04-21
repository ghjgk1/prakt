// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file Trend_board.ctl
  @author Danil Akhmatdinov (copied to Sklad project without changes)
  @brief Класс управления областями и кривыми тренда
*/

#uses "Trend_conf"
#uses "classes/Trend_curve"

class Trend_board
{
  public vector< shared_ptr<Trend_curve> > curvesVector;
  private string dpNavigation;
  private shape shpTrend;
  private int maxAreasId = 0;
  private mapping configTrend;
  private string panelName;

  public Trend_board(shape shpTrend, mapping configTrend, string dpNavigation, string panelName)
  {
    this.dpNavigation = dpNavigation;
    this.shpTrend = shpTrend;
    this.configTrend = configTrend;
    this.panelName = panelName;

    if (mappingHasKey(this.configTrend, "maxTimeSpan"))
      setValue(shpTrend, "areaMaximumTimeSpan", 0, this.configTrend["maxTimeSpan"]);

    shpTrend.acceptDrops(TRUE);
    ReadConfigsBoard();
  }

  public void AddNewCurveNonConfig(string dpe, int area)
  {
    string dpeWithMask = dpe;
    strreplace(dpe, TREND_MASK_DPE, this.dpNavigation);
    int dpAtrType = dpAttributeType(dpe + ":_original.._value");

    if (dynContains(TREND_ATTRTYPE_FORTREND, dpAtrType) > 0)
    {
      mapping propCurve = trend_defaultProp;
      propCurve["color"]   = TRCK_getRandomColorCurve();
      propCurve["areaNum"] = area;
      propCurve["dpe"]     = dpeWithMask;
      shared_ptr<Trend_curve> curve = new Trend_curve(this.shpTrend, propCurve, this.dpNavigation, this.configTrend);
      AddCurveInTrend(curve);
      if (TREND_DRAW_BY_CALCULATION)
        curve.AddValuesByCalculation();
    }

    TREND_CURVE_SCALED = false;
  }

  public mapping GetTrendConfig()
  {
    dyn_int areaSizes;
    getValue(shpTrend, "areaSizes", areaSizes);
    configTrend["areaSizes"] = areaSizes;
    dynClear(configTrend["curves"]);

    for (int i = 0; i < curvesVector.count(); i++)
    {
      const anytype curve = curvesVector[i];
      dynAppend(configTrend["curves"], curve.GetProperty());
    }

    return configTrend;
  }

  public void Reconfig(string conf)
  {
    try
    {
      this.configTrend = jsonDecode(conf);
      curvesVector.clear();
      int numTrendAreas;
      getValue(shpTrend, "numTrendAreas", numTrendAreas);

      for (int i = (numTrendAreas - 1); i >= 0; i--)
      {
        setValue(shpTrend, "removeTrendArea", i);
        delay(0, 50);
      }

      maxAreasId = 0;
      setValue(shpTrend, "addTrendArea");
      ReadConfigsBoard();
    }
    catch
    {
      dyn_errClass err = getLastException();
      throwError(err);
    }
  }

  public int RemoveArea(int idx)
  {
    this.maxAreasId--;
    this.RemoveCurvesInArea(idx);
    this.RedrawTimeScale();
  }

  public string AddCurveInTrend(shared_ptr<Trend_curve> curve)
  {
    try
    {
      AddNeededAreas(curve.GetProperty("areaNum"));
      curve.AddCurveInArea();
      curvesVector.append(curve);

      dyn_string a_names;
      getValue(shpTrend, "curveNames", curve.GetProperty("areaNum"), a_names);

      if (dynlen(a_names) <= 1)
        setMaxRulerCount();
    }
    catch
    {
      dyn_errClass err = getLastException();
      throwError(err);
    }
  }

  public void AddNeededAreas(int areaNum)
  {
    for (int i = 0; i <= areaNum; i++)
    {
      if (this.maxAreasId >= i)
        continue;
      else
      {
        setValue(shpTrend, "addTrendArea");
        setValue(shpTrend, "areaClosable", i, FALSE);
        this.RedrawTimeScale();
        setMaxRulerCountToNull();
      }
    }
  }

  public void AddAreaNames()
  {
    dynAppend(configTrend["areaNames"], "");
  }

  public void NotifyTimeIntervalChanged(time start, time span)
  {
    for (int i = 0; i < curvesVector.count(); i++)
      curvesVector[i].NotifyTimeIntervalChanged(start, span);
  }

  private int RemoveCurvesInArea(int numAreaDeleted)
  {
    for (int i = (curvesVector.count() - 1); i >= 0; i--)
    {
      const anytype curve = curvesVector[i];
      int numAreaInCurve = curve.GetProperty("areaNum");

      if (numAreaDeleted == numAreaInCurve)
        curvesVector.removeAt(i);
      else if (numAreaInCurve > numAreaDeleted)
        curve.UpdateAreaIdxOnBoard(numAreaInCurve - 1);
    }
  }

  public int RemoveCurveAtName(string name, int area)
  {
    for (int i = 0; i <= maxAreasId; ++i)
    {
      if (curvesVector[i].leadingCurve == name)
        curvesVector[i].leadingCurve = "";

      if (curvesVector[i].name == name)
      {
        curvesVector.removeAt(i);
        i--;
      }
    }
  }

  public anytype GetProperty(string propName = "")
  {
    anytype result;
    if (propName == "")        result = this.props;
    if (mappingHasKey(this.configTrend, propName)) result = this.configTrend[propName];
    return result;
  }

  public void RedrawTimeScaleForSizes(dyn_int sizes)
  {
    bool flag = false;

    for (int i = dynlen(sizes); i >= 1; i--)
    {
      if (sizes[i] == 0 || flag)
      {
        shpTrend.timeScaleVisibility(i - 1, false, SCALE_BOTTOM);
        shpTrend.linkAreas(maxAreasId, i - 1);
      }
      else
      {
        shpTrend.timeScaleVisibility(i - 1, true, SCALE_BOTTOM);
        shpTrend.timeFormat(i - 1, false, "%X", "%x");
        flag = true;
      }
    }
  }

  private void ReadConfigsBoard()
  {
    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      const mapping propCurve = this.configTrend["curves"][i];
      shared_ptr<Trend_curve> curve = new Trend_curve(this.shpTrend, propCurve, this.dpNavigation, this.configTrend);
      AddCurveInTrend(curve);
    }

    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      const mapping propCurve = this.configTrend["curves"][i];
      shared_ptr<Trend_curve> curve = new Trend_curve(this.shpTrend, propCurve, this.dpNavigation, this.configTrend);
      curve.LinkWithAnotherCurve();
    }

    setValue(shpTrend, "areaSizes", configTrend["areaSizes"]);

    if (TREND_DRAW_BY_CALCULATION)
    {
      if (mappingHasKey(g_trend_displayProperty[panelName], "timeBegin"))
      {
        setValue(shpTrend, "timeBegin", g_trend_displayProperty[panelName]["timeBegin"]
                 , "timeInterval", g_trend_displayProperty[panelName]["timeInterval"]);
      }

      string areasSmooth;
      string areasNum;

      for (int i = 0; i < curvesVector.count(); i++)
      {
        int areaNum = curvesVector[i].GetProperty("areaNum");
        curvesVector[i].AddValuesByCalculation(true);

        if (mappingHasKey(g_trend_displayProperty[panelName], "isTrendSmoothed"))
          if (mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curvesVector[i].GetDpeName()))
            areasSmooth += areaNum;

        if (!patternMatch("*" + areaNum + "*", areasNum))
        {
          curvesVector[i].setAutoScale();
          areasNum += areaNum;
        }
      }

      setAreaPlotOverlayText(areasSmooth);
    }

    setMaxRulerCount();
    TREND_CURVE_SCALED = false;
  }

  public void setAreaPlotOverlayText(string areasSmooth)
  {
    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      const mapping propCurve = this.configTrend["curves"][i];
      if (!patternMatch("*" + propCurve["areaNum"] + "*", areasSmooth))
        shpTrend.areaPlotOverlayText(propCurve["areaNum"], "<html><table><tr style='font-size:12px;color:rgb(161,164,166)'><td height='10%'></td></tr></table></html>");
      else
        shpTrend.areaPlotOverlayText(propCurve["areaNum"], "<html><table><tr style='font-size:12px;color:rgb(161,164,166)'><td height='10%'>AVG</td></tr></table></html>");
    }
  }

  private int setMaxRulerCount()
  {
    int num;
    if (mappingHasKey(this.configTrend, "multiRulerMode") && mappingHasKey(this.configTrend, "maxRulers"))
    {
      getValue(shpTrend, "numTrendAreas", num);
      if (this.configTrend["multiRulerMode"] == true)
        for (int i = 0; i < num; i++) shpTrend.maxRulerCount(i, this.configTrend["maxRulers"]);
      else
        for (int i = 0; i < num; i++) shpTrend.maxRulerCount(i, 1);
    }
  }

  private int setMaxRulerCountToNull()
  {
    int num;
    getValue(shpTrend, "numTrendAreas", num);
    for (int i = 0; i < num; i++) shpTrend.maxRulerCount(i, 0);
  }

  private int RedrawTimeScale()
  {
    int numTrendAreas;
    getValue(shpTrend, "numTrendAreas", numTrendAreas);
    this.maxAreasId = numTrendAreas - 1;

    for (int i = 0; i <= this.maxAreasId; i++)
    {
      if (i == maxAreasId)
      {
        shpTrend.timeScaleVisibility(i, true, SCALE_BOTTOM);
        shpTrend.timeFormat(i, false, "%X", "%x");
      }
      else
      {
        shpTrend.timeScaleVisibility(i, false, SCALE_BOTTOM);
        shpTrend.linkAreas(maxAreasId, i);
      }
    }
  }
};
