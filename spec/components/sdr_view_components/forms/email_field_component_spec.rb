# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SdrViewComponents::Forms::EmailFieldComponent, type: :component do
  let(:form) { build_form(test_model) }
  let(:test_model) { build_model(test_string_field:) }
  let(:test_string_field) { 'person@example.edu' }
  let(:field_name) { :test_string_field }

  it 'creates field with label' do
    render_inline(described_class.new(form:, field_name:))
    expect(page).to have_css('label.form-label', text: field_name)
    expect(page).to have_css('input.form-control[type="email"][value="person@example.edu"]:not(.is-invalid)')
    expect(page).to have_no_css('p.form-text')
    expect(page).to have_no_css('div.invalid-feedback.is-invalid')
  end

  context 'when help text is provided' do
    it 'creates field with help text' do
      render_inline(described_class.new(form:, field_name:, help_text: 'Helpful text'))
      expect(page).to have_css('input[type="email"][aria-describedby="test_string_field_help"]')
      expect(page).to have_css('p.form-text[id="test_string_field_help"]', text: 'Helpful text')
    end
  end

  context 'when field has an error' do
    before do
      test_model.errors.add(field_name, 'is invalid')
    end

    it 'creates field with invalid feedback' do
      render_inline(described_class.new(form:, field_name:))
      expect(page).to have_css(
        'input.form-control.is-invalid[type="email"][aria-invalid="true"][aria-describedby="test_string_field_error"]'
      )
      expect(page).to have_css('div.invalid-feedback.is-invalid', text: 'is invalid')
    end
  end

  context 'when field is marked as required (server-side validation)' do
    it 'creates input with aria-required attribute' do
      render_inline(described_class.new(form:, field_name:, mark_required: true))
      expect(page).to have_css('input[type="email"][aria-required="true"]')
    end
  end

  context 'when input args are provided' do
    it 'passes them to the input' do
      render_inline(described_class.new(form:, field_name:, input_placeholder: 'name@example.edu',
                                        input_classes: 'extra-class'))
      expect(page).to have_field(type: 'email', class: %w[form-control extra-class], placeholder: 'name@example.edu')
    end
  end
end
