<?php
class Base
{
    protected function setFilters($name) {}
}

class Child extends Base
{
    protected function setFilters(...$names) {}
}