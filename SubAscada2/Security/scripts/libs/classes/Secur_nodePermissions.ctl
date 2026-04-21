// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author Danil
*/

//----------------------------------------------------------------------------------------
// Libraries used (#uses)

//----------------------------------------------------------------------------------------
/**
	@brief Класс реализует отображение групп доступа для экранки
	@details
*/
class Secur_nodePermissions
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
///Конфигурация безопасности
	private mapping securityProperty;
///Имя точки топологии
	private string dpTopology;

//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------
/**
	@brief Конструктор
	@param shapes шейпы панели
	@param cnsTreeView объект дерева топологии
*/
	public Secur_nodePermissions(string dpTopology)
	{
		this.dpTopology = dpTopology;
		DpGetSecurity();
	}
//----------------------------------------------------------------------------------------
/**
	@brief Сохранение настроек безопасности для ноды
	@details
	@version 0.1
	@date 2022-09-09
*/
	public void DpGetSecurity()
	{
		string jsonSecurity;
		dpGet(this.dpTopology + ".JsonSecurity", jsonSecurity);
		try
		{
			this.securityProperty = jsonDecode(jsonSecurity);
		}
		catch
		{
			dyn_errClass err = getLastException();
			throwError(err);
		}
	}
//----------------------------------------------------------------------------------------
/**
	@brief Сохранение настроек безопасности для ноды
	@details
	@version 0.1
	@date 2022-09-09
*/
	public void SaveChanges()
	{
		string jsonSecurity = jsonEncode(this.securityProperty);
		dpSet(this.dpTopology + ".JsonSecurity", jsonSecurity);
	}
//----------------------------------------------------------------------------------------
/**
	@brief Возвращает имена групп которые могут видеть ноду
	@details Если нода не существует в конфигурации она создается и выдает разрешение
		группе root
	@version 0.1
	@date 2022-09-09
	return accesGroups группы которые могут выидеть ноду
*/
	public dyn_string GetGroupsAccessForNode(string node)
	{
		if(!mappingHasKey(this.securityProperty, node)
			|| !mappingHasKey(this.securityProperty[node], "Groups"))
		{
			this.securityProperty[node] = makeMapping(
				"Groups", makeDynString("root")
			);
		}
		dyn_string accesGroups = this.securityProperty[node]["Groups"];
		return accesGroups;
	}
//----------------------------------------------------------------------------------------
/**
	@brief Добавляет/удаляет вилимость для группы заданной ноды
	@details
	@param node имя ноды
	@param group группа
	@param add true - добавление / false - удаление
	@version 0.1
	@date 2022-09-09
*/
	public void SetGroupVisibilityForNode(string node, string group, bool add = TRUE)
	{
		if(!mappingHasKey(this.securityProperty, node)
			|| !mappingHasKey(this.securityProperty[node], "Groups"))
		{
			this.securityProperty[node] = makeMapping(
				"Groups", makeDynString("root")
			);
		}
		int posGroup = dynContains(this.securityProperty[node]["Groups"], group);
		if(add && posGroup < 1)
			dynAppend(this.securityProperty[node]["Groups"], group);
		else if(!add && posGroup > 0)
			dynRemove(this.securityProperty[node]["Groups"], posGroup);
	}
};
