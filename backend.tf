terraform {
  backend "gcs" {
    bucket = "tf-state-lab3-polishchuk-kyrylo-16"
    prefix = "env/dev/var-16.tfstate"
  }
}