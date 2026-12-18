# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SdrViewComponents::Forms::RadioButtonComponent, type: :component do
  let(:form) { build_form(test_model) }
  let(:test_model) { build_model(test_string_field:) }
  let(:test_string_field) { 'option1' }
  let(:field_name) { :test_string_field }

  it 'creates field with label' do
    render_inline(described_class.new(form:, field_name:, input_value: 'value1'))
    expect(page).to have_css('label.form-check-label[for="test_string_field_value1"]:not(.visually-hidden)',
                             text: field_name)
    expect(page).to have_css('input.form-check-input[type="radio"]#test_string_field_value1:not(.is-invalid)')
    expect(page).to have_no_css('p.form-text')
    expect(page).to have_no_css('div.invalid-feedback.is-invalid')
    expect(page.find('input.form-check-input[type="radio"]')).not_to be_checked
  end

  it 'renders the label before the input' do
    render_inline(described_class.new(form:, field_name:, input_value: 'value1'))
    expect(page).to have_css('div.form-check > label.form-check-label ~ input.form-check-input[type="radio"]')
  end

  context 'when radio_first is true' do
    it 'renders the input before the label' do
      render_inline(described_class.new(form:, field_name:, input_value: 'value1', radio_first: true,
                                        label_text: 'Value 1'))
      expect(page).to have_css('div.form-check > input.form-check-input[type="radio"] + label.form-check-label',
                               text: 'Value 1')
      expect(page).to have_no_css('label.form-check-label ~ input')
    end
  end

  context 'when label is hidden' do
    it 'creates field with hidden label' do
      render_inline(described_class.new(form:, field_name:, input_value: nil, label_hidden: true))
      expect(page).to have_css('label.form-check-label.visually-hidden', text: field_name)
    end
  end

  context 'when value of field name is the selected option' do
    it 'renders with the checkbox already checked' do
      render_inline(described_class.new(form:, field_name:, input_value: 'option1'))
      expect(page.find('input.form-check-input[type="radio"]')).to be_checked
    end
  end

  context 'when help text is provided' do
    it 'creates field with help text' do
      render_inline(described_class.new(form:, field_name:, input_value: nil, help_text: 'Helpful text'))
      expect(page).to have_css("input[aria-describedby='#{field_name}_help']")
      expect(page).to have_css("p.form-text[id='#{field_name}_help']", text: 'Helpful text')
    end
  end

  context 'when field has an error' do
    before do
      test_model.errors.add(field_name, 'is required')
    end

    it 'creates field with invalid feedback' do
      render_inline(described_class.new(form:, field_name:, input_value: nil))
      expect(page).to have_css('.form-check-input.is-invalid')
      expect(page).to have_css('div.invalid-feedback.is-invalid', text: 'is required')
    end
  end

  context 'when a group of radio buttons shares a field with an error' do
    before do
      test_model.errors.add(field_name, 'is required')
    end

    it 'renders the error once, with the radios described by it' do
      html = [
        described_class.new(form:, field_name:, input_value: 'value1', show_errors: false),
        described_class.new(form:, field_name:, input_value: 'value2', show_errors: false),
        SdrViewComponents::Forms::InvalidFeedbackComponent.new(form:, field_name:)
      ].map { |component| render_inline(component).to_html }.join
      group = Capybara.string(html)

      expect(group).to have_css('div.invalid-feedback', text: 'is required', count: 1)
      expect(group).to have_css('#test_string_field_error', count: 1)
      expect(group).to have_css('input[type="radio"][aria-invalid="true"][aria-describedby="test_string_field_error"]',
                                count: 2)
    end
  end

  context 'when input aria is provided' do
    before do
      test_model.errors.add(field_name, 'is required')
    end

    it 'merges it with the field arias' do
      render_inline(described_class.new(form:, field_name:, input_value: 'value1', help_text: 'Helpful text',
                                        input_aria: { describedby: 'other_id', label: 'Option 1' }))
      expect(page).to have_css('input[aria-invalid="true"]' \
                               '[aria-describedby="test_string_field_error test_string_field_help other_id"]' \
                               '[aria-label="Option 1"]')
    end
  end

  context 'when data is provided' do
    it 'creates field with data' do
      render_inline(described_class.new(form:, field_name:, input_value: nil, input_data: { test: 'test_data' }))
      expect(page).to have_css('input[data-test="test_data"]')
    end
  end

  context 'when input classes are provided' do
    it 'creates field with classes' do
      render_inline(described_class.new(form:, field_name:, input_value: nil, input_classes: 'test-class'))
      expect(page).to have_field(:test_string_field, class: 'form-check-input test-class')
    end
  end

  # The label's for must match the id that form.radio_button generates for the input,
  # otherwise the label is not associated with the input and clicking it does nothing.
  context 'when the value contains characters that are not preserved in an id' do
    {
      'm&m' => 'test_string_field_mm',
      'World' => 'test_string_field_world',
      'Citation Only' => 'test_string_field_citation_only',
      'a.b' => 'test_string_field_a_b'
    }.each do |input_value, expected_id|
      it "associates the label with the input for #{input_value.inspect}" do
        render_inline(described_class.new(form:, field_name:, input_value:))

        expect(page).to have_css("label.form-check-label[for=\"#{expected_id}\"]")
        expect(page).to have_css("input.form-check-input[type=\"radio\"][id=\"#{expected_id}\"]")
      end
    end
  end
end
