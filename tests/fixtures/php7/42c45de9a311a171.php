<?php
namespace App;
class Mixed {}
class Never {}
class Child extends Mixed {}
function run($value) {
    new Never();
    return $value instanceof Mixed;
}
