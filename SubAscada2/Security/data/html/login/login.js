$(document).ready(function()
{
  updateLangContent();
  //set the product version
  $("span#productVersion").html(initData.productVersion);

  checkSupportedBrowserPrerequisite = function()
  {
      return (
          Util.isWebSocketSupported() &&
          Util.isCanvasSupported() &&
          Util.isLocalStorageSupported() &&
          (Util.isInternetExplorer() ? Util.getInternetExplorerVersion() > 10 ? true : false : true)
      )
  }


  $("#username").keyup(function(event)
  {
    if (event.keyCode === 13) {
        $("#loginButton").click();
    }
  });

  $("#password").keyup(function(event)
  {
    if (event.keyCode === 13) {
        $("#loginButton").click();
    }
  });

  $("#password-control").click(function()
  {
    if ($('#password').attr('type') == 'password'){
      $(this).addClass('view');
      $('#password').attr('type', 'text');
    } else {
      $(this).removeClass('view');
      $('#password').attr('type', 'password');
    }
    return false;
  });

  $("#loginButton").click(function()
  {
    let username = $("#username").val();
    let password = $("#password").val();
    if (username === "")
    {
      return;
    }
    var oReq = new XMLHttpRequest();

    oReq.onreadystatechange = function(data)
    {
      if (this.readyState === 4)
      {
        if (this.status === 200)
        {
          document.location.href = "/data/ulc/ulc.html" + window.location.search;
        }
        else
        {
          if (this.status === 401)
          {
            alert("Неправильный логин или пароль");
          }
        }
      }
    };
    oReq.open("GET", "/data/ulc/auth.json", true, username, password);
    oReq.send();
  });

    if (checkSupportedBrowserPrerequisite())
    {
      document.getElementById('mainDiv').style.display = 'block';
    }
    else
    {
      var _ETMU = ETM_utilsCheckBrowser;
      ETM_Alert.browserSupport(_ETMU.isMobile(), Util.isWebSocketSupported(), Util.isCanvasSupported(), Util.isLocalStorageSupported());
    }


});

var updateLangContent = function()
{
  $("span.welcomeText").html(initData.lang.welcomeText);
  $("input.usernameEmptyText").attr("placeholder", initData.lang.usernameEmptyText);
  $("input.passwordEmptyText").attr("placeholder", initData.lang.passwordEmptyText);
  $("input#loginButton").attr("value", initData.lang.login);
  $("input#cancelButton").attr("value", initData.lang.cancel);
};