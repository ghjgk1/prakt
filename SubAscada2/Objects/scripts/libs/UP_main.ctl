// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
	@file $relPath
	@copyright $copyright
	@author Danil
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)
//--------------------------------------------------------------------------------
// Variables and Constants

//--------------------------------------------------------------------------------
//-------------------------------------------------------------------------------------------
/**
	@brief Установка иконок панели
	@details
	@param data 1-иконка 2-объект заливки
	@version 0.1
	@date 2022-02-28
	@return
*/

void IconChangeCB(dyn_anytype data, string dp, dyn_string theme)
{
	string icon = data[1];
	shape shp = data[2];
	shp.fill("[pattern,[fit,any," + theme[1] + "/" + icon + "]]");
}



/**
	@brief Получить относительный путь к изображению панели
	@details Изображение панели требуется при отправке панели на печать.
	Встроенная функция printPanel не работает в ULX клиенте
	@version 0.1
	@date 2022-10-26
*/
string UP_GetRelPanelImagePath()
{
    string directory = "\\data\\print\\images\\"+getUserName() + "\\";
    if(!isdir(PROJ_PATH + directory ))
    {
        mkdir(PROJ_PATH + directory);
    }
    return directory + "panelimage_"+ (long)getCurrentTime() + ".png";
}


/**
	@brief Печать панели
	@param moduleName имя модуля
	@param panelName имя панели
	@version 0.1
	@date 2022-10-26
	@return
*/
void UP_PrintPanel(string moduleName, string panelName)
{
	mapping diplsaySettings = jsonDecode(myDisplayName(1));

    if(diplsaySettings["model"] == "ulc")
    {
        string imageFile = UP_GetRelPanelImagePath();
        setValue(moduleName + "." + panelName + ":", "imageToFile", PROJ_PATH + imageFile);

		//TODO: Вынести хост в конфиг
        openUrl(UP_ULC_HOST_URL + "/data/print/print.html?type=image&printable=" + imageFile);
    }
    else
    {
        printPanel(moduleName,panelName, "panelOnly", 1);
    }
}
