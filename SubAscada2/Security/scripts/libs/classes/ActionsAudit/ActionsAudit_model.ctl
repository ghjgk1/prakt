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
#uses "ActionsAudit_conf"
//----------------------------------------------------------------------------------------
// Variables and Constants
//----------------------------------------------------------------------------------------
/**
	@brief ActionsAudit_model обеспечивает получение данных о событиях
*/
class ActionsAudit_model
{
  public ActionsAudit_model() {}
  ~ActionsAudit_model() {}
  /**
   * @brief Get the Data object
   *
   * @param view
  */
  public void GetData(shared_ptr <void> view)
  {
    const mapping DATA_FILTERS = view.GetFilters();
    startThread("GetDataByUser", view, DATA_FILTERS["User"], DATA_FILTERS);
  }
//----------------------------------------------------------------------------------------
//@private
//----------------------------------------------------------------------------------------
  /**
   * @brief Get the Data By User object
   *
   * @param view
   * @param USER
   * @param DATA_FILTERS
  */
  private void GetDataByUser(shared_ptr <void> view, const dyn_string &USERS, const mapping &DATA_FILTERS)
  {
    mapping data;

    if (mappingHasKey(DATA_FILTERS, "SystemName"))
      data = this.HandleData(QueryData(makeMapping("FROM_FILTER", this.GetQueryPartFrom(USERS, DATA_FILTERS["Category"])
                                       , "REMOTE_FILTER", DATA_FILTERS["SystemName"]
                                       , "TS_START", DATA_FILTERS["TimeStart"]
                                       , "TS_END", DATA_FILTERS["TimeEnd"]))
                             , DATA_FILTERS["ModuleName"]
                             , view);

    view.ShowData(data);
  }
  /**
   * @brief
   *
   * @param QUERY_VALUES
   * @return dyn_dyn_anytype
  */
  private dyn_dyn_anytype QueryData(const mapping QUERY_VALUES)
  {
    dyn_dyn_anytype data;
    dpQuery(FormatString(QUERY_VALUES), data);
    return data;
  }
  /**
   * @brief
   *
   * @param QUERY_VALUES
   * @return string
  */
  private string FormatString(const mapping QUERY_VALUES)
  {
    string query = "SELECT  '_original.._value', '_original.._stime' "
                   "FROM '{{FROM_FILTER}}' "
                   "REMOTE '{{REMOTE_FILTER}}' "
                   "TIMERANGE(\"{{TS_START}}\",\"{{TS_END}}\",1,0) "
                   "SORT BY 0 DESC";

    for (int i = 0; i < QUERY_VALUES.count(); i++)
      strreplace(query
                 , "{{" + QUERY_VALUES.keyAt(i) + "}}"
                 , QUERY_VALUES.valueAt(i));

    return query;
  }
  /**
   * @brief Get the Query Part From object
   *
   * @param USERS
   * @param CATEGORIES
   * @return string
  */
  private static string GetQueryPartFrom(const dyn_string &USERS
                                         , const dyn_string &CATEGORIES)
  {
    dyn_string listFilter;

    for (int i = 1; i <= CATEGORIES.count(); i++)
      for (int j = 1; j <= USERS.count(); j++)
        listFilter.append(ACTIONSAUDIT_DPE + USERS[j] + "_" + CATEGORIES[i] + ".ActionData");

    return "{" + strjoin(listFilter, ", ") + "}";
  }
  /**
   * @brief
  */
  private static mapping HandleData(dyn_dyn_anytype data, const dyn_string &MODULES, shared_ptr <void> view)
  {
    mapping result;

    if (data.count() > 0)
      data.removeAt(0);

    int height = 1;

    for (int i = 1; i <= data.count(); i++)
    {
      string dpe = data[i][1],
             stime = data[i][3];

      dyn_string dpeParts = strsplit(dpe, "_");

      string category = dpeParts.takeLast();
      strreplace(category, ".ActionData", "");

      //операции для получения пользователя
      dpeParts.takeFirst();
      dpeParts.takeFirst();
      string username = strjoin(dpeParts, "_");

      mapping action = jsonDecode(data[i][2]);
      mapping event = jsonDecode(action["Event"]);

      if (!dynContains(MODULES, event["ModuleName"]))
        continue;

      dynAppend(result["RegistrationTime"], stime);
      dynAppend(result["CategoryIS"], getCatStr("ActionsAudit", category));
      dynAppend(result["User"], username);

      for (int j = 1; j <= ACTIONSAUDIT_KEYS.count(); j++)
      {
        if (ACTIONSAUDIT_KEYS[j] == "ModuleName")
          dynAppend(result[ACTIONSAUDIT_KEYS[j]], mappingHasKey(event, ACTIONSAUDIT_KEYS[j]) ? getCatStr("ActionsAudit", event[ACTIONSAUDIT_KEYS[j]]) : "");
        else
          dynAppend(result[ACTIONSAUDIT_KEYS[j]], mappingHasKey(event, ACTIONSAUDIT_KEYS[j]) ? event[ACTIONSAUDIT_KEYS[j]] : "");
      }

      if (mappingHasKey(event, "Description"))
      {
        string description = event["Description"];
        int newHeight = description.count("\n") + 1;

        if (newHeight > height)
          height = newHeight;
      }
    }

    view.SetHeight(height);
    return result;
  }
};
///@}
