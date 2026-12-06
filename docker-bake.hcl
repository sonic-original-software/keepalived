target "default" {
  tags = [ "keepalived" ]
}

group "cd" { targets = ["default"] }
