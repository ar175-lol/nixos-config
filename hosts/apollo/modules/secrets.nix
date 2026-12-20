{
  config,
  inputs,
  pkgs,
  ...
}: {
  # Post-quantum native age key (AGE-SECRET-KEY-PQ-1...), generated on apollo
  # and deliberately outside the repo. The secrets are encrypted only to
  # age1pq... recipients; see docs/secrets.md before changing this.
  age.identityPaths = ["/var/lib/age/agenix_pq"];

  age.secrets = {
    ar175-password.file = ../../../secrets/ar175-password.age;
    mom-password.file = ../../../secrets/mom-password.age;
  };

  environment.systemPackages = [inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default];

  users.users.ar175.hashedPasswordFile = config.age.secrets.ar175-password.path;
  users.users.mom.hashedPasswordFile = config.age.secrets.mom-password.path;
}
