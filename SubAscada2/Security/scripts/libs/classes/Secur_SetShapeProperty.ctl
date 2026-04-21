enum Secur_Permissions
{
	NONE = 0,
	Open,
	Close,
	Configuration,
	Administration,
	Acknowledgment,
	ManualIput,
	TU,
	CreatingDP,
  NormalUserLvl
};
enum Secur_Credentials
{
	NONE = 0,
	Security,
	DigitModel,
  Exit,
  List,
  Settings,
  Events,
  Button,
  Button_Administrator,
  Button_Operator,
  IO_Field,
  IO_Field_Operator,
  IO_Field_Administrator,
  Trend
};
class Secur_SetShapeProperty
{
	static protected bool hasUserPermission = FALSE;
	static protected mapping m_credent = makeMapping(
		Secur_Credentials::Security 	,"Security"
		,Secur_Credentials::DigitModel	,"DigitModel"
    ,Secur_Credentials::Exit	,"Exit"
    ,Secur_Credentials::List	,"List"
    ,Secur_Credentials::Settings	,"Settings"
    ,Secur_Credentials::Events	,"Events"
    ,Secur_Credentials::Button	,"Button"
    ,Secur_Credentials::Button_Administrator	,"Button_Administrator"
    ,Secur_Credentials::Button_Operator	,"Button_Operator"
    ,Secur_Credentials::IO_Field	,"IO_Field"
    ,Secur_Credentials::IO_Field_Operator	,"IO_Field_Operator"
    ,Secur_Credentials::IO_Field_Administrator	,"IO_Field_Administrator"
    ,Secur_Credentials::Trend	,"Trend"
		);
	static public void Visibility(shape btn, Secur_Credentials area, Secur_Permissions permBit)
	{
		int bit = (int)permBit;
		if(mappingHasKey(m_credent, area))
		{
			getUserPermissionForArea(hasUserPermission, bit, m_credent[area]);
			setValue(btn, "visible", hasUserPermission);
		}
	}
	static public bool Enabled(shape btn, Secur_Credentials area, Secur_Permissions permBit)
	{
		int bit = (int)permBit;
		if(mappingHasKey(m_credent, area))
		{
			getUserPermissionForArea(hasUserPermission, bit, m_credent[area]);
			setValue(btn, "enabled", hasUserPermission);
      return hasUserPermission;
		}
    else return true;
	}

  	static public bool Permission(Secur_Credentials area, Secur_Permissions permBit)
	{
		int bit = (int)permBit;
		if(mappingHasKey(m_credent, area))
		{
			getUserPermissionForArea(hasUserPermission, bit, m_credent[area]);
   			return hasUserPermission;
		}
	}

	static public bool PermissionLvl(Secur_Credentials area, int permission)
	{
		for (int i = 4; i >= permission; i--)
			if (Permission(area, i))
				return true;
		return false;
	}
};

