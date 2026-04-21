// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
 * @file ActionsAudit_controller.ctl
 * @brief
 * @version 0.1
 * @copyright Copyright (c) 2023
 * @author D
 * @defgroup ActionsAudit
 * @date 2024-06-20
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)
//--------------------------------------------------------------------------------
#uses "ActionsAudit_conf"
#uses "application/services/tree_view/Secur_SetShapePropertyService"
//--------------------------------------------------------------------------------
// Variables and Constants
//--------------------------------------------------------------------------------

/**
 * @brief Регистрировать только события из массива ACTIONSAUDIT_EVENTCODES
*/
const bool ACTIONSAUDIT_REGONLYFROMLIST = true;

/**
 * @brief Массив кодов событий, для каждого из которых можно указать  CategoryIS: ActionsAudit_category,
                                                                      ModuleName: Secur_Credentials,
                                                                      Description: string,
                                                                      EventPriority: int,
                                                                      IsActive: bool   - Необязательное поле
*/
// const mapping ACTIONSAUDIT_EVENTCODES = makeMapping(
//     "CM_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::General
//                                                                         ,"Description", "Авторизация пользователя {{user}} в системе {{ui}}"
//                                                                         ,"EventPriority", 0),
//                                                     "CM_0002", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::General
//                                                                         ,"Description", "Выход пользователя {{user}} из системы {{ui}}"
//                                                                         ,"EventPriority", 0),
//
//                                                     "DM_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Изменение уставки: \"{{dp}}\" = \"{{value}}\""
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0002", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Добавление модели: \"{{name}}\""
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0003", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Удаление модели: \"{{name}}\""
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0004", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Добавление представления: {{cnsid}}"
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0005", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Исключение представления: {{cnsid}}"
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0006", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Добавление ноды: {{cnsid}}"
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0007", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Исключение ноды: {{cnsid}}"
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0008", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Редактирование свойства {{cnsid}}: {{property}} = {{value}}"
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0009", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Изменение порядка вверх: {{cnsid}}"
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0010", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Изменение порядка вниз: {{cnsid}}"
//                                                                         ,"EventPriority", 0),
//                                                     "DM_0011", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::DigitModel
//                                                                         ,"Description", "Применение конфигурации JSON: {{name}}"
//                                                                         ,"EventPriority", 0),
//
//                                                     "TR_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Создание тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0002", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Удаление тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0003", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Сохранение тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0004", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Изменение имени тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0005", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Создание пользовательского тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0006", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Удаление пользовательского тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0007", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Сохранение пользовательского тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0008", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Изменение имени пользовательского тренда {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0009", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Применение конфигурации JSON {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0010", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Печать данных {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "TR_0011", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Trend
//                                                                         ,"Description", "Запрос большого объема данных {{name}} под номером {{num}} за {{days}} дней"
//                                                                         ,"EventPriority", 0),
//
//                                                     "AT_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Создание таблицы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0002", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Удаление таблицы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0003", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Редактирование таблицы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0004", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Изменение имени таблицы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0005", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Изменение уровня доступа {{level}} таблицы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0006", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Изменение имени группы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0007", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Перенос таблицы {{name}} под номером {{num}} в новую группу"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0008", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Сохранение таблиц {{name}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0009", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Выгрузка данных из таблицы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0010", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Печать данных из таблицы {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "AT_0011", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Tables
//                                                                         ,"Description", "Запрос большого объема данных из таблицы {{name}} под номером {{num}}. {{count}} записей"
//                                                                         ,"EventPriority", 0),
//
//                                                     "MS_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Messages
//                                                                         ,"Description", "Запрос большого объема данных. {{count}} записей"
//                                                                         ,"EventPriority", 0),
//
//                                                     "RP_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Reports
//                                                                         ,"Description", "Создание отчета {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "RP_0002", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Reports
//                                                                         ,"Description", "Удаление отчета {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//                                                     "RP_0003", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Reports
//                                                                         ,"Description", "Редактирование отчета {{name}}"
//                                                                         ,"EventPriority", 0),
//                                                     "RP_0004", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Reports
//                                                                         ,"Description", "Просмотр отчета {{name}} под номером {{num}}"
//                                                                         ,"EventPriority", 0),
//
//                                                     "EV_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Создание шаблона события {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0002", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Удаление шаблона события {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0003", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Сохранение шаблона события {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0004", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Изменение статуса запуска события {{dp}}: {{status}}"
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0005", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Перезапуск события {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0006", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Применение конфигурации JSON {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0007", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Предпросмотр: запуск. DP - {{dp}}, element - {{element}}. Фильтр с {{start_time}} по {{end_time}}."
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0008", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Предпросмотр: сохранение в БД. DP - {{dp}}, element - {{element}}. Фильтр с {{start_time}} по {{end_time}}."
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0009", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Предпросмотр: отправка телеграммы в начале события. DP - {{dp}}, element - {{element}}. Фильтр с {{start_time}} по {{end_time}}."
//                                                                         ,"EventPriority", 0),
//                                                     "EV_0010", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Events
//                                                                         ,"Description", "Предпросмотр: отправка телеграммы в конце события. DP - {{dp}}, element - {{element}}. Фильтр с {{start_time}} по {{end_time}}."
//                                                                         ,"EventPriority", 0),
//
//                                                     "NT_0001", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Notifications
//                                                                         ,"Description", "Создание шаблона оповещения {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "NT_0002", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Notifications
//                                                                         ,"Description", "Удаление шаблона оповещения {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "NT_0003", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Notifications
//                                                                         ,"Description", "Сохранение шаблона оповещения {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "NT_0004", makeMapping("CategoryIS", ActionsAudit_category::UserActions
//                                                                         ,"ModuleName", Secur_Credentials::Notifications
//                                                                         ,"Description", "Изменение статуса запуска оповещения {{dp}}"
//                                                                         ,"EventPriority", 0),
//
//                                                     "IS_0001", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Превышено количество попыток входа пользователя: {{user}}"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0002", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Неуспешная попытка входа пользователя: {{login}}"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0003", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Изменение настроек регистрации действий пользователя"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0004", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Изменение политик пароля"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0005", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Нарушение целостности файлов в количестве {{count}}. DP - {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0006", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Отключение контроля целостности файлов. DP - {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0007", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Включение контроля целостности файлов. DP - {{dp}}"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0008", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Авторизация пользователя {{user}} в системе {{ui}}"
//                                                                         ,"EventPriority", 0),
//                                                     "IS_0009", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Выход пользователя {{user}} из системы {{ui}}"
//                                                                         ,"EventPriority", 0),
//
//                                                     "US_0001", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Блокировка пользователя {{user}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0002", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Разблокировка пользователя {{user}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0003", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Создание пользователя {{user}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0004", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Изменение настроек пользователя {{user}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0005", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Изменение индивидуальных свойств пользователя {{user}}: {{property}} = {{value}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0006", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Изменение групп пользователя {{user}}: {{property}} = {{value}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0007", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Удаление пользователя {{user}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0008", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Смена пароля пользователя {{user}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0009", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Создание группы {{group}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0010", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Изменение настроек группы {{group}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0011", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Изменение прав на группу {{group}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0012", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Удаление группы {{group}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0013", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Включение доступа к участку {{cnsid}} для группы {{group}}"
//                                                                         ,"EventPriority", 0),
//                                                     "US_0014", makeMapping("CategoryIS", ActionsAudit_category::CyberSecurity
//                                                                         ,"ModuleName", Secur_Credentials::Security
//                                                                         ,"Description", "Отключение доступа к участку {{cnsid}} для группы {{group}}"
//                                                                         ,"EventPriority", 0)
//                                                     );
