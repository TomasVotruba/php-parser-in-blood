<?php
class Base
{
    protected function log($message) {}
}

class Child extends Base
{
    protected function log($message) { return func_get_args(); }
}