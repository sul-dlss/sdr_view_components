# frozen_string_literal: true

module SdrViewComponents
  module Forms
    # Component for form email field
    class EmailFieldComponent < FieldComponent
      def input_component
        SdrViewComponents::Forms::BasicEmailFieldComponent.new(form:, field_name:, **input_args)
      end
    end
  end
end
