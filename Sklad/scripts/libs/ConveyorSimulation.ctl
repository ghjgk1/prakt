/**
 * ConveyorSimulation.ctl
 * Реалистичная симуляция двух связанных конвейеров для склада.
 *
 * Что моделируется:
 * - плавный разгон/торможение привода (hzActual -> hzSetpoint)
 * - поток изделий Conveyor1 -> буфер -> Conveyor2
 * - состояния STARVED/BLOCKED по фактической загрузке
 * - счётчики сессии/общие и часы наработки
 */

string DP1;
string DP2;

const float  TICK_SEC           = 0.5;
const float  MAX_SPEED_ITEMS_PM = 60.0;
const int    BUFFER_MAX_DEFAULT = 15;   // fallback если DP.maxLevel не задан
const float  HZ_MIN_WORK        = 8.0;
const float  HZ_MAX_WORK        = 50.0;
const float  HZ_RAMP_PER_SEC    = 12.0;

global int   g_bufferMax = BUFFER_MAX_DEFAULT;

global bool  g_running1 = false;
global bool  g_error1   = false;
global float g_speed1   = 10.0; // изделия/мин (задание оператора)
global int   g_itemCount1 = 0;
global int   g_total1     = 0;
global float g_runHours1  = 0.0;
global float g_hzActual1  = 0.0;
global float g_hzSet1     = 0.0;
global float g_progress1  = 0.0;

global bool  g_running2 = false;
global bool  g_error2   = false;
global float g_speed2   = 10.0;
global int   g_itemCount2 = 0;
global int   g_total2     = 0;
global float g_runHours2  = 0.0;
global float g_hzActual2  = 0.0;
global float g_hzSet2     = 0.0;
global float g_progress2  = 0.0;

global int   g_buffer  = 0;   // единственный промежуточный буфер
global float g_accumRunSec1 = 0.0;
global float g_accumRunSec2 = 0.0;
global float g_addProgress1 = 0.0;

// Флаг мягкой паузы C1 из-за полного буфера (не авария, не оператор)
global bool  g_buf1Paused = false;

// dpConnect-обработчик: реагирует на изменение maxLevel в DP
void onBufferMaxLevel(string dp, int val)
{
  if (val > 0)
  {
    g_bufferMax = val;
    DebugTN("ConveyorSimulation: g_bufferMax обновлён из DP ->", g_bufferMax);
  }
}

main()
{
  DebugTN("ConveyorSimulation: >>> СТАРТ <<<");

  DP1 = getSystemName() + "Conveyor1";
  DP2 = getSystemName() + "Conveyor2";
  if (getSystemName() == "") { DP1 = "System1:Conveyor1"; DP2 = "System1:Conveyor2"; }

  syncFromDP(DP1, g_running1, g_error1, g_speed1, g_itemCount1, g_total1, g_runHours1);
  syncFromDP(DP2, g_running2, g_error2, g_speed2, g_itemCount2, g_total2, g_runHours2);

  // Читаем maxLevel из DP; если не задан (0) — используем дефолт
  int dpMaxLevel;
  dpGet("Buffer.level",    g_buffer,
        "Buffer.maxLevel", dpMaxLevel);
  if (g_buffer < 0) g_buffer = 0;
  if (dpMaxLevel > 0)
    g_bufferMax = dpMaxLevel;
  if (g_buffer > g_bufferMax) g_buffer = g_bufferMax;

  // Подписываемся на изменение maxLevel — оператор может менять на лету
  dpConnect("onBufferMaxLevel", "Buffer.maxLevel");

  g_hzSet1 = speedToHz(g_speed1);
  g_hzSet2 = speedToHz(g_speed2);

  dpSet(DP1 + ".control.start",         false,
        DP1 + ".control.stop",          false,
        DP1 + ".control.resetCounter",  false,
        DP1 + ".control.simulateError", false,
        DP1 + ".control.resetError",    false,
        DP1 + ".motor.hzSetpoint",      g_hzSet1,
        DP1 + ".motor.hzActual",        g_hzActual1);

  dpSet(DP2 + ".control.start",         false,
        DP2 + ".control.stop",          false,
        DP2 + ".control.resetCounter",  false,
        DP2 + ".control.simulateError", false,
        DP2 + ".control.resetError",    false,
        DP2 + ".motor.hzSetpoint",      g_hzSet2,
        DP2 + ".motor.hzActual",        g_hzActual2);

  DebugTN("ConveyorSimulation: буфер стартовый уровень=", g_buffer, "макс=", g_bufferMax);

  dpConnect("onErrorActive1", DP1 + ".status.errorActive");
  dpConnect("onErrorActive2", DP2 + ".status.errorActive");

  dpConnect("onStart1",      DP1 + ".control.start");
  dpConnect("onStop1",       DP1 + ".control.stop");
  dpConnect("onSpeed1",      DP1 + ".control.speed");
  dpConnect("onReset1",      DP1 + ".control.resetCounter");
  dpConnect("onSimError1",   DP1 + ".control.simulateError");
  dpConnect("onResetError1", DP1 + ".control.resetError");

  dpConnect("onStart2",      DP2 + ".control.start");
  dpConnect("onStop2",       DP2 + ".control.stop");
  dpConnect("onSpeed2",      DP2 + ".control.speed");
  dpConnect("onReset2",      DP2 + ".control.resetCounter");
  dpConnect("onSimError2",   DP2 + ".control.simulateError");
  dpConnect("onResetError2", DP2 + ".control.resetError");

  while (true)
  {
    delay(0, (int)(TICK_SEC * 1000.0));
    cycle();
  }
}

