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
// Variables and Constants
//----------------------------------------------------------------------------------------

/**
*/
class Trend_configView
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
	/// Конфигурация тренда
	private mapping configTrend;
	/// Имя панели конфигурации
	private string panelConfig;
	/// Имя модуля конфигурации
	private string moduleConfig;
	/// Цнс айди точки данных выбранной для отображения тренда
	private string cns_id;
	/// Шэйп тренда
	private shape shpTrend;
	/// Имя панели которую будем открывать
	private const string trend_panelName_config = "Trend_panel_config";

  private bool nameChanged = false;
  private bool jsonChanged = false;

//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
/**
	@brief Конструктор
	@param configTrend конфигурация тренда
	@param panelConfig имя понели конфигурации
	@param moduleConfig имя модуля конфигурации
	@param cns_id цнс айди точки данных выбранной для отображения тренда
	@param shpTrend шейп тренда
*/
	public Trend_configView(mapping configTrend
						,string panelConfig
						,string moduleConfig
						,string cns_id
						,shape shpTrend)
	{
		this.cns_id = cns_id;
		this.configTrend = configTrend;
		this.panelConfig = panelConfig;
		this.moduleConfig = moduleConfig;
		this.shpTrend = shpTrend;
	}

//----------------------------------------------------------------------------------------
/**
	@brief Заполнение форм текущей конфигурацией панелей
	@details
	@version
	@date 2022-07-15
*/
	public void DisplayConfigPanels()
	{
		OpenPanelConfig("objects_parts/Trend_configPanels.xml");
	}

//----------------------------------------------------------------------------------------
/**
	@brief Заполнение форм текущей конфигурацией json
	@details
	@version
	@date 2022-07-15
*/
	public void DisplayConfigJson()
	{
		OpenPanelConfig("objects_parts/Trend_configJson.xml");
	}

//----------------------------------------------------------------------------------------
/**
	@brief Получение текущей конфигурациии json
	@details
	@version
	@date 2022-07-15
	@return configTrend конфигурация тренда
*/
	public mapping GetConfigTrend()
	{
		return this.configTrend;
	}
//----------------------------------------------------------------------------------------
/**
	@brief Установка новой конфигурациии json
	@details
	@param configTrend новый конфиг
	@version
	@date 2022-07-15
*/
	public void SetConfigTrend(mapping configTrend)
	{
		this.configTrend = configTrend;
	}
//----------------------------------------------------------------------------------------
/**
	@brief Получение cns_id текщуго тренда
	@details
	@version
	@date 2022-07-25
	@return cns_id айди точки данных тренда
*/
	public string GetCnsId()
	{
		return this.cns_id;
	}
//----------------------------------------------------------------------------------------
/**
	@brief Установка нового имени тренда
	@details
	@param newName имя тренда
	@version
	@date 2022-07-15
*/
	public void SetNewNameTrend(string newName)
	{
		this.configTrend["boardName"] = newName;
	}
//----------------------------------------------------------------------------------------
/**
	@brief Получение шэйпа тренда
	@details
	@date 2022-07-15
	@return shpTrend шэйп формы тренда
*/
	public shape GetShapeTrend()
	{
		return this.shpTrend;
	}

  public void SetFlagChangedName()
  {
    this.nameChanged = true;
  }

  public bool GetFlagChangedName()
  {
    return this.nameChanged;
  }

  public void SetFlagChangedJson()
  {
    this.jsonChanged = true;
  }

  public bool GetFlagChangedJson()
  {
    return this.jsonChanged;
  }
//----------------------------------------------------------------------------------------
//@protected members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
/**
	@brief Открытие вложеной панели конфигурации
	@details
	@param fileName путь и имя файла для открытия
	@version
	@date 2022-07-15
*/
	private void OpenPanelConfig(string fileName)
	{
		PanelOffModule(trend_panelName_config, moduleConfig);
		while(isPanelOpen(trend_panelName_config, moduleConfig))
		{
			delay(0, 10);
		}
		RootPanelOnModule(
			fileName
			,trend_panelName_config
			,moduleConfig
			,makeDynString(
				"$panelConfig:" + panelConfig
				,"$moduleConfig:" + myModuleName()
				)
			);
		while(!isPanelOpen(trend_panelName_config, moduleConfig))
		{
			delay(0, 100);
		}
	}
};
