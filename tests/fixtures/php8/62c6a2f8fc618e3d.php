<?php
class OrderService
{
    private LeadRepository $repository;

    public function boot($other)
    {
        $local = $other->repository;
    }
}