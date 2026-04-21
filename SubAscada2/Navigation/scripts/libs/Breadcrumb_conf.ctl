public const int STATUS_BAR_HEIGHT = 50;
public const string STATUS_BAR_PANEL = "Breadcrumb/StatusBar.xml";

/*
  @brief Список строк индикаторов
  @param ["PANEL"] путь к панели строки индикаторов
  @param ["WIDTH"] ширина строки индикаторов
  @param ["HEIGHT"] высота строки индикаторов
  @param ["PARAMETERS"] $-параметры панели
  @param $title название строки индикаторов, ключ к маппингу STATUS_BAR_NAME_TO_PROPERTIES
  @param $flyoutWidth ширина всплывающего окна
  */
public dyn_mapping STATUS_BARS = makeDynMapping(
    makeMapping("PANEL", STATUS_BAR_PANEL, "WIDTH", 300, "HEIGHT", STATUS_BAR_HEIGHT, "PARAMETERS", makeDynString("$title:Аварийный останов", "$flyoutWidth:400")),
    makeMapping("PANEL", STATUS_BAR_PANEL, "WIDTH", 185, "HEIGHT", STATUS_BAR_HEIGHT, "PARAMETERS", makeDynString("$title:HMI", "$flyoutWidth:275")),
    makeMapping("PANEL", STATUS_BAR_PANEL, "WIDTH", 130, "HEIGHT", STATUS_BAR_HEIGHT, "PARAMETERS", makeDynString("$title:PLC", "$flyoutWidth:225")),
    makeMapping("PANEL", STATUS_BAR_PANEL, "WIDTH", 244, "HEIGHT", STATUS_BAR_HEIGHT, "PARAMETERS", makeDynString("$title:Приводы", "$flyoutWidth:400")),
    makeMapping("PANEL", STATUS_BAR_PANEL, "WIDTH", 320, "HEIGHT", STATUS_BAR_HEIGHT, "PARAMETERS", makeDynString("$title:Вспомогательные системы", "$flyoutWidth:400")),
    makeMapping("PANEL", "Breadcrumb/Date.xml", "WIDTH", 243, "HEIGHT", STATUS_BAR_HEIGHT, "PARAMETERS", makeDynString()));

private const string FAULT_COLORS = "ASC_Green,ASC_Red";
private const string ALARM_COLORS = "ASC_Green,ASC_Yellow";
private const string STATES_COLORS = "ASC_Gray,ASC_Green,ASC_Red,ASC_Yellow";
private const string FAULT_INVERT_COLORS = "ASC_Red,ASC_Green";

/*
  @brief Свойства строк индикаторов
  @param ["BREADCRUMB_TITLE"] название, которое отображается в строке индикаторов
  @param ["FLYOUT_TITLE"] заголовок всплывающего окна
  @param ["STATES"] список индикаторов.
  @param ["TEXT"] полное название индикатора
  @param ["COLORS"] список цветов индикатора. Можно написать свой вариант: перечислить названия цветов через запятую
            <название цвета 0>,<название цвета 1>..<название цвета n>
            или выбрать из вариантов цветов выше
  */
