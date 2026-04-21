// License: NOLICENSE
//----------------------------------------------------------------------------------------
/**
 * @file ActionsAudit_controller.ctl
 * @brief
 * @version 0.1
 * @copyright Copyright (c) 2023
 * @author D
 * @defgroup ActionsAudit
 * @date 2024-06-20
*/

///@{
//----------------------------------------------------------------------------------------
// Libraries used (#uses)
//----------------------------------------------------------------------------------------
#uses "classes/ActionsAudit/ActionsAudit_view"
#uses "classes/ActionsAudit/ActionsAudit_model"
//----------------------------------------------------------------------------------------
// Variables and Constants
//----------------------------------------------------------------------------------------
/**
	@brief ActionsAudit_controller обеспечивает получение данных о событиях
*/
class ActionsAudit_controller
{
//----------------------------------------------------------------------------------------
//@private members
//----------------------------------------------------------------------------------------
  shared_ptr <ActionsAudit_view> view;
  shared_ptr <ActionsAudit_model> model;
//----------------------------------------------------------------------------------------
//@public members
//----------------------------------------------------------------------------------------
  /**
   * @brief Конструктор ActionsAudit_controller
  */
  public ActionsAudit_controller(shape panel,string showCategory)
  {
    view = new ActionsAudit_view(panel,showCategory);
    model = new ActionsAudit_model();
  }
  /**
   * @brief Получить события по фильтрам
   * @param filter фильтр времени и dpe
   * @param view класс отображения событий на панели
  */
  public void ShowData()
  {
    this.view.ClearTable();
    this.model.GetData(this.view);
  }
};
///@}
