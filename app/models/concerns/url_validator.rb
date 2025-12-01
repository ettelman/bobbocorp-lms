class UrlValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if value.blank? && options[:allow_blank]
    
    unless value =~ URI::DEFAULT_PARSER.make_regexp(%w[http https])
      record.errors.add(attribute, options[:message] || "must be a valid URL")
    end
  end
end 