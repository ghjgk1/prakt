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
#uses "classes/Trend_board"
#uses "Trend_conf"
// Variables and Constants
//----------------------------------------------------------------------------------------

/**
*/
class Trend_redrawer
{

//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------
  /// Объект класса тренд борда
  private shared_ptr<Trend_board> TrendBoard;
  /// Имя панели
  private string panelName;
  /// шейп тренда
  private shape shpTrend;
  ///Задача на обновление данных тренда актуальных значений
  public bool bTaskRefreshTrendData;
//----------------------------------------------------------------------------------------
  /**
  	@brief Конструктор
  	@param shapesTrend шэйп тренда
  */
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
      if(bTaskRefreshTrendData)
        RefreshTrendByCalculation(true);
    }
  }
  //----------------------------------------------------------------------------------------
  /**
  	@brief Обновление данных тренда
  	@details
  	@version
  */
  synchronized public void RefreshTrendByCalculation(bool isTaskRefresh = false)
  {
    bTaskRefreshTrendData = g_trend_displayProperty[panelName]["timeBegin"] + (int)g_trend_displayProperty[panelName]["timeInterval"] >= getCurrentTime();

    vector< shared_ptr<Trend_curve> > curvesVector = this.TrendBoard.curvesVector;
    string areasSmooth;

    time timeStart = g_trend_displayProperty[panelName]["timeBegin"];
    time timeEnd = g_trend_displayProperty[panelName]["timeBegin"] + g_trend_displayProperty[panelName]["timeInterval"];

    for (int i = 0; i < curvesVector.count(); i++)
    {
      const anytype curve = curvesVector[i];

      if (!isTaskRefresh)
      {
        if (mappingHasKey(g_trend_displayProperty[panelName], "timeStartByCalculation") && !mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curve.GetDpeName()))
        {
          time timeStartByCalculation = g_trend_displayProperty[panelName]["timeStartByCalculation"];
          time timeEndByCalculation = g_trend_displayProperty[panelName]["timeEndByCalculation"];

          if (timeStart > timeStartByCalculation && timeEnd < timeEndByCalculation && mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curve.GetDpeName()))
            continue;
        }
      }

      curve.AddValuesByCalculation();

      if (mappingHasKey(g_trend_displayProperty[panelName], "isTrendSmoothed"))
        if (mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curve.GetDpeName()))
          areasSmooth += curve.GetProperty("areaNum");

    }

    // Обновляем временные метки
    g_trend_displayProperty[panelName]["timeStartByCalculation"] = timeStart;
    g_trend_displayProperty[panelName]["timeEndByCalculation"] = timeEnd;
    TrendBoard.setAreaPlotOverlayText(areasSmooth);

    TREND_CURVE_SCALED = false;
  }

};
