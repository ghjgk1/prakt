/**
  @file $relPath
  UserManagementHooks class
*/

#uses "libCTRL"
#uses "classes/userManagement/PasswordPolicyConfig.ctl"

/**
  This class provides the methods for the UserManagementHooks.
  For available HOOK_* functions please refer to the chapter
  <a href="qthelp://wincc_oa/doc/UserAdmin/Classes/UserManagementHooks/UserManagementHooks.htm">UserManagementHooks</a>.
*/
class UserManagementHooks
{
  //===================================================
  //@public methods
  //===================================================

  /**
    This method checks the group name.

    @param groupName The name of the group to be checked.
    @param errMsg The variable to which the error message is written.

    @return bool Success
  */
  public static bool checkGroupName(string groupName, string& errMsg)
  {
    if (isFunctionDefined("HOOK_checkGroupName"))
    {
      return HOOK_checkGroupName(groupName, errMsg); //COVINFO LINE: defensive (cannot be reached with automatic tests)
    }
    else
    {
      errMsg = "";
      return TRUE;
    }
  }

  /**
    This method checks the user name.

    @param userName The user name to be checked.
    @param errMsg The variable to which the error message is written.

    @return bool success
  */
  public static bool checkUserName(string userName, string& errMsg)
  {
    int err = verUserName(userName);
    if(err != 0)
    {
      if(err == -1)
      {
        errMsg = getCatStr("userMan", "emptyUsername");
      }
      else if(err == -2)
      {
        errMsg = getCatStr("userMan", "rootUsername");
      }
      else if(err == -3)
      {
        errMsg = getCatStr("userMan", "usernameExists");
      }
      else
      {
        errMsg = getCatStr("userMan", "invalidUsername");
        strreplace(errMsg, "$pos", err);
        errMsg += " - " + getCatStr("userMan", "invalidChars") + " :,;!?()[]{}\"/\\'|*%@\\t\\$%.";
      }

      return FALSE;
    }

    if (isFunctionDefined("HOOK_checkUserName"))
    {
      return HOOK_checkUserName(userName, errMsg); //COVINFO LINE: defensive (cannot be reached with automatic tests)
    }
    else
    {
      errMsg = "";
      return TRUE;
    }
  }

  /**
  @author hflasch
  Originally implemented in ud_users.pnl (see also IM 117506) as isLegalUserName().
  Re-implemented and moved to userMan.ctl via TFS 47391 as um_verifyUserName().

  @param userName  ... Verifies if the name is a valid user name.

  @return int
   0 ... Name is valid
  -1 ... An empty string was provided
  -2 ... root, Root, ROOT etc. was provided
  -3 ... user with this name already exists
  1-based index of first invalid character
*/
public static int verUserName(string userName)
{
  if (userName == "")
  {
    return -1;
  }

  if (stricmp(userName, "root") == 0)
  {
    return -2;
  }

  if(getUserId(userName) != DEFAULT_USERID)
  {
    return -3;
  }

  string notAllowedChars = " :,;!?()[]{}\"/\\'|*%@\t\"$%.";

  for (int i = 0; i < strlen(userName); i++)
  {
    string ch = (string)userName[i];

    if (strpos(notAllowedChars, ch) >= 0)
      return i + 1;
  }

  return 0;
}

