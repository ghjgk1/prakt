/// @cond ETM_Internal
/**
  @file $relPath
  @brief LoginFrameworkView. View Class of base panel (Loginframework).
*/

/**
  @brief LoginFrameworkView class implements the LoginFrameworkChildView interface.
  This class implements a LoginFrameworkChildView for the vision/loginFramework/SystemUseNotification.pnl
  @details This class implements the view for vision/login.pnl. It handles setting and getting the properties
  of elements in the base panel as well as implementing the logic to switch between child panels.
*/
class LoginFrameworkView
{
  private mixed m_panel; //is actually the panel as an object
  private string m_btnCancel;
  private string m_btnAccept;
  private string m_btnHelp;
  private string m_cmbBxLanguage;
  private string m_txtPlatform;
  private string m_txtVersion;
  private string m_txtWelcome;
  private string m_enterBtnAsGuest;

  private string m_childPanel;
  private int m_langIndex;
  private bool m_initialized = FALSE;

  //--------------------------------------------------------------------------------
  //@public members
  //--------------------------------------------------------------------------------

  /**
    @brief Constructor of class LoginFrameworkView.
    @details Assigns all elements in the base panel, as well as the panel itself to a member variable.
    The parameters are optional since when these are first instanced, a panel does not exist (member variable
    of LoginFrameworkController) and values cannot be passed.

    <table>
    <caption id="multi_row">Parameters</caption>
    <tr><th>Parameter <th>Description
    <tr><td>mixed panel <td> Variable to access panel has to be called by passing "self" in a panel
    <tr><td>btnCancel <td colspan="2">Name of btn_Cancle in panel.
    <tr><td>btnAccept <td colspan="2"> Name of btn_Accept in panel.
    <tr><td>btnHelp<td colspan="2">  Name of btn_Help in panel.
    <tr><td>cmbBxLanguage<td colspan="2"> Name of cmbBx_Language in panel.
    <tr><td>txtPlatform<td colspan="2"> Name of txt_platform in panel.
    <tr><td>txtVersion<td colspan="2">  Name of txt_welcome in panel.
    </table>
  */
  public LoginFrameworkView(
    mixed panel = "",
    string btnCancel = "",
    string btnAccept = "",
    string btnHelp = "",
    string cmbBxLanguage = "",
    string txtPlatform = "",
    string txtVersion = "",
    string txtWelcome = "",
    string enterBtnAsGuest = ""
  )
  {
    m_panel = panel;
    m_btnCancel = btnCancel;
    m_btnAccept = btnAccept;
    m_btnHelp = btnHelp;
    m_cmbBxLanguage = cmbBxLanguage;
    m_txtPlatform = txtPlatform;
    m_txtVersion = txtVersion;
    m_txtWelcome = txtWelcome;
    m_enterBtnAsGuest = enterBtnAsGuest;
  }

  /**
    @brief The method returns the member variable m_btnCancle
    @return string m_btnCancel A string value stored in the member variable m_btnCancel.
  */
  public string getBtnCancel()
  {
    return m_btnCancel;
  }

  public string getBtnEnterAsGuestVisible()
  {
    return m_enterBtnAsGuest;
  }

  /**
    @brief The method returns the member variable m_btnAccept
    @return string m_btnAccept Value stored in the member variable m_btnAccept.
  */
  public string getBtnAccept()
  {
    return m_btnAccept;
  }

  /**
    @brief The method returns the member variable m_btnHelp.
    @return string m_btnHelp Value stored in member variable m_btnHelp.
  */
  public string getBtnHelp()
  {
    return m_btnHelp;
  }

  /**
    @brief The method returns the member variable m_cmbBxLanguage
    @return string m_cmbBxLanguage Value stored in the member variable m_cmbBxLanguage.
   */
  public string getCmbBxLanguage()
  {
    return m_cmbBxLanguage;
  }

  /**
    @brief The method returns the member variable m_txtPlatform
    @return string m_txtPlatform Value stored in the member variable m_txtPlatform.
   */
  public string getTxtPlatform()
  {
    return m_txtPlatform;
  }

  /**
    @brief The method returns the member variable m_txtVersion.
    @return string m_txtVersion Value stored in the member variable m_txtVersion.
   */
  public string getTxtVersion()
  {
    return m_txtVersion;
  }

  /**
    @brief The method returns the member variable m_txtWelcome.
    @return string m_txtWelcome Value stored in the member variable m_txtWelcome.
  */
  public string getTxtWelcome()
  {
    return m_txtWelcome;
  }

