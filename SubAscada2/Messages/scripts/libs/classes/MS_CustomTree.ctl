// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author Danil
*/

//----------------------------------------------------------------------------------------
// Libraries used (#uses)
#uses "MS_conf"

//----------------------------------------------------------------------------------------
/**
	@brief Класс реализует прорисовку цнс дерева
	@details
	@version 0.1
	@date 2022-08-09
*/
class MS_CustomTree
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  private dyn_string myUserGroupNames;
//----------------------------------------------------------------------------------------
//@protected members
//----------------------------------------------------------------------------------------
  protected string moduleNameForPanels, panelNameForPanels;
  public string selectedGroup;

//----------------------------------------------------------------------------------------
  /**
  	@brief Конструктор
  	@param tree объект дерева
  	@param dpPanelTopology имя точки данных где хранится конифгурация
  	@param moduleNameForPanels имя модуля где открываюся панели
  	@param panelNameForPanels  имя панели где открываюся панели
  */
  public MS_CustomTree(string moduleNameForPanels, string panelNameForPanels)
  {
    this.moduleNameForPanels = moduleNameForPanels;
    this.panelNameForPanels = panelNameForPanels;
    selectedGroup = "ALL";

  }


  /**
  @brief Заполняет дерево представлений
  @details
  @version 0.1
  @date 27.05.21
  */
  public void SetActiveGroup(string buttonName)
  {
    //this.activeTopButton = buttonName;
    SwitchPanel();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Заполняет дерево представлений
  	@details
  	@version 0.1
  	@date 27.05.21

   */

  public void FillTree(bool isEditorPanel = FALSE)
  {
    shp_cnsTree.clear();
    nodePermissions.DpGetSecurity();
    CreateTreeFromParams(isEditorPanel);
    ExpandAndSelectNodes();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Сохранение дерева в топологию
  	@details
  	@version
  	@date 2022-03-03
  */
  public void SaveChanges()
  {
    cnsPanelTopology.SaveChanges();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Фиксация изменения состояния дерева
  	@details
  	@param node имя ноды
  	@param what действие
  	@version
  	@date 2022-03-03
  */
  public void ChangeStatus(string node, int what)
  {
    if (what == 1)
    {
      selectedNode = node;
    }
    else if (what == 2)
    {
      dynAppend(expandedNodes, node);
    }
    else if (what == 3)
    {
      int pos = dynContains(expandedNodes, node);

      if (pos > 0)
      {
        dynRemove(expandedNodes, pos);
      }
    }

    dynUnique(expandedNodes);
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Смена отображаемой панели
  	@details
  	@version
  	@date 2022-05-05
  */
  public void SwitchPanel()
  {
    DebugFTN("MS", "isPanelOpen", isPanelOpen(this.panelNameForPanels, moduleNameForPanels), isPanelOpen("UP_PANELNAME_MESSAGES", moduleNameForPanels));

    if (isPanelOpen("UP_PANELNAME_MESSAGES", moduleNameForPanels))
    {
      mapping group = MS_GROUPS_CONF[selectedGroup];
      DebugFTN("MS", " SwitchPanel setNewDp", group);
      invokeMethod(
        moduleNameForPanels + ".UP_PANELNAME_MESSAGES:"
        , "setNewDp"
        , group["dp"]
        , group["acknowledgeAvailable"]
        , group["ackDp"]
      );
    }
    else
    {
      OpenPanelInModule(UP_MAINPANEL_MODULES_CONF["Crashes"]["filename"]
                        , makeDynString()	, "UP_PANELNAME_MESSAGES");
    }
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Смена вкладки панели навигации
  	@details
  	@param buttonName имя кнопки
  	@version
  	@date 2022-05-05
  */
  public void SetActiveButton(string buttonName)
  {
    this.activeTopButton = buttonName;
    SwitchPanel();
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Считывание вкладки которая была открыта
  	@details
  	@version
  	@date 2022-05-05
  	@return activeTopButton имя кнопки
  */
  public string GetActiveButton()
  {
    return this.activeTopButton;
  }
//----------------------------------------------------------------------------------------
  /**
  	@brief Возвращение активной ноды
  	@details
  	@version
  	@date 2022-05-05
  	@return selectedNode имя ноды
  */
  public string GetActiveCnsId()
  {
    return this.selectedNode;
  }

//----------------------------------------------------------------------------------------
//@protected members
//----------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------
  /**
  	@brief Открытие панели в указанном модуле
  	@details
  	@param fileName имя файла
  	@param params = makeDynString() доллар параметры
  	@version
  	@date 2022-05-05
  */
  protected void OpenPanelInModule(string fileName, dyn_string params = makeDynString())
  {
    PanelOffModule(this.panelNameForPanels, this.moduleNameForPanels);

    while (isPanelOpen(this.panelNameForPanels, this.moduleNameForPanels))
    {
      delay(0, 10);
    }

    string dp = MS_GROUPS_CONF[selectedGroup]["dp"];
    //cnsGetId(selectedNode, dp);
    dyn_string dollars = makeDynString("$id:none", "$systemName:" + getSystemName(), "$dp:" + dp);
    dynAppend(dollars, params);
    //DebugN("TTT",fileName,this.panelNameForPanels,this.moduleNameForPanels,dollars);
    RootPanelOnModule(
      fileName
      , "UP_PANELNAME_MESSAGES"
      , this.moduleNameForPanels
      , dollars
    );
  }


};




