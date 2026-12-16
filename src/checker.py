"""Offline phone number line-type detection."""
import phonenumbers
from phonenumbers import PhoneNumberType

MAX_NUMBERS = 20
MOBILE, FIXED, OTHER, INVALID = "موبایل", "ثابت", "نوع دیگر", "نامعتبر"
UNCLEAR = "موبایل یا ثابت (قابل تشخیص نیست)"

_DIGITS = str.maketrans("۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩", "01234567890123456789")
_TYPES = {
    PhoneNumberType.MOBILE: MOBILE,
    PhoneNumberType.FIXED_LINE: FIXED,
    PhoneNumberType.FIXED_LINE_OR_MOBILE: UNCLEAR,
}


def split_numbers(text):
    """One number per line (commas also accepted)."""
    text = (text or "").replace("،", "\n").replace(",", "\n")
    return [line.strip() for line in text.splitlines() if line.strip()]


def classify(raw):
    value = raw.translate(_DIGITS).strip()
    if value.startswith("00"):
        value = "+" + value[2:]
    try:
        number = phonenumbers.parse(value, None)
    except phonenumbers.NumberParseException:
        return INVALID
    if not phonenumbers.is_valid_number(number):
        return INVALID
    return _TYPES.get(phonenumbers.number_type(number), OTHER)
