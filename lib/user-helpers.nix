{ dotfilesRoot, ... }:
{
  ageObtainUserPassword = username: {
    age.secrets.${username} = {
      file = (dotfilesRoot + "/secrets/user_passwords/${username}.age");
      owner = "root";
      group = "root";
    };
  };
  genUser = name: {
    ${name} = {
      isNormalUser = true;
      description = name;
      home = "/home/${name}";
    };
  };

}
