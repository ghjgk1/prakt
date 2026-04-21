// Панель разделяющей линии
public const string MAIN_DATA_SEPARATING_LINE_PANEL = "Process/MainData/MainData_parts/SeparatingLine.xml";

// Ширина элемента
public const int MAIN_DATA_ELEMENT_WIDTH = 175;

// Список значений
public const string MAIN_DATA_VALUE_PANEL = "Process/MainData/MainData_parts/LabelUnit.xml";
public const int MAIN_DATA_VALUE_HEIGHT = 130;

// Режим
public const string MAIN_DATA_MODES_PANEL = "Process/MainData/MainData_parts/MainData_Mode.xml";
public const int MAIN_DATA_MODE_HEIGHT = 147;

// Список аварий
public const string MAIN_DATA_ALERTS_PANEL = "Process/MainData/MainData_parts/MainData_Alert.xml";
public const int MAIN_DATA_ALERT_HEIGHT = 25;

/*
  @brief Список блоков
  @details 1) Список значений; 2) Режим; 3) Список аварий
  @param ["PANEL"] путь к панели
  @param ["WIDTH"] ширина панели
  @param ["HEIGHT"] высота панели
  @param ["PARAMETERS"] $-параметры панели

  $-параметры списка значений
  @param $sysName имя системы
  @param $dpe точка днных
  @param $dpeError точка данных. Если приобретает значение 1, то панель окрашивается в красный цвет. Необязательный параметр, можно оставить пустым
  @param $label название
  @param $unit единица измерения

  $-параметры режима
  @param $sysName имя системы
  @param $dpeMode1..$dpeMode11 режим
  @param $dpeNumMode номер режима
  @param $dpeNormal нормальный останов
  @param $dpeFast быстрый останов
  @param $dpeEmerg аварийный останов

  $-параметры списка аварий
  @param $sysName имя системы
  @param $dpe точка данных. Авария отображается, если значение равно 1
  @param $text текст на панели
  */
public vector<dyn_mapping> MAIN_DATA_BLOCKS = makeVector(
      makeDynMapping(
        makeMapping("PANEL", MAIN_DATA_VALUE_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_VALUE_HEIGHT, "PARAMETERS",
                    makeDynString("$sysName:System1:", "$dpe:Process.Status.Uncoiler.F_spec", "$dpeError:", "$label:Натяжение\nна входе", "$unit:кг/мм2")),
        makeMapping("PANEL", MAIN_DATA_VALUE_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_VALUE_HEIGHT, "PARAMETERS",
                    makeDynString("$sysName:System1:", "$dpe:Process.Status.Stand.Speed", "$dpeError:", "$label:Скорость клети\n", "$unit:м/мин")),
        makeMapping("PANEL", MAIN_DATA_VALUE_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_VALUE_HEIGHT, "PARAMETERS",
                    makeDynString("$sysName:System1:", "$dpe:Process.Status.Soft_Stand.ZF1", "$dpeError:Rdy.Set_Roll.Shutdown.OK", "$label:Усилие\nпреднагрузки", "$unit:т")),
        makeMapping("PANEL", MAIN_DATA_VALUE_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_VALUE_HEIGHT, "PARAMETERS",
                    makeDynString("$sysName:System1:", "$dpe:Process.Status.Rewinder.F_spec", "$dpeError:", "$label:Натяжение\nна выходе", "$unit:кг/мм2")),
        makeMapping("PANEL", MAIN_DATA_VALUE_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_VALUE_HEIGHT, "PARAMETERS",
                    makeDynString("$sysName:System1:", "$dpe:Process.Status.Gauge.Thickness.value", "$dpeError:", "$label:Толщина", "$unit:мкм"))
      ),
      makeDynMapping(
        makeMapping("PANEL", MAIN_DATA_MODES_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_MODE_HEIGHT, "PARAMETERS", makeDynString(
                      "$sysName:System1:",
                      "$dpeMode1:Process.Status.Process.WR_Change",
                      "$dpeMode10:Process.Status.Process.Emerg_Stop",
                      "$dpeMode11:Process.Status.Process.Feed_Mode",
                      "$dpeMode2:Process.Status.Process.Mill_is_Stopped",
                      "$dpeMode3:Process.Status.Process.RollCleaning_Mode",
                      "$dpeMode4:Process.Status.Process.Run_Mode",
                      "$dpeMode5:Process.Status.Process.Hold_Mode",
                      "$dpeMode6:Process.Status.Process.Reg_STO",
                      "$dpeMode7:Process.Status.Process.Auto_slow",
                      "$dpeMode8:Process.Status.Process.Normal_Stop",
                      "$dpeMode9:Process.Status.Process.Fast_Stop",
                      "$dpeNumMode:Process.Status.Process.Num",
                      "$dpeEmerg:Process.Status.Process.Emerg_Stop",
                      "$dpeFast:Process.Status.Process.Fast_Stop",
                      "$dpeNormal:Process.Status.Process.Normal_Stop"))
      ),
      makeDynMapping(
        makeMapping("PANEL", MAIN_DATA_ALERTS_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_ALERT_HEIGHT, "PARAMETERS", makeDynString(
                      "$sysName:System1:", "$dpe:Faults.Comm.Faults.PLC_1_CommFlt", "$text:Связь PLC2-PLC1")),
        makeMapping("PANEL", MAIN_DATA_ALERTS_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_ALERT_HEIGHT, "PARAMETERS", makeDynString(
                      "$sysName:System1:", "$dpe:Faults.Comm.Faults.PLC_2_CommFlt", "$text:Связь PLC1-PLC2")),
        makeMapping("PANEL", MAIN_DATA_ALERTS_PANEL, "WIDTH", MAIN_DATA_ELEMENT_WIDTH, "HEIGHT", MAIN_DATA_ALERT_HEIGHT, "PARAMETERS", makeDynString(
                      "$sysName:System1:", "$dpe:Faults.Comm.Faults.SRV_PLC_All", "$text:Связь HMI-PLC"))
      )
    );
