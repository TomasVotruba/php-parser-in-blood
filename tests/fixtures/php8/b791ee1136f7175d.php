<?php
class Base
{
    public function __construct(protected string $value) {}
}

class Child extends Base {}