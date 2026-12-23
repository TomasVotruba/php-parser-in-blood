<?php
class Service
{
    public function boot($x)
    {
        $local = str_contains($x, 'a');
    }
}