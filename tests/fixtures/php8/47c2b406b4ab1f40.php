<?php
class OrderService
{
    public function __construct(private readonly LeadRepository $repository)
    {
        $local = $this->repository;
    }
}