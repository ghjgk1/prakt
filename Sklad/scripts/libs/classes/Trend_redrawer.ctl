// License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
	@file Trend_redrawer.ctl
	@author Danil (copied to Sklad project without changes)
	@brief Перерисовка трендов по расчёту — периодическое обновление данных
*/

#uses "classes/Trend_board"
#uses "Trend_conf"

class Trend_redrawer
{
  private shared_ptr<Trend_board> TrendBoard;
  private string panelName;
  private shape shpTrend;
  public bool bTaskRefreshTrendData;

  public Trend_redrawer(shared_ptr<Trend_board> TrendBoard, string panelName, shape shpTrend)
  {
    this.TrendBoard = TrendBoard;
    this.panelName = panelName;
    this.shpTrend = shpTrend;

    if (g_trend_displayProperty[panelName]["timeBegin"] + (int)g_trend_displayProperty[panelName]["timeInterval"] >= getCurrentTime())
      bTaskRefreshTrendData = true;

    startThread("SetTaskRefreshTrendData");
  }

  ~Trend_redrawer()
  {
    this.TrendBoard = nullptr;
  }

  private void SetTaskRefreshTrendData()
  {
    while (true)
    {
      delay(TREND_TIME_UPDATE);
      if (bTaskRefreshTrendData)
        RefreshTrendByCalculation(true);
    }
  }

  synchronized public void RefreshTrendByCalculation(bool isTaskRefresh = false)
  {
    bTaskRefreshTrendData = g_trend_displayProperty[panelName]["timeBegin"] + (int)g_trend_displayProperty[panelName]["timeInterval"] >= getCurrentTime();

    vector< shared_ptr<Trend_curve> > curvesVector = this.TrendBoard.curvesVector;
    string areasSmooth;

    time timeStart = g_trend_displayProperty[panelName]["timeBegin"];
    time timeEnd   = g_trend_displayProperty[panelName]["timeBegin"] + g_trend_displayProperty[panelName]["timeInterval"];

    for (int i = 0; i < curvesVector.count(); i++)
    {
      const anytype curve = curvesVector[i];

      if (!isTaskRefresh)
      {
        if (mappingHasKey(g_trend_displayProperty[panelName], "timeStartByCalculation")
            && !mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curve.GetDpeName()))
        {
          time timeStartByCalculation = g_trend_displayProperty[panelName]["timeStartByCalculation"];
          time timeEndByCalculation   = g_trend_displayProperty[panelName]["timeEndByCalculation"];

          if (timeStart > timeStartByCalculation && timeEnd < timeEndByCalculation
              && mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curve.GetDpeName()))
            continue;
        }
      }

      curve.AddValuesByCalculation();

      if (mappingHasKey(g_trend_displayProperty[panelName], "isTrendSmoothed"))
        if (mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curve.GetDpeName()))
          areasSmooth += curve.GetProperty("areaNum");
    }

    g_trend_displayProperty[panelName]["timeStartByCalculation"] = timeStart;
    g_trend_displayProperty[panelName]["timeEndByCalculation"]   = timeEnd;
    TrendBoard.setAreaPlotOverlayText(areasSmooth);
    TREND_CURVE_SCALED = false;
  }
};
