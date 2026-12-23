<?php
class OrderService
{
    private LeadRepository|OrderRepository $repository;

    public function boot()
    {
        $local = $this->repository;
    }
}