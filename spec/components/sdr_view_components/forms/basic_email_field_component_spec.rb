# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SdrViewComponents::Forms::BasicEmailFieldComponent, type: :component do
  let(:form) { build_form(test_model) }
  let(:test_model) { build_model(test_string_field:) }
  let(:test_string_field) { 'person@example.edu' }
  let(:field_name) { :test_string_field }

  it 'creates an email input' do
    render_inline(described_class.new(form:, field_name:))
    expect(page).to have_css('input.form-control[type="email"][name="test_string_field"]' \
                             '[value="person@example.edu"]')
  end

  context 'when classes are provided' do
    it 'merges them with form-control' do
      render_inline(described_class.new(form:, field_name:, classes: 'extra-class'))
      expect(page).to have_field(type: 'email', class: %w[form-control extra-class])
    end
  end

  context 'when additional args are provided' do
    it 'passes them to the email field' do
      render_inline(described_class.new(form:, field_name:, required: true, placeholder: 'name@example.edu'))
      expect(page).to have_css('input[type="email"][required][placeholder="name@example.edu"]')
    end
  end
end
