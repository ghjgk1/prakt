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
public float getBarLineScale(float currentValue, float maxValue, float minValue, bool inverted = false)
{
  if (currentValue > maxValue)
    return 0;

  if (currentValue < minValue)
    return 1;

  float total, value;

  if (maxValue > 0 && minValue == 0)
  {
    total = maxValue;
    value = currentValue;
  }
  else if (minValue > 0)
  {
    total = maxValue - minValue;
    value = currentValue - minValue;
  }
  else if (maxValue == 0)
  {
    total = abs(minValue);
    value = total - abs(currentValue);
  }
  else if (maxValue > 0 && minValue < 0)
  {
    total = maxValue + abs(minValue);
    value = currentValue >= 0 ? total / 2 + currentValue : total / 2 -  abs(currentValue);
  }
  else
  {
    total = abs(minValue) - abs(maxValue);
    value = abs(minValue) + currentValue;
  }

  float result = value / total > 1 ? 0 : value / total < - 1 ? 1 : inverted ? value / total : 1 - value / total;
  return result;
}

//--------------------------------------------------------------------------------
//@private members
//--------------------------------------------------------------------------------

