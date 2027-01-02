stack "lplaziv-bot" {
  source = "${find_in_parent_folders("_stacks/dreamingway-bot")}"

  path = "lplaziv-bot"

  values = {
    name = "lplaziv-bot"

    admin_role           = "Maintainers"
    games                = ["MC", "PZ"]

    credential = {
      vault_name  = "Homelab"
      secret_name = "lplaziv-bot"
    }
  }
}
