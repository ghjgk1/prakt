// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author Finist
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)
#uses "classes/userManagement/UserManagementHooks"
#uses "classes/userManagement/UserManagementUser"
#uses "classes/userManagement/UserManagement"
#uses "classes/userManagement/PasswordPolicyConfig"
//--------------------------------------------------------------------------------
// Variables and Constants

struct Secur_TimeIntervalSettings
{
	bool IsStartBoundActive = FALSE;
	bool IsEndBoundActive = FALSE;
	time StartTimeBound;
	time EndTimeBound;
};

class Secur_UserDefinedSettings
{
	private shared_ptr<UserManagement> m_um = nullptr;
	private shared_ptr<UserManagementUser> m_user = nullptr;
	private shared_ptr<UserManagementGroup> m_group = nullptr;
	private private string userName;
	private mapping props = makeMapping("Email"		,"Email"
                    ,"PwdExpiration"		,"PwdExpiration"
										,"LastPwd"			,"lastPwd"
										,"LastPwdChange"	,"lastPwdChange"
										,"LockDate"			,"lockDate"
										,"MustChangePwd"	,"mustChangePwd"
										,"UnlimitedPwd"		,"unlimitedPwd"
										,"WrongPwdNumber"	,"wrongPwdNumber"
										,"Theme"			,"Theme"
										,"HistTimeStart"	,"HistTimeStart"
										,"HistTimeEnd"		,"HistTimeEnd"
										);
	public Secur_UserDefinedSettings(string userName)
	{
		this.userName = userName;
		m_um = UserManagement::getInstance();
		m_user = m_um.getUserByName(userName);
	}
	public int InitUserDefinedSettings()
	{
		string userName = m_user.getName();
		for (int i = 1; i <= mappinglen(props); i++)
		{
			string key   = mappingGetKey(props, i);
			string value = props[key];
			string dpSettings = "_uss_" + value;
			string dpUserSettings = "_usr_" + userName + "_" + value;
			if(!dpExists(dpUserSettings))
			{
				int ierr;
				dpCopy(dpSettings, dpUserSettings, ierr);
				dpCopyOriginal(dpSettings, dpUserSettings, ierr);
				if(value == "PwdExpiration")
				{
					dyn_string content = makeDynString(PASSWORD_EXPIRATION);
					dpSet(dpUserSettings + ".Content", content);
				}

			}
		}
	}
	public bool MustChangePwd()
	{
		if(m_user.getDomain() != "") return FALSE;
		bool mustChangeExpiration = FALSE;
		bool mustChangeHandle = FALSE;
		bool unlimitedPwd = FALSE;
		int timeDuration = 0;
		time LastPwdChange;
		dyn_string result =  GetUserContentSetting(props["MustChangePwd"]);
		if(dynlen(result) > 0)
			mustChangeHandle = result[1];
		result = GetUserContentSetting(props["PwdExpiration"]);
		if(dynlen(result) > 0)
			timeDuration = result[1];
		result = GetUserContentSetting(props["LastPwdChange"]);
		if(dynlen(result) > 0)
			LastPwdChange = result[1];
		if(period(LastPwdChange) != 0 && timeDuration != 0)
		{
			if(period(getCurrentTime()) > period(LastPwdChange) + timeDuration)
				mustChangeExpiration = TRUE;
		}
		result = GetUserContentSetting(props["UnlimitedPwd"]);
		if(dynlen(result) > 0)
		{
			unlimitedPwd = result[1];
		}
		if(unlimitedPwd)
			mustChangeExpiration = FALSE;
		if(mustChangeExpiration || mustChangeHandle)
			return TRUE;
		return FALSE;
	}

/**
@brief Функция проверки необходимости смены пароля для пользователя
@details Функция проверяет необходимость изменения пароля (по инд.настройкам пользователя:сменить пароль при след.входе или истечении срока действия)
и, при необходимости, вызывает соответствующее окно.
@details Вызванное окно смены пароля блокирует все действия пользователя,
пока не будет произведена смена пароля - сделано для невозможности пользователем игнорировать требование.
@author Кущенко А.А.
@date 06.10.2023
*/
  public void Secur_ChangePass(string userName)
  {
    if(MustChangePwd())
	  {
    dyn_float df;
    dyn_string ds;
    do {
				ChildPanelOnCentralModalReturn("vision/changePassword.pnl",
											getCatStr("STD", "changepassword"),
		      								makeDynString("$username:" + userName), df, ds);
       }
    while ((dynlen(df) == 0) || (df[1] == 0));
	  }
  }

	public Secur_TimeIntervalSettings GetTimeIntervalData()
	{
		Secur_TimeIntervalSettings timeIntervalSettings;
		dyn_string dsresult = GetUserContentSetting("HistTimeStart");
		if(dynlen(dsresult) == 2)
		{
			timeIntervalSettings.IsStartBoundActive = dsresult[1];
			timeIntervalSettings.StartTimeBound = dsresult[2];
		}
		dsresult = GetUserContentSetting("HistTimeEnd");
		if(dynlen(dsresult) == 2)
		{
			timeIntervalSettings.IsEndBoundActive = dsresult[1];
			timeIntervalSettings.EndTimeBound = dsresult[2];
		}
		return timeIntervalSettings;
	}
	public void SetTimeIntervalData(Secur_TimeIntervalSettings timeIntervalSettings)
	{
		SetUserContentSetting(
			"HistTimeStart"
			,makeDynString(
				timeIntervalSettings.IsStartBoundActive
				,timeIntervalSettings.StartTimeBound
			)
		);
		SetUserContentSetting(
			"HistTimeEnd"
			,makeDynString(
				timeIntervalSettings.IsEndBoundActive
				,timeIntervalSettings.EndTimeBound
			)
		);
	}
	public void SetNewTimeSetPwd(time t)
	{
		string sTime = t;
		SetUserContentSetting(props["LastPwdChange"], sTime);

	}
	public bool GetUserSettingBool(string setting)
	{
		bool bresult = FALSE;
		dyn_string dsresult = GetUserContentSetting(setting);
		if(dynlen(dsresult) > 0)
		{
			bresult = dsresult[1];
		}
		return bresult;
	}

  	public string GetUserSettingString(string setting)
	{
		string sresult = "";
		dyn_string dsresult = GetUserContentSetting(setting);
		if(dynlen(dsresult) > 0)
		{
			sresult = dsresult[1];
		}
		return sresult;
	}

	public float GetUserPwdExpiration()
	{
		float intresult = 0;
		dyn_string dsresult = GetUserContentSetting(props["PwdExpiration"]);
		if(dynlen(dsresult) > 0)
		{
			intresult = dsresult[1];
			int secInDay = 60*60*24;
			intresult = intresult / secInDay;
		}
		return intresult;
	}
	public int SetUserPwdExpiration(float value)
	{
		float expiration = value * 60*60*24;
		dyn_string temp = makeDynString(expiration);
		SetUserContentSetting(props["PwdExpiration"], temp);
	}
  	public void SetUserEmail(string email)
	{
		SetUserContentSetting(props["Email"], email);
	}
	public void SetUserSettingBool(string setting, bool value)
	{
		dyn_string temp = makeDynString(value);
		SetUserContentSetting(setting, temp);
	}
	private int SetUserContentSetting(string setting, anytype content)
	{
		dpSet("_usr_" + userName + "_" + setting + ".Content", content);
	}
	private anytype GetUserContentSetting(string setting)
	{
		anytype content;
		if(dpExists("_usr_" + userName + "_" + setting + ".Content"))
			dpGet("_usr_" + userName + "_" + setting + ".Content", content);
		return content;
	}
};
