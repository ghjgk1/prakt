/**
 * @file MS__MessagerConnector.ctl
 * @author D
 * @brief Класс, хранящий в себе запрос сообщений или connect
 * @version 0.1
 * @date 2022-05-05
 *
 * @copyright Copyright (c) 2022
 *
 */
#uses "MS_conf"
/**
 * @brief Класс, хранящий в себе запрос сообщений или connect
 */
class MS_MessagerConnector
{
  int cnt = 0;
  shape table;
  string query;
  /**
   * @brief Класс, хранящий в себе запрос сообщений или connect
   * @param query запрос, сформированный MS_Messager
   * @param table форма таблицы
   */
  public MS_MessagerConnector(string query,  shape table, string str = "noTime")
  {
    this.table = table;
    this.query = query;
    DebugFTN("MS",str);

    DebugFTN("MS_LOG", ">>> MS_MessagerConnector INIT: str=" + str + " | query=" + query);

    //if (patternMatch("*TIMERANGE*", query) || patternMatch("SELECT ALL ALERT *", query))
    if (patternMatch("*TIMERANGE*", query))
    {
      strreplace(query, "_EL", "_DP");
      strreplace(query, "'_alert_hdl.._act_state'", "'_alert_hdl.._ack_state'");

      dyn_dyn_anytype tab;
      DebugFTN("MS", "TIMERANGE query", query);
      DebugFTN("MS_LOG", "TIMERANGE: выполняю dpQuery");
      dpQuery(query, tab);
      DebugFTN("MS_LOG", "TIMERANGE: dpQuery вернул строк=" + dynlen(tab));
      if (dynlen(tab) <= 1)
        DebugFTN("MS_LOG", "WARN TIMERANGE: результат пустой (нет данных за период или неверный фильтр DP)");

      dataQuery("time", tab);
    }

    if (!patternMatch("*TIMERANGE*", query) && !patternMatch("*LAST*", query))
    {
      strreplace(query, "SELECT ALL ALERT ", "SELECT ALERT ");
      DebugFTN("MS", "ACTIVE query", query);
      DebugFTN("MS_LOG", "ACTIVE: подключаю dpQueryConnectSingle str=" + str);

      // Retry-логика: если архив недоступен — ждём до 5 секунд и повторяем
      int retries = 0;
      int err = 0;
      do
      {
        err = dpQueryConnectSingle("dataQuery", 1, str, query);
        if (err == 0) break;
        DebugFTN("MS_LOG", "ACTIVE: архив недоступен (err=" + err + "), попытка " + (retries+1) + "/10");
        delay(0, 500);
        retries++;
      } while (retries < 10);

      if (err != 0)
        DebugFTN("MS_LOG", "ACTIVE ERROR: архив так и не ответил за 5с. Запрос не зарегистрирован.");
      else
        DebugFTN("MS_LOG", "ACTIVE: dpQueryConnectSingle зарегистрирован (попытка " + (retries+1) + ")");
    }

    if (patternMatch("*LAST*", query))
    {
      DebugFTN("MS", "LAST query", query);
      DebugFTN("MS_LOG", "LAST: подключаю dpQueryConnectSingle");
      strreplace(query, "SELECT ALL ALERT ", "SELECT ALERT ");
      setQuery(query);
      dpQueryConnectSingle("dataQuery", 1, "maxLines", query);
      DebugFTN("MS_LOG", "LAST: dpQueryConnectSingle зарегистрирован");
    }
  }
  private string setQuery(string text)
  {
    query = text;
  }
  private string getQuery()
  {
    return query;
  }


