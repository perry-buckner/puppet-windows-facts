# frozen_string_literal: true

# pending_reboot.rb
#
# Custom Facter fact: is a reboot pending on this Windows server?
#
# Clean-room sample in the same style as is_domain_controller.rb.
# Checks the usual registry markers Windows sets when a reboot is
# required (component servicing, Windows Update, pending file renames).

Facter.add(:pending_reboot) do
  confine kernel: 'windows'

  setcode do
    require 'win32/registry'

    markers = [
      'SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
      'SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired',
    ]

    pending = markers.any? do |path|
      begin
        Win32::Registry::HKEY_LOCAL_MACHINE.open(path) { |_key| true }
      rescue StandardError
        false
      end
    end

    unless pending
      begin
        Win32::Registry::HKEY_LOCAL_MACHINE.open(
          'SYSTEM\CurrentControlSet\Control\Session Manager'
        ) do |key|
          pending = !key['PendingFileRenameOperations'].nil?
        end
      rescue StandardError
        pending = false
      end
    end

    pending
  end
end
