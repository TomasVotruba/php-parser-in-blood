<?php
class Base
{
    protected function setFilters($name) {}
}

class Middle extends Base {}

class Leaf extends Middle
{
    protected function setFilters($name) {}
}