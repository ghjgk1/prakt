/**
 * @file MS__Messager.ctl
 * @author D
 * @brief Класс конструирования запроса сообщений
 * @version 0.1
 * @date 2022-05-05
 *
 * @copyright Copyright (c) 2022
 *
 */
#uses "MS_conf"
#uses "classes/MS__MessagerConnector"
/**
 * @brief Класс конструирования запроса сообщений
 */
class MS_Messager
{
    public dyn_bool toggleFilters;
    public string selection = "SELECT ALERT ";
    public string from;
    private string likeFilter;
    private string maxLines;
    private dyn_string classFilters;
    private string timerange;
    private shared_ptr <MS_MessagerConnector> messagerConnector;

    public MS_Messager(string dp, shape table, string str = "noTime")
    {
        if (dp == "LAST")
        {
          setMaxLines(1);
          dp = "PLC_ALARM_*";
        }

        for (int i = 1; i <= mappinglen(MS_ALCLASS_CONF); i++)
        {
            toggleFilters[i] = TRUE;
            for (int j = 1; j <= dynlen(MS_ALCLASS_CONF[i]["class"]); j++)
            {
                classFilters[i] += "'_alert_hdl.._class' LIKE " + "\"*" + MS_ALCLASS_CONF[i]["class"][j] + "\"";
                if (j != dynlen(MS_ALCLASS_CONF[i]["class"]))
                    classFilters[i] += " OR ";
            }
        }
        for (int i = 1; i <= mappinglen(MS_QUERY_CONF); i++)
        {
            if (mappingHasKey(MS_QUERY_CONF[i], "source") && patternMatch("*.._*", MS_QUERY_CONF[i]["source"]))
            {
                if (selection != "SELECT ALERT ")
                    selection += ", ";
                selection += MS_QUERY_CONF[i]["source"];
            }
        }
        selection += " FROM ";
        from = "'" + MS_DP_MASK + "'";
        strreplace(from, "{dpName}", dp);
        updateTable(table, str);
    }

    public void setLikeFilter(string filter, string val)
    {
        if (val != "")
            likeFilter = " AND " + filter + " LIKE " + "\"*" + val + "*\"";
        else
            likeFilter = "";
    }

    public void setTimeRange(dyn_time vals = makeDynTime())
    {
        if (dynlen(vals) != 2)
            timerange = "";
        else if (dynlen(vals) == 2)
            timerange = " TIMERANGE(\"" + (string)vals[1] + "\",\"" + (string)vals[2] + "\",1,0)";
    }

    public void setMaxLines(int line)
    {
        if (line != "")
            maxLines = " LAST " + line;
        else
            maxLines = "";
    }

    public void updateTable(shape table, string str)
    {
        DebugFTN("MS", "updateTable", str);

        string query = selection + from;
        for (int i = 1; i <= dynlen(toggleFilters); i++)
            if (toggleFilters[i] == TRUE)
            {
                if (!patternMatch("* WHERE *", query) && classFilters[i] != "")
                    query += " WHERE (" + classFilters[i];
                else if (classFilters[i] != "")
                    query += " OR " + classFilters[i];
            }
        if (patternMatch("* WHERE *", query))
            query += ")";
        if (timerange == "")
            query += " AND '_alert_hdl.._act_state' != 0";
        if (likeFilter != "")
            query += likeFilter;
        query += timerange;
        if (timerange == "")
          query += " SORT BY 2";
        else
          query += " SORT BY 2";

        if (maxLines != "")
           query += maxLines;

        table.deleteAllLines();
        messagerConnector = nullptr;
        DebugFTN("MS", "updateTable query", query);
        messagerConnector = new MS_MessagerConnector(query, table, str);
    }
};
