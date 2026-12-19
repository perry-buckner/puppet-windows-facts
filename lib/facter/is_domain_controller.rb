# frozen_string_literal: true

# is_domain_controller.rb
#
# Custom Facter fact: is the Windows server a domain controller?
#
# Modeled on a production fact Perry Buckner wrote at Travelers (pre-AI,
# syntax worked out from public examples). This public version is a
# clean-room rewrite — no employer code or data.
#
# How it works:
#   Win32_ComputerSystem.DomainRole values:
#     0 = Standalone Workstation
#     1 = Member Workstation
#     2 = Standalone Server
#     3 = Member Server
#     4 = Backup Domain Controller
#     5 = Primary Domain Controller
#   DomainRole >= 4 means the box is a domain controller.
#
# Usage in a manifest:
#   if $facts['is_domain_controller'] {
#     # DC-only configuration
#   }

Facter.add(:is_domain_controller) do
  confine kernel: 'windows'

  setcode do
    begin
      require 'win32ole'
      wmi = WIN32OLE.connect('winmgmts://./root/cimv2')
      computers = wmi.ExecQuery('SELECT DomainRole FROM Win32_ComputerSystem')
      role = nil
      computers.each { |computer| role = computer.DomainRole }
      !role.nil? && role >= 4
    rescue StandardError
      # Fall back to checking for the NTDS service, which only exists
      # on domain controllers.
      begin
        require 'win32/registry'
        Win32::Registry::HKEY_LOCAL_MACHINE.open(
          'SYSTEM\CurrentControlSet\Services\NTDS'
        ) { |_key| true }
      rescue StandardError
        false
      end
    end
  end
end