  /**
    This method checks the password quality.

    @param password The chosen password.
    @param errMsg The variable to which the error message is written.

    @return bool Success
  */
  public static bool checkPasswordQuality(string password, string& errMsg)
  {
    if (isFunctionDefined("HOOK_checkPasswordQuality"))
    {
      return HOOK_checkPasswordQuality(password, errMsg); //COVINFO LINE: defensive (cannot be reached with automatic tests)
    }

    int val;
    int returnVal = paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), "auth", "passwordPolicy", val);
    if(returnVal == -1 || val == 1)
    {
      //check if config is valid
      if(!checkPasswordPolicyConstants(errMsg))
      {
        throwError(makeError("", PRIO_WARNING, ERR_PARAM, 0, "PasswordPolicyConfig.ctl", getCatStr("userMan", "invalidPasswordPolicyConfig")));
        return false;
      }

      //generate the patterns for the check
      string uppercasePattern = "*";
      for(int i = 0; i < UPPERCASE_MIN_COUNT; i++)
      {
        uppercasePattern += "[" + UPPERCASE_CHARS + "]*";
      }

      string lowercasePattern = "*";
      for(int i = 0; i < LOWERCASE_MIN_COUNT; i++)
      {
        lowercasePattern += "[" + LOWERCASE_CHARS + "]*";
      }

      string specialPattern = "*";
      for(int i = 0; i < SPECIAL_MIN_COUNT; i++)
      {
        specialPattern += "[" + SPECIAL_CHARS + "]*";
      }

      string digitPattern = "*";
      for(int i = 0; i < DIGIT_MIN_COUNT; i++)
      {
        digitPattern += "[" + DIGIT_CHARS + "]*";
      }

      //check the password
      if(strlen(password) >= PASSWORD_MIN_LENGTH &&
         patternMatch(uppercasePattern, password) &&
         patternMatch(lowercasePattern, password) &&
         patternMatch(specialPattern, password) &&
         patternMatch(digitPattern, password))
      {
        errMsg = "";
        return TRUE;
      }
      errMsg = getCatStr("userMan", "passwordInvalidPolicy");
      return FALSE;
    }
    else
    {
      if(password == "")
      {
        errMsg = getCatStr("userMan", "emptyPasswordNotAllowed");
        return FALSE;
      }
      errMsg = "";
      return TRUE;
    }
  }

    /**
    Проверка диапазона исторических данных(начало).

    @param st - время начала; et - время окончания.
    @param errMsg The variable to which the error message is written.

    @return bool Success
  */
  public static bool checkTimeQuality(time st, time et, string& errMsg)
  {
    if (isFunctionDefined("HOOK_checkTimeQuality"))
    {
      return HOOK_checkTimeQuality(st, et, errMsg); //COVINFO LINE: defensive (cannot be reached with automatic tests)
    }

    if(st > et)
    {
      errMsg = "Дата начала не должна быть больше даты окончания!";
      return FALSE;
    }

    else
    {
      errMsg = "";
      return TRUE;
    }
  }

  /**
    This method generates the initial password.

    @param password The variable the password is written to.
    @param errMsg The variable to which the error message is written.

    @return bool Success
  */
  public static bool generateInitialPassword(string& password, string& errMsg)
  {
    if (isFunctionDefined("HOOK_generateInitialPassword"))
    {
      return HOOK_generateInitialPassword(password, errMsg); //COVINFO LINE: defensive (cannot be reached with automatic tests)
    }

    //check if config is valid
    if(!checkPasswordPolicyConstants(errMsg))
    {
      password = "";
      throwError(makeError("", PRIO_WARNING, ERR_PARAM, 0, "PasswordPolicyConfig.ctl", getCatStr("userMan", "invalidPasswordPolicyConfig")));
      return false;
    }

    //local help variables for safe random generation
    dyn_string dsPassword;
    dsPassword[PASSWORD_MIN_LENGTH] = "";

    //generate uppercase characters in password at a random position according to the password policy
    generatePolicyOnRandomPosition(dsPassword, UPPERCASE_MIN_COUNT, UPPERCASE_CHARS);
    generatePolicyOnRandomPosition(dsPassword, LOWERCASE_MIN_COUNT, LOWERCASE_CHARS);
    generatePolicyOnRandomPosition(dsPassword, SPECIAL_MIN_COUNT, SPECIAL_CHARS);
    generatePolicyOnRandomPosition(dsPassword, DIGIT_MIN_COUNT, DIGIT_CHARS);

    //now fill free places of random password with random characters
    for (int i = 1; i <= PASSWORD_MIN_LENGTH; i++)
    {
      if(dsPassword[i] == "")
      {
        char randomCharacter = PASSWORD_CHARS[secureRandom() % strlen(PASSWORD_CHARS)];
        dsPassword[i] = randomCharacter;
      }
    }

    password = dynStringToString(dsPassword, "");
    errMsg = "";
    return TRUE;
  }

  //===================================================
  //@private methods
  //===================================================

  private static void generatePolicyOnRandomPosition(dyn_string& dsPassword, int policyLength, string chars)
  {
    //generates the needed policy on a random position otherwise the password will be created according to a pattern
    for(int i = 1; i <= policyLength; i++)
    {
      int idx = (secureRandom() % PASSWORD_MIN_LENGTH) + 1;
      while(dsPassword[idx] != "")
      {
        idx = (secureRandom() % PASSWORD_MIN_LENGTH) + 1;
      }
      dsPassword[idx] = chars[secureRandom() % strlen(chars)];
    }
  }

  //===================================================
  //@public methods
  //===================================================

  /**
    This method checks the constants set in the password policy.

    @param errMsg The variable to which the error message is written.

    @return bool Success
  */
  public static bool checkPasswordPolicyConstants(string& errMsg)
  {
    if((UPPERCASE_MIN_COUNT + LOWERCASE_MIN_COUNT + SPECIAL_MIN_COUNT + DIGIT_MIN_COUNT) <= PASSWORD_MIN_LENGTH &&
       (UPPERCASE_MIN_COUNT  >= 0 && strlen(UPPERCASE_CHARS) > 0) &&
       (LOWERCASE_MIN_COUNT  >= 0 && strlen(LOWERCASE_CHARS) > 0) &&
       (SPECIAL_MIN_COUNT    >= 0 && strlen(SPECIAL_CHARS)   > 0) &&
       (DIGIT_MIN_COUNT      >= 0 && strlen(DIGIT_CHARS)     > 0) &&
       (PASSWORD_MIN_LENGTH  >= 0 && strlen(PASSWORD_CHARS)  > 0))
    {
      errMsg = "";
      return TRUE;
    }
    errMsg = getCatStr("userMan", "invalidPasswordPolicyConfig");
    return FALSE;
  }
};
