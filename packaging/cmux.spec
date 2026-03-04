Name:           cmux
Version:        0.61.0
Release:        1%{?dist}
Summary:        Terminal multiplexer CLI for cmux — socket control client for AI coding agents

License:        MIT
URL:            https://github.com/manaflow-ai/cmux
# Source tarball contains the pre-compiled binary + LICENSE, produced by
# scripts/build-linux-rpm.sh before rpmbuild is invoked.
Source0:        %{name}-%{version}.tar.gz

BuildArch:      x86_64
Requires:       glibc

# Swift static-links its stdlib, so no libswift* runtime dep is needed.
%global __requires_exclude ^libswift

%description
cmux is a terminal multiplexer with vertical tabs and agent notification support.
This package provides the cmux CLI, a Unix-socket client used to script and
control a running cmux session from the command line or from AI coding agents
(e.g. Claude Code hooks).

%prep
%setup -q

# Binary is already compiled; nothing to build.
%build

%install
install -D -m 0755 cmux %{buildroot}%{_bindir}/cmux

%files
%license LICENSE
%{_bindir}/cmux

%changelog
* Wed Mar 04 2026 manaflow-ai <hello@cmux.dev> - 0.61.0-1
- Initial Linux RPM packaging
