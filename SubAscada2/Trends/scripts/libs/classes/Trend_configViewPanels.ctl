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
#uses "Trend_conf"
#uses "classes/Trend_configView"
// Variables and Constants
//----------------------------------------------------------------------------------------

/**
*/
class Trend_configViewPanels
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  /// Cсылка на объект вьюшки конфига (общий конфиг)
  private shared_ptr<Trend_configView> configView;
  /// Шэйпы панели
  private mapping shapes;
  /// Текущая конфигурация тренда
  private mapping configTrend;
  /// Сохраненная конфигурация тренда
  private mapping configTrendSaved;
  /// Цнс айди точки данных выбранной для отображения тренда
  private mapping selectedId;
  /// Указывает что выбрана конфигуция тренда на дереве кривых
  private bool isSelectedCurve;
  /// Типы данных кривых
  private mapping curveTypesName =  makeMapping(
                                      TREND_CURVE_TYPE_POINTS,	"Точки"
                                      , TREND_CURVE_TYPE_STEPS,	"Ступени"
                                      , TREND_CURVE_TYPE_LINEAR,	"Линейный"
                                      , TREND_CURVE_TYPE_EVENT,	"События"
                                    );
  /// Заливка графика тренда
  private mapping curveFilledName =  makeMapping(
                                       TREND_CURVE_FILLED_NONE,	"Нет"
                                       , TREND_CURVE_FILLED_AXIS,	"Снизу"
                                       , TREND_CURVE_FILLED_REFVALUE,	"Опорное значение"
                                     );
