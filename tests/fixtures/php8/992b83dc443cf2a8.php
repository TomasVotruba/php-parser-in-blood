<?php
class OrderService
{
    public function boot()
    {
        $local = $this->getUser();
    }

    private function getUser(): User
    {
        return $this->user;
    }
}