void cycle()
{
  tickConveyor1(TICK_SEC);
  tickConveyor2(TICK_SEC);
  publishState();
}

void syncFromDP(string dp, bool &running, bool &error, float &speed, int &itemCount, int &total, float &runHours)
{
  dpGet(dp + ".status.running",          running,
        dp + ".status.errorActive",      error,
        dp + ".control.speed",           speed,
        dp + ".counters.itemCount",      itemCount,
        dp + ".counters.totalProcessed", total,
        dp + ".counters.runHours",       runHours);
  speed = clampf(speed, 1.0, MAX_SPEED_ITEMS_PM);
}

void onStart1(string dp, bool val)
{
  if (!val) return;
  dpSet(DP1 + ".control.start", false);
  DebugTN("ConveyorSimulation: onStart1 triggered, g_error1=", g_error1);
  if (!canStart(DP1, g_error1)) return;

  g_running1 = true;
  dpSet(DP1 + ".status.running", true);
  DebugTN("ConveyorSimulation: Conveyor1 STARTED, g_running1=true");
}

void onStop1(string dp, bool val)
{
  if (!val) return;
  dpSet(DP1 + ".control.stop", false);
  g_running1 = false;
  g_buf1Paused = false;  // оператор остановил — сбрасываем паузу
  dpSet(DP1 + ".status.running", false,
        DP1 + ".status.errorMessage", "Остановлен оператором");
}

void onSpeed1(string dp, float val)
{
  if (val <= 0.0 || val > MAX_SPEED_ITEMS_PM) return;
  g_speed1 = val;
  g_hzSet1 = speedToHz(g_speed1);
  dpSet(DP1 + ".motor.hzSetpoint", g_hzSet1);
}

void onReset1(string dp, bool val)
{
  if (!val) return;
  dpSet(DP1 + ".control.resetCounter", false);
  g_itemCount1 = 0;
  dpSet(DP1 + ".counters.itemCount", 0);
}

void onSimError1(string dp, bool val)
{
  if (!val) return;
  dpSet(DP1 + ".control.simulateError", false);
  if (!g_error1) triggerError(DP1, 1, "Искусственная ошибка оператора");
}

void onResetError1(string dp, bool val)
{
  if (!val) return;
  dpSet(DP1 + ".control.resetError", false);
  clearError(DP1, g_error1, g_running1, g_hzActual1, 1);
}

void onStart2(string dp, bool val)
{
  if (!val) return;
  dpSet(DP2 + ".control.start", false);
  DebugTN("ConveyorSimulation: onStart2 triggered, g_error2=", g_error2);
  if (!canStart(DP2, g_error2)) return;

  g_running2 = true;
  dpSet(DP2 + ".status.running", true);
  DebugTN("ConveyorSimulation: Conveyor2 STARTED, g_running2=true");
}

void onStop2(string dp, bool val)
{
  if (!val) return;
  dpSet(DP2 + ".control.stop", false);
  g_running2 = false;
  dpSet(DP2 + ".status.running", false,
        DP2 + ".status.errorMessage", "Остановлен оператором");
}

void onSpeed2(string dp, float val)
{
  if (val <= 0.0 || val > MAX_SPEED_ITEMS_PM) return;
  g_speed2 = val;
  g_hzSet2 = speedToHz(g_speed2);
  dpSet(DP2 + ".motor.hzSetpoint", g_hzSet2);
}

void onReset2(string dp, bool val)
{
  if (!val) return;
  dpSet(DP2 + ".control.resetCounter", false);
  g_itemCount2 = 0;
  dpSet(DP2 + ".counters.itemCount", 0);
}

void onSimError2(string dp, bool val)
{
  if (!val) return;
  dpSet(DP2 + ".control.simulateError", false);
  if (!g_error2) triggerError(DP2, 2, "Искусственная ошибка оператора");
}

void onResetError2(string dp, bool val)
{
  if (!val) return;
  dpSet(DP2 + ".control.resetError", false);
  clearError(DP2, g_error2, g_running2, g_hzActual2, 2);
}

