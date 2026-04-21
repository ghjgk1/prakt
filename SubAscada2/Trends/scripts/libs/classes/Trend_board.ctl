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
#uses "classes/Trend_curve"
//----------------------------------------------------------------------------------------
// Variables and Constants
//----------------------------------------------------------------------------------------
class Trend_board
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  ///вектор объектов кривых
  public vector< shared_ptr<Trend_curve> > curvesVector;
  ///точка для которой настроен тренд
  private string dpNavigation;
  ///шэйп тренда
  private shape shpTrend;
  /// наибольший номер зоны тренда (при инициализации равен 0)
  private int maxAreasId = 0;
  ///конфигурация тренда
  private mapping configTrend;
  /// Имя панели
  private string panelName;
//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------
  /**
  	@brief Конструктор
  	@param boardView объект таблицы
  	@param board имя панели на которой находится тренд
  */
  public Trend_board(shape shpTrend, mapping configTrend, string dpNavigation, string panelName)
  {
    this.dpNavigation = dpNavigation;
    this.shpTrend = shpTrend;
    this.configTrend = configTrend;
    this.panelName = panelName;

    if (mappingHasKey(this.configTrend, "maxTimeSpan"))
    {
      setValue(shpTrend, "areaMaximumTimeSpan", 0, this.configTrend["maxTimeSpan"]);
    }

    shpTrend.acceptDrops(TRUE);
    ReadConfigsBoard();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Добавление нового тренда с цнс дерева или списка точек данных
  	@details Точка данных может быть с маской TREND_MASK_DPE, но не обязательно
  	@param dpe точка данных (может быть с маской {dpName})
  	@param area область в которую добавляется кривая
  	@version
  	@date 2022-06-03
  	@return
    @note 25.10.2023 Кущенко А.А. - для объекта Trend_curve добавлена передача конфигурации тренда
  */
  public void AddNewCurveNonConfig(string dpe, int area)
  {
    string dpeWithMask = dpe;
    strreplace(dpe, TREND_MASK_DPE, this.dpNavigation);
    int dpAtrType = dpAttributeType(dpe + ":_original.._value");

    if (dynContains(TREND_ATTRTYPE_FORTREND, dpAtrType) > 0)
    {
      mapping propCurve = trend_defaultProp;
      propCurve["color"] = TRCK_getRandomColorCurve();
      propCurve["areaNum"] = area;
      propCurve["dpe"] = dpeWithMask;
      shared_ptr <Trend_curve> curve = new Trend_curve(this.shpTrend, propCurve, this.dpNavigation, this.configTrend);
      AddCurveInTrend(curve);
      if(TREND_DRAW_BY_CALCULATION)
        curve.AddValuesByCalculation();
      }

    TREND_CURVE_SCALED = false;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Получение конфигурации тренда для редактирования
  	@details Возвращает маппинг
  	@version 0.1
  	@date 2022-06-08
  	@return configTrend конфигурация трендов
  */
  public mapping GetTrendConfig()
  {
    dyn_int areaSizes;
    getValue(shpTrend, "areaSizes", areaSizes);
    configTrend["areaSizes"] = areaSizes;
    dynClear(configTrend["curves"]);

    for (int i = 0; i < curvesVector.count(); i++)
    {
      const anytype curve = curvesVector[i];
      mapping configCurve = curve.GetProperty();
      dynAppend(configTrend["curves"], configCurve);
    }

    return configTrend;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Установка новых свойств тренда
  	@details
  	@param conf конфиг json
  	@version
  	@date 2022-06-08
  */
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
      // catch the error
      dyn_errClass err = getLastException();
      throwError(err);
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Удаление области
  	@details При удалении области меняются индексы вышестоящих областей
  	@version 0.1
  	@date 27.05.21
  	@param idx номер области
  */
  public int RemoveArea(int idx)
  {
    this.maxAreasId--;
    this.RemoveCurvesInArea(idx);
    //перерисовка шкалы времени
    this.RedrawTimeScale();
  }



//----------------------------------------------------------------------------------------
  /**
  	@brief Добаление линии в область
  	@details Если есть линия на области, а сама область еще не создана
  	(например при инициализации тренда), вызывается метод создающий область
  	@version 0.1
  	@date 27.05.21
  	@param curve ссылка на объект линии

  */
  public string AddCurveInTrend(shared_ptr<Trend_curve> curve)
  {
    try
    {
      // линия находится на области которая не создана, надо создать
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
      // catch the error
      dyn_errClass err = getLastException();
      throwError(err);
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Добаление области
  	@details Здесь создаются области при начальной прорисовке тренда, если требуется
  	создать область больше чем сейчас есть, то создаются все недостающие области до
  	номера AreaNumMax
  	@version 0.1
  	@date 27.05.21
  	@param AreaNumMax номер области

  */
  public void AddNeededAreas(int areaNum)
  {
    for (int i = 0; i <= areaNum; i++)
    {
      if (this.maxAreasId >= i)
        continue;
      else
      {
        // this.maxAreasId = i;
        setValue(shpTrend, "addTrendArea");
        setValue(shpTrend, "areaClosable", i, FALSE);
        this.RedrawTimeScale();
        setMaxRulerCountToNull();
      }
    }
  }

  /**
  	@brief Добаление пустого имени области к конфигу
  	@details Добавляет пустое имя к конфигу. Требуется при создании новой области
  	@date 25.10.2023
  	@autor Кущенко А.А.

  */
  public void AddAreaNames()
  {
    dynAppend(configTrend["areaNames"], "");
  }


  public void NotifyTimeIntervalChanged(time start, time span)
  {
    for (int i = 0; i < curvesVector.count(); i++)
    {
      curvesVector[i].NotifyTimeIntervalChanged(start, span);
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Удалить все линии на области
  	@version 0.1
  	@date 27.05.21
  	@param numArea номер области

  */
  private int RemoveCurvesInArea(int numAreaDeleted)
  {
    for (int i = (curvesVector.count() - 1); i >= 0 ; i--)
    {
      const anytype curve = curvesVector[i];
      int numAreaInCurve = curve.GetProperty("areaNum");

      if (numAreaDeleted == numAreaInCurve)
      {
        curvesVector.removeAt(i);
      }
      else if (numAreaInCurve > numAreaDeleted)
      {
        curve.UpdateAreaIdxOnBoard(numAreaInCurve - 1);
      }
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Удалить линию по имени
  	@details При удалении надо отвязать линии которые были с ним связаны
  	@version 0.1
  	@date 27.05.21
  	@param name имя линии
  	@param area номер области
  */
  public int RemoveCurveAtName(string name, int area)
  {
    for (int i = 0; i <= maxAreasId; ++i)
    {
      //удаляем привязки на эту линиию
      if (curvesVector[i].leadingCurve == name)
        curvesVector[i].leadingCurve = "";

      //удаляем саму линию
      if (curvesVector[i].name == name)
      {
        curvesVector.removeAt(i);
        i--;
      }
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Возвращение свойств конфигурации тренда
  	@details Если propName не указан, возвращается все свойства
  	@param propName имя свойства
  	@version
  	@date 2022-06-16
  */
  public anytype GetProperty(string propName = "")
  {
    anytype result;

    if (propName == "")
    {
      result = this.props;
    }

    if (mappingHasKey(this.configTrend, propName))
    {
      result = this.configTrend[propName];
    }

    return result;
  }

  public void RedrawTimeScaleForSizes(dyn_int sizes)
  {
    bool flag = false;

    for (int i = dynlen(sizes); i >= 1; i--)
    {
      if (sizes[i] == 0 || flag)
      {
        shpTrend.timeScaleVisibility(i - 1, false, SCALE_BOTTOM); // убираем шкалу
        shpTrend.linkAreas(maxAreasId, i - 1);
      }
      else
      {
        shpTrend.timeScaleVisibility(i - 1, true, SCALE_BOTTOM); // шкала времени внизу
        shpTrend.timeFormat(i - 1, false, "%X", "%x");
        flag = true;
      }
    }
  }

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------
  /**
  	@brief Считать сохраненные конфиги, создать области и линии
  	@details
  	@version
  	@date 2022-05-30
    @note 25.10.2023 Кущенко А.А. - для объекта Trend_curve добавлена передача конфигурации тренда
  */
  private void ReadConfigsBoard()
  {
    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      const mapping propCurve = this.configTrend["curves"][i];
      shared_ptr<Trend_curve> curve = new Trend_curve(this.shpTrend, propCurve, this.dpNavigation, this.configTrend);
      AddCurveInTrend(curve);
    }

//     привзяка линий к лидирующей, следует осуществлять только после построения всех кривых
    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      const mapping propCurve = this.configTrend["curves"][i];
      shared_ptr<Trend_curve> curve = new Trend_curve(this.shpTrend, propCurve, this.dpNavigation, this.configTrend);
      curve.LinkWithAnotherCurve();
    }

    setValue(shpTrend, "areaSizes", configTrend["areaSizes"]);

    if(TREND_DRAW_BY_CALCULATION)
    {
        if (mappingHasKey(g_trend_displayProperty[panelName], "timeBegin"))
        {
            setValue(shpTrend, "timeBegin", g_trend_displayProperty[panelName]["timeBegin"]
            , "timeInterval", g_trend_displayProperty[panelName]["timeInterval"]
          );
        }

        string areasSmooth;
        string areasNum;
        for (int i = 0; i < curvesVector.count(); i++)
        {
          int areaNum = curvesVector[i].GetProperty("areaNum");
          curvesVector[i].AddValuesByCalculation(true);
          if(mappingHasKey(g_trend_displayProperty[panelName],"isTrendSmoothed"))
            if(mappingHasKey(g_trend_displayProperty[panelName]["isTrendSmoothed"], curvesVector[i].GetDpeName()))
              areasSmooth += areaNum;
          if(!patternMatch("*" + areaNum + "*", areasNum))
          {
              curvesVector[i].setAutoScale();
              areasNum += areaNum;
          }
        }

        setAreaPlotOverlayText(areasSmooth);
    }

//     установка максимального числа реперных линий
    setMaxRulerCount();

    TREND_CURVE_SCALED = false;
  }

  public void setAreaPlotOverlayText(string areasSmooth)
  {
      for(int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
      {
        const mapping propCurve = this.configTrend["curves"][i];
        if(!patternMatch("*" + propCurve["areaNum"] + "*", areasSmooth))
          shpTrend.areaPlotOverlayText(propCurve["areaNum"], "<html><table ><tr style='font-size:12px; color:rgb(161, 164, 166)'><td height='10%'></td></tr></table></html>");
        else
          shpTrend.areaPlotOverlayText(propCurve["areaNum"], "<html><table ><tr style='font-size:12px; color:rgb(161, 164, 166)'><td height='10%'>AVG</td></tr></table></html>");
      }
  }

  //----------------------------------------------------------------------------------------
  /**
  	@brief установка максимального числа реперных линий
  	@details
  	@version
  	@date 02.06.23

  */
  private int setMaxRulerCount()
  {
    int num;

    if (mappingHasKey(this.configTrend, "multiRulerMode") && mappingHasKey(this.configTrend, "maxRulers"))
    {
      getValue(shpTrend, "numTrendAreas", num);

      if (this.configTrend["multiRulerMode"] == true)
      {
        for (int i = 0; i < num; i++)
        {
          shpTrend.maxRulerCount(i, this.configTrend["maxRulers"]);
        }
      }
      else
      {
        for (int i = 0; i < num; i++)
        {
          shpTrend.maxRulerCount(i, 1);
        }
      }

    }
  }
  //----------------------------------------------------------------------------------------
  /**
  	@brief установка максимального числа реперных линий равному 0
  	@details
  	@version
  	@date 02.06.23

  */
  private int setMaxRulerCountToNull()
  {
    int num;
    getValue(shpTrend, "numTrendAreas", num);

    for (int i = 0; i < num; i++)
    {
      shpTrend.maxRulerCount(i, 0);
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Перерисовка шкалы времени
  	@details При добавлении новой области, шкала должна быть у нее, а у остальных
  	отсутствовать т.е. удаляем у всех кроме нижней
  	@version 0.1
  	@date 27.05.21

  */
  private int RedrawTimeScale()
  {
    int numTrendAreas;
    getValue(shpTrend, "numTrendAreas", numTrendAreas);
    this.maxAreasId = numTrendAreas - 1;

    for (int i = 0; i <= this.maxAreasId; i++)
    {
      if (i == maxAreasId) // если номер области последний
      {
        shpTrend.timeScaleVisibility(i, true, SCALE_BOTTOM);// шкала времени внизу
        shpTrend.timeFormat(i, false, "%X", "%x");
      }
      else
      {
        shpTrend.timeScaleVisibility(i, false, SCALE_BOTTOM);// убираем шкалу
        shpTrend.linkAreas(maxAreasId, i);
      }
    }
  }
};
