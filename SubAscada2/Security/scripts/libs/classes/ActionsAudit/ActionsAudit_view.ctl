// License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
 * @file ActionsAudit_model.ctl
 * @brief
 * @version 0.1
 * @copyright Copyright (c) 2023
 * @author D
 * @defgroup ActionsAudit
 * @date 2024-06-20
*/

///@{
//----------------------------------------------------------------------------------------
// Libraries used (#uses)
//----------------------------------------------------------------------------------------
#uses "userMan"
#uses "ActionsAudit_conf"
//----------------------------------------------------------------------------------------
// Variables and Constants
//----------------------------------------------------------------------------------------
/**
	@brief ActionsAudit_view обеспечивает
*/
class ActionsAudit_view
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  private mapping actionsData;
  private mapping shapes;
//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------
  /**
   * @brief Конструктор ActionsAudit_view
  */
    public ActionsAudit_view(shape panel,string showCategory)
  {
    shapes = GetMappingShapesPanel(panel);
    SetUsersList();


    for (int i = 0; i < ACTIONSAUDIT_CATEGORIES_MAP.count(); i++)
    {
      if (showCategory == "" || ACTIONSAUDIT_CATEGORIES_MAP.valueAt(i) == showCategory)
      {
        DebugTN(ACTIONSAUDIT_CATEGORIES_MAP.valueAt(i),i);
          setValue(shapes["tbl_categories"], "appendLine", "Selector", TRUE
                   , "Category", getCatStr("ActionsAudit", ACTIONSAUDIT_CATEGORIES_MAP.valueAt(i))
                   , "ID", ACTIONSAUDIT_CATEGORIES_MAP.valueAt(i));
        }
    }

    setValue(shapes["tbl_categories"], "adjustColumn", 1);

    for (int i = 0; i < ACTIONSAUDIT_CREDENT_MAP.count(); i++)
      setValue(shapes["tbl_modules"], "appendLine", "Selector", TRUE
               , "Module", getCatStr("ActionsAudit", ACTIONSAUDIT_CREDENT_MAP.valueAt(i))
               , "ID", ACTIONSAUDIT_CREDENT_MAP.valueAt(i));

    setValue(shapes["tbl_modules"], "adjustColumn", 1);
    dyn_string sysNames;
    dyn_uint ids;
    getSystemNames(sysNames, ids);

    for (int i = 1; i <= sysNames.count(); i++)
    {
            setValue(shapes["tbl_systems"], "appendLine", "Selector", (i==1)
               , "System", sysNames[i] + ":");
    }

    setValue(shapes["tbl_systems"], "adjustColumn", 1);
  }
  /**
   * @brief Destroy the ActionsAudit_model object
   *
  */
  ~ActionsAudit_view() {}
  /**
   * @brief
   *
  */
  public void ClearTable()
  {
    shape table = shapes["tbl_main"];
    table.rowHeight(20);
    table.deleteAllLines();
  }
  /**
   * @brief
   *
   * @param DATA
  */
  public void ShowData(const mapping &DATA)
  {
    shape table = shapes["tbl_main"];
    this.actionsData = DATA;

    if (mappingHasKey(DATA, "RegistrationTime"))
      table.appendLines(dynlen(DATA["RegistrationTime"])
                        , "RegistrationTime", DATA["RegistrationTime"]
                        , "CategoryIS", DATA["CategoryIS"]
                        , "User", DATA["User"]
                        , "SystemName", DATA["SystemName"]
                        , "ComputerName", DATA["ComputerName"]
                        , "DigitalModelObject", DATA["DigitalModelObject"]
                        , "ModuleName", DATA["ModuleName"]
                        , "EventCode", DATA["EventCode"]
                        , "Description", DATA["Description"]
                        , "EventPriority", DATA["EventPriority"]);

    table.sort(TRUE, "RegistrationTime");

    for (int i = 0; i < table.columnCount(); i++)
      table.adjustColumn(i);
  }
  /**
   * @brief Get the Filters object
   *
   * @return mapping
  */
  public mapping GetFilters()
  {
    mapping filters;

    getValue(shapes["dte_timeStart"], "dateTime", filters["TimeStart"]);
    getValue(shapes["dte_timeEnd"], "dateTime", filters["TimeEnd"]);

    filters["User"] = GetFilterByTable("tbl_users", "User");

    dyn_string sysNames = GetFilterByTable("tbl_systems", "System");

    if (sysNames.count() > 0)
      filters["SystemName"] = sysNames.first();

    filters["Category"] = GetFilterByTable("tbl_categories", "ID");
    filters["ModuleName"] = GetFilterByTable("tbl_modules", "ID");

    return filters;
  }
  /**
   * @brief Set the Height object
   *
   * @param rowNum
  */
  public void SetHeight(int rowNum)
  {
    shape table = shapes["tbl_main"];

    if (rowNum != 1 && table.rowHeight() < rowNum * 20)
      table.rowHeight(rowNum * 20);
  }
//----------------------------------------------------------------------------------------
//@private
//----------------------------------------------------------------------------------------
  /**
   * @brief Get the Filter By Table object
   *
   * @param tableName
   * @param columnName
   * @return dyn_string
  */
  private dyn_string GetFilterByTable(string tableName, string columnName)
  {
    dyn_string result;
    shape table = shapes[tableName];

    for (int i = 0; i < table.lineCount(); i++)
    {
      if (table.cellValueRC(i, "Selector"))
        result.append(table.cellValueRC(i, columnName));
    }

    return result;
  }
  /**
   * @brief Set the Users List object
   *
  */
  private void SetUsersList()
  {
    dyn_mapping users = getAllUsersPVSS();

    for (int i = 1; i <= users.count(); i++)
    {
      if (users[i]["Disabled"])
        continue;

      setValue(shapes["tbl_users"], "appendLine"
               , "Selector", TRUE
               , "User", users[i]["Name"]);
    }

    setValue(shapes["tbl_users"], "adjustColumn", 1);
  }
  /**
  * @brief Получение шейпов панели
  * @param panel объект панели
  */
  private static mapping GetMappingShapesPanel(anytype panel)
  {
    if (getType(panel) != SHAPE_VAR)
      return makeMapping();

    mapping shapesMap;
    dyn_shape shapesPanel = panel.shapes();

    for (int i = 1; i <= dynlen(shapesPanel); i++)
    {
      shape shp = shapesPanel[i];
      shapesMap[shp.name()] = shp;
    }

    return shapesMap;
  }
};
///@}
