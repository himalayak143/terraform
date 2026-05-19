resource "aws_s3_bucket" "terra-tf" {
  bucket = "terra-tf-bucketk7685"

  tags = {

    name = "terra-tf-bucketk7685"
  }
}

resource "aws_s3_bucket_versioning" "terra-tf-versioning" {
  bucket = aws_s3_bucket.terra-tf.id
  versioning_configuration {
    status = "Enabled"
  }
}
