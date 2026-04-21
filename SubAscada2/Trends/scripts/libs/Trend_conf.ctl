// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
	@author Danil Akhmatdinov
	@bref Определение основных переменных и констант трендов
*/
//переменная позволяет считывать исторические данные в трендах непосредственно из базы данных
global const bool TREND_DRAW_BY_CALCULATION = true;
//Интервал времени в секундах, через который происходит обновление отображаемых на тренде значений при обращении к базе данных
global const int TREND_TIME_UPDATE = 5;
//коэффициент, указывающий, во сколько раз количество значений должно превышать значение "ширины" тренда, чтобы включилась логика оптимизации
global const int TREND_OPTIMIZATION_ACTIVATION_RATIO = 3;
//Определяет, следует ли усреднять булевские значения при построении тренда
global const bool TREND_AVERAGE_BOOLEAN_VALUES = false;
// Определяет, следует ли выполнять прямое чтение данных из NGA во время выполнения сценария
global const bool TREND_USE_NGA_DIRECT_READ = true;
//Флаг, сигнализирующий изменение масштаба по оси значений пользователем, изменяется скриптом
global bool TREND_CURVE_SCALED = true;

///Массив цветов линий для графиков
global const mapping g_Trend_curve_colors = makeMapping(
	"TmkTrend_lilac"		,"{198, 62, 255}"
	,"TmkTrend_Purple"		,"{211, 60, 139}"
	,"TmkTrend_Pink"		,"{255, 74, 100}"
	,"TmkTrend_Red"			,"{213, 57, 67}"
	,"TmkTrend_Orange"		,"{235, 102, 8}"
	,"TmkTrend_Lemon"		,"{255, 176, 0}"
	,"TmkTrend_Lime"		,"{187, 255, 0}"
	,"TmkTrend_Green"		,"{33, 170, 0}"
	,"TmkTrend_Grass"		,"{0, 168, 140}"
	,"TmkTrend_Mint"		,"{6, 234, 190}"
	,"TmkTrend_Ice"			,"{51, 237, 242}"
	,"TmkTrend_Skyblue"		,"{49, 193, 244}"
	,"TmkTrend_Blue"		,"{45, 131, 232}"
	,"TmkTrend_Aquamarine"	,"{46, 85, 229}"
	,"TmkTrend_Plum"		,"{117, 48, 226}"
);

//переменная для хранения статуса профиля трендов: общие или пользовательские
global int profile_trend;
///переменная для хранения выставленных настроек в тренде
global mapping g_trend_displayProperty;
///маска по умолчанию для имен кривых
global const string TREND_MASK_DPE = "{dpName}";
///устанавливать ли фильтр на дерево точек данных в окне трендов
global const bool TREND_IS_FILTERED_DPTREE = FALSE;
//добавлять ли в дерево точек данных связанные DP
global const bool TREND_INTERCONNECT_DP_TREE_ENABLE = FALSE;

global mapping m_curvesTrend;
/// параметры вида линии тренда
global const int TREND_POINT_NONE				= 0;
global const int TREND_POINT_RECT				= 1; //(rectangles)
global const int TREND_POINT_X					= 2; //(x signs)
global const int TREND_POINT_PLUS				= 3; //(+ signs)
global const int TREND_POINT_STAR				= 4; //(stars)
global const int TREND_POINT_CIRCLE				= 5; //(circles)
global const int TREND_POINT_TRIANGLE			= 6; //(triangles)
global const int TREND_POINT_FILLED_CIRCLE		= 7; //(filled circles)
global const int TREND_POINT_FILLED_TRIANGLE	= 8; //(filled triangles)
///по умолчанию
global const int TREND_POINT_DEFAULT			= TREND_POINT_NONE;

global const int TREND_CURVE_TYPE_POINTS		= 0;
global const int TREND_CURVE_TYPE_STEPS			= 1;
global const int TREND_CURVE_TYPE_LINEAR		= 2;
global const int TREND_CURVE_TYPE_EVENT			= 4;

global const int TREND_CURVE_FILLED_NONE		= 0;
global const int TREND_CURVE_FILLED_AXIS			= 1;
global const int TREND_CURVE_FILLED_REFVALUE		= 2;
///период трендов по умолчанию
global const int TREND_TIME_DURATION			= 3*60*60;
/// массив типов данных которые могут выводиться на тренды
global const dyn_int  TREND_ATTRTYPE_FORTREND	=	makeDynInt(
	BOOL_VAR
	,INT_VAR
	,LONG_VAR
	,ULONG_VAR
	,FLOAT_VAR
	,UINT_VAR
	);

///настройки тренда по дефолту
const mapping trend_defaultProp = makeMapping(
	"curveType", TREND_CURVE_TYPE_STEPS
	,"curveLeader", ""
	,"pointType", TREND_POINT_CIRCLE
	,"propEvent", makeMapping()
	,"autoScale", false
	,"maxVal", 100
	,"dpe", ""
	,"color", g_Trend_curve_colors["TmkTrend_lilac"]
	,"minVal", 0
	,"curveFilled", TREND_CURVE_FILLED_NONE
	,"refValue", "0.0"
	);


/**
@brief Ограничения периода просмотра трендов
@details Установка константных значений
@author Субботина А.С.
@date 19.06.2025
*/
global const bool TREND_IGNORE_MAX_PERIOD = FALSE;
global const int TREND_MAX_PERIOD_IN_DAYS = 3;

/**
@brief Поиск по материалу
@details Отображение типа материала для соответствующей ноды
*/
global const mapping TREND_TYPE_MAT = makeMapping(
                                        "melt", makeDynString("*")    //плавка
                                        , "batch", makeDynString("*")    //партия
                                        , "billet", makeDynString("SINT3.T3:UGPT.CHS*", "SINT3.T3:UGPT.RHF*") //заготовка
                                        , "multiple", makeDynString("SINT3.T3:UGPT.CTM1*", "SINT3.T3:UGPT.SM*") //крата
                                        , "shell", makeDynString("SINT3.T3:UGPT.PCM*") //гильза
                                        , "pipe", makeDynString("SINT3.T3:UOT.CTMG*") //труба
                                        , "rolling_pipe", makeDynString("SINT3.T3:UGPT.RCM*") //прокатанная труба
                                        , "rough_pipe", makeDynString("SINT3.T3:UGPT.HRM*", "SINT3.T3:UGPT.CTM2*")); //черновая труба

/**
@brief Поиск по материалу
@details Имя элемента в каскадном меню
*/
global const mapping TREND_TYPE_MAT_NAME = makeMapping(
      "melt", "Плавка"
      , "batch", "Партия"
      , "billet", "Заготовка"
      , "multiple", "Крата"
      , "shell", "Гильза"
      , "pipe", "Труба"
      , "rolling_pipe", "Прокатанная труба"
      , "rough_pipe", "Черновая труба");


