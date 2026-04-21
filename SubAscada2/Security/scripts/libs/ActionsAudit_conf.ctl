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
#uses "application/services/tree_view/Secur_SetShapePropertyService"
//--------------------------------------------------------------------------------
// Variables and Constants
//--------------------------------------------------------------------------------
/**
 * @brief Биты категорий ИБ
*/
enum ActionsAudit_category
{
	NONE = 0,
	CyberSecurity,
	UserActions
};
/**
 * @brief
*/
struct ActionsAudit_action                //не используется
{
	time registrationTime;                  //определяется автоматически
	ActionsAudit_category categoryIS;       //передает пользователь
	string userId;                          //определяется автоматически
	string systemName;                      //определяется автоматически
  string computerName;                    //определяется автоматически
  string digitalModelObject;              //определяется автоматически getDollarValue($id),
                                                      //можно сделать передаваемым параметром для открываемых панелей
  string moduleName;                      //передает пользователь
  string eventCode;                       //передает пользователь
  mapping additionalParameters;           //передает пользователь
  int eventPriority;                      //передает пользователь, предустановлен 10
  int hash;                               //hash всего маппинга без данного параметра
};
/**
 * @brief Точка данных записи действия пользователя '_ActionsAudit_root_SystemConfiguration'
*/
const string ACTIONSAUDIT_DPE = "_ActionsAudit_";

/**
 * @brief Количество дней, при превышении которых необходимо создать лог
*/
const int ACTIONSAUDIT_TREND_MAX_DAYS_NOTIFICATION = 5;

/**
 * @brief Количество записей, при превышении которых необходимо создать лог, для библиотеки "Таблицы"
*/
const int ACTIONSAUDIT_TABLE_MAX_ROWS_NOTIFICATION = 500;

/**
 * @brief Количество записей, при превышении которых необходимо создать лог, для библиотеки "Сообщения"
*/
const int ACTIONSAUDIT_MESSAGE_MAX_ROWS_NOTIFICATION = 500;

/**
 * @brief Ключи, используемые при регистрации действия пользователя
*/
const dyn_string ACTIONSAUDIT_KEYS = makeDynString("SystemName"
                                                  ,"ComputerName"
                                                  ,"DigitalModelObject"
                                                  ,"ModuleName"
                                                  ,"EventCode"
                                                  ,"Description"
                                                  ,"EventPriority");

/**
 * @brief Соответствие бит-текст для категорий ИБ
*/
const mapping ACTIONSAUDIT_CATEGORIES_MAP = makeMapping(ActionsAudit_category::CyberSecurity 	,"CyberSecurity"
                                                      , ActionsAudit_category::UserActions	,"UserActions");

/**
 * @brief Соответствие бит-текст для модулей
*/
const mapping ACTIONSAUDIT_CREDENT_MAP = makeMapping(Secur_Credentials::Security 	,"Security"
                                                    ,Secur_Credentials::Trend	,"Trend"
                                                    ,Secur_Credentials::Tables	,"Tables"
                                                    ,Secur_Credentials::Production	,"Production"
                                                    ,Secur_Credentials::DigitModel	,"DigitalModel"
                                                    ,Secur_Credentials::Events		,"Events"
                                                    ,Secur_Credentials::Messages	,"Messages"
                                                    ,Secur_Credentials::Reports	,"Reports"
                                                    //,Secur_Credentials::General ,"General"
                                                    //,Secur_Credentials::Notifications, "Notifications"
                                                    );