  /**
   * @brief Заполнение таблицы, данными запроса
   * @param str ""
   * @param tab результат запроса
   * @return private
   */
  private void dataQuery(string str, dyn_dyn_anytype tab)
  {
    string comment;

    cnt++;

    // ---- ДИАГНОСТИКА: получение данных из БД ----
    DebugFTN("MS_LOG", ">>> dataQuery ВЫЗВАН: str=" + str + " | вызов №" + cnt + " | строк в tab=" + dynlen(tab));
    if (dynlen(tab) <= 1)
    {
      DebugFTN("MS_LOG", "WARN dataQuery: tab пустой или содержит только заголовок!");
      DebugFTN("MS_LOG", "     Возможные причины:");
      DebugFTN("MS_LOG", "     1. DP из фильтра не существуют (проверь MessagesList.ctl FILTERS)");
      DebugFTN("MS_LOG", "     2. На этих DP нет настроенных алармов (_alert_hdl)");
      DebugFTN("MS_LOG", "     3. Нет активных/исторических событий за выбранный период");
      DebugFTN("MS_LOG", "     4. Неверное условие WHERE в запросе (проверь MS_conf.ctl MS_QUERY_CONF)");
      DebugFTN("MS_LOG", "     Запрос был: " + this.query);
    }
    else
    {
      DebugFTN("MS_LOG", "OK dataQuery: получено " + (dynlen(tab) - 1) + " записей из БД");
      if (dynlen(tab) < 10) DebugFTN("MS_LOG", "dataQuery tab содержимое:", tab);
    }
    // ---- КОНЕЦ ДИАГНОСТИКИ получения ----

    DebugFTN("MS1", tab);
    DebugFTN("MS", "start dataQuery", cnt, "row=" + dynlen(tab), str);

    if (dynlen(tab) < 10) DebugFTN("MS", tab);

    dyn_string result, dynDelLine;

    if (str == "maxLines")
    {
      dyn_dyn_anytype tabVsp;
      string query = getQuery();
      strreplace(query, " AND '_alert_hdl.._last' == 1", " AND '_alert_hdl.._last' == 1  AND '_alert_hdl.._ack_state' !=  2");
      DebugFTN("MS_LOG", "maxLines: выполняю уточняющий dpQuery: " + query);
      dpQuery(query, tabVsp);
      DebugFTN("MS_LOG", "maxLines: уточняющий dpQuery вернул строк=" + dynlen(tabVsp));

      tab = tabVsp;
      table.deleteAllLines();
    }

    if (str == "time")
    {
      if (patternMatch("*'_alert_hdl.._text' LIKE*", this.query))
      {
        int pos1 = strpos(this.query, "'_alert_hdl.._text' LIKE", 0);
        int pos2 = strpos(this.query, "TIMERANGE", 0);

        comment = substr(this.query, pos1, pos2 - pos1);
        strreplace(comment, "'_alert_hdl.._text' LIKE ", "");
        strreplace(comment, "\"", "");
        strreplace(comment, "\\", "");
        strreplace(comment, " ", "");
        DebugFTN("MS_LOG", "time: текстовый фильтр comment=" + comment);
      }
    }

    AdjustColumns(str);

    // ---- ДИАГНОСТИКА: отображение данных в таблице ----
    int rowsInserted = 0;
    int rowsSkippedGone = 0;
    int rowsSkippedFilter = 0;
    // ---- КОНЕЦ объявления счётчиков ----

    for (int i = 2; i <= dynlen(tab); i++)
    {
      int alertState, ackState,  numStr;
      bool value, ack_oblig, direction;
      string delLine = tab[i][MS_QUERY_CONF[11]["index"]];
      string deleteLine;
      string color;

      if (str == "time" && patternMatch("*'_alert_hdl.._text' LIKE*", this.query))
      {
        DebugN("CONTINUE");

        if (!patternMatch(comment, tab[i][5].text(0)) && !patternMatch(comment, tab[i][5].text(1)))
        {
          rowsSkippedFilter++;
          continue;
        }
      }

      alertState = tab[i][9];
      ackState = tab[i][10];

      value = tab[i][6];
      ack_oblig = tab[i][7];
      direction  = tab[i][8];


      if ((str == "noTime") || (str == "maxLines") || (str == "drive") || str == "drive_flyout")
      {
        table.deleteLine(1, "#11", delLine);

        if (dynlen(tab) < 5)
          DebugFTN("MS", "deleteLine", delLine, table.lineCount());

        color = getColValue(tab[i][MS_BCOLINDEX_CONF]);
      }

      bool messageGone = ((alertState == 0) || ((alertState == 3) && (ackState == 2) && !direction));

      if ((!messageGone && (str == "noTime" || str == "maxLines" || str == "drive" || str == "drive_flyout")) || (str == "time"))
      {
        table.insertLineN(0);
        rowsInserted++;

        if (dynlen(tab) < 5)
          DebugFTN("MS", "insertLineN", i, table.lineCount());


        for (int j = 1; j <= mappinglen(MS_QUERY_CONF); j++)
        {
          string val;
          int width;

          if (mappingHasKey(MS_QUERY_CONF[j], "map"))
            val = getMapValue(tab[i], j);
          else if (mappingHasKey(MS_QUERY_CONF[j], "index"))
            val = tab[i][MS_QUERY_CONF[j]["index"]];

          if (mappingHasKey(MS_QUERY_CONF[j], "cut"))
            val = getCutValue(val, MS_QUERY_CONF[j]["cut"]);

          if (str == "time" && j == 8)
          {
            if (tab[i][j] && tab[i][j - 1])
              val = "Пришло";
            else if (tab[i][j] && !tab[i][j - 1])
              val = "Пришло";
            else if (!tab[i][j])
              val = "Ушло";
          }

          if (((str == "noTime") || (str == "maxLines"))  &&  j == 8)
          {
            if (ackState == 0)
              val = "Новый";

            if (ackState == 2)
              val = "Квит.";

            if (alertState == 3)
              val = "Не квит.";
          }

          table.cellValueRC(0, "#" + j, val);


          dyn_string parts = strsplit(tab[i][3], ":");
          string alertClass = parts.at(1);
          string foreColor = alertClass == "warning." ? "Black" : "White";

          if (str != "time" && color != "")
          {
            if ((ackState == 2) && (j == 1))
            {
              table.cellBackColRC(0, "#1", color);
              table.cellForeColRC(0, "#1", foreColor);
            }

            if (ackState == 0 || alertState == 3)
            {
              table.cellBackColRC(0, "#" + j, color);
              table.cellForeColRC(0, "#" + j, foreColor);
            }

          }
          else if (str == "time" && j == 1 && tab[i][8])
          {
            color = alertClass == "alert." ? "ASC_Red" : alertClass == "warning." ? "ASC_Yellow" : "ASC_Blue";
            table.cellBackColRC(0, "#1", color);
            table.cellForeColRC(0, "#1", foreColor);
          }

        }

      }
      else
      {
        if (messageGone) rowsSkippedGone++;
      }

    }

    // ---- ДИАГНОСТИКА: итоги отображения ----
    DebugFTN("MS_LOG", "<<< dataQuery ИТОГ: str=" + str
             + " | добавлено строк в таблицу=" + rowsInserted
             + " | пропущено (messageGone)=" + rowsSkippedGone
             + " | пропущено (textFilter)=" + rowsSkippedFilter);
    if (rowsInserted == 0 && dynlen(tab) > 1)
    {
      DebugFTN("MS_LOG", "WARN: данные из БД есть (" + (dynlen(tab)-1) + " зап.), но ни одна строка НЕ добавлена в таблицу!");
      DebugFTN("MS_LOG", "     Возможные причины:");
      DebugFTN("MS_LOG", "     1. Все записи отфильтрованы как messageGone (alertState=0 или квитированы+ушли)");
      DebugFTN("MS_LOG", "     2. str='" + str + "' не совпадает с ожидаемым режимом (noTime/time/maxLines)");
      DebugFTN("MS_LOG", "     3. Все записи отфильтрованы текстовым фильтром comment='" + comment + "'");
    }
    // ---- КОНЕЦ ДИАГНОСТИКИ отображения ----

    if (str == "time")
      table.sort(false, "#3");

    DebugFTN("MS", "end dataQuery", cnt);
  }

