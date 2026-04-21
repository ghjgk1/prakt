
class Trend_ScriptWrapper
{
    private static string QUERY_TEMPLATE = "SELECT ALL '_original.._value', '_original.._stime', '_original.._status64' FROM '{{DPES}}' {{REMOTE_ADD}} TIMERANGE(\"{{TIME_START}}\",\"{{TIME_END}}\",1,0)";

    private time eps;
    private mapping config;

    private mapping dpeToParamName;

    public Trend_ScriptWrapper(mapping config)
    {
        setPeriod(this.eps, 0, 100);
        this.config = config;
        this.dpeToParamName = MakeRelationDpeToParamName();
    }

    /*
        val[1] - массив значений
        val[2] - массив меток времени
        val[3] - _status64
    */
    public dyn_mixed GetValuesForInterval(time start, time span)
    {
        time end = start + span;

        if(mappinglen(dpeToParamName) > 0)
        {
            return CalculateInterval(start, end);
        }
        else
        {
            //TODO
            dyn_string dollarParams = makeDynString("$start:" + (string)start , "$end:" + (string)end);
            dyn_mixed vals;
            evalScript(vals, config["script"], dollarParams);
            return vals;
        }

    }

    private dyn_mixed CalculateInterval(time start, time end)
    {
        dyn_anytype rValues;
        dyn_time    tValues;
        dyn_bit64   sValues;

        mapping paramValues = GetFirstValuesForParams(start);
        string query = GetQueryString(start, end);
        dyn_dyn_anytype qValues;
        dpQuery(query, qValues);
        for(int i = 2; i <= dynlen(qValues); i++)
        {
            string dpeName = qValues[i][1];
            paramValues[dpeToParamName[dpeName]] = makeDynMixed(qValues[i][2], qValues[i][3], qValues[i][4]);

            try
            {
                string script = GetScript(paramValues);
                anytype rValue;
                evalScript(rValue, script, makeDynString());

                time    tValue = qValues[i][3];
                bit64   sValue = GetSumStatus64(paramValues);

                if(dynlen(tValues) > 0 &&  tValue - tValues.last() < eps )
                {
                    rValues[dynlen(rValues)] = rValue;
                    tValues[dynlen(rValues)] = tValue;
                    sValues[dynlen(rValues)] = sValue;
                }
                else
                {
                    dynAppend(rValues, rValue);
                    dynAppend(tValues, tValue);
                    dynAppend(sValues, sValue);
                }
            }
            catch{}

        }

        return makeDynMixed(rValues, tValues, sValues);
    }

    private mapping GetFirstValuesForParams(time start)
    {
        mapping values;
        mapping parameters = this.config["parameters"];


        for(int i = 1; i <= mappinglen(parameters); i++)
        {
            string name = mappingGetKey(parameters,i);
            mapping varaible = mappingGetValue(parameters,i);

            if(varaible["type"] == "dpe")
            {
                string dpe = varaible["value"];
                dyn_mixed paramValue;
                dpGetAsynch
                (
                    start
                    , makeDynString(dpe + ":_original.._value", dpe + ":_original.._stime", dpe + ":_original.._status64")
                    , paramValue
                );
                values[name] = paramValue;
            }
            else
            {
                values[name] = varaible["value"];
            }

        }
        return values;
    }

    private string GetScript(mapping paramValues)
    {
        string script = "";

        for(int i = 1; i <= mappinglen(paramValues); i++)
        {
            string name = mappingGetKey(paramValues, i);
            dyn_mixed var = mappingGetValue(paramValues, i);
            string definition = "anytype " + name + " = " +var[1]+";\n";
            script += definition;
        }
        try
        {
            script += "anytype main(){return "+ this.config["function"] +";}";
        }
        catch
        {
            throwError(getLastException());
        }
        return script;
    }


    private bit64 GetSumStatus64(mapping paramValues)
    {
        bit64 result;

        for(int i = 1; i <= mappinglen(paramValues); i++)
        {
            string name = mappingGetKey(paramValues,i);
            dyn_mixed data = mappingGetValue(paramValues,i);

            result = result | data[3];
        }
        return result;
    }

    private mapping MakeRelationDpeToParamName()
    {
        mapping relation;
        mapping params = this.config["parameters"];

        for(int i = 1; i <= mappinglen(params); i++)
        {
            string name = mappingGetKey(params,i);
            mapping varaible = mappingGetValue(params,i);

            if(varaible["type"] == "dpe")
            {
                relation[varaible["value"]] = name;
            }


        }

        return relation;
    }

    private string GetQueryString(time start, time end)
    {
        string query = QUERY_TEMPLATE;
        dyn_string dpesList = mappingKeys(dpeToParamName);

		string strTimeStart = FormatTimeToQuery(start);
		string strTimeEnd = FormatTimeToQuery(end);
    string dpes = "{" +strjoin(dpesList, ",") + "}";

		string remoteAdd;
		if(isDistributed())
		{
			remoteAdd =  " REMOTE '"+dpSubStr(dpesList[1], DPSUB_SYS)+"'";
		}

		strreplace(query, "{{REMOTE_ADD}}", remoteAdd);
		strreplace(query, "{{DPES}}", dpes);
		strreplace(query, "{{TIME_START}}", strTimeStart);
		strreplace(query, "{{TIME_END}}", strTimeEnd);

		return query;
    }

    private string FormatTimeToQuery(time timeToFormat)
    {
        return formatTime("%Y.%m.%d %H:%M:%S", timeToFormat);
    }


};
