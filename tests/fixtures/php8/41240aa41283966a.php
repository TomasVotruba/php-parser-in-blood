<?php
class Service
{
    public function boot($x)
    {
        $local = \Foo\sprintf('%s', $x);
    }
}