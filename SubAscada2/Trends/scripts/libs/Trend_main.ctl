// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author Danil
  @brief Общие функции для трендов
*/

//----------------------------------------------------------------------------------------
// Libraries used (#uses)

//----------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------
/**
	@brief Получение рандомного цвета для линий
	@version 0.1
	@date 2022-08-08
	@return цвет их набора g_Trend_curve_colors
*/

string TRCK_getRandomColorCurve()
{
  int	rnd = rand() % mappinglen(g_Trend_curve_colors) + 1; //+1 защита от нуля
  string color_curve = mappingGetValue(g_Trend_curve_colors, rnd);
  return color_curve;
}

//----------------------------------------------------------------------------------------
/**
	@brief Функция возвращает интревал выпуска материала
	@details Выполняет запрос в БД PostgreSQL в таблицу событий и возвращает время события
		материала
	@param dp точка данных по которой ищем
	@param matCode номер материала
	@param typeMat тип материала
	@version
	@date 2022-07-14
	@return startEndTimes массив времен
*/

dyn_time Trend_GetDatesMaterialCode(string dp, string matCode, string typeMat)
{
  string rollNumber = matCode;

  time end = getCurrentTime();
  time start = end - 7 * 24 * 60 * 60;
  dyn_time startAndEnd = getStartAndEnd(start, end, rollNumber);
  return startAndEnd;
}

private dyn_time getStartAndEnd(time start, time end, string target)
{
  time resultStart;
  time resultEnd;

  time tmp;
  dyn_int dynTmpInt;
  dyn_string names_dyn;
  dyn_string alloys_dyn;
  dyn_time startTime_dyn;
  dyn_time endTime_dyn;
  dyn_int count_dyn;
  dyn_float length_dyn;
  time tmp;
  string dpeRunMode = "System1:Process.Status.Report.Coil_Proccessed";
  string dpeLength = "System1:Process.Status.Line.Coil_length";
  string dpeRollName = "System1:Process.Status.Report.Coil_id_passport";
  string dpeAlloy = "System1:";

  dyn_bool val;
  dyn_time t;
  int ret;

  string roll = "";
  string alloy = "";
  time start_time;
  int start_time_int;
  float total_length = 0;
  bool isStarted = false;



  ret = dpGetPeriod(start, end, 1, dpeRunMode, val, t);
  int cnt = 0;

  if ((ret == -1) || (dynlen(val) == 0))
  {
    DebugN("dpGetPeriod Run_Mode caused an error or no values exist");
  }
  else
  {
    int i;
    //loop variable

    for (i = 1; i <= dynlen(val); i++)
    {
      if ((i == 1) && (val[i] == false))
        continue;

      if (val[i] == true)
      {
        if (!isStarted)
        {
          start_time = t[i];
          isStarted = true;

          ret = dpGetAsynch(t[i], dpeRollName, roll);

          if (ret == -1) roll = "";
        }
      }
      else
      {
        if (isStarted)
        {

          ret = dpGetAsynch(t[i]
                            , dpeLength, total_length
                           );

          if (ret == -1) total_length = 0;

          start_time_int = start_time;
          start_time = start_time_int;

          if (total_length > 500 && roll == target)
          {
            resultStart = start_time;
            resultEnd = t[i];
            cnt++;
          }

          isStarted = false;
        }

      }
    }
  }

  return resultStart == resultEnd ? makeDynTime() : makeDynTime(resultStart, resultEnd);
}
