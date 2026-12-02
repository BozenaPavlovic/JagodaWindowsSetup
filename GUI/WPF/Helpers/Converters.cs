using System;
using System.Globalization;
using System.Windows;
using System.Windows.Data;
using System.Windows.Media;

namespace JagodaWindowsSetup.WPF.Converters
{
    /// <summary>
    /// Converts boolean to Visibility (inverse of built-in BooleanToVisibilityConverter)
    /// </summary>
    public class InverseBooleanToVisibilityConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            bool boolValue = false;
            if (value is bool)
            {
                boolValue = (bool)value;
            }
            return boolValue ? Visibility.Collapsed : Visibility.Visible;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            bool result = true;
            if (value is Visibility)
            {
                Visibility visibility = (Visibility)value;
                result = visibility != Visibility.Visible;
            }
            return result;
        }
    }

    /// <summary>
    /// Converts null to Visibility
    /// </summary>
    public class NullToVisibilityConverter : IValueConverter
    {
        public Visibility TrueValue { get; set; }
        public Visibility FalseValue { get; set; }

        public NullToVisibilityConverter()
        {
            TrueValue = Visibility.Visible;
            FalseValue = Visibility.Collapsed;
        }

        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            bool isNull = value == null;
            if (!isNull && value is string)
            {
                string str = (string)value;
                isNull = string.IsNullOrWhiteSpace(str);
            }
            return isNull ? TrueValue : FalseValue;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }

    /// <summary>
    /// Inverts a boolean value
    /// </summary>
    public class BooleanInverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            bool boolValue = false;
            if (value is bool)
            {
                boolValue = (bool)value;
            }
            return !boolValue;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            bool boolValue = false;
            if (value is bool)
            {
                boolValue = (bool)value;
            }
            return !boolValue;
        }
    }

    /// <summary>
    /// Converts equality comparison to Visibility
    /// </summary>
    public class EqualityToVisibilityConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            if (value == null && parameter == null)
                return Visibility.Visible;

            if (value == null || parameter == null)
                return Visibility.Collapsed;

            return value.Equals(parameter) ? Visibility.Visible : Visibility.Collapsed;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }

    /// <summary>
    /// Formats a string with parameters
    /// </summary>
    public class StringFormatConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            string format = parameter as string;
            if (!string.IsNullOrEmpty(format))
            {
                return string.Format(culture, format, value);
            }
            return value != null ? value.ToString() : string.Empty;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }

    /// <summary>
    /// Converts log level to color
    /// </summary>
    public class LogLevelToColorConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            string level = value as string;
            if (!string.IsNullOrEmpty(level))
            {
                string upperLevel = level.ToUpperInvariant();
                if (upperLevel == "ERROR" || upperLevel == "FATAL" || upperLevel == "CRITICAL")
                {
                    return new SolidColorBrush(Color.FromRgb(0xFF, 0x6B, 0x6B));
                }
                else if (upperLevel == "WARN" || upperLevel == "WARNING")
                {
                    return new SolidColorBrush(Color.FromRgb(0xFF, 0xD9, 0x3D));
                }
                else if (upperLevel == "INFO" || upperLevel == "INFORMATION")
                {
                    return new SolidColorBrush(Color.FromRgb(0x4A, 0x90, 0xD9));
                }
                else if (upperLevel == "DEBUG" || upperLevel == "TRACE")
                {
                    return new SolidColorBrush(Color.FromRgb(0x75, 0x75, 0x75));
                }
                else if (upperLevel == "SUCCESS")
                {
                    return new SolidColorBrush(Color.FromRgb(0x4E, 0xCD, 0xC4));
                }
            }
            return new SolidColorBrush(Color.FromRgb(0x1A, 0x1A, 0x1A));
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }

    /// <summary>
    /// Converts enum to boolean for RadioButton binding
    /// </summary>
    public class EnumToBooleanConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            if (value == null || parameter == null)
                return false;

            string enumValue = value.ToString();
            string targetValue = parameter.ToString();

            return enumValue.Equals(targetValue, StringComparison.OrdinalIgnoreCase);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            bool boolValue = false;
            if (value is bool)
            {
                boolValue = (bool)value;
            }
            if (boolValue && parameter != null)
            {
                return Enum.Parse(targetType, parameter.ToString());
            }
            return Binding.DoNothing;
        }
    }

    /// <summary>
    /// Multi-value converter for AND logic
    /// </summary>
    public class AndMultiConverter : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            if (values == null) return false;
            foreach (object value in values)
            {
                bool boolValue = false;
                if (value is bool)
                {
                    boolValue = (bool)value;
                }
                if (!boolValue)
                    return false;
                if (value == null)
                    return false;
            }
            return true;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }

    /// <summary>
    /// Multi-value converter for OR logic
    /// </summary>
    public class OrMultiConverter : IMultiValueConverter
    {
        public object Convert(object[] values, Type targetType, object parameter, CultureInfo culture)
        {
            if (values == null) return false;
            foreach (object value in values)
            {
                bool boolValue = false;
                if (value is bool)
                {
                    boolValue = (bool)value;
                }
                if (boolValue)
                    return true;
                if (value != null && !(value is bool))
                    return true;
            }
            return false;
        }

        public object[] ConvertBack(object value, Type[] targetTypes, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}