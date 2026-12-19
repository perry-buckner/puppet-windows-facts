# puppet-windows-facts

Custom Facter facts for Windows Server, from a Puppet/Hiera environment
managing 5,000+ Windows servers.

## The story

At Travelers, Perry Buckner wrote a small Ruby custom fact — before AI
assistants, syntax worked out from public examples — that answered one
question: **is this server a domain controller?** True or false, so
manifests could branch on it. Short code, real production use.

This repo is a clean-room public version of that idea, rewritten from
scratch. No employer code or data. Two companion facts in the same style
(pending reboot, WSUS target group) are included as samples.

## Facts

| Fact | Returns | How |
|---|---|---|
| `is_domain_controller` | `true` / `false` | `Win32_ComputerSystem.DomainRole >= 4` (4 = BDC, 5 = PDC), NTDS service registry fallback |
| `pending_reboot` | `true` / `false` | Component Based Servicing + Windows Update reboot markers, `PendingFileRenameOperations` |
| `wsus_target_group` | string or `nil` | `TargetGroup` under the Windows Update policy key |

## Usage

Drop `lib/facter/*.rb` into a module's `lib/facter/` directory (or a
`facterpath` location), then branch in manifests:

```puppet
if $facts['is_domain_controller'] {
  # domain-controller-only configuration
}

if $facts['pending_reboot'] {
  notify { 'Reboot pending': }
}
```

Verify on a node:

```
facter is_domain_controller pending_reboot wsus_target_group
```

## Attribution

Modeled on Perry Buckner's production custom fact. Public versions
rewritten clean-room; companion facts are samples in the same style.

- Profile: https://github.com/perry-buckner
- Site: https://perry-buckner.github.io
- PowerShell toolkit: https://github.com/perry-buckner/windows-server-toolkit
