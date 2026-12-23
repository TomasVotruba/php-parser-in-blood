<?php
trait HasCache
{
    private array $cache = [];
}
class Service
{
    use HasCache;
}