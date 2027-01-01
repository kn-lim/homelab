unit "onepassword-secret-read" {
  source = "${find_in_parent_folders("_units/onepassword/read")}"

  path = "onepassword-secret-read"

  values = {
    vault_name  = values.credential.vault_name
    secret_name = values.credential.secret_name
  }
}

unit "chattingway" {
  source = "${find_in_parent_folders("_units/chattingway")}"

  path = "chattingway"

  autoinclude {
    dependency "onepassword-secret-read" {
      config_path = unit.onepassword-secret-read.path

      mock_outputs = {
        fields = {
          public_key           = "public_key"
          token                = "token"
          cloudflare_api_token = "cloudflare_api_token"
          cloudflare_zone_id   = "cloudflare_zone_id"
        }
        sections = {
          for game in try(values.games, []) : game => {
            address        = "address"
            container_name = "container_name"
            instance_arn   = "arn:aws:ec2:us-west-2:123456789012:instance/i-mock"
          }
        }
      }

      mock_outputs_allowed_terraform_commands = ["init", "import", "validate", "plan"]
    }

    inputs = {
      enable_counter_table = try(values.enable_counter_table, false)

      # Each game in values.games, for example "MC", is a section of the 1Password item with the fields that the mock outputs list.
      # The name of the section is the prefix of the environment variables.
      ec2_instance_arns = [for game in try(values.games, []) : dependency.onepassword-secret-read.outputs.sections[game]["instance_arn"]]
      ssm_instance_arns = [for game in try(values.games, []) : dependency.onepassword-secret-read.outputs.sections[game]["instance_arn"]]

      endpoint_environment_variables = {
        DISCORD_BOT_PUBLIC_KEY = dependency.onepassword-secret-read.outputs.fields["public_key"]
        TASK_FUNCTION_NAME     = "${values.name}-task"
      }

      task_environment_variables = merge(
        {
          COUNTER_DISCORD_ADMIN_ROLE = try(values.admin_role, "")
          COUNTER_TABLE_NAME         = "${values.name}-counters"
          DISCORD_BOT_TOKEN          = dependency.onepassword-secret-read.outputs.fields["token"]
        },
        [for game in try(values.games, []) : {
          CLOUDFLARE_API_TOKEN         = dependency.onepassword-secret-read.outputs.fields["cloudflare_api_token"]
          CLOUDFLARE_ZONE_ID           = dependency.onepassword-secret-read.outputs.fields["cloudflare_zone_id"]
          "${game}_ADDRESS"            = dependency.onepassword-secret-read.outputs.sections[game]["address"]
          "${game}_CONTAINER_NAME"     = dependency.onepassword-secret-read.outputs.sections[game]["container_name"]
          "${game}_DISCORD_ADMIN_ROLE" = try(values.admin_role, "")
          "${game}_INSTANCE_ID"        = split("/", dependency.onepassword-secret-read.outputs.sections[game]["instance_arn"])[1]
        }]...
      )
    }
  }

  values = {
    name = values.name
  }
}