void onErrorActive1(string dp, bool val)
{
  g_error1 = val;
  if (val) g_buf1Paused = false;  // авария снимает паузу — статус управляет аварийный сценарий
}
void onErrorActive2(string dp, bool val) { g_error2 = val; }

void tickConveyor1(float dtSec)
{
  // Порог предупреждения (90%)
  int warnLevel = (int)(g_bufferMax * 0.9);
  if (warnLevel < 1) warnLevel = 1;

  // Автовозобновление: сначала проверяем выход из паузы, потом уже вход 
  if (g_buf1Paused && g_buffer < g_bufferMax)
  {
    g_buf1Paused = false;
    DebugTN("ConveyorSimulation: C1 возобновление — буфер освободился");
  }

  // Автопауза: буфер полон (только если не в паузе уже)
  if (g_running1 && !g_error1 && !g_buf1Paused && g_buffer >= g_bufferMax)
  {
    g_buf1Paused = true;
    DebugTN("ConveyorSimulation: C1 мягкая пауза — буфер полон");
  }

  // Вычисляем targetHz: 0 если остановлен / ошибка / пауза
  float targetHz = (g_running1 && !g_error1 && !g_buf1Paused) ? g_hzSet1 : 0.0;
  g_hzActual1 = rampHz(g_hzActual1, targetHz, dtSec);

  // Статусное сообщение при паузе / остановке
  if (!g_running1 || g_error1)
    return;

  if (g_buf1Paused)
  {
    dpSet(DP1 + ".status.errorMessage", "Линия 1: ПАУЗА — буфер полон (" + g_buffer + "/" + g_bufferMax + ")");
    return;
  }

  // --- Рабочий тик ---
  g_accumRunSec1 += dtSec;
  if (g_accumRunSec1 >= 30.0) { g_runHours1 += g_accumRunSec1 / 3600.0; g_accumRunSec1 = 0.0; }

  // Скорость считается напрямую от задания оператора, Hz используется только
  // для визуального разгона (чтобы полосы ленты двигались), но не для счётчика.
  // Так снимается проблема нулевого effectiveRate при начальном разгоне.
  float effectiveRate = g_speed1;

  int prevWhole1 = (int)g_progress1;
  g_progress1 += (effectiveRate / 60.0) * dtSec;
  int newWhole1  = (int)g_progress1;

  if (newWhole1 > prevWhole1)
  {
    g_buffer++;
    g_itemCount1++;
    g_total1++;
    if (g_progress1 > 10000.0) g_progress1 -= 10000.0;
  }

  // Статус: норма / предупреждение
  if (g_buffer >= warnLevel)
    dpSet(DP1 + ".status.errorMessage", "Линия 1: работает — буфер заполняется (" + g_buffer + "/" + g_bufferMax + ")");
  else
    dpSet(DP1 + ".status.errorMessage", "Линия 1: работает");
}

void tickConveyor2(float dtSec)
{
  float targetHz = (g_running2 && !g_error2) ? g_hzSet2 : 0.0;
  g_hzActual2 = rampHz(g_hzActual2, targetHz, dtSec);

  if (!(g_running2 && !g_error2)) return;

  g_accumRunSec2 += dtSec;
  if (g_accumRunSec2 >= 30.0) { g_runHours2 += g_accumRunSec2 / 3600.0; g_accumRunSec2 = 0.0; }

  // Если буфер пуст — ждём появления товара
  if (g_buffer <= 0)
  {
    dpSet(DP2 + ".status.errorMessage", "Линия 2: ОЖИДАНИЕ (Буфер пуст)");
    return;
  }

  float speedFraction = (g_hzSet2 > 0.0) ? (g_hzActual2 / g_hzSet2) : 0.0;
  if (speedFraction > 1.0) speedFraction = 1.0;
  float effectiveRate = g_speed2 * speedFraction; // items/min

  int prevWhole2 = (int)g_progress2;
  g_progress2 += (effectiveRate / 60.0) * dtSec;
  int newWhole2  = (int)g_progress2;

  if (newWhole2 > prevWhole2 && g_buffer > 0)
  {
    g_buffer--;
    g_itemCount2++;
    g_total2++;
    if (g_progress2 > 10000.0) g_progress2 -= 10000.0;
  }

  // Замораживаем у границы если буфер пуст
  if (g_buffer <= 0)
  {
    float nextWhole2 = (float)((int)g_progress2 + 1);
    if (g_progress2 >= nextWhole2 - 0.01) g_progress2 = nextWhole2 - 0.01;
  }

  dpSet(DP2 + ".status.errorMessage", "Линия 2: работа (Буфер: " + g_buffer + "/" + g_bufferMax + ")");
}

