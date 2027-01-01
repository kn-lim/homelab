stack "dreamingway-bot" {
  source = "${find_in_parent_folders("_stacks/dreamingway-bot")}"

  path = "dreamingway-bot"

  values = {
    name = "dreamingway-bot"

    credential = {
      vault_name  = "Homelab"
      secret_name = "dreamingway-bot"
    }
  }
}
