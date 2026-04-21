/**
  @file PasswordPolicyConfig.ctl
  These constants allow the adjusting of the password policy can.
    This policy is used for check and generation and is activated by default.
    With the config entry [auth] passwordPolicy = 0 it can be disabled.
    The following variables can be adjusted:

      - UPPERCASE_MIN_COUNT: the minimum count of the uppercase characters
      - UPPERCASE_CHARS: the uppercase characters that are used
      - LOWERCASE_MIN_COUNT: the minimum count of the lowercase characters
      - LOWERCASE_CHARS: the lowercase characters that are used
      - SPECIAL_MIN_COUNT: the minimum count of the special characters
      - SPECIAL_CHARS: the special characters that are used
      - DIGIT_MIN_COUNT: the minimum count of the digit characters
      - DIGIT_CHARS: the digit characters that are used
      - PASSWORD_MIN_LENGTH: the minimum length of the full password
      - PASSWORD_CHARS: all characters that are used in a password

    @note The adjustements should be reasonable, which means that contradicting settings, e.g. UPPERCASE_MIN_COUNT = 10 and PASSWORD_MIN_LENGTH = 8, will always lead to a failing policy.
*/

//-------------------------CONSTANTS FOR PASSWORD POLICY-----------------------------------------

const int UPPERCASE_MIN_COUNT = 1; /**< Minimum count of uppercase characters within a password */
const string UPPERCASE_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"; /**< Allowed uppercase characters */

const int LOWERCASE_MIN_COUNT = 0; /**< Minimum count of lowercase characters within a password */
const string LOWERCASE_CHARS = "abcdefghijklmnopqrstuvwxyz"; /**< Allowed lowercase characters */

const int SPECIAL_MIN_COUNT = 1; /**< Minimum count of special characters within a password */
const string SPECIAL_CHARS = "!#$%&()*+,-./:;<=>?@_{}"; /**< Allowed special characters */

const int DIGIT_MIN_COUNT = 0; /**<  Minimum count of digits within a password */
const string DIGIT_CHARS = "0123456789"; /**< Allowed digits */

const int PASSWORD_MIN_LENGTH = 8; /**<  Minimum password length */
const string PASSWORD_CHARS = UPPERCASE_CHARS + LOWERCASE_CHARS + SPECIAL_CHARS + DIGIT_CHARS; /**< All allowed characters (UPPERCASE_CHARS + LOWERCASE_CHARS + SPECIAL_CHARS + DIGIT_CHARS)*/

const int PASSWORD_EXPIRATION = 60*60*24*30; /**<  Default password expiration date sec */

//------------------------------------------------------------------------------------------------
