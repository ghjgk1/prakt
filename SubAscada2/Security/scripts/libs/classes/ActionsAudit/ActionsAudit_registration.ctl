// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author D
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)
//--------------------------------------------------------------------------------
#uses "application/services/tree_view/Secur_SetShapePropertyService"
#uses "ActionsAudit_conf"
#uses "ActionsAudit_events"
#uses "UP_conf_ulc"
//--------------------------------------------------------------------------------
// Variables and Constants
//--------------------------------------------------------------------------------
/**
 * @brief
 *
*/
class ActionsAudit_registration
{
  /**
   * @brief Аудирование события
   * @param eventCode код события, параметры кода события можно указать в 'ActionsAudit_events' в ACTIONSAUDIT_EVENTCODES
   * @param category категория события
   * @param moduleName модуль события
   * @param description описание события с ключами дополнительных параметров 'Текст события {{keyExample}}'
   * @param additionalParameters дополнительные параметры в виде массива makeMapping(keyExample, keyValue)
   * @param eventPriority приоритет события
  */
  static public void Registration(string eventCode
                                  , mapping additionalParameters = makeMapping()
                                  , ActionsAudit_category category = ActionsAudit_category::UserActions
                                  , Secur_Credentials moduleName = Secur_Credentials::Messages
                                  , string description = ""
                                  , int eventPriority = 0)
  {
    if (ACTIONSAUDIT_REGONLYFROMLIST && !mappingHasKey(ACTIONSAUDIT_EVENTCODES, eventCode))
      return;

    mapping conf = mappingHasKey(ACTIONSAUDIT_EVENTCODES, eventCode) ? ACTIONSAUDIT_EVENTCODES[eventCode] : makeMapping();

    if (mappingHasKey(conf, "IsActive") && !conf["IsActive"])
      return;

    mapping event = makeMapping("SystemName", getSystemName()
                                , "ComputerName", GetComputerName()
                                , "DigitalModelObject", (isDollarDefined("$id") ? getDollarValue("$id") : "")
                                , "EventCode", eventCode
                                , "AdditionalParameters", additionalParameters
                                , "ModuleName", (mappingHasKey(conf, "ModuleName") ? ACTIONSAUDIT_CREDENT_MAP[conf["ModuleName"]] : ACTIONSAUDIT_CREDENT_MAP[moduleName])
                                , "Description", (mappingHasKey(conf, "Description") ? FormatDescription(conf["Description"], additionalParameters) : FormatDescription(description, additionalParameters))
                                , "EventPriority", (mappingHasKey(conf, "EventPriority") ? conf["EventPriority"] : eventPriority));

    string dpAction = ACTIONSAUDIT_DPE + getUserName() + "_" + (mappingHasKey(conf, "CategoryIS") ? ACTIONSAUDIT_CATEGORIES_MAP[conf["CategoryIS"]] : ACTIONSAUDIT_CATEGORIES_MAP[category]);

    if (!dpExists(dpAction))
    {
      dpCreate(dpAction, "_ActionsAudit");
      dpSetWait(dpAction + ".ActionData" + ":_archive.._type", DPCONFIG_DB_ARCHIVEINFO
                , dpAction + ".ActionData" + ":_archive.._archive", TRUE
                , dpAction + ".ActionData" + ":_archive.1._type", DPATTR_ARCH_PROC_VALARCH
                , dpAction + ".ActionData" + ":_archive.1._class", getSystemName() + "_NGA_G_EVENT"
                , dpAction + ".ActionData" + ":_archive.1._std_type", DPATTR_VALUE_SMOOTH
                , dpAction + ".ActionData" + ":_archive.1._std_tol", 10

                , dpAction + ".Hash" + ":_archive.._type", DPCONFIG_DB_ARCHIVEINFO
                , dpAction + ".Hash" + ":_archive.._archive", TRUE
                , dpAction + ".Hash" + ":_archive.1._type", DPATTR_ARCH_PROC_VALARCH
                , dpAction + ".Hash" + ":_archive.1._class", getSystemName() + "_NGA_G_EVENT"
                , dpAction + ".Hash" + ":_archive.1._std_type", DPATTR_VALUE_SMOOTH
                , dpAction + ".Hash" + ":_archive.1._std_tol", 10);
    }

    string oldHash;
    dpGet(dpAction + ".Hash", oldHash);

    string eventJson = jsonEncode(event);
    string hash = CreateEventHash(eventJson, dpAction, oldHash);

    mapping action = makeMapping("Hash", hash
                                 , "Event", eventJson);

    dpSet(dpAction + ".ActionData", jsonEncode(action)
          , dpAction + ".Hash", hash);
  }

  static public string CreateEventHash(string eventJson, string dp, string oldHash)
  {
    return cryptoHash(eventJson + dp + oldHash, "SHA1");
  }

  static private string GetComputerName()
  {
    mapping displaySetting = jsonDecode(myDisplayName(1));

    if (displaySetting["model"] == "ulc" && mappingHasKey(UP_ULC_HOST_URL, getHostname()))
      return UP_ULC_HOST_URL[getHostname()];

    return displaySetting["model"];
  }

  static private string FormatDescription(string description, mapping parameters)
  {
    for (int i = 0; i < parameters.count(); i++)
      strreplace(description, "{{" + parameters.keyAt(i) + "}}", parameters.valueAt(i));

    return description;
  }
};

