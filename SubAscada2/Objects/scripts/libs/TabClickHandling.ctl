// $License: NOLICENSE
//--------------------------------------------------------------------------------
/**
  @file $relPath
  @copyright $copyright
  @author Subbotina
*/

//--------------------------------------------------------------------------------
// Libraries used (#uses)

//--------------------------------------------------------------------------------
// Variables and Constants


//--------------------------------------------------------------------------------
//@public members
//--------------------------------------------------------------------------------

public void handleTabClick(bool toggleState, dyn_string borderShapeNames, string gradient)
{
  setValue("BACKGROUND", "fill", toggleState ? "[solid]" : gradient);

  for (int i = 0; i < dynlen(borderShapeNames); i++)
    setValue(borderShapeNames.at(i), "visible", !toggleState);
}
//--------------------------------------------------------------------------------
//@private members
//--------------------------------------------------------------------------------

