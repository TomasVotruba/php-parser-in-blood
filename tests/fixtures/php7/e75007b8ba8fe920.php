<?php
trait Greets
{
    public function greet(): string { return 'hi'; }
}
class Service
{
    use Greets;
}