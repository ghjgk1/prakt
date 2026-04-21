// ============================================================
//  MessagesList.ctl — список групп алармов проекта СКЛАД
//  Переопределяет конфиг из библиотеки SubAscada2/Messages
//  Одиночный * — корректный wildcard для dpQuery в WinCC OA
// ============================================================

//--------------------------------------------------------------------------------
//@public members
//--------------------------------------------------------------------------------
public const dyn_mapping MESSAGES = makeDynMapping(
  makeMapping(
    "ID",       "0",
    "PARENT_ID","",
    "NAME",     "Все аварии",
    "FILTERS",  makeDynString("System1:Conveyor*")
  ),
  makeMapping(
    "ID",       "1",
    "PARENT_ID","",
    "NAME",     "Конвейер 1",
    "FILTERS",  makeDynString("System1:Conveyor1*")
  ),
  makeMapping(
    "ID",       "2",
    "PARENT_ID","",
    "NAME",     "Конвейер 2",
    "FILTERS",  makeDynString("System1:Conveyor2*")
  )
);
