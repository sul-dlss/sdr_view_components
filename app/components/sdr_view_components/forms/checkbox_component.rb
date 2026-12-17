# frozen_string_literal: true

module SdrViewComponents
  module Forms
    # Component for form checkbox field
    class CheckboxComponent < FieldComponent
      # @param checkbox_first [Boolean] Whether to render the checkbox before its label, rather than after it.
      #   Bootstrap floats the checkbox left either way; this changes the DOM order, and so the order
      #   in which a screen reader in browse mode reaches the checkbox and its label.
      def initialize(checkbox_first: false, **args)
        @checkbox_first = checkbox_first
        args[:container_classes] = merge_classes('form-check', args[:container_classes])
        args[:label_default_class] = 'form-check-label'
        args[:variant] = :help_text_below
        super(**args)
      end

      def input_component
        SdrViewComponents::Forms::BasicCheckboxComponent.new(form:, field_name:, **input_args)
      end

      def input_before_label?
        @checkbox_first
      end
    end
  end
end
