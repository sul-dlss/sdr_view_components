# frozen_string_literal: true

module SdrViewComponents
  module Forms
    # Component for form email field
    class BasicEmailFieldComponent < BasicComponent
      def call
        form.email_field field_name, class: classes, **args
      end

      def classes
        merge_classes('form-control', @classes)
      end
    end
  end
end
