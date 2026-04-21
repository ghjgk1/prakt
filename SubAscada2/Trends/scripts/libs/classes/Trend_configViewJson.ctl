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
#uses "UP_conf_ulc"
// Variables and Constants
//----------------------------------------------------------------------------------------

/**
*/
class Trend_configViewJson
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  /// Cсылка на объект вьюшки конфига (общий конфиг)
  private shared_ptr<Trend_configView> configView;
  /// Конфигурация тренда
  private mapping configTrend;
  /// Шэйпы панели
  private mapping shapes;
  /// Обязательные ключи конфигурации тренда
  private dyn_string keysFirstLevel = makeDynString(
                                        "boardName"
                                        , "areaSizes"
                                        , "multiRulerMode"
                                        , "maxRulers"
                                        , "curves"
                                      );
  /// Обязательные ключи конфигурации кривой
  private dyn_string keysCurveMustHave = makeDynString(
      "curveType"
      , "areaNum"
      , "curveLeader"
      , "pointType"
      , "propEvent"
      , "autoScale"
      , "maxVal"
      , "dpe"
      , "color"
      , "minVal"
      , "curveFilled"
      , "refValue"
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
  public Trend_configViewJson(shared_ptr<Trend_configView> configView, mapping shapes)
  {
    this.configView = configView;
    this.configTrend = configView.GetConfigTrend();
    this.shapes = shapes;
    FillJsonData();
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Считывание данных с панели txtEdit_configJson и сохранение в json
  	@details
  	@version
  	@date 2022-07-25
  */
  public void SaveNewConfigJson()
  {
    string jsonData;
    getValue(shapes["txtEdit_configJson"], "text", jsonData);
    mapping newConfigTrend;
    newConfigTrend = jsonDecode(jsonData);
    string errMess = CheckError(newConfigTrend);
    dyn_float dreturnf;
    dyn_string dreturns;

    if (errMess == "")
    {
      this.configTrend = newConfigTrend;
      configView.SetConfigTrend(this.configTrend);
      ChildPanelOnCentral(
        "0objects_parts/vision/MessageWarning.pnl",
        "Сохранение изменений",
        makeDynString("$textWarning:Изменения сохранены", "$1:Ok")
      );
    }
    else
    {
      ChildPanelOnCentral(
        "0objects_parts/vision/MessageWarning.pnl",
        "Сохранение изменений",
        makeDynString("$textWarning:" + errMess, "$1:Ok")
      );
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Экспорт настроек тренда в файл
  	@details
  	@version
  	@date 2022-07-25
  */
  public void ExportJsonData()
  {
    mapping diplsaySettings = jsonDecode(myDisplayName(1));

    if (diplsaySettings["model"] == "ulc")
    {
      ExportJsonDataULC();
    }
    else
    {
      ExportJsonDataDesktopUI();
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Импорт настроек тренда из файла
  	@details
  	@version
  	@date 2022-07-25
  */
  public void ImprtJsonData()
  {
    string jsonData, sFile;
    fileSelector(sFile, getPath(SOURCE_REL_PATH), FALSE, "*.json", TRUE);

    if (sFile != "")
    {
      if (access(sFile, F_OK) == 0)
      {
        fileToString(sFile, jsonData);
        setValue(shapes["txtEdit_configJson"], "text", jsonData);
      }
    }
  }

//----------------------------------------------------------------------------------------
//@protected members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------
  /**
  	@brief Заполнение данными текстблока
  	@details
  	@version
  	@date 2022-07-25
  */
  private FillJsonData()
  {
    string jsonData = jsonEncode(configTrend, FALSE);
    setValue(shapes["txtEdit_configJson"], "text", jsonData);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Проверка новых данных на целостность
  	@details
  	@param data считанные данные из текстблока
  	@version
  	@date 2022-07-25
  	@return err текст ошибки
  */
  private string CheckError(mapping data)
  {
    string err = "";

    if (mappinglen(data) == 0)
    {
      return err = "Ошибка в структуре JSON";
    }

    for (int i = 1; i <= dynlen(keysFirstLevel); i++)
    {
      if (!mappingHasKey(data, keysFirstLevel[i]))
      {
        err = "В шаблоне отсутсвует ключ " + keysFirstLevel[i];
        return err;
      }
    }

    for (int i = 1; i <= dynlen(data["curves"]); i++)
    {
      mapping curveConf = data["curves"][i];
      dyn_string keysCurve = mappingKeys(curveConf);

      for (int j = 1; j <= dynlen(keysCurveMustHave); j++)
      {
        if (dynContains(keysCurve, keysCurveMustHave[j]) <= 0)
        {
          err = "В шаблоне отсутсвует ключ " + keysCurveMustHave[j] + " у кривой " + i;
          return err;
        }
      }
    }

    return err;
  }

  private ExportJsonDataULC()
  {
    string jsonData, sFile;
    getValue(shapes["txtEdit_configJson"], "text", jsonData);

    string hash = cryptoHash(jsonData, "SHA1");
    string pathFileUlc = PROJ_PATH + "/data/exchange/objects/" + substr(hash, 0, 2) + "/";
    mkdir(pathFileUlc);
    pathFileUlc += substr(hash, 2);

    if (access(pathFileUlc, F_OK) != 0)
    {
      SetDataToFile(pathFileUlc, jsonData);
    }

    string url = UP_ULC_HOST_URL + "/data/exchange/index.html?object=" + hash + "&name=event_template.json";
    openUrl(url);
  }


  private ExportJsonDataDesktopUI()
  {
    string jsonData, sFile;
    getValue(shapes["txtEdit_configJson"], "text", jsonData);
    fileSelector(sFile, getPath(SOURCE_REL_PATH), FALSE, "*.json", FALSE);

    if (sFile != "")
    {
      if (access(sFile, F_OK) == 0)
      {
        dyn_float  dfAnswer;
        dyn_string dsAnswer;
        ChildPanelOnCentralModalReturn("vision/MessageInfo",
                                       getCatStr("general", "information"),
                                       makeDynString(getCatStr("sql", "overwrite"),
                                           getCatStr("general", "yes"),
                                           getCatStr("general", "no")),
                                       dfAnswer, dsAnswer);

        if (dfAnswer[1] == 1)
        {
          // Overwrite file
          SetDataToFile(sFile, jsonData);
        }
      }
      else
      {
        // File does not exist
        SetDataToFile(sFile + ".json", jsonData);
      }
    }
  }

//----------------------------------------------------------------------------------------
  /**
  	@brief Запись данных в файл
  	@details
  	@param sFile путь к файлу
  	@param sData данные в формате string
  	@version
  	@date 2022-07-25
  */
  private void SetDataToFile(string sFile, string sData)
  {
    file f = fopen(sFile, "w");

    if (ferror(f))
    {
      fclose(f);
    }

    fputs(sData, f);
    fclose(f);
  }
};
