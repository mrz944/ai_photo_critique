module ExifHelper
  def format_exposure_bias(exposure_bias)
    return "0 EV" if exposure_bias.to_f.zero?

    value = exposure_bias.to_f
    sign = value.positive? ? "+" : "-"
    abs_value = value.abs

    if abs_value == 1
      "#{sign}1 EV"
    elsif (abs_value * 3).to_i == 1
      "#{sign}1/3 EV"
    elsif (abs_value * 3).to_i == 2
      "#{sign}2/3 EV"
    else
      "#{sign}#{abs_value} EV"
    end
  end

  def format_f_number(f_number)
    "f/#{format_fraction(f_number)}"
  end

  def format_focal_length(focal_length)
    "#{format_fraction(focal_length)} mm"
  end

  def format_exposure_time(exposure_time)
    if exposure_time.is_a?(String) && exposure_time.include?('/')
      "#{exposure_time} s"
    else
      "#{format_fraction(exposure_time)} s"
    end
  end

  private

  def format_fraction(fraction)
    return fraction unless fraction.is_a?(String) && fraction.include?('/')
    numerator, denominator = fraction.split('/').map(&:to_f)
    "%g" % (numerator / denominator).round(3)
  end
end
