<?php
foo(<<<EOT
  x
  EOT, 1);
foo(<<<EOT
  x
  EOT)->bar();