//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
  /**
  	@brief Конструктор
  	@param configView ссылка на объект вьюшки конфига (общий конфиг)
  	@param shapes шэйпы панели
  */
  public Trend_configViewPanels(shared_ptr<Trend_configView> configView, mapping shapes)
  {
    this.configView = configView;
    this.shapes = shapes;
    this.configTrend = configView.GetConfigTrend();
    this.configTrendSaved = this.configTrend;
    FillCurvesTree();
    setValue(shapes["txtFld_Name"], "text", this.configTrend["boardName"]);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Отображение свойств кривой или зоны по выбору в дереве данных
  	@details Либо выбор кривой, либо зоны
  	@version
  	@date 2022-07-22
  */
  public void DisplayIdProperty()
  {
    this.selectedId = GetSelectedId();
    ChangeVisibleShapes();

    if (isSelectedCurve)
    {
      DisplayCurveProperty();
    }
    else
    {
      DisplayAreaProperty();
    }

  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Сохранение настроек для зоны или кривой
  	@details
  	@version
  	@date 2022-07-22
  */
  public void SetNewConfigForId()
  {
    if (this.selectedId == "") return;

    if (isSelectedCurve)
    {
      SetCurveProperty();
    }
    else
    {
      SetAreaProperty();
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Сохранение настроек во вьюшку
  	@details
  	@version
  	@date 2022-07-22
  */
  public void SetNewConfigInView()
  {
    SetNewNameTrend();
    SetNewConfigForId();
    configView.SetConfigTrend(this.configTrend);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Объеденить\разъеденить все линии в области
  	@details
  	@param merge объединять кривые true/false
  	@version
  	@date 2022-07-20
  */
  public void ChangeCurvesBindingInArea(bool merge)
  {
    int areaNum = selectedId["areaNum"];
    string curveLeader = "";

    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      if (merge)
      {
        if (this.configTrend["curves"][i]["areaNum"] == areaNum
            && curveLeader == "")
        {
          curveLeader = this.configTrend["curves"][i]["dpe"];
          this.configTrend["curves"][i]["curveLeader"] = "";
        }
        else if (this.configTrend["curves"][i]["areaNum"] == areaNum)
        {
          this.configTrend["curves"][i]["curveLeader"] = curveLeader;
        }
      }
      else
      {
        if (this.configTrend["curves"][i]["areaNum"] == areaNum)
        {
          this.configTrend["curves"][i]["curveLeader"] = "";
        }
      }

    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Установка нового имени тренда
  	@details
  	@param newName имя тренда
  	@version
  	@date 2022-07-25
  */
  public void SetNewNameTrend()
  {
    string newName;
    getValue(shapes["txtFld_Name"], "text", newName);

    if (this.configTrend["boardName"] != newName)
      this.configView.SetFlagChangedName();

    this.configTrend["boardName"] = newName;
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Вкл/откл редактирования кривой типа события
  	@details
  	@param enabled включить редактирование true/false
  	@version
  	@date 2022-07-25
  */
  public void ChangeEnablesCurveProp(bool enabled)
  {
    setMultiValue(
      shapes["btn_addEventProp"]		, "enabled"		, enabled
      , shapes["btn_delEventProp"]		, "enabled"		, enabled
      , shapes["tbl_eventProp"]		, "enabled"		, enabled
      , shapes["cbox_curveFilled"]		, "enabled"		, !enabled
    );

    if (enabled)
      setValue(shapes["cbox_curveFilled"]		, "selectedPos"		, TREND_CURVE_FILLED_AXIS + 1);

  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Удаление области
  	@details
  	@param areaNum номер области с нуля
  	@version
  	@date 2022-07-25

    @note 25.10.2023 Кущенко А.А. - Добавлено удаление имени для удаленной области из конфигурации тренда
  */
  public void DeleteArea(int areaNum)
  {
    for (int i = dynlen(this.configTrend["curves"]); i >= 1; i--)
    {
      if (this.configTrend["curves"][i]["areaNum"] == areaNum)
      {
        dynRemove(this.configTrend["curves"], i);
      }
      else if (this.configTrend["curves"][i]["areaNum"] > areaNum)
      {
        this.configTrend["curves"][i]["areaNum"] = this.configTrend["curves"][i]["areaNum"] - 1;
      }
    }

    dynRemove(this.configTrend["areaSizes"], areaNum + 1);
    dynRemove(this.configTrend["areaNames"], areaNum + 1); //добавлено
    configView.SetConfigTrend(this.configTrend);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Удаление кривой
  	@details
  	@param posInArray номер кривой в массиве
  	@version
  	@date 2022-07-25
  */
  public void DeleteCurve(int posInArray)
  {
    dynRemove(this.configTrend["curves"], posInArray);
    configView.SetConfigTrend(this.configTrend);
    FillCurvesTree();
  }

//----------------------------------------------------------------------------------------
//@protected members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
  /**
  	@brief Сохранение настроек для области
  	@details
  	@version
  	@date 2022-07-22

    @note 25.10.2023 Кущенко А.А. - Добавлено сохранение имени области для конфигурации тренда
  */
  private void SetAreaProperty()
  {
    int posInArrayPropSize = selectedId["areaNum"] + 1;
    getValue(shapes["txtFld_areaSize"]
             , "text"
             , this.configTrend["areaSizes"][posInArrayPropSize]
            );

    getValue(shapes["txtFld_areaName"]
             , "text"
             , this.configTrend["areaNames"][posInArrayPropSize]
            );
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Сохранение настроек для кривой
  	@details
  	@version
  	@date 2022-07-22
  */
  private void SetCurveProperty()
  {
    int arrayPos = this.selectedId["arrayPos"];
    mappingRemove(this.configTrend["curves"][arrayPos], "minVal");
    mappingRemove(this.configTrend["curves"][arrayPos], "maxVal");
    mappingRemove(this.configTrend["curves"][arrayPos], "refValue");
    getMultiValue(
      shapes["rect_curveColor"]
      , "backCol"
      , this.configTrend["curves"][arrayPos]["color"]
      , shapes["chbox_autoscale"]
      , "state"
      , 0
      , this.configTrend["curves"][arrayPos]["autoScale"]
      , shapes["txtfld_minScale"]
      , "text"
      , this.configTrend["curves"][arrayPos]["minVal"]
      , shapes["txtfld_maxScale"]
      , "text"
      , this.configTrend["curves"][arrayPos]["maxVal"]
      , shapes["cbox_linkedCurve"]
      , "selectedText"
      , this.configTrend["curves"][arrayPos]["curveLeader"]
      , shapes["txtfld_refValue"]
      , "text"
      , this.configTrend["curves"][arrayPos]["refValue"]
    );

    //Свойства события
    this.configTrend["curves"][arrayPos]["propEvent"] = makeMapping();
    int lines;
    getValue(shapes["tbl_eventProp"], "lineCount", lines);

    for (int i = 0; i < lines; i++)
    {
      string text, value, color;
      getValue(shapes["tbl_eventProp"]
               , "cellValueRC", i, "text", text
               , "cellValueRC", i, "value", value
               , "cellBackColRC", i, "color", color
              );
      this.configTrend["curves"][arrayPos]["propEvent"][value] = makeMapping(
            "fillColor"	, color
            , "color"	, color
            , "text"		, text
          );
    }

    //Тип линии
    string text_curveType;
    getValue(shapes["cbox_curveType"], "text", text_curveType);

    for (int i = 1; i <= mappinglen(curveTypesName); i++)
    {
      const anytype value = mappingGetKey(curveTypesName, i);
      const anytype text = curveTypesName[value];

      if (text_curveType == text)
      {
        this.configTrend["curves"][arrayPos]["curveType"] = value;
      }
    }

    //Тип заливки
    string text_curveFilled;
    getValue(shapes["cbox_curveFilled"], "text", text_curveFilled);

    for (int i = 1; i <= mappinglen(curveFilledName); i++)
    {
      const anytype value = mappingGetKey(curveFilledName, i);
      const anytype text = curveFilledName[value];

      if (text_curveFilled == text)
      {
        this.configTrend["curves"][arrayPos]["curveFilled"] = value;
      }
    }

    int position_pointType;
    getValue(shapes["cbox_pointType"], "selectedPos", position_pointType);
    this.configTrend["curves"][arrayPos]["pointType"] = position_pointType - 1;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Заполнение дереве кривых
  	@details
  	@version
  	@date 2022-07-25
  */
  private void FillCurvesTree()
  {
    int columnsNum;
    shape tree_curves = shapes["tree_curves"];
    getValue(tree_curves, "columns", columnsNum);

    if (columnsNum <= 0)
      tree_curves.addColumn("Список");

    tree_curves.clear();
    tree_curves.headerHidden(true);

    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      const mapping curve = this.configTrend["curves"][i];

      if (!tree_curves.itemExists(curve["areaNum"]))
      {
        int areaNumStartWithOne = curve["areaNum"] + 1;
        tree_curves.appendItemNC(""
                                 , curve["areaNum"]
                                 , "Область " + areaNumStartWithOne);
      }

      string curveId = GetCurveId(curve);
      string description = GetCurveDescription(curve);

      tree_curves.appendItemNC
      (
        curve["areaNum"]
        , curveId + i
        , description
      );
      tree_curves.setForeColor
      (
        curveId + i
        , 0
        , curve["color"]
      );
    }

    tree_curves.expandAll();
  }

  private string GetCurveName(mapping curve)
  {
    if (!mappingHasKey(curve, "sourceData"))
    {
      return curve["dpe"];
    }

    string type = curve["sourceData"]["type"];
    return "Curve:" + curve["sourceData"][type];
  }

  private string GetCurveId(mapping curve)
  {
    if (!mappingHasKey(curve, "sourceData"))
    {
      return curve["areaNum"] + " " + curve["dpe"] + " ";
    }

    string type = curve["sourceData"]["type"];
    return curve["areaNum"] + " Curve:" + curve["sourceData"][type] + " ";
  }

  private string GetCurveDescription(mapping curve)
  {
    if (!mappingHasKey(curve, "sourceData"))
    {
      return GetDpeInMask(curve["dpe"]);
    }

    string type = curve["sourceData"]["type"];

    if (type == "dpe")
    {
      return GetDpeInMask(curve["sourceData"]["dpe"]);
    }

    return "Curve:" + curve["sourceData"][type] + " ";
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Установка текущего масштаба в настройках
  	@details
  	@version
  	@date 2022-07-26
  */
  public void SetScaleValues()
  {
    float min, max;
    shape shpTrend = configView.GetShapeTrend();
    string curveName = GetDpeInMask(selectedId["dpe"]);
    getValue(shpTrend, "curveMin", curveName, min);
    getValue(shpTrend, "curveMax", curveName, max);

    if (abs(max) + abs(min) > 10)
    {
      min = floor(min);
      max = floor(max);
    }

    setValue(shapes["txtfld_minScale"]	, "text", min);
    setValue(shapes["txtfld_maxScale"]	, "text", max);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Возвращает id выбранной ноды в дереве объектов
  	@details
  	@version
  	@date 2022-07-22
  	@return selectedId выбранная нода
  */
  private mapping GetSelectedId()
  {
    mapping selectedId;
    shape tree_curves = shapes["tree_curves"];
    string id = tree_curves.selectedItem();
    dyn_string splittedSpace = strsplit(id, " ");

    if (dynlen(splittedSpace) == 1)
    {
      selectedId["areaNum"] = (int)splittedSpace[1];
      isSelectedCurve = FALSE;
    }
    else if (dynlen(splittedSpace) == 3)
    {
      selectedId["areaNum"] = splittedSpace[1];
      selectedId["dpe"] = splittedSpace[2];
      selectedId["arrayPos"] = splittedSpace[3];
      isSelectedCurve = TRUE;
    }

    return selectedId;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Скрытие ненужных форм при выборе кривой или области
  	@details
  	@version
  	@date 2022-07-22

    @note 25.10.2023 Кущенко А.А. - Добавлены установки видимости объектов для полей названия областей
  */
  private void ChangeVisibleShapes()
  {
    setMultiValue(
      shapes["txt_DescCurve"]			, "visible"	, isSelectedCurve
      , shapes["cbox_curveType"]		, "visible"	, isSelectedCurve
      , shapes["rect_curveColor"]		, "visible"	, isSelectedCurve
      , shapes["cbox_pointType"]		, "visible"	, isSelectedCurve
      , shapes["chbox_autoscale"]		, "visible"	, isSelectedCurve
      , shapes["txtfld_minScale"]		, "visible"	, isSelectedCurve
      , shapes["txtfld_minScale"]		, "visible"	, isSelectedCurve
      , shapes["txtfld_maxScale"]		, "visible"	, isSelectedCurve
      , shapes["txtfld_maxScale"]		, "visible"	, isSelectedCurve
      , shapes["btn_addEventProp"]		, "visible"	, isSelectedCurve
      , shapes["btn_delEventProp"]		, "visible"	, isSelectedCurve
      , shapes["txt_eventVals"]		, "visible"	, isSelectedCurve
      , shapes["tbl_eventProp"]		, "visible"	, isSelectedCurve
      , shapes["curveType_text"]		, "visible"	, isSelectedCurve
      , shapes["color_text"]			, "visible"	, isSelectedCurve
      , shapes["pointType_text"]		, "visible"	, isSelectedCurve
      , shapes["txt_minScale"]			, "visible"	, isSelectedCurve
      , shapes["txt_maxScale"]			, "visible"	, isSelectedCurve
      , shapes["txt_link"]				, "visible"	, isSelectedCurve
      , shapes["cbox_linkedCurve"]		, "visible"	, isSelectedCurve
      , shapes["curveFilled_text"]				, "visible"	, isSelectedCurve
      , shapes["refValueFill_text"]				, "visible"	, isSelectedCurve
      , shapes["cbox_curveFilled"]		, "visible"	, isSelectedCurve
      , shapes["refValue_text"]				, "visible"	, isSelectedCurve
      , shapes["txtfld_refValue"]		, "visible"	, isSelectedCurve

      , shapes["areaSize_text"]		, "visible"	, !isSelectedCurve
      , shapes["areaName_text"]		, "visible"	, !isSelectedCurve
      , shapes["txtFld_areaSize"]		, "visible"	, !isSelectedCurve
      , shapes["txtFld_areaName"]		, "visible"	, !isSelectedCurve
      , shapes["btn_unlinkAll"]		, "visible"	, !isSelectedCurve
      , shapes["btn_linkAll"]			, "visible"	, !isSelectedCurve
    );
    //DebugN(getValue(shapes["txt_eventVals"]		,"visible"	));
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Заполнение форм текущей конфигурацией панелей свойств линии
  	@details
  	@version
  	@date 2022-07-15
  */
  private void DisplayCurveProperty()
  {
    mapping selectedCurve = this.configTrend["curves"][this.selectedId["arrayPos"]];
    bool enableEventShapes = (selectedCurve["curveType"] == TREND_CURVE_TYPE_EVENT) ? TRUE : FALSE;
    ChangeEnablesCurveProp(enableEventShapes);
    string descrCurve;

    if (dpExists(GetDpeInMask(selectedCurve["dpe"])))
    {
      descrCurve = dpGetDescription(GetDpeInMask(selectedCurve["dpe"]), -2);
    }
    else
    {
      descrCurve = "Not Implemented";
    }

    string curveType = curveTypesName[selectedCurve["curveType"]];
    string curveFilled = curveFilledName[selectedCurve["curveFilled"]];

    if (enableEventShapes)
      curveFilled = curveFilledName[TREND_CURVE_FILLED_AXIS];

    setMultiValue(
      shapes["txt_DescCurve"]			, "text"	, "Имя кривой: " + descrCurve
      , shapes["cbox_curveType"]		, "selectedText"	, curveType
      , shapes["rect_curveColor"]		, "backCol"		, selectedCurve["color"]
      , shapes["cbox_pointType"]		, "selectedPos"	, selectedCurve["pointType"] + 1
      , shapes["chbox_autoscale"]		, "state"		, 0, selectedCurve["autoScale"]
      , shapes["txtfld_minScale"]		, "enabled"		, !selectedCurve["autoScale"]
      , shapes["txtfld_minScale"]		, "text"			, selectedCurve["minVal"]
      , shapes["txtfld_maxScale"]		, "enabled"		, !selectedCurve["autoScale"]
      , shapes["txtfld_maxScale"]		, "text"			, selectedCurve["maxVal"]
      , shapes["cbox_curveFilled"]		, "selectedText"		, curveFilled
      , shapes["cbox_curveFilled"]		, "enabled"		, !enableEventShapes
      , shapes["txtfld_refValue"]		, "enabled"			, (curveFilled != curveFilledName[TREND_CURVE_FILLED_NONE])
      , shapes["txtfld_refValue"]		, "text"			, selectedCurve["refValue"]
    );
    FillCbox_LinkedCurve(selectedCurve);
    FillShapes_Event(selectedCurve);
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Заполнение комбобокса привязки к другой линии
  	@details
  	@param selectedCurve конфигурация выбранной кривой
  	@version
  	@date 2022-07-22
  */
  private void FillCbox_LinkedCurve(mapping selectedCurve)
  {
    //привязка к другой линии
    setValue(shapes["cbox_linkedCurve"], "deleteAllItems");
    setValue(shapes["cbox_linkedCurve"], "appendItem", "");

    for (int i = 1; i <= dynlen(this.configTrend["curves"]); i++)
    {
      if (this.configTrend["curves"][i]["areaNum"] != selectedCurve["areaNum"]
          || this.configTrend["curves"][i]["dpe"] == selectedCurve["dpe"])
      {
        continue;
      }

      string curveName = GetCurveName(this.configTrend["curves"][i]);
      setValue(
        shapes["cbox_linkedCurve"]
        , "appendItem"
        , curveName
      );
    }

    setValue(
      shapes["cbox_linkedCurve"]
      , "selectedText"
      , selectedCurve["curveLeader"]
    );
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Заполенение событий кривой
  	@details
  	@param selectedCurve конфигурация выбранной кривой
  	@version
  	@date 2022-07-22
  */
  private void FillShapes_Event(mapping selectedCurve)
  {
    //Свойства событий
    setValue(shapes["tbl_eventProp"], "deleteAllLines");

    for (int i = 1; i <= mappinglen(selectedCurve["propEvent"]); i++)
    {
      const anytype valueDp = mappingGetKey(selectedCurve["propEvent"], i);
      const anytype curveValueProp = selectedCurve["propEvent"][valueDp];
      setValue(
        shapes["tbl_eventProp"]
        , "appendLine"
        , "value", valueDp
        , "color", ""
        , "text", curveValueProp["text"]
      );
      setValue(
        shapes["tbl_eventProp"]
        , "cellBackColRC"
        , i - 1
        , "color"
        , curveValueProp["color"]
      );

    }

    setValue(shapes["tbl_eventProp"], "sort", "value");
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Отобразить размеры области
  	@details
  	@version
  	@date 2022-07-22

    @note 25.10.2023 Кущенко А.А. - Добавлена установка значения для конфигурации названия областей
  */
  private void DisplayAreaProperty()
  {
    int posInArrayPropSize = selectedId["areaNum"] + 1;
    setValue(shapes["txtFld_areaSize"], "text", this.configTrend["areaSizes"][posInArrayPropSize]);
    setValue(shapes["txtFld_areaName"], "text", this.configTrend["areaNames"][posInArrayPropSize]);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Вернуть точку данных исходя из маски
  	@details
  	@param mask маска точки
  	@version
  	@date 2022-07-25
  	@return Точка без маски
  */
  private string GetDpeInMask(string mask)
  {
    string cnsId = configView.GetCnsId();
    string dpName;
    cnsGetId(cnsId, dpName);

    if (dpExists(dpName))
    {
      strreplace(mask, TREND_MASK_DPE, dpName);
    }

    return mask;
  }
};
