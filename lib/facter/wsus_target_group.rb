# frozen_string_literal: true

# wsus_target_group.rb
#
# Custom Facter fact: which WSUS target group is this server in?
#
# Clean-room sample in the same style as is_domain_controller.rb.
# Reads the client-side targeting group from the Windows Update policy
# key. Returns nil when client-side targeting is not configured.

Facter.add(:wsus_target_group) do
  confine kernel: 'windows'

  setcode do
    require 'win32/registry'

    begin
      Win32::Registry::HKEY_LOCAL_MACHINE.open(
        'SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
      ) do |key|
        group = key['TargetGroup']
        group.nil? || group.empty? ? nil : group
      end
    rescue StandardError
      nil
    end
  end
end
