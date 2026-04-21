// $License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author Danil
*/

//----------------------------------------------------------------------------------------
// Libraries used (#uses)
#uses "application/services/tree_view/dm/DM_conf"
#uses "uss_userSettings"
#uses "application/services/tree_view/Secur_cnsTreeViewService"
#uses "classes/Secur_nodePermissions"
//----------------------------------------------------------------------------------------
/**
	@brief Класс реализует отображение групп доступа для экранки
	@details
*/
class Secur_nodePermissionsView
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
///Шэйп таблицы с группами
	private shape tblGroups;
///Имя выбранной ноды
	private string selectedNode;
///Объект управления разрешением кому отображать ноды
	private shared_ptr <Secur_nodePermissions> nodePermissions;
	private shared_ptr <Secur_cnsTreeView> cnsTreeView;
//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------
/**
	@brief Конструктор
	@param shapes шейпы панели
	@param cnsTreeView объект дерева топологии
*/
	public Secur_nodePermissionsView(mapping shapes
							,shared_ptr <Secur_cnsTreeView> cnsTreeView)
	{
		tblGroups = shapes["tblGroups"];
		string dpTopology = cnsTreeView.cnsPanelTopology.GetDpPanelTopology();
		this.selectedNode = cnsTreeView.GetActiveCnsId();
		this.cnsTreeView = cnsTreeView;
		this.nodePermissions = new Secur_nodePermissions(dpTopology);

	}
//----------------------------------------------------------------------------------------
/**
	@brief Заполнение таблицы данными
	@details
	@version 0.1
	@date 2022-09-09
*/
	public void FillTablePermission()
	{
		this.FillTableWithExistingGroups();
		dyn_string groupsVisible = nodePermissions.GetGroupsAccessForNode(this.selectedNode);
		int linesNum = tblGroups.lineCount();
		for(int i = 0; i < linesNum; i++)
		{
			string name;
			getValue(tblGroups, "cellValueRC", i, "GroupName", name);
			if(dynContains(groupsVisible, name) > 0)
				setValue(tblGroups, "cellValueRC", i, "Visible", TRUE);
			else
				setValue(tblGroups, "cellValueRC", i, "Visible", FALSE);
		}
	}
//----------------------------------------------------------------------------------------
/**
	@brief Изменение настроек безопасности для ноды
	@details
	@version 0.1
	@date 2022-09-09
*/
	public void ChangeGroupVisible(int row, bool visible)
	{
		string nameGroup;
		getValue(tblGroups, "cellValueRC", row, "GroupName", nameGroup);
		nodePermissions.SetGroupVisibilityForNode(
			this.selectedNode
			,nameGroup
			,visible
		);
		nodePermissions.SaveChanges();
	}
//----------------------------------------------------------------------------------------
/**
	@brief Устанавливает видимость группы для дочерних объектов
	@details
	@param group группа
	@param add true - добавление / false - удаление
	@version
	@date 2022-03-17
*/
	public void ChangeGroupVisibleChilds(string group, bool add = TRUE, string node = this.selectedNode)
	{
		dyn_mapping childsData = cnsTreeView.cnsPanelTopology.GetGhildsConfig(node);
		for(int i = 1; i <= dynlen(childsData); i++)
		{
			string childNodeId = childsData[i]["CnsId"];
			nodePermissions.SetGroupVisibilityForNode(childNodeId, group, add);
			if (childNodeId != node && dynlen(cnsTreeView.cnsPanelTopology.GetGhildsConfig(childNodeId)) > 1)
				this.ChangeGroupVisibleChilds(group, add, childNodeId);
		}
		if (node == this.selectedNode)
			nodePermissions.SaveChanges();
	}

//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
//----------------------------------------------------------------------------------------
/**
	@brief Заполнение таблицы всеми группами которые есть
	@details
	@version 0.1
	@date 2022-09-09
*/
	private void FillTableWithExistingGroups()
	{
		tblGroups.deleteAllLines();
		dyn_string groupName;
		dyn_string groupFullNames;
		dpGet(
			"_Groups.UserName"	,groupName
			,"_Groups.FullName"	,groupFullNames
		);
		tblGroups.appendLines(
			dynlen(groupName)
			,"GroupName", groupName
			,"Groups", groupFullNames
		);
	}
};