void publishState()
{
  // progress в ДП — дробная часть накопленного счётчика [0.0, 1.0).
  // g_progress хранит непрерывно растущее значение; frac() даёт позицию
  // коробки на ленте без потери информации при сбросе счётчика.
  float pub1 = g_progress1 - (int)g_progress1;
  float pub2 = g_progress2 - (int)g_progress2;

  dpSet(DP1 + ".status.running",      g_running1,
        DP1 + ".status.progress",     pub1,
        DP1 + ".motor.hzActual",      g_hzActual1,
        DP1 + ".motor.hzSetpoint",    g_hzSet1,
        DP1 + ".counters.itemCount",  g_itemCount1,
        DP1 + ".counters.totalProcessed", g_total1,
        DP1 + ".counters.runHours",   g_runHours1,
        "Buffer.level",               g_buffer);

  dpSet(DP2 + ".status.running",      g_running2,
        DP2 + ".status.progress",     pub2,
        DP2 + ".motor.hzActual",      g_hzActual2,
        DP2 + ".motor.hzSetpoint",    g_hzSet2,
        DP2 + ".counters.itemCount",  g_itemCount2,
        DP2 + ".counters.totalProcessed", g_total2,
        DP2 + ".counters.runHours",   g_runHours2);
}

bool canStart(string dp, bool localError)
{
  bool dpError;
  int ackState;
  dpGet(dp + ".status.errorActive", dpError,
        dp + ".status.errorActive:_alert_hdl.._ack_state", ackState);

  DebugTN("ConveyorSimulation: canStart dp=", dp, "localError=", localError, "dpError=", dpError, "ackState=", ackState);

  if (dpError || localError)
  {
    dpSet(dp + ".status.errorMessage", "ПУСК отклонен: сначала сбросьте ошибку");
    return false;
  }

  // Разрешаем запуск только при отсутствии неквитированного аларма.
  if (ackState != 0)
  {
    dpSet(dp + ".status.errorMessage", "ПУСК отклонен: квитируйте аларм в таблице");
    return false;
  }
  return true;
}

void clearError(string dp, bool &gErr, bool &gRun, float &hzActual, int num)
{
  if (!gErr)
  {
    DebugTN("ConveyorSimulation: Conveyor" + num + " — ошибки нет");
    return;
  }

  gErr = false;
  gRun = false;
  hzActual = 0.0;

  dpSetWait(dp + ".status.errorActive",  false,
            dp + ".status.running",      false,
            dp + ".motor.hzActual",      0.0,
            dp + ".status.errorMessage", "Ошибка сброшена. Квитируйте аларм для запуска.");
}

void maybeRaiseRandomError(string dp, int num, bool &gErr, bool &gRun, float hzActual, bool isBlocked)
{
  if (gErr || !gRun) return;

  int riskPermille = 1; // 0.1%
  if (hzActual > 45.0) riskPermille += 2;
  if (isBlocked)       riskPermille += 2;

  if ((rand() % 1000) < riskPermille)
  {
    triggerError(dp, num, "");
    gErr = true;
    gRun = false;
  }
}

void triggerError(string dp, int num, string forcedMsg)
{
  string msg = forcedMsg;
  if (msg == "")
  {
    dyn_string errors;
    dynAppend(errors, "Застревание товара на секции " + (int)(rand() % 8 + 1));
    dynAppend(errors, "Перегрев привода: температура " + (int)(rand() % 20 + 70) + " C");
    dynAppend(errors, "Пробуксовка ленты");
    dynAppend(errors, "Нет сигнала от датчика присутствия");
    msg = "К" + num + ": " + errors[rand() % dynlen(errors) + 1];
  }

  dpSetWait(dp + ".status.running",      false,
            dp + ".status.errorMessage", msg,
            dp + ".motor.hzActual",      0.0,
            dp + ".status.errorActive",  true);
}

float clampf(float v, float minV, float maxV)
{
  if (v < minV) return minV;
  if (v > maxV) return maxV;
  return v;
}

float speedToHz(float speedItemsPm)
{
  float speed = clampf(speedItemsPm, 1.0, MAX_SPEED_ITEMS_PM);
  return HZ_MIN_WORK + (speed - 1.0) * (HZ_MAX_WORK - HZ_MIN_WORK) / (MAX_SPEED_ITEMS_PM - 1.0);
}

float hzToItemsPerMin(float hz)
{
  if (hz <= HZ_MIN_WORK) return 0.0;
  return (hz - HZ_MIN_WORK) * (MAX_SPEED_ITEMS_PM / (HZ_MAX_WORK - HZ_MIN_WORK));
}

float rampHz(float current, float target, float dtSec)
{
  float delta = HZ_RAMP_PER_SEC * dtSec;
  if (current < target) return (current + delta > target) ? target : current + delta;
  if (current > target) return (current - delta < target) ? target : current - delta;
  return current;
}
