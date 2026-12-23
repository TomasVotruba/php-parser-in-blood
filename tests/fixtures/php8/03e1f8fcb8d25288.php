<?php
class OrderService
{
    private ?LeadRepository $repository;

    public function boot()
    {
        $local = $this->repository;
    }
}