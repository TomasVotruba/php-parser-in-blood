<?php
trait HasCache
{
    private array $cache = [];
}
trait Cacheable
{
    use HasCache;
}
class Service
{
    use Cacheable;
}