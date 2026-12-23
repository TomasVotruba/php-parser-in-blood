<?php
class OrderService
{
    private \Mautic\LeadBundle\Entity\LeadRepository $repository;

    public function boot()
    {
        $local = $this->repository;
    }
}