public mapping STATUS_BAR_NAME_TO_PROPERTIES = makeMapping(
      "HMI", makeMapping(
        "BREADCRUMB_TITLE", "HMI",
        "FLYOUT_TITLE", "HMI",
        "STATES", makeDynMapping(
          makeMapping("DPE", "Faults.Comm.Faults.SRV1_PLC1_CommFlt", "TEXT", "Связь Сервера 1 с PLC1", "COLORS", FAULT_COLORS),
          makeMapping("DPE", "Faults.Comm.Faults.SRV1_PLC2_CommFlt", "TEXT", "Связь Сервера 1 с PLC2", "COLORS", FAULT_COLORS),
          makeMapping("DPE", "Faults.Comm.Faults.SRV2_PLC1_CommFlt", "TEXT", "Связь Сервера 2 с PLC1", "COLORS", FAULT_COLORS),
          makeMapping("DPE", "Faults.Comm.Faults.SRV2_PLC2_CommFlt", "TEXT", "Связь Сервера 2 с PLC2", "COLORS", FAULT_COLORS))),
      "PLC", makeMapping(
        "BREADCRUMB_TITLE", "PLC",
        "FLYOUT_TITLE", "PLC",
        "STATES", makeDynMapping(
          makeMapping("DPE", "Faults.Comm.Faults.PLC_1_CommFlt", "TEXT", "Связь PLC2 с PLC1", "COLORS", FAULT_COLORS),
          makeMapping("DPE", "Faults.Comm.Faults.PLC_2_CommFlt", "TEXT", "Связь PLC1 с PLC2", "COLORS", FAULT_COLORS))),
      "Приводы", makeMapping(
        "BREADCRUMB_TITLE", "Приводы",
        "FLYOUT_TITLE", "Приводы",
        "STATES", makeDynMapping(
          makeMapping("DPE", "LED.A4", "TEXT", "Привод разматывателя основного", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.A2", "TEXT", "Привод разматывателя дублирующего", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.W3", "TEXT", "Привод клети", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.A7", "TEXT", "Привод наматывателя (Master)", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.A8", "TEXT", "Привод наматывателя (Slave)", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.A10", "TEXT", "Привод ролика плоскостности", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.A10_DeflectorRoll", "TEXT", "Привод ролика огибного", "COLORS", STATES_COLORS))),
      "Аварийный останов", makeMapping(
        "BREADCRUMB_TITLE", "Авар останов",
        "FLYOUT_TITLE", "Аварийный останов",
        "STATES", makeDynMapping(
          makeMapping("DPE", "Lock.Emerg_Stop.C1", "TEXT", "Пульт +С1(2) - Стан", "COLORS", FAULT_INVERT_COLORS),
          makeMapping("DPE", "Lock.Emerg_Stop.C2", "TEXT", "Пульт +С2 - Стан", "COLORS", FAULT_INVERT_COLORS),
          makeMapping("DPE", "Lock.Emerg_Stop.C4", "TEXT", "Пульт +С4 - Помещение гидростанций", "COLORS", FAULT_INVERT_COLORS),
          makeMapping("DPE", "Lock.Emerg_Stop.C5", "TEXT", "Пульт +С4 - Помещение гидростанций СОЖ", "COLORS", FAULT_INVERT_COLORS),
          makeMapping("DPE", "Lock.Emerg_Stop.M5", "TEXT", "Шкаф =M+5 - ПСУ", "COLORS", FAULT_INVERT_COLORS),
          makeMapping("DPE", "Lock.Emerg_Stop.W", "TEXT", "Шкаф входа клети +W - ПСУ", "COLORS", FAULT_INVERT_COLORS))),
      "Вспомогательные системы", makeMapping(
        "BREADCRUMB_TITLE", "Вспом сист",
        "FLYOUT_TITLE", "Вспомогательные системы",
        "STATES", makeDynMapping(
          makeMapping("DPE", "LED.HSL", "TEXT", "ГНД", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.HSH", "TEXT", "ГВД", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.Coolant", "TEXT", "СОЖ", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.Gear_Lube", "TEXT", "Редукторная смазка", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.Aux", "TEXT", "Вспом. устройства приводов DCM", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.Alarm", "TEXT", "Электрическое предупреждение", "COLORS", ALARM_COLORS),
          makeMapping("DPE", "LED.Fault", "TEXT", "Электрическая неисправность", "COLORS", FAULT_COLORS),
          makeMapping("DPE", "LED.Hyd_Lub", "TEXT", "Неисправность гидравлики и/или смазки", "COLORS", FAULT_COLORS),
          makeMapping("DPE", "LED.Exhaust", "TEXT", "Режим работы вентиляторов отсоса испарений", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.REBS", "TEXT", "Режим работы системы REBS", "COLORS", STATES_COLORS),
          makeMapping("DPE", "LED.Pneumo", "TEXT", "Режим работы пневматической системы", "COLORS", STATES_COLORS))));
