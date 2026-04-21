// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author karavaev
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)
#uses "classes/ActionsAudit/ActionsAudit_registration"
#uses "ActionsAudit_conf"
//--------------------------------------------------------------------------------
// Variables and Constants

class ActionsAuditHashChecker
{
  /**
   * @brief Проверка целостности логов за определенный период
   * @param user пользователь
   * @param category категория ИБ
   * @param from дата с
   * @param to дата до
   * @return количество записей не прошедших проверку
  */
  static public int Check(string systemName, string user, ActionsAudit_category category, time from, time to)
  {
    string dp = ACTIONSAUDIT_DPE + user + "_" + ACTIONSAUDIT_CATEGORIES_MAP[category];
    string hashDpe = dp + ".Hash",
           actionDataDpe = dp + ".ActionData";

    dyn_dyn_anytype hashData = QueryData(makeMapping("FROM_FILTER", hashDpe, "REMOTE_FILTER", systemName, "TS_START", from, "TS_END", to));
    dyn_dyn_anytype actionData = QueryData(makeMapping("FROM_FILTER", actionDataDpe, "REMOTE_FILTER", systemName, "TS_START", from, "TS_END", to));

    //1я проверка: соответствие кол-ва hash`а кол-ву json-данных
    if (dynlen(hashData) != dynlen(actionData))
      return dynMax(makeDynInt(dynlen(hashData), dynlen(actionData)));

    int badLogs = 0;

    //2я проверка: соответствие позиций hash`а позициям json-данных
    for (int i = 2; i <= dynlen(hashData); i++)
    {
      string hash = hashData[i][2];
      mapping action = jsonDecode(actionData[i][2]);

      if (hash != action["Hash"])
        badLogs++;
    }

    //если что-то обнаружили, то возвращаем результат 2ой проверки
    if (badLogs)
      return badLogs;

    //3я проверка на целостность списка логов
    //начинаем проверку со 2го элемента, поскольку для первого нет данных для проверки
    for (int i = 3; i <= dynlen(hashData); i++)
    {
      string oldHash = hashData[i - 1][2];
      string hash = hashData[i][2];
      mapping action = jsonDecode(actionData[i][2]);
      mapping event = jsonDecode(action["Event"]);

      string checkHash = ActionsAudit_registration::CreateEventHash(jsonEncode(event), dp, oldHash);

      if (checkHash != hash)
        badLogs++;
    }

    return badLogs;
  }

  static private dyn_dyn_anytype QueryData(const mapping QUERY_VALUES)
  {
    dyn_dyn_anytype data;
    dpQuery(FormatString(QUERY_VALUES), data);
    return data;
  }

  static private string FormatString(const mapping QUERY_VALUES)
  {
    string query = "SELECT  '_original.._value', '_original.._stime' "
                   "FROM '{{FROM_FILTER}}' "
                   "REMOTE '{{REMOTE_FILTER}}' "
                   "TIMERANGE(\"{{TS_START}}\",\"{{TS_END}}\",1,0) "
                   "SORT BY 0";

    for (int i = 0; i < QUERY_VALUES.count(); i++)
      strreplace(query
                 , "{{" + QUERY_VALUES.keyAt(i) + "}}"
                 , QUERY_VALUES.valueAt(i));

    return query;
  }
};
