# frozen_string_literal: true

#
# Copyright 2017, Artem Sidorenko
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

describe 'os-hardening::auditd' do
  cached(:chef_run) do
    ChefSpec::SoloRunner.new.converge(described_recipe)
  end

  subject { chef_run }

  it 'should install auditd' do
    is_expected.to install_package('auditd')
  end

  context 'with a separate audit dispatcher (audit < 3.0)' do
    let(:chef_run) do
      ChefSpec::SoloRunner.new.converge(described_recipe)
    end

    before do
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with('/sbin/audispd').and_return(true)
    end

    it 'should configure the dispatcher' do
      is_expected.to render_file('/etc/audit/auditd.conf').with_content { |content|
        expect(content).to match(%r{^dispatcher = /sbin/audispd$})
        expect(content).to match(/^disp_qos = lossy$/)
      }
    end
  end

  context 'without a separate audit dispatcher (audit >= 3.0)' do
    let(:chef_run) do
      ChefSpec::SoloRunner.new.converge(described_recipe)
    end

    before do
      allow(File).to receive(:exist?).and_call_original
      allow(File).to receive(:exist?).with('/sbin/audispd').and_return(false)
    end

    it 'should not set the deprecated dispatcher options' do
      is_expected.to render_file('/etc/audit/auditd.conf').with_content { |content|
        expect(content).not_to match(/^(dispatcher|disp_qos) /)
        expect(content).to match(/^num_logs = 5\nname_format = NONE$/)
      }
    end
  end
end