  /**
    @brief The method sets the items of the language combo box in the base panel.
    @param languages dyn_string containing all languages available in a project.
   */
  public void setCmbBxLanguageItems(dyn_string languages)
  {
    string activeLang = getLocale(getActiveLang());

    int pos = dynContains(languages, activeLang);

    setValue(m_cmbBxLanguage, "items", languages);
    setValue(m_cmbBxLanguage, "selectedPos", pos > 0 ? pos : 1);
  }
/**
    @brief The method returns the value stored in the member variable m_langIndex
    @return int m_langIndex: value of the m_langIndex.
  */
  public int getLangIndex()
  {
    return m_langIndex;
  }

  /**
    @brief The method sets the value of member variable m_langindex to the value of the
    input parameter
    @param langIndex Value to be stored in the m_langIndex.
  */
  public void setLangIndex(int langIndex)
  {
    m_langIndex = langIndex;
  }

  /**
    @brief The method sets the tooltips and/or text to elements in the base panel.

  */
  public void setLanguage()
  {
    this.setObjectText(m_btnHelp, getCatStr("para", "help", m_langIndex));
    this.setObjectToolTip(m_btnHelp, getCatStr("para", "help", m_langIndex));
    this.setObjectToolTip(m_cmbBxLanguage, getCatStr("OaLogin", "chooseLang", m_langIndex));
    this.setObjectText(m_txtWelcome, getCatStr("OaLogin", "login_welcometext", m_langIndex));
  }
  /**
    @brief The method sets set the member variable m_initialized to the value of the
    input parameter. This function is called with TRUE when the view is initialized and the member_variables
    are set.
    @param initialized Value to be stored in the member variable m_initialized.
  */
  public void setInitialized(bool initialized)
  {
    m_initialized = initialized;
  }

  /**
    @brief The method returns if the view has been initialized.
    @return bool m_initialized Value of the member variable m_initialized.
  */
  public bool isInitialized()
  {
    return m_initialized;
  }

  /**
    @brief The method adds a new childpanel to base panel and deletes the old one.
    This function is called by the old childpanel. Therefore no code after removeSymbol()
    will be called.

    parameter | description
    ------------- | -------------
    panel | Panel to be added to the base panel.
    dollars |	Dollar parameters for the child panel.
  */
  public void switchPanel(string panel, dyn_string dollars)
  {
    if (getShape("SpacerLogin") != 0)
      addSymbol(myModuleName(), m_panel.name, panel, panel, 0, "login", dollars);
    else
      addSymbol(myModuleName(), m_panel.name, panel, panel, dollars, 0,0,0,1,1);

    if(m_childPanel != "")
    {
      string tempPanel = m_childPanel;
      m_childPanel = panel;
      removeSymbol(myModuleName(), m_panel.name, tempPanel); // nothing can happen after this because calling symbol is removed
    }
    else
    {
      m_childPanel = panel;
    }
  }

  /**
    @brief The method returns the text of an object.
    @param object Name of the object from which the text should be returned.
    @return string text Text of the object.
  */
  public string getObjectText(string object)
  {
    string text;
    getValue(object, TEXT, text);
    return text;
  }

/**
    @brief The method sets the enabled property of the given object.

    parameter | description
    ------------- | -------------
    object | Name of the object which should be (dis)abled.
    enabled |	The value to which the enabled property should be set.
  */
  public void setObjectEnabled(string object, bool enabled)
  {
    setValue(object, ENABLED, enabled);
  }

  /**
    @brief The method sets the visible property of the given object.

    parameter | description
    ------------- | -------------
    object | Name of the object which should be (in)visible.
    enabled |	The value to which the visible property should be set.
  */
  public void setObjectVisible(string object, bool visible)
  {
    setValue(object, VISIBLE, visible);
  }

  /**
    @brief The method sets the text property of the given object.

    parameter | description
    ------------- | -------------
    object | Name of the object which text should be set.
    enabled |	The value to which the text should be set.
  */
  public void setObjectText(string object, string text)
  {
    setValue(object, TEXT, text);
  }

  /**
    @brief The method sets the tooltip property of the given object.

    parameter | description
    ------------- | -------------
    object | Name of the object which tooltip should be set.
    enabled |	The value to witch the tooltip should be set.
  */
  public void setObjectToolTip(string object, string toolTip)
  {
    setValue(object, TOOLTIP, toolTip);
  }
};
/// @endcond
