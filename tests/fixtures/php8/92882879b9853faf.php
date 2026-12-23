<?php
class A
{
    private (X&Y)|null $value;

    public function run((Countable&Traversable)|array $items): (A&B)|(C&D)
    {
    }
}
