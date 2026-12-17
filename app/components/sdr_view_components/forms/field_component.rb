# frozen_string_literal: true

module SdrViewComponents
  module Forms
    # Base component for all form fields.
    class FieldComponent < BaseComponent
      renders_one :additional_container_content

      # @param show_errors [Boolean] Whether to render the field's invalid feedback. Set to false when several
      #   inputs share a field (e.g. a radio button group) and the error is rendered once elsewhere. The input
      #   still gets aria-invalid and an aria-describedby pointing at the field's error id.
      def initialize(form:, field_name:, container_classes: [], variant: :default, show_errors: true, **args) # rubocop:disable Metrics/ParameterLists
        @form = form
        @field_name = field_name
        @container_classes = container_classes
        @variant = variant
        # In the help_text_below variant, the help text is rendered below the input field.
        # This is necessary for some types of fields such as checkboxes.
        raise ArgumentError, 'invalid variant' unless %i[default help_text_below].include?(@variant)

        @show_errors = show_errors
        @args = args
        super()
      end

      attr_reader :form, :args, :field_name, :variant

      # Any component that inherits from FieldComponent must implement this method
      # or provide its own template.
      def input_component
        raise NotImplementedError
      end

      ##########################################################################
      # Argument builders for the various sub-components of a form field.
      # These methods extract arguments from the main args hash
      # based on a prefix convention.

      # Returns a hash of arguments for the container element.
      # Prefix and argument with 'container_' in order for it to be passed to
      # the container div. (i.e. :container_class will be passed as :class to
      # the container div)
      def container_args
        args_for(args:, prefix: 'container_')
      end

      # Returns a hash of arguments for the error element.
      # Prefix and argument with 'error_' in order for it to be passed to
      # to the invalid feedback element.
      def error_args
        args_for(args:, prefix: 'error_')
      end

      # Returns a hash of arguments for the help text element.
      # Prefix and argument with 'help_' in order for it to be passed to
      # to the help text element.
      def help_text_args
        args_for(args:, prefix: 'help_').merge({ id: help_text_id })
      end

      # Returns a hash of arguments for the input element.
      # Prefix and argument with 'input_' in order for it to be passed to
      # the input element.
      # A caller-supplied :input_aria is merged with the field's arias, with
      # describedby values joined. The field's own arias (e.g. invalid, required)
      # take precedence, so a caller can't override the field's error state.
      def input_args
        args_for(args:, prefix: 'input_').then do |input|
          input.merge({ aria: merge_arias(field_aria, input[:aria]) })
        end
      end

      # Returns a hash of arguments for the label element.
      # Prefix and argument with 'label_' in order for it to be passed to
      # the label element.
      def label_args
        args_for(args:, prefix: 'label_')
      end

      # Subclasses may override, e.g., for radio buttons.
      def label_field_name
        field_name
      end

      def container_classes
        merge_classes(@container_classes)
      end

      def help_text_below?
        variant == :help_text_below
      end

      # Subclasses may override to render the input before the label, e.g., for checkboxes.
      def input_before_label?
        false
      end

      def show_errors?
        @show_errors
      end
      ##########################################################################

      private

      def merge_arias(arias, other_arias)
        return arias if other_arias.blank?

        arias.merge(other_arias.symbolize_keys) do |key, value, other_value|
          key == :describedby ? merge_actions(value, other_value) : value
        end
      end

      def error_aria
        InvalidFeedbackSupport.arias_for(field_name:, form:).tap do |arias|
          arias[:describedby] = merge_actions(arias[:describedby], help_text_id) if help_text_args[:text].present?
        end
      end

      def field_aria
        error_aria.tap do |arias|
          # Set aria-required if we want to indicate required, but the field
          # does not actually have a required attribute
          #
          # This is used for collection/work forms where we do server-side
          # validation and don't want to block form submission on empty fields
          arias[:required] = true if @args[:mark_required]
        end
      end

      def help_text_id
        @help_text_id ||= form.field_id(field_name, 'help')
      end
    end
  end
end
