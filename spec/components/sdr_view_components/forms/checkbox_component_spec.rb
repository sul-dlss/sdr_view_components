# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SdrViewComponents::Forms::CheckboxComponent, type: :component do
  let(:form) { build_form(test_model) }
  let(:test_model) { build_model(test_boolean_field:) }
  let(:field_name) { :test_boolean_field }
  let(:test_boolean_field) { false }

  it 'creates field with label' do
    render_inline(described_class.new(form:, field_name:))
    expect(page).to have_css('label.form-check-label:not(.visually-hidden)', text: field_name)
    expect(page).to have_css('input.form-check-input[type="checkbox"]:not(.is-invalid)')
    expect(page).to have_no_css('p.form-text')
    expect(page).to have_no_css('div.invalid-feedback.is-invalid')
    expect(page.find('input.form-check-input[type="checkbox"]')).not_to be_checked
  end

  it 'renders the label before the input' do
    render_inline(described_class.new(form:, field_name:))
    expect(page).to have_css('div.form-check > label.form-check-label ~ input.form-check-input[type="checkbox"]')
  end

  context 'when checkbox_first is true' do
    it 'renders the input before the label' do
      render_inline(described_class.new(form:, field_name:, checkbox_first: true, label_text: 'I agree'))
      expect(page).to have_css('div.form-check > input.form-check-input[type="checkbox"] + label.form-check-label',
                               text: 'I agree')
      expect(page).to have_no_css('label.form-check-label ~ input')
    end
  end

  context 'when label is hidden' do
    it 'creates field with hidden label' do
      render_inline(described_class.new(form:, field_name:, label_hidden: true))
      expect(page).to have_css('label.form-check-label.visually-hidden', text: field_name)
    end
  end

  context 'when value of field name is true' do
    let(:test_boolean_field) { true }

    it 'renders with the checkbox already checked' do
      render_inline(described_class.new(form:, field_name:))
      expect(page.find('input.form-check-input[type="checkbox"]')).to be_checked
    end
  end

  context 'when help text is provided' do
    it 'creates field with help text' do
      render_inline(described_class.new(form:, field_name:, help_text: 'Helpful text'))
      expect(page).to have_css("input[aria-describedby='#{field_name}_help']")
      expect(page).to have_css("p.form-text[id='#{field_name}_help']", text: 'Helpful text')
    end
  end

  context 'when field has an error' do
    before do
      test_model.errors.add(field_name, 'is required')
    end

    it 'creates field with invalid feedback' do
      render_inline(described_class.new(form:, field_name:))
      expect(page).to have_css('.form-check-input.is-invalid')
      expect(page).to have_css('div.invalid-feedback.is-invalid', text: 'is required')
    end
  end

  context 'when data is provided' do
    it 'creates field with data' do
      render_inline(described_class.new(form:, field_name:, input_data: { test: 'test_data' }))
      expect(page).to have_css('input[data-test="test_data"]')
    end
  end

  context 'when input classes are provided' do
    it 'creates field with classes' do
      render_inline(described_class.new(form:, field_name:, input_classes: 'test-class'))
      expect(page).to have_field(:test_boolean_field, class: 'form-check-input test-class')
    end
  end
end