  /**
   * @brief Настройка ширины и видимости колонок
   */
  private void AdjustColumns(string str)
  {
    for (int j = 1; j <= mappinglen(MS_QUERY_CONF); j++)
        {
          int width=100;
            if (mappingHasKey(MS_QUERY_CONF[j], "width"))
                width = MS_QUERY_CONF[j]["width"];
            table.columnWidth(j - 1, width);

            if (str == "maxLines")
              table.columnVisibility(j - 1, MS_VISIBLE_MASK_MAXLINES[j]);

            if (str == "time")
              table.columnVisibility(j - 1, MS_VISIBLE_MASK_TIME[j]);

            if (str == "noTime")
              table.columnVisibility(j - 1, MS_VISIBLE_MASK_NOTIME[j]);

            if (str == "drive" || str == "drive_flyout")
            {
              table.columnVisibility(j - 1, MS_VISIBLE_MASK_DRIVE[j]);
              if (j == 3) table.columnWidth(j - 1, 70);
            }
         }

  }
  /**
   * @brief Подмена результатов запроса в соотетствии с MS_QUERY_CONF['колонка']["map"]
   */
  private anytype getMapValue(dyn_anytype &tab, int i)
  {
    anytype val;
    dyn_string keys = mappingKeys(MS_QUERY_CONF[i]["map"]);
    string search;

    if (mappingHasKey(MS_QUERY_CONF[i], "mapBy") && MS_QUERY_CONF[i]["mapBy"] != "")
      search = tab[MS_QUERY_CONF[i]["mapBy"]];
    else
      search = tab[MS_QUERY_CONF[i]["index"]];

    for (int j = 1; j <= dynlen(keys); j++)
      if (patternMatch("*" + keys[j] + "*", search))
        return MS_QUERY_CONF[i]["map"][keys[j]];

    return "";
  }
  /**
   * @brief Обрезание имени системы и/или dp-элементов
   */
  private string getCutValue(string val, int cutType)
  {
    if ((cutType == 1 || cutType == 2) && patternMatch("*:*", val))
    {
      dyn_string split = strsplit(val, ":");
      val = split[2];
    }

    if (cutType == 2 && patternMatch("*.*", val))
    {
      dyn_string split = strsplit(val, ".");
      val = split[1];
    }

    return val;
  }
  /**
   * @brief Получение цвета заливки строки
   */
  private string getColValue(string alClass)
  {
    alClass = getCutValue(alClass, 1);

    for (int i = 1; i <= mappinglen(MS_ALCLASS_CONF); i++)
      if (dynlen(dynPatternMatch(alClass, MS_ALCLASS_CONF[i]["class"])) == 1 && mappingHasKey(MS_ALCLASS_CONF[i], "backCol"))
        return MS_ALCLASS_CONF[i]["backCol"];

    return "";
  }
};
