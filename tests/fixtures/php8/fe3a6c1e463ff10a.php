<?php
class RedisAdapter
{
    public function __construct(
        #[Autowire(env: 'json:MAUTIC_CACHE_ADAPTER_REDIS')]
        array $servers,
        #[First, Second] private string $namespace,
    ) {
    }
}
