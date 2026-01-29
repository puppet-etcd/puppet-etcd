# == Class: etcd::config
#
class etcd::config {
  # Compute a bunch of variables to be compatible with both very old facts and new ones
  $has_os_facts = ($::facts != undef and $::facts['os'] != undef)
  $has_os_family_fact = ($has_os_facts and $::facts['os']['family'] != undef)
  $has_os_release_facts = ($has_os_facts and $::facts['os']['release'] != undef)
  $os_family = $has_os_family_fact ? { false => $::osfamily, default => $::facts['os']['family'] }
  $os_distro_release_major = $has_os_release_facts ? { false => $::operatingsystemmajrelease, default => $facts['os']['release']['major'] }

  if $os_family == 'Ubuntu' {
    file { '/etc/etcd':
      ensure => 'directory',
      owner  => 'etcd',
      group  => 'etcd',
      mode   => '0755',
    }
  }

  file { $::etcd::config_file_path:
    ensure  => 'file',
    content => template("${module_name}/etc/etcd/etcd.conf.erb"),
  }

  file { $::etcd::config_yaml_path:
    ensure  => 'file',
    owner   => 'etcd',
    group   => 'etcd',
    mode    => '0640',
    content => template("${module_name}/etc/etcd/etcd.yml.erb"),
  }

  if $::etcd::manage_package and $::etcd::journald_forward_enable and String($os_distro_release_major) == '7' {
    file { '/etc/systemd/system/etcd.service.d':
      ensure => 'directory',
      owner  => 'root',
      group  => 'root',
      mode   => '0755',
    }
    file { '/etc/systemd/system/etcd.service.d/journald.conf':
      ensure  => file,
      owner   => 'root',
      group   => 'root',
      mode    => '0644',
      content => template("${module_name}/journald.conf.erb"),
    } ~>
    exec { 'systemctl-daemon-reload etcd_service':
      refreshonly => true,
      command     => '/usr/bin/systemctl daemon-reload',
    }
  }

  if String($os_distro_release_major) == '6' {
    file { '/etc/init.d/etcd':
      ensure  => file,
      owner   => 'root',
      group   => 'root',
      mode    => '0755',
      content => template("${module_name}/etc/etcd.init"),
    }
  }
}
